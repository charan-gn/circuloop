# CircuLoop — a local marketplace for reusable things and recoverable waste

CircuLoop is **Facebook Marketplace for trash**: a neighbourhood board where
households, shops, offices, collectors, repairers and recyclers post reusable
materials, find each other, and chat about pickup. Every listing has its own
chat thread. Every person has their own account.

The whole product runs on a laptop. Phones and other laptops on the same Wi-Fi
open the laptop's address in a browser. No internet, no cloud account and no
external service is required. If the laptop server is switched off, the app
keeps showing the listings and chats already saved in the browser, and queues
new listings and messages until the server is reachable again.

> **Scope decision (2026-12-19):** QR codes, inspections, material passports,
> processing steps, token balances and the signed event-chain UI are **out of
> the product**. The marketplace surface is accounts + listings + one chat per
> listing. The older ledger/mesh code is kept only as an internal experiment and
> is not part of the marketplace flow.

## What is in the marketplace

### Accounts
- Create an account with a display name, unique handle, 4–8 digit PIN, role and
  neighbourhood.
- Roles: household, shop, office, collector, repairer, recycler, other.
- Log in on any device against the laptop server. Sessions are bearer tokens;
  PINs are stored as salted scrypt hashes.
- Public profile shows name, handle, role and neighbourhood — never the PIN.

### Listings
- Post what you have: title, material, condition, weight in kg, description,
  pickup area, optional photo/emoji and an optional price per kg.
- Materials: PET plastic, cardboard, metal scrap, e-waste, used cooking oil,
  textiles, furniture, agri residue.
- Conditions: reusable, repairable, recycle only.
- Status: available, reserved, collected. The owner can change it.
- Browse, search and filter by material, condition and status.
- Each card shows owner, quantity, location, age and chat activity.

### One chat per listing
- Opening a listing opens that listing's private thread. Threads never mix.
- Any signed-in neighbour can message the owner; the owner replies in the same
  thread.
- Messages are stored per listing and polled while the thread is open.
- Chat works from the cached copy when the server is offline and flushes later.

### Local-first behaviour
- The browser keeps a snapshot of listings, stats and each opened chat in
  `localStorage`.
- If the API is unreachable, the board renders from that snapshot and shows an
  **offline** banner.
- New listings and messages are written to an outbox with client-generated
  UUIDs. They are retried automatically when the server is back.
- A service worker caches the app shell, so a previously opened device can load
  CircuLoop even when the laptop server is off.
- The server is the shared source of truth **when it is available**. There is no
  attempt to merge two divergent online writers; the outbox is append-only and
  idempotent by UUID.

### The laptop server
- FastAPI + SQLite, bound to `0.0.0.0` so other devices on the Wi-Fi can join.
- Serves the static marketplace UI at `/` and the JSON API under the same
  origin, so there is no CORS or internet dependency.
- Prints the local and LAN URLs on startup.
- Data lives in `ledger/circuloop.db` by default.

## Quick start

```bash
# 1. Start the marketplace (creates .venv and installs the two Python deps if needed)
./tools/web.sh

# 2. Open the printed local URL, usually:
#    http://localhost:8000/
#    http://<laptop-lan-ip>:8000/   from a phone on the same Wi-Fi
```

Seed the demo board with people, listings and chats:

```bash
./tools/demo.sh
```

Demo accounts (PIN `1234` for all):

| Handle | Person | Role |
|--------|--------|------|
| `asha` | Asha | household |
| `ravi` | Ravi | collector |
| `meera` | Meera | repairer |
| `kabir` | Kabir | recycler |
| `priya` | Priya | shop |
| `dev` | Dev | office |

## Demo flow

1. Open the board as a guest and browse the seeded listings.
2. Create an account (or log in as `asha`) and post an old laptop for pickup.
3. Open the listing's own chat and send a pickup question as `ravi`.
4. Log in as `ravi`, reply in the same thread, and mark the pickup as arranged.
5. Stop the server, refresh the page: the cached board and chats still open, and
   a new message is queued in the outbox.
6. Start the server again: the queued message syncs automatically.
7. Open the LAN URL on a phone on the same Wi-Fi: the same board and chats are
   there, with no internet connection.

## API

Base URL: `http://<host>:8000`. JSON UTF-8. Errors are
`{"error":"code","detail":"..."}`.

### Accounts

