# CircuLoop — Connecting the Circular Economy Into One Local Ecosystem

Reusable materials and recoverable waste often fail to reach their highest-value use because waste generators, households, commercial establishments, collectors, recyclers, repair services, manufacturers, and existing waste infrastructure operate in disconnected systems. This creates information gaps, inefficient collection, low material recovery, and missed opportunities to reuse or remanufacture materials.

CircuLoop connects waste generators, collectors, repairers, recyclers, remanufacturers and municipal facilities on one offline-first ledger. Every reusable material or recoverable waste lot is signed on the phone, hash-chained, and carried over Nearby, SMS or the internet until any online phone syncs it to the ledger. A QR on the lot opens its **material passport** for the next processor. CircuLoop closes the gap with discovery and matching, a pickup workflow, highest-value routing, and proof of where each kilogram went.

One token = **1 kg** of recoverable material. `TRANSFER` carries the buyback price in paise per kg. The architecture uses a hash-chained signed ledger, offline SQLite outbox, Nearby + SMS relay, QR provenance and a transport box.

Contracts v1 were frozen at T1; T2–T7 implement the new domain in code.

The web UI is a **Flutter** app (`circuloop_web/circuloop_web_flutter`) served by a **Serverpod** server (`circuloop_web/circuloop_web_server`). It shows the community listing board and a separate chat thread for every listing; Serverpod proxies listing/chat calls to the Python ledger so the web UI and the Android mesh share the same SQLite source of truth. Listings and chat messages are pulled and relayed by connected phones.

## Task board

Status: `open` / `claimed` / `done` / `blocked`. Claim one task at a time. Read Contracts before coding.
Branch: `task-<ID>-<name>`. `APP` below = `android/app/src/main/java/com/circuloop`. Do not edit files listed under another task.

| ID | Task | Status | Claimed by | Branch | Touches (files/folders) | Depends on |
|----|------|--------|------------|--------|-------------------------|------------|
| T1 | Detach + rename + fresh README and contracts v1 | done | charan | task-T1-detach-rename | README.md, android/, ledger/, tools/, demo/, .gitignore | — |
| T2 | Actor profiles + `/match` + hierarchy routing + tests | open | — | task-T2-match | ledger/, ledger/tests/, contracts/ | T1 |
| T3 | LISTING and PICKUP_* events: ledger validation + generator flow in the app | open | — | task-T3-pickup | ledger/, APP/batch/, APP/qr/, APP/data/, APP/ui/, APP/core/, android/app/src/test/, android/app/src/main/res/layout/, android/app/src/main/AndroidManifest.xml | T1, T2 |
| T4 | INSPECT and PROCESS events + collector and processor screens | open | — | task-T4-process | ledger/, APP/box/, APP/buyer/, APP/mesh/, APP/ui/, APP/data/, APP/core/, android/app/src/test/, android/app/src/main/res/layout/, android/app/src/main/AndroidManifest.xml | T3 |
| T5 | Impact endpoint + dashboard screen | open | — | task-T5-impact | ledger/impact.py, ledger/app.py, ledger/tests/, APP/impact/, APP/MainActivity.kt, android/app/src/main/res/layout/, android/app/src/main/AndroidManifest.xml, android/app/src/test/ | T4 |
| T6 | Material rates feed (re-skin of prices) | open | — | task-T6-rates | ledger/prices.py, ledger/app.py, ledger/tests/, APP/prices/, APP/MainActivity.kt, android/app/src/main/res/layout/, android/app/src/main/AndroidManifest.xml, android/app/src/test/, ledger/web/ | T1 |
| T7 | New demo/seed.py + demo script | open | — | task-T7-demo | demo/, README.md | T2, T3, T4, T5, T6 |

Workflow: claim a task in the Inbox, create `task-<ID>-<name>` from the previous task branch, touch only your listed files, add tests with the change (pytest for `ledger/`, `testDebugUnitTest` for Android), report real command output, and get the task merged before the next dependent task lands. Do not push to `main`; report what to review.

## Contracts

**v1, frozen at T1.** Change only with a Decisions log entry and an Inbox notice to everyone affected. Base URL `http://<host>:8000`, JSON UTF-8. Errors: `{"error":"code","detail":"..."}`.

### Identifiers, units and vocabulary

