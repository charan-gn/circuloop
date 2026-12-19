from __future__ import annotations

import html
import json
import os
import sys
import time
from pathlib import Path
from typing import Any
from urllib.parse import quote

from fastapi import Body, FastAPI, Query, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import HTMLResponse, JSONResponse, RedirectResponse

from crypto import (
    MARKET_BATCH,
    canonical_event,
    sha256_hex,
    validate_public_key,
    verify_signature,
)
from db import BatchNotFound, EventConflict, LedgerDb, PrevMismatch
from discovery import start_discovery
from barter import (
    BarterError,
    apply_deltas,
    barter_deltas,
    derive_offers,
    offer_public,
    validate_barter_event,
)
from prices import router as prices_router
from listings import (
    ListingError,
    create_listing,
    get_listing,
    list_listings,
    list_messages,
    mesh_feed,
    post_message,
    relay_batch,
)
from tokens import compute_balances, trades_for_crop, weighted_price
from validation import ValidationError, validate_actor_registration, validate_event

DEFAULT_DB = Path(__file__).resolve().parent / "circuloop.db"
UI_PORT = os.environ.get("CIRCULOOP_UI_PORT", "8082")


def _link_host(request: Request) -> str:
    hostname = request.url.hostname or "localhost"
    return "localhost" if hostname == "testserver" else hostname


def _public_ledger_url(request: Request) -> str:
    configured = os.environ.get("CIRCULOOP_PUBLIC_LEDGER_URL", "").strip()
    if configured:
        return configured.rstrip("/")
    hostname = _link_host(request)
    port = request.url.port
    authority = hostname if port in (None, 80, 443) else f"{hostname}:{port}"
    return f"{request.url.scheme}://{authority}"


def _public_api_url(request: Request) -> str:
    configured = os.environ.get("CIRCULOOP_PUBLIC_API_URL", "").strip()
    if configured:
        return configured.rstrip("/")
    return f"{request.url.scheme}://{_link_host(request)}:8080"


def _public_ui_url(request: Request) -> str:
    configured = (
        os.environ.get("CIRCULOOP_PUBLIC_UI_URL")
        or os.environ.get("CIRCULOOP_UI_URL")
        or ""
    ).strip()
    if configured:
        return configured if configured.endswith("/") else f"{configured}/"
    return f"{request.url.scheme}://{_link_host(request)}:{UI_PORT}/"


def _discovery_manifest(request: Request) -> dict:
    ledger_url = _public_ledger_url(request)
    api_url = _public_api_url(request)
    ui_url = _public_ui_url(request)
    return {
        "service": "circuloop",
        "ledgerUrl": ledger_url,
        "apiUrl": api_url,
        "uiUrl": ui_url,
        "connectUrl": f"circuloop://connect?ledger={quote(ledger_url, safe='')}",
    }


def http_port() -> int:
    configured = os.environ.get("CIRCULOOP_HTTP_PORT") or os.environ.get("PORT")
    if configured:
        return int(configured)
    args = sys.argv
    for index, arg in enumerate(args):
        if arg == "--port" and index + 1 < len(args):
            return int(args[index + 1])
        if arg.startswith("--port="):
            return int(arg.split("=", 1)[1])
    return 8000


class ApiError(Exception):
    def __init__(self, status: int, error: str, detail: str = "", **extra: Any) -> None:
        self.status = status
        self.payload = {"error": error, "detail": detail, **extra}
        super().__init__(detail)


def event_out(row: dict) -> dict:
    return {
        "eventId": row["event_id"],
        "batchId": row["batch_id"],
        "type": row["type"],
        "actorId": row["actor_id"],
        "ts": row["ts"],
        "lat": row["lat"],
        "lon": row["lon"],
        "data": json.loads(row["data_json"]),
        "prevHash": row["prev_hash"],
        "hash": row["hash"],
        "sig": row["sig"],
    }


def load_batches(db: LedgerDb) -> dict[str, list[dict]]:
    return {
        batch_id: [event_out(row) for row in db.events_for_batch(batch_id)]
        for batch_id in db.register_batches()
    }


