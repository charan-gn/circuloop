"""Listings and per-listing chat backed by the ledger SQLite database.

Listings are lightweight community boards anchored to a lot id. The signed
lifecycle events remain the source of truth for token balances; the board adds
material listings and a chat thread per listing, and both can be replicated
between devices through the mesh feed/relay endpoints.
"""

from __future__ import annotations

import re
import time
import uuid
from typing import Any

from db import LedgerDb

MATERIALS = (
    "pet_plastic",
    "cardboard",
    "metal_scrap",
    "ewaste",
    "used_cooking_oil",
    "textiles",
    "furniture",
    "agri_residue",
)
CONDITIONS = ("reusable", "repairable", "recycle_only")
LATLON_RE = re.compile(r"^-?\d{1,3}\.\d{6}$")

MAX_NOTE_CHARS = 500
MAX_MESSAGE_CHARS = 2_000


class ListingError(ValueError):
    def __init__(self, status: int, code: str, detail: str) -> None:
        self.status = status
        self.code = code
        self.detail = detail
        super().__init__(detail)


def _fail(status: int, code: str, detail: str) -> None:
    raise ListingError(status, code, detail)


def _is_int(value: Any) -> bool:
    return isinstance(value, int) and not isinstance(value, bool)


def _uuid(value: Any, label: str, code: str = "bad_listing") -> str:
    if not isinstance(value, str) or not value.strip():
        _fail(400, code, f"{label} must be a UUIDv4 string")
    try:
        parsed = uuid.UUID(value.strip())
    except (ValueError, AttributeError, TypeError):
        _fail(400, code, f"{label} must be a UUIDv4 string")
    if parsed.version != 4:
        _fail(400, code, f"{label} must be a UUIDv4 string")
    return str(parsed)


def _optional_uuid(raw: dict, key: str, label: str, code: str = "bad_listing") -> str:
    value = raw.get(key)
    return str(uuid.uuid4()) if value is None else _uuid(value, label, code)


def _text(
    value: Any,
    label: str,
    max_chars: int,
    *,
    required: bool,
    code: str = "bad_listing",
) -> str | None:
    if value is None and not required:
        return None
    if not isinstance(value, str):
        _fail(400, code, f"{label} must be a string")
    text = value.strip()
    if not text and not required:
        return None
    if not text:
        _fail(400, code, f"{label} must not be empty")
    if len(text) > max_chars:
        _fail(400, code, f"{label} must be at most {max_chars} characters")
    for char in text:
        if ord(char) < 0x20 and char not in ("\n", "\t"):
            _fail(400, code, f"{label} contains control characters")
    return text


def _lat_lon(lat: Any, lon: Any) -> tuple[str | None, str | None]:
    if lat is None and lon is None:
        return None, None
    if not isinstance(lat, str) or not isinstance(lon, str):
        _fail(400, "bad_listing", "lat and lon must both be 6-decimal strings")
    lat = lat.strip()
    lon = lon.strip()
    if not LATLON_RE.match(lat) or not LATLON_RE.match(lon):
        _fail(400, "bad_listing", "lat and lon must have exactly 6 decimal places")
    if not -90 <= float(lat) <= 90:
        _fail(400, "bad_listing", "lat is out of range")
    if not -180 <= float(lon) <= 180:
        _fail(400, "bad_listing", "lon is out of range")
    return lat, lon


def _ts(value: Any, default: int, label: str, code: str = "bad_listing") -> int:
    if value is None:
        return default
    if not _is_int(value) or value <= 0:
        _fail(400, code, f"{label} must be a positive integer epoch ms")
    return value


def validate_listing(raw: Any, now_ms: int | None = None) -> dict:
    if not isinstance(raw, dict):
        _fail(400, "bad_listing", "listing must be a JSON object")
    now = now_ms if now_ms is not None else int(time.time() * 1000)

    material = raw.get("material")
    if not isinstance(material, str):
        _fail(400, "bad_listing", "material must be one of the accepted materials")
    material = material.strip().lower()
    if material not in MATERIALS:
        _fail(400, "bad_listing", f"unknown material: {material}")

    condition = raw.get("condition")
    if not isinstance(condition, str):
        _fail(400, "bad_listing", "condition must be reusable, repairable or recycle_only")
    condition = condition.strip().lower()
    if condition not in CONDITIONS:
        _fail(400, "bad_listing", f"unknown condition: {condition}")

    weight = raw.get("weightKg")
    if not _is_int(weight) or weight <= 0 or weight > 1_000_000:
        _fail(400, "bad_listing", "weightKg must be a positive integer")
    if any(isinstance(value, float) for value in raw.values()):
        _fail(400, "bad_listing", "floats are not allowed")

    lat, lon = _lat_lon(raw.get("lat"), raw.get("lon"))
    owner = _text(raw.get("ownerId"), "ownerId", 128, required=False)
    actor_name = _text(raw.get("actorName"), "actorName", 80, required=False)

    return {
        "listingId": _optional_uuid(raw, "listingId", "listingId"),
        "lotId": _optional_uuid(raw, "lotId", "lotId"),
        "material": material,
        "condition": condition,
        "weightKg": weight,
        "note": _text(raw.get("note"), "note", MAX_NOTE_CHARS, required=False),
        "lat": lat,
        "lon": lon,
        "ownerId": owner,
        "actorName": actor_name,
        "ts": _ts(raw.get("ts"), now, "ts"),
    }