| Method + path | Body | Response |
|---|---|---|
| `POST /accounts` | `{handle,name,pin,role?,location?}` | `201 {account,token}` |
| `POST /accounts/login` | `{handle,pin}` | `200 {account,token}` |
| `POST /accounts/logout` | — (Bearer) | `{ok:true}` |
| `GET /accounts/me` | — (Bearer) | account |
| `PATCH /accounts/me` | `{name?,role?,location?}` (Bearer) | account |
| `GET /accounts/{accountId}` | — | public account |

`account` is
`{accountId,handle,name,role,location,createdAt}`.

### Listings

| Method + path | Body / query | Response |
|---|---|---|
| `GET /listings` | `material?`, `condition?`, `status?`, `q?`, `owner?`, `limit?` | `{listings,updatedAt}` |
| `POST /listings` | listing payload (Bearer) | `201 listing` |
| `GET /listings/{listingId}` | — | listing |
| `PATCH /listings/{listingId}` | `{title?,note?,status?,location?,pricePerKgPaise?}` (Bearer, owner) | listing |
| `GET /listings/{listingId}/messages` | — | `{listingId,messages,updatedAt}` |
| `POST /listings/{listingId}/messages` | `{body,messageId?,ts?}` (Bearer) | `201 message` |
| `GET /market/stats` | — | `{accounts,listings,messages,availableKg,collectedKg,byMaterial,updatedAt}` |
| `GET /market/feed?since=ms` | — | changed listings and chats for sync |
| `POST /market/sync` | `{listings,chats}` | idempotent batch upsert |

Listing payload:
`{listingId?,title,material,condition,weightKg,note?,location?,lat?,lon?,photo?,pricePerKgPaise?,ts?}`.
`listingId` is a UUIDv4 generated when omitted. `lat`/`lon`, when present, are
paired 6-decimal strings. Weights and prices are integers (kg and paise).

Listing response adds
`{ownerId,actorName,status,createdAt,updatedAt,messageCount,lastMessageAt}`.

Message response:
`{messageId,listingId,senderId,senderName,body,ts,createdAt}`.

### Health and compatibility

| Method + path | Response |
|---|---|
| `GET /health` | `{ok:true}` |
| `GET /docs` | FastAPI API docs |
| `GET /` | marketplace web app |
| `GET /dashboard` | `307` redirect to `/` |

Legacy batch/event endpoints from the earlier prototype remain available under
`/events`, `/batches`, `/barter`, `/prices` and `/mesh`, but the marketplace UI
does not use them. They are not part of the product contract.

## Data and privacy

- SQLite database: `ledger/circuloop.db`.
- Accounts: handle, display name, role, neighbourhood, salted PIN hash.
- Sessions: SHA-256 hash of the bearer token, never the raw token.
- Listings and chats are visible to anyone who can reach the laptop server.
- No analytics, no external fonts, no CDN, no internet calls from the UI.

## Architecture

```
Browser PWA (web/)
  ├─ static HTML/CSS/JS, no build step
  ├─ localStorage snapshot + outbox
  └─ service worker app-shell cache
        │  same-origin HTTP
        ▼
FastAPI (ledger/)
  ├─ accounts + sessions (scrypt PIN hashes)
  ├─ listings + per-listing messages
  ├─ SQLite (ledger/circuloop.db)
  └─ serves web/ at /
```

The legacy Android mesh/relay experiment is still in `android/`, but it is not
required to run or demo the marketplace.

## Tests

```bash
# Python API tests
.venv/bin/python -m pytest -q ledger/tests

# JavaScript syntax check for the no-build UI
node --check web/app.js
```

The API tests cover account creation/login, session auth, listing ownership,
filtering, per-listing chat isolation, idempotency, stats and offline sync
endpoints.

## Project status

| Area | Status |
|---|---|
| Marketplace README and scope reset | done |
| Accounts, sessions, profiles | in progress |
| Listings with ownership, filters, status | in progress |
| Per-listing chat | in progress |
| Local-first cache + outbox + service worker | in progress |
| Laptop server serving UI + API | in progress |
| Demo seed and demo script | in progress |
| Legacy QR/inspection UI removed from product surface | done (docs/UI) |

## Decisions

- **2026-12-19:** The product is a marketplace, not a traceability/passport app.
  QR, inspections, PROCESS steps and token balances are out of scope.
- **2026-12-19:** Accounts are local to the laptop server. PIN + bearer session
  is enough for a trusted neighbourhood deployment; no email or OAuth.
- **2026-12-19:** Listings and chats are append-only from the client's point of
  view. Client UUIDs make retries idempotent.
- **2026-12-19:** The web UI has no build step and no external assets so it can
  run on a laptop with no internet.