def append_one(db: LedgerDb, raw: Any) -> dict:
    try:
        event = validate_event(raw)
    except ValidationError as exc:
        raise ApiError(400, "bad_event", str(exc))

    actor = db.get_actor(event["actorId"])
    if not actor:
        raise ApiError(422, "unknown_actor", "actor is not registered")

    canonical = canonical_event(event)
    if event["hash"] != sha256_hex(canonical):
        raise ApiError(400, "bad_hash", "hash does not match the canonical event")

    if not verify_signature(actor["pub_key"], event["sig"], canonical.encode("utf-8")):
        raise ApiError(400, "bad_signature", "signature does not verify for the actor")

    history = [event_out(row) for row in db.events_for_batch(event["batchId"])]
    already_stored = any(
        item["eventId"] == event["eventId"] and item["hash"] == event["hash"]
        for item in history
    )
    if not already_stored and event["type"] in {"BARTER", "TRANSFER"}:
        batches = load_batches(db)
        offers = derive_offers(batches)
        if event["type"] == "BARTER":
            try:
                validate_barter_event(event, batches, offers)
            except BarterError as exc:
                raise ApiError(exc.status, exc.code, exc.detail, **exc.extra)
        else:
            balances = apply_deltas(
                compute_balances(history),
                barter_deltas(offers).get(event["batchId"]),
            )
            requested = int(event["data"]["tokens"])
            available = balances.get(event["actorId"], 0)
            if requested > available:
                raise ApiError(
                    409,
                    "insufficient_balance",
                    "transfer exceeds the sender's balance",
                    balance=available,
                )

    data_json = json.dumps(
        event["data"],
        sort_keys=True,
        separators=(",", ":"),
        ensure_ascii=False,
    )
    try:
        seq, head = db.append_event(event, data_json, int(time.time() * 1000))
    except PrevMismatch as exc:
        raise ApiError(
            409,
            "prev_mismatch",
            "event does not extend the current batch head",
            head=exc.head,
        )
    except BatchNotFound:
        raise ApiError(404, "batch_not_found", "batch has no REGISTER event")
    except EventConflict as exc:
        raise ApiError(409, "event_conflict", str(exc))

    return {"ok": True, "batchId": event["batchId"], "head": head, "seq": seq}


def verify_events(db: LedgerDb, rows: list[dict]) -> dict:
    head = ""
    last_hash = rows[-1]["hash"] if rows else ""
    for row in rows:
        event = event_out(row)
        if event["prevHash"] != head:
            return {
                "valid": False,
                "events": len(rows),
                "head": last_hash,
                "brokenAt": event["eventId"],
                "reason": "prevHash does not match the preceding event",
            }
        canonical = canonical_event(event)
        if event["hash"] != sha256_hex(canonical):
            return {
                "valid": False,
                "events": len(rows),
                "head": last_hash,
                "brokenAt": event["eventId"],
                "reason": "hash does not match the canonical event",
            }
        actor = db.get_actor(event["actorId"])
        if not actor or not verify_signature(
            actor["pub_key"], event["sig"], canonical.encode("utf-8")
        ):
            return {
                "valid": False,
                "events": len(rows),
                "head": last_hash,
                "brokenAt": event["eventId"],
                "reason": "signature does not verify",
            }
        head = event["hash"]
    return {"valid": True, "events": len(rows), "head": head}


def build_summary(db: LedgerDb, rows: list[dict], include_events: bool) -> dict:
    events = [event_out(row) for row in rows]
    register = events[0]
    if register["type"] != "REGISTER":
        raise ApiError(404, "not_found", "batch not found")
    register_data = register["data"]

    balances = apply_deltas(
        compute_balances(events),
        barter_deltas(derive_offers(load_batches(db))).get(register["batchId"]),
    )
    last_seq = {register["actorId"]: rows[0]["seq"]}
    for row, event in zip(rows[1:], events[1:]):
        if event["type"] == "TRANSFER":
            last_seq[event["actorId"]] = row["seq"]
            last_seq[event["data"]["toActorId"]] = row["seq"]

    owner = max(balances, key=lambda actor: (balances[actor], last_seq.get(actor, 0)))
    summary = {
        "batchId": register["batchId"],
        "crop": register_data["crop"],
        "grade": register_data["grade"],
        "initialKg": int(register_data["weightKg"]),
        "balances": balances,
        "ownerId": owner,
        "tamperCount": sum(1 for row in rows if row["type"] == "TAMPER"),
        "lastHash": rows[-1]["hash"],
        "verified": verify_events(db, rows)["valid"],
    }
    if include_events:
        summary["events"] = events
    return summary