- `lotId`: UUIDv4. `actorId`: `generator:<uuid>` | `collector:<uuid>` | `processor:<uuid>` | `box:<uuid>`.
- Roles: **generator** (household, shop, restaurant, office), **collector** (individual, vehicle or bin box), **processor** (recycler, repairer, remanufacturer, municipal facility), **box** (a device identity carried by a collector).
- Tokens: integer kilograms. **1 token = 1 kg** of recoverable material.
- `ts`: Unix epoch milliseconds (integer). `lat`/`lon`: decimal-degree strings with exactly 6 decimals, or `null`. No floats anywhere in `data`: integers only (prices in paise, weights in kg, distance in metres, percentages in integer basis points or 0–100).
- Materials: `pet_plastic`, `cardboard`, `metal_scrap`, `ewaste`, `used_cooking_oil`, `textiles`, `furniture`, `agri_residue`.
- Condition: `reusable` | `repairable` | `recycle_only`.
- Hierarchy routes, best first: `reuse > repair > remanufacture > recycle > dispose`.

### Event

```json
{"eventId":"uuid","lotId":"uuid","type":"REGISTER","actorId":"generator:uuid",
 "ts":1764000000123,"lat":"17.385044","lon":"78.486671",
 "data":{"condition":"reusable","material":"pet_plastic","weightKg":100},
 "prevHash":"<hex>","hash":"<hex>","sig":"<base64>"}
```

Types: `REGISTER | TRANSFER | GPS | TAMPER | DELIVER | BARTER | PRICE | LISTING | PICKUP_REQUEST | PICKUP_ACCEPT | INSPECT | PROCESS`.

| type | `data` fields |
|------|---------------|
| REGISTER | `material` str, `condition` str, `weightKg` int. Genesis only (`prevHash=""`). Mints `weightKg` tokens to `actorId`. |
| TRANSFER | `toActorId` str, `tokens` int, `pricePerKgPaise` int? Buyback price. Balance must cover it. |
| LISTING | `material` str, `condition` str, `weightKg` int, `windowStartTs` int, `windowEndTs` int, `note` str?. Subsequent event on the lot chain; top-level `lat`/`lon` is the pickup point. |
| PICKUP_REQUEST | `listingEventId` str, `collectorId` str, `windowStartTs` int, `windowEndTs` int. |
| PICKUP_ACCEPT | `requestEventId` str, `etaTs` int. |
| INSPECT | `condition` str, `weightKg` int, `contaminationPct` int (0–100), `note` str?. Re-grades the lot on arrival. |
| PROCESS | `route` str, `process` str (`sorted`/`repaired`/`shredded`/`remanufactured`/`composted`/`disposed`), `outputKg` int, `residueKg` int?, `toActorId` str?. |
| GPS | `accuracyM` int. `lat`/`lon` required. |
| TAMPER | `kind` str: `movement`/`light`/`proximity`/`geofence`/`contamination`/`hazard`; `detail` str?. |
| DELIVER | `toActorId` str?, `note` str?. |
| BARTER | `offerId` uuid, `action` `offer`/`accept`/`cancel`, `withActorId` str, `giveKg` int, `service` str (`repair`/`remanufacture`/`recycle`/`collection`), `serviceCreditPaise` int, `note` str?. Material-for-service swap (for example an old appliance for repair credit). |
| PRICE | `material` str, `market` str, `pricePerKgPaise` int, `source` str. Use `lotId="rates"`; not shown in a lot's passport. |

### Canonical bytes, hash, signature and vector

Canonical bytes = UTF-8 JSON of the nine signed fields `{eventId,lotId,type,actorId,ts,lat,lon,data,prevHash}` with keys sorted A–Z at every level, `,`/`:` separators, no extra whitespace, ASCII keys and ASCII string values. Exclude `hash` and `sig`. Floats are rejected.

`hash` = lowercase hex SHA-256 of the canonical bytes. `sig` = base64 DER ECDSA P-256/SHA-256 over the canonical bytes. The actor's public key is base64 SPKI DER, registered while online (`POST /actors`).

Test vector (verified by `ledger/tests/test_ledger.py` and `android/app/src/test/java/com/circuloop/core/EventTest.kt`):

```
canonical = {"actorId":"generator:33333333-3333-4333-8333-333333333333","data":{"condition":"reusable","material":"pet_plastic","weightKg":100},"eventId":"11111111-1111-4111-8111-111111111111","lat":null,"lon":null,"lotId":"22222222-2222-4222-8222-222222222222","prevHash":"","ts":1764000000000,"type":"REGISTER"}
sha256 = c3c56027ff8d4f7bf87d89e6a40d86853ce838c3af165ab10c22a270c3ace933
```

### Chain, idempotency and conflicts

- One linear chain per `lotId`; genesis is `prevHash=""`. The ledger appends only if `prevHash` equals the current lot head, otherwise `409 {"error":"prev_mismatch","head":"..."}`. On conflict, sign a **new** event with the returned head and discard the old one.
- `POST /events` is idempotent by `eventId`: replaying the same signed event returns the original result and never appends twice.
- One offline writer per lot at a time; the collector's box becomes that writer for GPS/TAMPER while the lot is in transit. Relay events unchanged; never re-sign.
- `GET /events?lotId=<id>` returns events in chain order. `GET /lots/{lotId}/verify` recomputes hashes, signatures and links.

