# CircuLoop — one local circular-economy ecosystem

CircuLoop connects waste generators, collectors, repairers, recyclers, remanufacturers and municipal facilities on one offline-first ledger. Every reusable material or recoverable waste lot is signed on the phone, hash-chained, and carried over Nearby, SMS or the internet until any online phone syncs it to the ledger. A QR on the lot opens its **material passport** for the next processor.

The problem: reusable materials and recoverable waste rarely reach their highest-value use because the actors operate in disconnected systems. CircuLoop closes the gap with discovery and matching, a pickup workflow, highest-value routing, and proof of where each kilogram went.

One token = **1 kg** of recoverable material. `TRANSFER` carries the buyback price in paise per kg. The architecture is the proven AgriChain v2 mechanics — hash-chained signed ledger, offline SQLite outbox, Nearby + SMS relay, QR provenance, transport box — newly detached as **CircuLoop** with no AgriChain data or compatibility.

This branch (`task-T1-detach-rename`) starts from the v2-era code line that matches these mechanics (tag `v0.3`) and is the CircuLoop starting point. The later v3 ledger-orderer line remains on the original `agri-chain` `main`; it is not part of this product. T1 froze the contract and renamed the product surface; T2–T7 implement the new domain in code.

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
| `GET /` or `/dashboard` | — | HTML dashboard: lots, live events, barter, rates, chain health |
| `GET /static/*` | — | dashboard CSS/JS (no CDN, works offline) |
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

One envelope, compact keys: `{"v":2,"k":"E","id":"<uuid>","s":"<senderId>","t":ms,"ttl":6,"ev":[...]}`. `k` is `E` (events) or `A` (ack, `"ack":[eventId,...]`). Event keys: `i` eventId, `b` lotId, `y` type, `a` actorId, `t` ts, `la` lat, `lo` lon, `d` data, `p` prevHash, `g` sig. `hash` is omitted; receivers recompute it. Transports implement `Transport { id, available(), maxPayload, send(envelope), onReceive }`: Nearby (Bluetooth/WiFi Direct), SMS (GSM radio), Internet (HTTP to the ledger).

SMS sends only `REGISTER`, `TRANSFER`, `TAMPER`, `DELIVER`, `LISTING`, `PICKUP_REQUEST` and `PICKUP_ACCEPT` — the small, essential events for low-connectivity collectors. **GPS never goes over SMS.** Text chunks are `CL1|<msgId>|<idx>/<total>|<base64>`, ≤140 base64 chars per chunk (≤160-char SMS), 2 s between sends, persisted outbox, ACK to the originating number. Receivers reassemble before relaying. Relay dedupe is by `eventId` in the persisted `seen` set; any node with internet POSTs (idempotent by `eventId`), broadcasts an ACK and marks acked events synced; without internet, queue in the SQLite outbox (`circuloop_sync.db`) and forward on every available transport with `ttl-1`, dropping at 0.

QR payload: `circuloop://lot/<lotId>`. Scanning opens the material passport: provenance, balances, condition history, route, tamper/contamination flags, recycle-content proof and last price.

## Inbox

Append only. `[date time] FROM name → TO name/all: message | open / done`

## Decisions log

- 2026-12-19 charan: CircuLoop is based on the v2-era hash-chained code line (`v0.3`) because contracts v1 require a SHA-256 chain per lot, `409 prev_mismatch`, offline SQLite outbox, Nearby + SMS relay, `ledger/tokens.py` and the simulated rates feed. The later v3 ledger-orderer line (`main`) is not part of this product and stays on `agri-chain`.
- 2026-12-19 charan: Product/package rename is `AgriChain`/`com.agrichain` → `CircuLoop`/`com.circuloop`; app name, theme, root project, log tags, discovery service/token, env vars (`CIRCULOOP_*`), default ledger DB (`ledger/circuloop.db`), SharedPreferences (`circuloop_*`), SQLite outbox (`circuloop_sync.db`), QR scheme `circuloop://lot/` and SMS prefix `CL1|` are renamed. Version starts at `0.1` (`versionCode 1`).
- 2026-12-19 charan: Contracts v1 are frozen in this README. The T1 scaffold keeps the legacy v2 field names (`batchId`, `crop`, `grade`, `farmer`/`buyer`) in existing code so the existing 32 ledger and Android tests pass after the rename; T2–T4 migrate the live wire/data code to the frozen CircuLoop names (`lotId`, `material`, `condition`, `generator`/`collector`/`processor`). Do not add aliases or backward-compatibility branches.
- 2026-12-19 charan: 1 token = 1 kg of recoverable material. `pricePerKgPaise` on TRANSFER is the buyback price; the rates feed is a separate signed `PRICE` stream on the pseudo-lot `rates` (T6 re-skins `ledger/prices.py`, replacing mandi crops with the eight materials).
- 2026-12-19 charan: Hierarchy routing is a pure function with the fixed preference `reuse > repair > remanufacture > recycle > dispose`. Condition gates the top routes and each material has a supported-route list; T2 implements the same table in Python and Kotlin.
- 2026-12-19 charan: SMS carries `REGISTER`, `TRANSFER`, `TAMPER`, `DELIVER`, `LISTING`, `PICKUP_REQUEST`, `PICKUP_ACCEPT` only; GPS never goes over SMS. This keeps the low-connectivity collector flow complete without leaking route traces over GSM text.
- 2026-12-19 charan: Impact CO2 factors are illustrative static planning values (`factorsVersion: "illustrative-v1"`), documented in the contract; they are not an LCA claim. Formula and rounding are fixed in contracts v1.
- 2026-12-19 charan: `BARTER` is a material-for-service swap (for example a used appliance for repair credit); `PRICE` uses `lotId="rates"`; `/match` distances are integer metres rounded half up.
- 2026-12-19 charan: The old AgriChain demo seed is removed (`demo/README.md` points to T7). No agri crop/mandi demo story remains; the legacy prices seed is explicitly scheduled for replacement in T6.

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

```bash
# Ledger + dashboard (auto-creates .venv if deps are missing).
# Dashboard: http://localhost:8000/  ·  API docs: /docs
# Default DB: ledger/circuloop.db. Disable UDP discovery with CIRCULOOP_DISCOVERY=0.
./tools/ledger.sh

# Ledger tests (32 passed at T1)
python3 -m venv .venv
. .venv/bin/activate
pip install -r ledger/requirements-dev.txt
cd ledger && python -m pytest -q

# Android unit tests (JDK 17 + Android SDK platform 36 + build-tools 35)
export JAVA_HOME="$HOME/.local/opt/jdk-17.0.21+9"
export ANDROID_HOME=/path/to/android-sdk
cd android && ./gradlew testDebugUnitTest

# Build/install on a USB phone (optional; needs adb + device)
./tools/phone.sh

# Demo seed + script: T7 (demo/README.md placeholder until then).
```

USB / LAN notes: `adb reverse tcp:8000 tcp:8000` lets the app reach `http://127.0.0.1:8000`; emulators use `http://10.0.2.2:8000`; LAN phones auto-detect the ledger over UDP 8100 or take the printed LAN URL. The transport box, mesh relay and sync screens are under the launcher; the collector box logs GPS/contamination offline and relays via Nearby/SMS to the first online phone, which syncs to the ledger.