def validate_message(raw: Any, now_ms: int | None = None) -> dict:
    if not isinstance(raw, dict):
        _fail(400, "bad_message", "message must be a JSON object")
    now = now_ms if now_ms is not None else int(time.time() * 1000)
    sender_id = (
        _text(raw.get("senderId"), "senderId", 128, required=False, code="bad_message")
        or "guest"
    )
    sender_name = (
        _text(raw.get("senderName"), "senderName", 80, required=False, code="bad_message")
        or sender_id
    )
    body = _text(
        raw.get("body"), "body", MAX_MESSAGE_CHARS, required=True, code="bad_message"
    )
    return {
        "messageId": _optional_uuid(raw, "messageId", "messageId", code="bad_message"),
        "senderId": sender_id,
        "senderName": sender_name,
        "body": body,
        "ts": _ts(raw.get("ts"), now, "ts", code="bad_message"),
    }


def listing_public(row: dict) -> dict:
    return {
        "listingId": row["listing_id"],
        "lotId": row["lot_id"],
        "material": row["material"],
        "condition": row["condition"],
        "weightKg": int(row["weight_kg"]),
        "note": row["note"],
        "lat": row["lat"],
        "lon": row["lon"],
        "ownerId": row["owner_id"],
        "actorName": row["actor_name"],
        "ts": int(row["ts"]),
        "createdAt": int(row["created_at"]),
        "updatedAt": int(row["updated_at"]),
        "messageCount": int(row.get("message_count") or 0),
        "lastMessageAt": row.get("last_message_at"),
    }


def message_public(row: dict) -> dict:
    return {
        "messageId": row["message_id"],
        "listingId": row["listing_id"],
        "senderId": row["sender_id"],
        "senderName": row["sender_name"],
        "body": row["body"],
        "ts": int(row["ts"]),
        "createdAt": int(row["created_at"]),
    }


def create_listing(db: LedgerDb, raw: Any, now_ms: int | None = None) -> dict:
    listing = validate_listing(raw, now_ms)
    now = now_ms if now_ms is not None else int(time.time() * 1000)
    db.add_listing(listing, now)
    row = db.get_listing(listing["listingId"])
    return listing_public(row or {})


def get_listing(db: LedgerDb, listing_id: str) -> dict:
    row = db.get_listing(listing_id)
    if row is None:
        _fail(404, "not_found", "listing not found")
    return listing_public(row)


def list_listings(db: LedgerDb) -> list[dict]:
    return [listing_public(row) for row in db.list_listings()]


def post_message(
    db: LedgerDb,
    listing_id: str,
    raw: Any,
    now_ms: int | None = None,
) -> dict:
    if db.get_listing(listing_id) is None:
        _fail(404, "not_found", "listing not found")
    message = validate_message(raw, now_ms)
    now = now_ms if now_ms is not None else int(time.time() * 1000)
    _, row = db.add_listing_message(listing_id, message, now)
    return message_public(row)


def list_messages(db: LedgerDb, listing_id: str) -> list[dict]:
    if db.get_listing(listing_id) is None:
        _fail(404, "not_found", "listing not found")
    return [message_public(row) for row in db.listing_messages(listing_id)]


def mesh_feed(
    db: LedgerDb,
    since: int = 0,
    limit: int = 100,
    now_ms: int | None = None,
) -> dict:
    if since < 0:
        _fail(400, "bad_request", "since must be zero or positive")
    listings = [listing_public(row) for row in db.listings_since(since, limit)]
    chats = [message_public(row) for row in db.messages_since(since, limit)]
    stamps = [item["createdAt"] for item in listings] + [item["createdAt"] for item in chats]
    updated_at = max(stamps, default=since)
    return {
        "updatedAt": updated_at,
        "serverTime": now_ms if now_ms is not None else int(time.time() * 1000),
        "listings": listings,
        "chats": chats,
    }


def relay_batch(db: LedgerDb, payload: Any, now_ms: int | None = None) -> dict:
    if not isinstance(payload, dict):
        _fail(400, "bad_request", "body must be an object")
    listings = payload.get("listings", [])
    chats = payload.get("chats", [])
    if not isinstance(listings, list) or not isinstance(chats, list):
        _fail(400, "bad_request", "listings and chats must be arrays")
    now = now_ms if now_ms is not None else int(time.time() * 1000)
    accepted: list[str] = []
    accepted_listings: list[str] = []
    accepted_chats: list[str] = []
    rejected: list[dict] = []

    for item in listings:
        item_id = item.get("listingId") if isinstance(item, dict) else None
        try:
            listing = create_listing(db, item, now)
            listing_id = listing["listingId"]
            accepted.append(listing_id)
            accepted_listings.append(listing_id)
        except ListingError as exc:
            rejected.append(
                {
                    "id": item_id,
                    "kind": "listing",
                    "error": exc.code,
                    "detail": exc.detail,
                }
            )

    for item in chats:
        item_id = item.get("messageId") if isinstance(item, dict) else None
        listing_id = item.get("listingId") if isinstance(item, dict) else None
        if not isinstance(listing_id, str) or not listing_id.strip():
            rejected.append(
                {
                    "id": item_id,
                    "kind": "chat",
                    "error": "bad_message",
                    "detail": "listingId is required",
                }
            )
            continue
        try:
            message = post_message(db, listing_id.strip(), item, now)
            message_id = message["messageId"]
            accepted.append(message_id)
            accepted_chats.append(message_id)
        except ListingError as exc:
            rejected.append(
                {
                    "id": item_id,
                    "kind": "chat",
                    "error": exc.code,
                    "detail": exc.detail,
                }
            )

    return {
        "accepted": accepted,
        "acceptedListings": accepted_listings,
        "acceptedChats": accepted_chats,
        "rejected": rejected,
        "updatedAt": now,
    }