### Permissions

- `REGISTER`: generator only, genesis.
- `LISTING`, `PICKUP_REQUEST`, `TRANSFER`, `BARTER`: current holder only.
- `PICKUP_ACCEPT`: a collector; the accepted `collectorId` must match.
- `GPS`, `TAMPER`: `box:` actor only. The box binds to the lot out of band by scanning the lot QR; the ledger authorizes the box role, and the collector is responsible for the physical binding.
- `DELIVER`: bound box or current holder.
- `INSPECT`: collector (on pickup/delivery) or processor.
- `PROCESS`: processor only.
- `PRICE`: any registered actor, only on `lotId="rates"`.

### Hierarchy routing

A pure function `recommend_route(material, condition)` returns the highest-value route in the order `reuse > repair > remanufacture > recycle > dispose` that is both valid for the condition and supported by the material. Conditions gate the top of the hierarchy: `reusable` may reuse, `repairable` may repair, `recycle_only` skips straight to remanufacture/recycle. Per-material supported routes (first match wins in hierarchy order) are:

| material | reusable | repairable | recycle_only |
|----------|----------|------------|--------------|
| pet_plastic | recycling (no reuse) | recycling | remanufacture, then recycle |
| cardboard | recycling | recycling | remanufacture, then recycle |
| metal_scrap | recycling | recycling | remanufacture, then recycle |
| ewaste | reuse | repair, then remanufacture | remanufacture, then recycle |
| used_cooking_oil | remanufacture | remanufacture | remanufacture, then recycle |
| textiles | reuse | repair, then remanufacture | remanufacture, then recycle |
| furniture | reuse | repair, then remanufacture | remanufacture, then recycle |
| agri_residue | remanufacture | remanufacture | remanufacture, then recycle |

`GET /match` includes the route for the queried material and the actor's `serviceType`; the generator UI shows the same recommendation for each lot. T2 implements the single pure function in Python and Kotlin with tests.

### Ledger REST

| Method + path | Body / query | Response |
|---------------|--------------|----------|
| `GET /health` | — | `{"ok":true}` |
| `GET /` or `/dashboard` | — | `307` redirect to the Flutter UI served by Serverpod (`http://<host>:8082/`; override with `CIRCULOOP_UI_URL`) |
| `POST /actors` | `{"actorId","name","role","pubKey","accepts":[material...],"lat","lon","serviceType"}` | `201 {"actorId"}`; `409` if key differs |
| `GET /actors/{actorId}` | — | actor profile including `accepts`, `lat`, `lon`, `serviceType` |
| `GET /match?material=&lat=&lon=&limit=` | `lat`/`lon` 6-decimal strings, `limit` 1–50 | `{"material","hierarchyRoute","matches":[{"actorId","name","role","serviceType","distanceM","accepts","lat","lon"}]}` nearest first, integer metres |
| `POST /events` | one Event | `201 {"ok":true,"lotId","head","seq"}`; `400` bad hash/sig; `409 {"error":"prev_mismatch","head":"..."}`; `422` unknown actor |
| `POST /events/bulk` | `{"events":[Event,...]}` | `200 {"results":[{"eventId","ok","status","error"?}]}` appended in order |
| `GET /events?lotId=<id>` | — | `{"lotId","head","events":[Event,...]}` in chain order |
| `GET /events/recent?limit=20` | limit 1–100 | `{"events":[Event + seq + material],"updatedAt":ms}` newest first |
| `GET /stats?limit=20` | limit 1–100 | `{"actors","lots","events","tamperEvents","validChains","recent","updatedAt"}` |
| `GET /lots/{lotId}` | — | LotSummary with `events` |
| `GET /lots?owner=<actorId>` | — | `{"lots":[LotSummary]}` without `events` |
| `GET /lots/{lotId}/verify` | — | `{"valid":bool,"events":int,"head":str,"brokenAt"?:eventId,"reason"?}` |
| `GET /trades?material=<material>` | material required | `{"material","updatedAt":ms,"pricePerKgPaise":int\|null,"trades":[...]}` |
| `GET /rates?material=<material>&market=<market>` | filters optional | `{"updatedAt":ms,"rates":[{"material","market","pricePerKgPaise","source","ts"}]}` |
| `POST /rates/refresh` | `{"material"?,"market"?}` | same shape as `GET /rates` |
| `GET /barter/offers?actorId=<id>&status=<s>` | filters optional | `{"offers":[...]}` newest first |
| `GET /barter/offers/{offerId}` | — | one offer object |
| `GET /impact?actorId=<id>&material=<material>` | either filter optional | see below |
| `GET /listings` | — | `{"listings":[ListingView,...],"updatedAt":ms}` newest first |
| `POST /listings` | Listing payload (below) | `201` ListingView; idempotent by `listingId`; `400 {"error":"bad_listing","detail":"..."}` |
| `GET /listings/{listingId}` | — | ListingView; `404` if missing |
| `GET /listings/{listingId}/messages` | — | `{"listingId","messages":[ChatMessageView,...],"updatedAt":ms}` |
| `POST /listings/{listingId}/messages` | `{"messageId"?,"senderId","senderName"?,"body","ts"?}` | `201` ChatMessageView; idempotent by `messageId`; `400 bad_message` |
| `GET /mesh/feed?since=ms&limit=100` | `since` ≥ 0, `limit` 1–500 | `{"updatedAt","serverTime","listings":[...],"chats":[...]}` changed since `since`, for mesh pull |
| `POST /mesh/relay` | `{"listings":[...],"chats":[...]}` | `200 {"accepted","acceptedListings","acceptedChats","rejected"}` idempotent batch upsert for mesh upload |