- **2026-12-19:** The old Serverpod/Flutter and Android clients are legacy
  experiments, not the primary marketplace. They can be removed in a later
  cleanup without touching the API.

## Part B — Serverpod backend, signed ledger and Android contract

Part B adds the server-side circular-economy backend on top of the legacy
marketplace repository. It keeps the Part A sequencer and `circuloop_codec`
wire format, and exposes every economic action as a signed, idempotent binary
message processed in one database transaction. All user-initiated economic
writes go through the sequencer. The only exception is automatic time-based
expiry of listings/orders (scheduled future call, inline cleanup and `market`
reads), which updates `EXPIRED` status and releases reservations without a
signed message, ledger entry or `ORDER_EXPIRED` notice.

### What Part B contains

| Path | Purpose |
| --- | --- |
| `circuloop_codec/` | Shared Dart wire codec: binary message layouts, `msgId`, P-256 signing/verification, DER↔raw conversion (`P256Crypto.derDecodeToRaw`) |
| `circuloop_server/` | Serverpod 4.2 backend: Part A ledger sequencer plus Part B actors, lots, listings, orders, settlements, credits, disputes, reputation, read endpoints, hosted SPA and SMS webhook |
| `circuloop_client/` | Generated Serverpod client used by Dart/Flutter and as the protocol reference for Android |
| `circuloop_server/migrations/` | Part A and Part B SQL migrations, applied on startup when `SERVERPOD_APPLY_MIGRATIONS=true` |
| `docs/android-contract.md` | Complete Android integration contract: transport URLs, Keystore DER→raw signing, message layouts, endpoints/models, offline outbox + idempotent `submitBatch`, reconciliation via `syncSince`/`watchNotices`/`latestCheckpoint`, every reject code and every notice type |
| `circuloop_server/docker-compose.yaml` | Postgres + server composition (server image builds from repo root so the codec path dependency is available) |

Highlights:

- **Single signed ledger:** messages are at most 198 bytes, end with a raw
  64-byte P-256 `r||s` signature (DER is rejected), use integer grams and
  integer paise, and are deduplicated by 12-byte `msgId`.
- **Idempotent batch sync:** `ledger.submitBatch` accepts up to 100 messages and
  returns per-message accepted/duplicate/pending/rejected results; out-of-order
  dependencies are queued and retried.
- **Reconciliation:** `ledger.syncSince` pages sequentially with chain
  checkpoints, `ledger.latestCheckpoint` exposes the signed head, and
  `actor.watchNotices`/`dispute.watch` stream signed notices and dispute
  updates.
- **Business rules:** 200 bps delivery tolerance with automatic weight dispute,
  integer-paise settlement/refund, 20-sample median price tables, linear
  vesting credits, arbiter dispute resolution and clamped reputation scoring.
- **Web surface:** hosted SPA on port 8082, exact-origin CORS/security
  middleware, and HMAC-authenticated `POST /webhooks/sms`.

### Quick start with Docker Compose

From the repository root:

```bash
docker compose -f circuloop_server/docker-compose.yaml up --build
```

This starts:

- Postgres on host port `8090` (database `circuloop`)
- `circuloop_server` built from the repo root, running in production mode with
  migrations applied automatically
  - API/WebSocket: `http://localhost:8080/` (Android emulator:
    `http://10.0.2.2:8080/`)
  - Insights: `http://localhost:8081/`
  - Web SPA, CORS middleware and SMS webhook: `http://localhost:8082/`

Open `http://localhost:8082/` for the hosted SPA. Stop with:

```bash
docker compose -f circuloop_server/docker-compose.yaml down
```

The compose file contains development-only passwords and placeholder secrets
(`SERVERPOD_SERVICE_SECRET`, `smsWebhookSecret`, `arbiterActorId`). Replace
them, set the production public hosts in
`circuloop_server/config/production.yaml`, and terminate TLS in front of port
8080 before exposing the server. See `circuloop_server/README.md` for local
development, configuration variables, endpoints and webhook details.

### Tests

Dart SDK `^3.12.2` is required. The test config uses an embedded PostgreSQL
instance, so no external database is needed:

```bash
# From the repository root
dart pub get
cd circuloop_codec && dart test --reporter expanded
cd ../circuloop_server && dart test --reporter expanded
```

`circuloop_codec` covers wire round-trips, validation, signatures and DER
conversion; `circuloop_server` covers the Part A sequencer, Part B integration
flows, credits, disputes and the web/SPA/SMS webhook surface.

See `docs/android-contract.md` for the Android client contract.