def create_app(db_path: str | None = None) -> FastAPI:
    app = FastAPI(title="CircuLoop Ledger", version="0.1")
    db = LedgerDb(db_path or os.environ.get("CIRCULOOP_DB", str(DEFAULT_DB)))
    app.state.db = db

    if db_path is None:
        @app.on_event("startup")
        def _start_discovery() -> None:
            start_discovery(http_port())

    app.add_middleware(
        CORSMiddleware,
        allow_origins=["*"],
        allow_methods=["*"],
        allow_headers=["*"],
    )

    @app.exception_handler(ApiError)
    async def api_error_handler(request: Request, exc: ApiError) -> JSONResponse:
        return JSONResponse(status_code=exc.status, content=exc.payload)

    @app.exception_handler(ListingError)
    async def listing_error_handler(request: Request, exc: ListingError) -> JSONResponse:
        return JSONResponse(
            status_code=exc.status,
            content={"error": exc.code, "detail": exc.detail},
        )

    @app.exception_handler(RequestValidationError)
    async def request_error_handler(request: Request, exc: RequestValidationError) -> JSONResponse:
        return JSONResponse(
            status_code=400,
            content={"error": "bad_request", "detail": "Invalid request"},
        )

    @app.get("/health")
    def health() -> dict:
        return {"ok": True}

    @app.post("/actors", status_code=201)
    def register_actor(payload: Any = Body(...)) -> dict:
        try:
            actor = validate_actor_registration(payload)
        except ValidationError as exc:
            raise ApiError(400, "bad_actor", str(exc))
        try:
            validate_public_key(actor["pubKey"])
        except (ValueError, TypeError):
            raise ApiError(400, "bad_key", "pubKey must be a P-256 SPKI DER key")

        created, existing = db.add_actor(
            actor["actorId"],
            actor["name"],
            actor["role"],
            actor["pubKey"],
            int(time.time() * 1000),
        )
        if not created and existing["pub_key"] != actor["pubKey"]:
            raise ApiError(
                409,
                "actor_key_mismatch",
                "actorId is already registered with a different key",
            )
        return {"actorId": actor["actorId"]}

    @app.get("/actors/{actor_id}")
    def get_actor(actor_id: str) -> dict:
        actor = db.get_actor(actor_id)
        if not actor:
            raise ApiError(404, "not_found", "actor not found")
        return {
            "actorId": actor["actor_id"],
            "name": actor["name"],
            "role": actor["role"],
            "pubKey": actor["pub_key"],
        }

    @app.post("/events", status_code=201)
    def post_event(payload: Any = Body(...)) -> dict:
        return append_one(db, payload)

    @app.post("/events/bulk")
    def post_events(payload: Any = Body(...)) -> dict:
        if not isinstance(payload, dict) or not isinstance(payload.get("events"), list):
            raise ApiError(400, "bad_request", 'body must be {"events":[...]}')
        results = []
        for raw in payload["events"]:
            event_id = raw.get("eventId") if isinstance(raw, dict) else None
            try:
                result = append_one(db, raw)
                results.append(
                    {
                        "eventId": event_id,
                        "ok": True,
                        "status": 201,
                        "seq": result["seq"],
                        "head": result["head"],
                    }
                )
            except ApiError as exc:
                results.append(
                    {
                        "eventId": event_id,
                        "ok": False,
                        "status": exc.status,
                        "error": exc.payload["error"],
                        "detail": exc.payload.get("detail", ""),
                    }
                )
        return {"results": results}

    @app.get("/events/recent")
    def recent_events(limit: int = Query(default=20, ge=1, le=100)) -> dict:
        crops = {}
        for batch_id in db.register_batches():
            rows = db.events_for_batch(batch_id)
            if rows:
                crops[batch_id] = json.loads(rows[0]["data_json"]).get("crop")
        events = []
        for row in db.recent_events(limit):
            event = event_out(row)
            event["seq"] = row["seq"]
            event["crop"] = crops.get(event["batchId"])
            events.append(event)
        return {"events": events, "updatedAt": int(time.time() * 1000)}

    @app.get("/events")
    def list_events(batchId: str = Query(...)) -> dict:
        rows = db.events_for_batch(batchId)
        if not rows:
            raise ApiError(404, "not_found", "batch not found")
        return {
            "batchId": batchId,
            "head": rows[-1]["hash"],
            "events": [event_out(row) for row in rows],
        }

    @app.get("/trades")
    def list_trades(crop: str = Query(...)) -> dict:
        batches = [
            [event_out(row) for row in db.events_for_batch(batch_id)]
            for batch_id in db.register_batches()
        ]
        trades = trades_for_crop(batches, crop)
        return {
            "crop": crop,
            "updatedAt": int(time.time() * 1000),
            "pricePerKgPaise": weighted_price(trades),
            "trades": trades,
        }

    @app.get("/barter/offers")
    def list_barter_offers(
        actorId: str | None = None,
        status: str | None = None,
    ) -> dict:
        offers = list(derive_offers(load_batches(db)).values())
        if actorId:
            offers = [
                offer
                for offer in offers
                if actorId in (offer["actorId"], offer["withActorId"])
            ]
        if status:
            offers = [offer for offer in offers if offer["status"] == status]
        offers.sort(key=lambda offer: (offer["ts"], offer["offerId"]), reverse=True)
        return {"offers": [offer_public(offer) for offer in offers]}

    @app.get("/barter/offers/{offer_id}")
    def get_barter_offer(offer_id: str) -> dict:
        offer = derive_offers(load_batches(db)).get(offer_id)
        if offer is None:
            raise ApiError(404, "not_found", "offer not found")
        return offer_public(offer)

    @app.get("/batches/{batch_id}/verify")
    def verify_batch(batch_id: str) -> dict:
        if batch_id == MARKET_BATCH:
            raise ApiError(404, "not_found", "batch not found")
        rows = db.events_for_batch(batch_id)
        if not rows:
            raise ApiError(404, "not_found", "batch not found")
        return verify_events(db, rows)

    @app.get("/batches/{batch_id}")
    def get_batch(batch_id: str) -> dict:
        if batch_id == MARKET_BATCH:
            raise ApiError(404, "not_found", "batch not found")
        rows = db.events_for_batch(batch_id)
        if not rows:
            raise ApiError(404, "not_found", "batch not found")
        return build_summary(db, rows, include_events=True)

    @app.get("/batches")
    def list_batches(owner: str | None = None) -> dict:
        batches = []
        for batch_id in db.register_batches():
            rows = db.events_for_batch(batch_id)
            if not rows:
                continue
            summary = build_summary(db, rows, include_events=False)
            if owner is None or summary["balances"].get(owner, 0) > 0:
                batches.append(summary)
        return {"batches": batches}

    @app.get("/listings")
    def get_listings() -> dict:
        return {
            "listings": list_listings(db),
            "updatedAt": int(time.time() * 1000),
        }

    @app.post("/listings", status_code=201)
    def post_listing(payload: Any = Body(...)) -> dict:
        return create_listing(db, payload)

    @app.get("/listings/{listing_id}")
    def get_listing_route(listing_id: str) -> dict:
        return get_listing(db, listing_id)

    @app.get("/listings/{listing_id}/messages")
    def get_listing_messages(listing_id: str) -> dict:
        return {
            "listingId": listing_id,
            "messages": list_messages(db, listing_id),
            "updatedAt": int(time.time() * 1000),
        }

    @app.post("/listings/{listing_id}/messages", status_code=201)
    def post_listing_message(listing_id: str, payload: Any = Body(...)) -> dict:
        return post_message(db, listing_id, payload)

    @app.get("/mesh/feed")
    def get_mesh_feed(
        since: int = Query(default=0, ge=0),
        limit: int = Query(default=100, ge=1, le=500),
    ) -> dict:
        return mesh_feed(db, since=since, limit=limit)

    @app.post("/mesh/relay")
    def post_mesh_relay(payload: Any = Body(...)) -> dict:
        return relay_batch(db, payload)

    @app.get("/stats")
    def stats(limit: int = Query(default=20, ge=1, le=100)) -> dict:
        batches = []
        for batch_id in db.register_batches():
            rows = db.events_for_batch(batch_id)
            if not rows:
                continue
            batches.append(build_summary(db, rows, include_events=False))
        crops = {batch["batchId"]: batch["crop"] for batch in batches}
        recent = []
        for row in db.recent_events(limit):
            event = event_out(row)
            event["seq"] = row["seq"]
            event["crop"] = crops.get(event["batchId"])
            recent.append(event)
        return {
            "actors": len(db.all_actors()),
            "batches": len(batches),
            "events": db.event_count(),
            "tamperEvents": sum(batch["tamperCount"] for batch in batches),
            "validChains": sum(1 for batch in batches if batch["verified"]),
            "recent": recent,
            "updatedAt": int(time.time() * 1000),
        }

    @app.get("/discover")
    def discover(request: Request) -> dict:
        return _discovery_manifest(request)

    @app.get("/connect", include_in_schema=False)
    def connect(request: Request) -> HTMLResponse:
        manifest = _discovery_manifest(request)
        connect_url = html.escape(manifest["connectUrl"], quote=True)
        ledger_url = html.escape(manifest["ledgerUrl"], quote=True)
        ui_url = html.escape(manifest["uiUrl"], quote=True)
        return HTMLResponse(
            "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\">"
            "<meta name=\"viewport\" content=\"width=device-width,initial-scale=1\">"
            "<title>Connect CircuLoop</title></head><body>"
            "<h1>Connect CircuLoop</h1>"
            f"<p><a href=\"{connect_url}\">Open the CircuLoop Android app</a></p>"
            f"<p>Ledger: <a href=\"{ledger_url}/health\">{ledger_url}</a></p>"
            f"<p>Web UI: <a href=\"{ui_url}\">{ui_url}</a></p>"
            "<p>Android devices on the same LAN can also use UDP 8100 discovery. "
            "In GitHub Codespaces, open this page on the phone and tap the app link once; "
            "the app saves the URL and reconnects automatically on launch.</p>"
            "</body></html>"
        )

    @app.get("/", include_in_schema=False)
    @app.get("/dashboard", include_in_schema=False)
    def dashboard(request: Request) -> RedirectResponse:
        return RedirectResponse(_public_ui_url(request), status_code=307)

    app.include_router(prices_router)
    return app


app = create_app()