### Listings, per-listing chat, Flutter UI and Serverpod

Listings are community material offers tied to a lot id; they do not replace the signed event chain. Create one with `{"listingId"?,"lotId"?,"material","condition","weightKg","note"?,"lat"?,"lon"?,"ownerId"?,"actorName"?,"ts"?}` (UUIDv4 ids are generated when omitted; `lat` and `lon` must be paired 6-decimal strings). `ListingView` adds `createdAt`, `updatedAt`, `messageCount`, `lastMessageAt`. Every listing has its own chat thread; `ChatMessageView` is `{"messageId","listingId","senderId","senderName","body","ts","createdAt"}`.

Serverpod exposes typed `listings.list()`, `listings.create(ListingDraft)`, `listings.messages(listingId)` and `listings.sendMessage(listingId, MessageDraft)` endpoints over its generated client and proxies them to the ledger (`CIRCULOOP_LEDGER_URL`, default `http://127.0.0.1:8000`). The Flutter board (wide two-pane or narrow list/chat layout) polls the Serverpod API, creates listings, selects a listing to open its separate chat, and sends messages. Ledger errors are passed through as typed `ApiException(code, message)`.

`LotSummary`:

```json
{"lotId":"uuid","material":"pet_plastic","condition":"reusable","initialKg":100,
 "balances":{"generator:uuid":100},"ownerId":"generator:uuid",
 "tamperCount":0,"lastHash":"<hex>","verified":true,"events":[]}
```

`ownerId` = holder of the largest balance (ties: most recent transfer). A `TRANSFER` may not exceed the sender's balance; the ledger rejects it with `409 insufficient_balance`. `GET /trades` is the material buyback report over priced TRANSFERs.

`GET /match` ranks registered actors with `material` in `accepts` by haversine distance from (`lat`,`lon`) in integer metres (rounded half up), nearest first, then `actorId`; `limit` defaults to 10. Collector, processor and municipal actors are eligible; generator actors are not unless they explicitly accept the material.

`GET /impact` aggregates accepted `PROCESS` events. `recoveredKg` = sum of `outputKg` where `route` is `reuse`, `repair`, `remanufacture` or `recycle`; `disposedKg` = sum of `outputKg` where `route` is `dispose`. `diversionRateBps` = `round(recoveredKg * 10000 / (recoveredKg + disposedKg))`, or 0 when both are zero. `co2AvoidedG` = `round(sum(outputKg * factor[route][material]))`; factors are **illustrative** static planning values, not a verified LCA:

| material | g CO2e avoided per kg recovered | note |
|----------|-------------------------------|------|
| pet_plastic | 1800 | virgin PET resin displacement |
| cardboard | 900 | virgin fibre and pulp displacement |
| metal_scrap | 8000 | mixed ferrous/non-ferrous secondary metal |
| ewaste | 4000 | component recovery plus base-metal recovery |
| used_cooking_oil | 2500 | biodiesel feedstock credit |
| textiles | 3000 | fibre reuse or remanufacture |
| furniture | 1200 | avoided virgin timber and board |
| agri_residue | 600 | compost or board displacement |

Response: `{"actorId":str|null,"material":str|null,"recoveredKg":int,"disposedKg":int,"diversionRateBps":int,"co2AvoidedG":int,"factorsVersion":"illustrative-v1"}`. T5 implements and documents these as illustrative.

### Mesh, SMS and QR

One envelope, compact keys: `{"v":2,"k":"E","id":"<uuid>","s":"<senderId>","t":ms,"ttl":6,"ev":[...]}`. `k` is `E` (events), `A` (ack, `"ack":[eventId,...]` and/or `"ac":[contentId,...]`) or `C` (content, `"c":[...]`). Event keys: `i` eventId, `b` lotId, `y` type, `a` actorId, `t` ts, `la` lat, `lo` lon, `d` data, `p` prevHash, `g` sig. `hash` is omitted; receivers recompute it.

Content items inside `k=C` envelopes are compact too: `{"k":"L","id":listingId,"lot":lotId,"m":material,"c":condition,"w":weightKg,"t":ts}` for a listing (optional `n` note, paired `la`/`lo`, `o` ownerId, `an` actorName), and `{"k":"M","id":messageId,"l":listingId,"s":senderId,"sn":senderName,"b":body,"t":ts}` for a per-listing chat message. Online nodes pull listings/chat from `GET /mesh/feed?since=<updatedAt>` and upload their outbox to `POST /mesh/relay`; both are idempotent by `listingId`/`messageId`. Transports implement `Transport { id, available(), maxPayload, send(envelope), onReceive }`: Nearby (Bluetooth/WiFi Direct), SMS (GSM radio), Internet (HTTP to the ledger).

SMS sends only `REGISTER`, `TRANSFER`, `TAMPER`, `DELIVER`, `LISTING`, `PICKUP_REQUEST` and `PICKUP_ACCEPT` — the small, essential events for low-connectivity collectors. **GPS never goes over SMS.** Text chunks are `CL1|<msgId>|<idx>/<total>|<base64>`, ≤140 base64 chars per chunk (≤160-char SMS), 2 s between sends, persisted outbox, ACK to the originating number. Receivers reassemble before relaying. Relay dedupe is by `eventId` in the persisted `seen` set; any node with internet POSTs (idempotent by `eventId`), broadcasts an ACK and marks acked events synced; without internet, queue in the SQLite outbox (`circuloop_sync.db`) and forward on every available transport with `ttl-1`, dropping at 0.

QR payload: `circuloop://lot/<lotId>`. Scanning opens the material passport: provenance, balances, condition history, route, tamper/contamination flags, recycle-content proof and last price.

## Inbox

Append only. `[date time] FROM name → TO name/all: message | open / done`

## Decisions log

- 2026-12-19 charan: CircuLoop uses the v2-era hash-chained architecture because contracts v1 require a SHA-256 chain per lot, `409 prev_mismatch`, offline SQLite outbox, Nearby + SMS relay, `ledger/tokens.py` and the simulated rates feed.
- 2026-12-19 charan: Product and package identity is `CircuLoop`/`com.circuloop`; app name, theme, root project, log tags, discovery service/token, env vars (`CIRCULOOP_*`), default ledger DB (`ledger/circuloop.db`), SharedPreferences (`circuloop_*`), SQLite outbox (`circuloop_sync.db`), QR scheme `circuloop://lot/` and SMS prefix `CL1|` are used throughout. Version starts at `0.1` (`versionCode 1`).
- 2026-12-19 charan: Contracts v1 are frozen in this README. The T1 scaffold keeps the legacy v2 field names (`batchId`, `crop`, `grade`, `farmer`/`buyer`) in existing code so the existing 32 ledger and Android tests pass after the rename; T2–T4 migrate the live wire/data code to the frozen CircuLoop names (`lotId`, `material`, `condition`, `generator`/`collector`/`processor`). Do not add aliases or backward-compatibility branches.
- 2026-12-19 charan: 1 token = 1 kg of recoverable material. `pricePerKgPaise` on TRANSFER is the buyback price; the rates feed is a separate signed `PRICE` stream on the pseudo-lot `rates` (T6 re-skins `ledger/prices.py`, replacing mandi crops with the eight materials).
- 2026-12-19 charan: Hierarchy routing is a pure function with the fixed preference `reuse > repair > remanufacture > recycle > dispose`. Condition gates the top routes and each material has a supported-route list; T2 implements the same table in Python and Kotlin.
- 2026-12-19 charan: SMS carries `REGISTER`, `TRANSFER`, `TAMPER`, `DELIVER`, `LISTING`, `PICKUP_REQUEST`, `PICKUP_ACCEPT` only; GPS never goes over SMS. This keeps the low-connectivity collector flow complete without leaking route traces over GSM text.
- 2026-12-19 charan: Impact CO2 factors are illustrative static planning values (`factorsVersion: "illustrative-v1"`), documented in the contract; they are not an LCA claim. Formula and rounding are fixed in contracts v1.
- 2026-12-19 charan: `BARTER` is a material-for-service swap (for example a used appliance for repair credit); `PRICE` uses `lotId="rates"`; `/match` distances are integer metres rounded half up.
- 2026-12-19 charan: The legacy demo seed is removed (`demo/README.md` points to T7). No legacy crop/mandi demo story remains; the legacy prices seed is explicitly scheduled for replacement in T6.

## Blockers

- **No Android phone attached.** JVM tests and the ledger suite run locally; SMS/Nearby/box device checks remain manual and must not be marked verified without quoted `adb`/`logcat` output.
- **T1 scaffold vs frozen names.** Existing code still uses the legacy v2 field names until T2–T4 migrate them. Do not build new features on the legacy names; follow Contracts v1.

## Demo flow the finished project must support

1. A household lists old electronics (`REGISTER` + `LISTING`) and gets a recommended route.
2. `/match` finds a nearby collector; `PICKUP_REQUEST` → `PICKUP_ACCEPT`.
3. The collector box logs GPS and a contamination flag while offline; events relay over SMS or Nearby to any online phone, which syncs to the ledger.
4. A repairer `INSPECT`s and re-grades the lot, repairs part (`PROCESS`), and sends the rest to a recycler.
5. A manufacturer scans the QR and sees the material passport with recycled-content provenance.
6. The impact dashboard shows kg diverted from landfill and CO2 avoided.

## Run instructions

Prerequisites for the web stack: Flutter 3.44.4+ / Dart 3.12.2+, Serverpod CLI 4.2.0 (`dart install serverpod_cli@4.2.0`), and Python 3 with `ledger/requirements.txt` (the ledger script creates `.venv` when needed).

```bash
# Ledger + Flutter UI served by Serverpod.
# Flutter UI: http://localhost:8082/  ·  Serverpod API: http://localhost:8080/
# Ledger API/docs: http://localhost:8000/ (/docs) · Default DB: ledger/circuloop.db
# Disable UDP discovery with CIRCULOOP_DISCOVERY=0.
# Builds the Flutter web app automatically when sources are newer than web/app.
./tools/web.sh
./tools/web.sh --build      # force a fresh Flutter web build
./tools/web.sh --no-build   # serve the existing build

# Ledger only (the Android mesh and Serverpod proxy both use it).
./tools/ledger.sh

# Ledger tests (auto-creates .venv if deps are missing).
.venv/bin/python -m pip install -r ledger/requirements-dev.txt
(cd ledger && ../.venv/bin/python -m pytest -q)

# Serverpod + Flutter tests and analysis.
(cd circuloop_web/circuloop_web_server && dart analyze --fatal-infos && dart test)
(cd circuloop_web/circuloop_web_flutter && flutter analyze && flutter test)

# Regenerate Serverpod client/server code after editing .spy.yaml or endpoints.
(cd circuloop_web/circuloop_web_server && serverpod generate)

# Serverpod hot-reload development runner (starts Serverpod + Flutter app;
# run ./tools/ledger.sh first so the proxy can reach the ledger).
(cd circuloop_web/circuloop_web_server && serverpod start)

# Android unit tests (JDK 17 + Android SDK platform 36 + build-tools 35)
export JAVA_HOME="$HOME/.local/opt/jdk-17.0.21+9"
export ANDROID_HOME=/path/to/android-sdk
cd android && ./gradlew testDebugUnitTest

# Build/install on a USB phone (optional; needs adb + device)
./tools/phone.sh

# Demo seed + script: T7 (demo/README.md placeholder until then).
```

### GitHub Codespaces autostart

In GitHub Codespaces use `./tools/codespaces.sh` (or let `.devcontainer/devcontainer.json` run it on start with `--detach`). It builds the Flutter UI if needed, starts the ledger + Serverpod, makes ports `8000`/`8080`/`8082` public through `gh codespace ports visibility`, and configures runtime URLs for the Codespaces forwarded hostnames:

- Flutter UI: `https://<codespace>-8082.app.github.dev/`
- Ledger (public for Android): `https://<codespace>-8000.app.github.dev/`
- Serverpod API: `https://<codespace>-8080.app.github.dev/`
- Android connect page: `https://<codespace>-8000.app.github.dev/connect`
- Discovery manifest: `https://<codespace>-8000.app.github.dev/discover`
- Deep link: `circuloop://connect?ledger=<encoded-ledger-url>`

Codespaces has no LAN route to a phone, so LAN UDP 8100 broadcasts cannot reach it (that remains automatic on a local Wi-Fi network). For Codespaces, open the `/connect` page on the Android device and tap **Open the CircuLoop Android app** once: the app saves the public ledger URL, validates it with `/health` on launch, and auto-connects thereafter. Use `./tools/codespaces.sh --status` and `./tools/codespaces.sh --stop` to manage the detached stack.

### Serverpod Cloud deployment

The Serverpod project is under `circuloop_web/`. Generated code and the Flutter UI build live in the workspace; `circuloop_web/circuloop_web_server/web/app` is produced by `serverpod run flutter_build` and is gitignored. The repo includes `circuloop_web/.github/workflows/deploy.yml`, which deploys on pushes to `deploy` or manual runs.

One-time setup on a machine with your Serverpod Cloud account:

1. Set the public hosts/ports in `circuloop_web/circuloop_web_server/config/production.yaml` (the template uses `api.examplepod.com` / `app.examplepod.com`).
2. Deploy the Python ledger somewhere reachable by Serverpod Cloud (the proxy defaults to `http://127.0.0.1:8000`, which is local only) and set `CIRCULOOP_LEDGER_URL` in the Serverpod Cloud project variables, e.g. `serverpod cloud variable set CIRCULOOP_LEDGER_URL https://ledger.example.com` (see `serverpod cloud variable --help`).
3. From `circuloop_web/circuloop_web_server`, run `serverpod cloud launch` once to authenticate, create/link the project, and commit the generated `scloud.yaml` (with pre-deploy hooks `serverpod generate` and `serverpod run flutter_build`). Deploy later with `serverpod cloud deploy`.
4. For CI deploys, add the `SERVERPOD_CLOUD_TOKEN` repository secret (see the workflow header) and push to the `deploy` branch.

Local deployment through Serverpod (`tools/web.sh`) was smoke-tested; Serverpod Cloud launch/deploy requires the user's Serverpod Cloud account and a hosted ledger URL, so it is not run automatically here.

USB / LAN notes: `adb reverse tcp:8000 tcp:8000` lets the app reach `http://127.0.0.1:8000`; emulators use `http://10.0.2.2:8000`; LAN phones auto-detect the ledger over UDP 8100 or take the printed LAN URL. The transport box, mesh relay and sync screens are under the launcher; the collector box logs GPS/contamination offline and relays via Nearby/SMS to the first online phone, which syncs to the ledger. For a remote browser hitting `tools/web.sh`, configure `circuloop_web_server/config/development.yaml` `apiServer.publicHost`/`webServer.publicHost` (or deploy with production config) so `/assets/assets/config.json` points at the reachable API host.

## Part A: running and API

Part A is the signed lot ledger implemented in Dart/Serverpod (Serverpod 4.2, PostgreSQL):

- `circuloop_codec/` — pure-Dart wire codec and P-256 crypto (`encode`, `decode`, `msgId`, `verify`, `derDecodeToRaw`, body builders/decoders, constants). Golden vectors in `circuloop_codec/test/golden_vectors.json`.
- `circuloop_client/` — generated Serverpod client models/endpoints.
- `circuloop_server/` — ledger sequencer, lot rules, pending retry, checkpoints, notices and endpoints. Migration: `circuloop_server/migrations/20261219095607766/definition.sql`.
- `docs/circuloop-design.md` — normative frame layouts, enums, reject codes, table schema, state machine, retry/checkpoint/hash rules, endpoints and **reconstructed assumptions**.

### Run locally

Prerequisites: Dart SDK `^3.12.2` and either Docker (for the bundled PostgreSQL compose file) or an embedded PostgreSQL setup.

```bash
cd circuloop_server

# 1. PostgreSQL 16 on localhost:8090, database `circuloop`, user `postgres`.
#    Password comes from config/passwords.yaml (`development.database`).
docker compose up -d

# 2. Apply migrations and start the API server (http://localhost:8080).
dart run bin/main.dart --apply-migrations
# or, with the Serverpod CLI: `serverpod start`
```

- `config/development.yaml` points at `localhost:8090`; the server schedules the pending-message sweep when it starts (`server.dart` `run()`).
- To run without Docker, add `dataPath: .serverpod/development/pgdata` (and `port: 8090`) under `database:` in `config/development.yaml` to use Serverpod's embedded PostgreSQL.
- After changing models or endpoints, run `serverpod generate` from `circuloop_server` (this regenerates client code, server protocol and test tools; add a migration with `serverpod create-migration` if tables change).

### Ledger signing key

The ledger signs every RECEIPT, NOTICE and CHECKPOINT with a raw P-256 key stored in `circuloop_server/config/passwords.yaml`:

```yaml
development:
  database: '...'
  ledgerSigningKey: '<64 hex characters = 32-byte P-256 private scalar>'
```

`ledgerSigningKey` can be placed in the active run-mode section or `shared`; see `config/passwords.example.yaml`. `config/passwords.yaml` is for local development only (dummy fixed keys) — replace it with a real secret in staging/production and never commit real keys. The ledger actor id is derived from the key's public point (`SHA-256(pubkey)[0..8]`); the client verifies receipts/notices/checkpoints with the matching compressed public key.

### Tests

```bash
cd circuloop_codec && dart test      # codec golden vectors + framing/crypto rules (32 tests)

cd ../circuloop_server && dart test  # Serverpod integration tests against real PostgreSQL (23 tests)
```

`circuloop_server/config/test.yaml` uses embedded PostgreSQL (`dataPath: .serverpod/test/pgdata`, ephemeral ports, future-call scan 100 ms), so `dart test` needs **no Docker**. Coverage: bad signatures, DER/oversize/forged-ledger/unsigned rejects, idempotent resubmit, checkpoint + Merkle verification, 50 concurrent submits with gapless unique `seq`, out-of-order pending + retry expiry, every mass-balance/split/merge/process reject, full `split → process → merge` lineage, and `watchNotices` streaming. Run `dart analyze` in each package to check for warnings.

### API summary

All endpoints take/return generated Serverpod models; binary ids are `ByteData` on the wire and lowercase hex strings in models. Errors are `LedgerException(message, code)`.

**`LedgerEndpoint`**

| Method | Arguments | Returns | Notes |
|---|---|---|---|
| `submit` | `ByteData message` | `Receipt` | Full pipeline: IP limit (300/min) → frame/body validation → ledger-signed/unsigned policy → actor lookup/status → signature verify → actor limit (60/min) → single transaction with head lock, idempotency, sequencing, effects, receipt, checkpoint every 20 entries, inline pending retry. |
| `submitBatch` | `List<ByteData> messages` | `List<Receipt>` | Sequential; hard cap 64 (`LedgerException('batch_too_large')` above 64, before processing). |
| `getReceipt` | `ByteData msgId` (12 bytes) | `Receipt?` | Latest stored signed receipt (updated when a pending entry resolves). |
| `syncSince` | `int sinceSeq, int limit` | `SyncPage` | Entries with `seq > sinceSeq` ascending (limit clamped 1..500), including rejected/pending entries; `nextSeq`, `headSeq`, `hasMore`. Negative `sinceSeq` → `invalid_argument`. |
| `latestCheckpoint` | — | `Checkpoint` | Newest signed checkpoint; creates one covering uncovered entries; `no_entries` when head `seq == 0`. |

**`LotEndpoint`**

| Method | Arguments | Returns | Notes |
|---|---|---|---|
| `getLot` | `ByteData lotId` (12 bytes) | `Lot?` | Current state (`held` / `in_transit` / `consumed`). |
| `lineage` | `ByteData lotId` (12 bytes) | `LineageView` | Ancestors, descendants and events (ordered by `seq`, `id`); missing lot → `LedgerException('lot_not_found')`. |
| `lotsHeldBy` | `ByteData actorId` (8 bytes) | `List<Lot>` | Lots with `ownerId = actorId` and `status = 'held'`. |

**`ActorEndpoint`**

| Method | Arguments | Returns | Notes |
|---|---|---|---|
| `register` | `ByteData pubkey` (33-byte compressed P-256), `String role` | `Actor` | `actorId = SHA-256(pubkey)[0..8]`; roles: `generator`, `collector`, `processor`, `recycler`, `repairer`, `remanufacturer`, `municipal`. Idempotent for the same key+role; errors: `invalid_pubkey`, `invalid_role`, `actor_exists`. |
| `watchNotices` | `ByteData actorId` (8 bytes) | `Stream<Notice>` | Polls the outbox (100 ms) and yields signed notices (`LOT_CREATED`, `LOT_HANDOVER`, `LOT_RECEIVED`, `LOT_SPLIT`, `LOT_MERGED`, `LOT_PROCESSED`, `PENDING`, `REJECTED`) addressed to the actor. |

Generated FutureCalls for pending retry: `retryPending.sweep()` (also scheduled every 5 s while the server runs) and `retryPending.retryOne(msgIdHex)`.

Lot message types accepted from registered actors (signed, ≤ 198-byte frames): `LOT_CREATE (0x50)`, `LOT_HANDOVER (0x51)`, `LOT_RECEIVE (0x52)`, `LOT_SPLIT (0x53)`, `LOT_MERGE (0x54)`, `LOT_PROCESS (0x55)`; legacy v3 client types (`0x01`–`0x23`) are accepted generically. See `docs/circuloop-design.md` for body layouts, reject reasons (1–31), notice kinds, hash/checkpoint formulas and the assumption log.
