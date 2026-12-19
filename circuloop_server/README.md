# circuloop_server — Part B Serverpod backend

`circuloop_server` is the Serverpod 4.2 backend for CircuLoop Part B. It
completes the Part A sequencer with the circular-economy domain: actors, lots,
listings, orders, settlements, credits, disputes and reputation. Every economic
action is a signed binary message (decoded by the shared `circuloop_codec`
package) submitted to a single ledger sequencer transaction. The only
unsigned state mutation is automatic expiry of listings/orders (scheduled
future call, inline cleanup and `market` reads), which marks them `EXPIRED`
and releases reservations without a ledger entry or `ORDER_EXPIRED` notice.
The server also hosts a small SPA, exact-origin CORS security middleware and
the SMS webhook.

Related packages:

- `../circuloop_codec` — wire messages, `msgId`, P-256 signing/verification and
  `P256Crypto.derDecodeToRaw` (Android Keystore DER → raw 64-byte signature).
- `../circuloop_client` — generated Serverpod client.
- `../docs/android-contract.md` — complete Android integration contract
  (message layouts, endpoints/models, offline outbox, reconciliation, reject
  codes and notice types).

## Layout

| Path | Purpose |
| --- | --- |
| `lib/server.dart` | Entry point: configures SPA, SMS webhook and security middleware, then starts Serverpod |
| `lib/src/endpoints/` | `actor`, `ledger`, `market`, `credit`, `reputation`, `dispute`, `lot` endpoints |
| `lib/src/services/` | Sequencer (`ledger_service.dart`), projections, domain handlers, web/security/rate-limit code |
| `lib/src/generated/` | Generated Serverpod protocol, models and endpoint wiring |
| `migrations/` | Part A + Part B SQL migrations |
| `web/static/` | Hosted SPA (`index.html`) served on the web server |
| `config/` | `development.yaml`, `test.yaml`, `staging.yaml`, `production.yaml`, `passwords.yaml` (development-only secrets) |
| `docker-compose.yaml` | Postgres + server services; server builds from the repository root |
| `Dockerfile` | Multi-stage build copying both `circuloop_codec` and `circuloop_server` into a workspace |

## Quick start (Docker Compose)

Run from the **repository root** (the build context must include both
`circuloop_codec` and `circuloop_server`):

```bash
docker compose -f circuloop_server/docker-compose.yaml up --build
```

Services:

- **Postgres** — `ghcr.io/serverpod/postgres:16`, database `circuloop`, mapped
  to host port `8090`.
- **server** — built from `circuloop_server/Dockerfile`, depends on Postgres,
  runs with:
  - `SERVERPOD_RUN_MODE=production`
  - `SERVERPOD_APPLY_MIGRATIONS=true`
  - database overrides for the compose Postgres (`host=postgres`,
    `port=5432`, `name=circuloop`, `user=postgres`, `requireSsl=false`)
  - development secrets (`SERVERPOD_SERVICE_SECRET`,
    `SERVERPOD_PASSWORD_smsWebhookSecret`,
    `SERVERPOD_PASSWORD_arbiterActorId`)
  - `SERVERPOD_ALLOWED_ORIGINS` for localhost ports
  - ports `8080` (API/WebSocket), `8081` (Insights), `8082` (web/SPA/webhook)

Check it is up:

```bash
curl -sS http://localhost:8082/ | head
```

Stop the stack:

```bash
docker compose -f circuloop_server/docker-compose.yaml down
# add -v to also remove the Postgres volumes
```

The compose passwords/secrets are development defaults. Before deployment,
replace them (`SERVERPOD_DATABASE_PASSWORD`, `SERVERPOD_SERVICE_SECRET`,
`SERVERPOD_PASSWORD_smsWebhookSecret`, `SERVERPOD_PASSWORD_arbiterActorId`),
set real public hosts in `config/production.yaml`, and terminate TLS in front
of port 8080.

## Local development (without building the container)

Requires Dart SDK `^3.12.2`. From the repository root:

```bash
dart pub get
cd circuloop_server
dart run bin/main.dart --apply-migrations
```

The default `development` run mode loads `config/development.yaml`:

- API `http://localhost:8080`
- Insights `http://localhost:8081`
- Web/SPA/webhook `http://localhost:8082`
- Embedded local PostgreSQL data under `.serverpod/development/pgdata`
  (migrations are applied with `--apply-migrations`; the embedded server uses
  a Unix socket)

If you prefer an external PostgreSQL, set `SERVERPOD_DATABASE_*` and remove
`dataPath` from the config (or run with `SERVERPOD_RUN_MODE=production` and
provide the database and password env vars). Do not run the compose Postgres
and the embedded development database against the same directory.

## Configuration

Serverpod reads `config/<runMode>.yaml` and `config/passwords.yaml`; environment
variables override them.

| Variable | Purpose |
| --- | --- |
| `SERVERPOD_RUN_MODE` | `development` (default), `test`, `staging` or `production` |
| `SERVERPOD_APPLY_MIGRATIONS` | `true`/`false` — apply migrations on startup |
| `SERVERPOD_SERVER_ROLE` | `monolith` (default), `serverless` or `maintenance` |
| `SERVERPOD_SERVICE_SECRET` | Serverpod Insights/service secret |
| `SERVERPOD_DATABASE_HOST`, `SERVERPOD_DATABASE_PORT`, `SERVERPOD_DATABASE_NAME`, `SERVERPOD_DATABASE_USER` | PostgreSQL connection |
| `SERVERPOD_DATABASE_REQUIRE_SSL` | `true`/`false` (`bool.parse`, case-sensitive literals) |
| `SERVERPOD_DATABASE_PASSWORD` | Database password (alternative: `SERVERPOD_PASSWORD_database`) |
| `SERVERPOD_PASSWORD_<key>` | Custom passwords: `serviceSecret`, `smsWebhookSecret`, `arbiterActorId` |
| `SERVERPOD_ALLOWED_ORIGINS` | Comma-separated browser/WebSocket origins; normalized to lowercase with trailing slashes dropped |
| `CIRCULOOP_SERVICE_SECRET` | Overrides the password used to derive the deterministic ledger signing key |
| `CIRCULOOP_SMS_WEBHOOK_SECRET` | Overrides the SMS webhook HMAC secret |
| `CIRCULOOP_ARBITER_ACTOR_ID` | Actor id allowed to submit `DISPUTE_RESOLVE`; a value starting with `REPLACE_WITH` is treated as unconfigured |
| `CIRCULOOP_API_RATE_LIMIT` | Per-IP + gateway API requests per minute (default `300`) |

Notes:

- `production.yaml` ships with placeholder public hosts and database settings.
  Override them for real deployments; `docker-compose.yaml` supplies local
  database overrides.
- `arbiterActorId` must be the 16-hex actor id of a registered arbiter key;
  otherwise dispute resolution returns `arbiter_not_configured`.
- The ledger signing key is deterministically derived from the configured
  service secret (`CIRCULOOP_SERVICE_SECRET` → `passwords.serviceSecret` →
  `passwords.smsWebhookSecret`), so all server instances sharing the secret
  produce the same `signerPublicKey` for receipts, notices and checkpoints.

## API overview

All endpoints are exposed through the generated `circuloop_client` client, and
the API server listens on port `8080`. Every user-initiated economic write goes
through the signed ledger (`ledger.submit` / `ledger.submitBatch`); automatic
listing/order expiry is the sole unsigned housekeeping mutation, so clients
must refresh `market` views to observe `EXPIRED` rows.

| Endpoint | Methods |
| --- | --- |
| `actor` | `registerActor`, `register`, `getActor`, `listActors`, stream `watchNotices(actorId)` |
| `ledger` | `submit`, `submitBatch`, `getReceipt`, `syncSince`, `latestCheckpoint` |
| `market` | read-only listings, orders, price tables, settlements and lots (`listings`, `listing`, `orders`, `order`, `priceTables`, `priceTable`, `settlements`, `settlement`, `settlementForOrder`, `lots`, `lot`) |
| `credit` | `balance`, `history`, `vesting` |
| `reputation` | `score`, `leaderboard` |
| `dispute` | `list`, `get`, stream `watch()` |
| `lot` | `getLot`, `lineage`, `lotsHeldBy` |

Key behaviour:

- **Wire format:** signed message = body + raw 64-byte P-256 `r||s` signature;
  maximum 198 bytes; DER signatures are rejected (`der_signature`). `msgId` =
  first 12 bytes of `SHA-256(body)` as 24 lowercase hex chars. Grams are `u32`
  and money is integer paise; no floats.
- **Idempotent submission:** `submit` returns `ACCEPTED` (`ok`), duplicate
  accepted (`duplicate`, original seq/receipt/notices), `PENDING` (`pending`,
  waiting on a dependency), or `REJECTED` (`ERR <code>` with a codec/server
  code). Resubmitting a failed pending message returns `FAILED`
  (`duplicate=true`, failed signed receipt). `submitBatch` processes up to 100
  messages sequentially and returns per-message results plus counts and
  `headSeq`; over 100 returns `error=batch_too_large` without processing, and
  rate limiting returns `error=rate_limited`.
- **Out-of-order handling:** messages with missing dependencies are stored in
  `pending_message`, retried automatically up to 5 times at 500 ms intervals
  and retried inline when a dependency is accepted; exhausted retries fail with
  `dependency_timeout`.
- **Receipts and notice:** accepted receipt text is
  `OK <TYPE> <entityId|-> <msgId first 8 hex>`; pending is
  `PENDING <msgId first 8> <missingDependency>`; failures are `ERR <code>`.
  The 17 notice types are `LOT_CREATED`, `LOT_HANDOVER_RECORDED`,
  `LOT_RECEIVED`, `LOT_SPLIT`, `LOT_MERGED`, `LOT_PROCESSED`,
  `LISTING_CREATED`, `ORDER_RESERVED`, `ORDER_IN_TRANSIT`, `ORDER_CANCELLED`,
  `ORDER_EXPIRED`, `SETTLEMENT_COMPLETED`, `DISPUTE_OPENED`,
  `DISPUTE_RESOLVED`, `CREDIT_MINTED`, `CREDIT_TRANSFERRED`,
  `CREDIT_RETIRED`. `ORDER_EXPIRED` is defined but not currently emitted;
  automatic expiry writes no ledger entry and no notice. Receipts, notices and
  checkpoints carry server raw signatures and `signerPublicKey`.
- **Reconciliation:** `syncSince(seq, limit)` returns accepted `ledger_entry`
  rows with `seq > seq` (default 100, max 500) plus `fromSeq`, `nextSeq`,
  `headSeq`, `hasMore` and the latest `checkpoint`. Checkpoint `headHash` chains
  `prevHash|seq|msgId|messageType|actorId|entityId|rawHex` with SHA-256.
- **Domain rules:**
  - Delivery tolerance is 200 bps of the handed-over quantity. A shortfall
    greater than 2% automatically opens a weight dispute (`reasonCode=1`,
    `autoOpened=true`) and marks the order `DISPUTED`; within tolerance the
    order settles at received grams.
  - Money is `amountPaise(grams, pricePerKgPaise) = (grams * price + 500) ~/ 1000`.
    Settlement records `sellerPayablePaise` and `buyerRefundPaise = total - sellerPayable`.
  - `LOT_PROCESS` output must equal `floor(inputGrams * yieldBps / 10000)`.
  - Credits mint once per `PROCESSED` lot by its owner for up to lot grams,
    vest linearly from `vestingStart` over `vestingDurationSecs`, and spend
    vested unspent buckets FIFO.
  - Price tables store the median of the latest 20 settled prices per material.
  - Dispute reasons are `1` weight, `2` quality, `3` non-delivery, `4` other;
    only the configured arbiter can resolve, with awards summing to the ordered
    grams.
  - Reputation score is
    `clamp(500 + 10*completedOrders + 20*disputesWon + 5*disputesPartial - 25*disputesLost - 5*canceledOrders, 0, 1000)`.

## Web server (port 8082)

- **SPA:** `GET /` and unknown client routes serve `web/static/index.html`.
- **CORS/security middleware:** exact-match allowed origins from
  `allowedOrigins` config or `SERVERPOD_ALLOWED_ORIGINS`; allows `GET`, `POST`,
  `OPTIONS` and headers `Content-Type`, `X-Circuloop-Signature`,
  `X-Circuloop-Encoding`, with max-age `600`. Preflight from a disallowed
  `Origin` returns `403`.
- **SMS webhook:** `POST /webhooks/sms` (also `OPTIONS` → 204):
  - Maximum body size 4096 bytes; larger requests return `413 ERR payload_too_large`.
  - Requires `x-circuloop-signature` = hex HMAC-SHA256 of the raw body using
    `CIRCULOOP_SMS_WEBHOOK_SECRET` or `passwords.smsWebhookSecret` (optional
    `sha256=` prefix, case-insensitive). Missing secret → `500 ERR webhook_not_configured`;
    missing/bad signature → `401 ERR unauthorized`.
  - Payload formats: JSON `{ "payload": "...", "encoding": "..."? }`, form
    `payload=...&encoding=...`, or plain body with `encoding` query parameter or
    `x-circuloop-encoding` header. Encodings: `base64`/`b64` (default, unpadded
    and base64url accepted) or `hex`. Bad/missing payload or unsupported
    encoding → `400 ERR bad_payload` (non-string JSON `encoding` →
    `400 ERR bad_encoding`).
  - Codec errors return `400 ERR <codec code>`. On success it submits through
    the ledger and returns HTTP `200` with `result.receipt`; replays are
    idempotent. More than 60 requests/minute per remote IP returns
    `429 ERR rate_limited`.

For the full wire layout, endpoint/model field lists, Android Keystore signing
flow, offline outbox rules, reconciliation flow, all reject codes and notice
types, see `../docs/android-contract.md`.

## Tests

The test config (`config/test.yaml`) uses ports `0` and an embedded PostgreSQL
data directory (`.serverpod/test/pgdata`), so no external database is needed.
Dart SDK `^3.12.2` is required. From the repository root:

```bash
dart pub get
cd circuloop_server && dart test --reporter expanded
cd ../circuloop_codec && dart test --reporter expanded
```

`circuloop_server` tests cover the Part A sequencer, Part B end-to-end
marketplace/credits/disputes flows, and the web SPA, security middleware and
SMS webhook integration.

## Verification

```bash
# Analyze the Part B Dart packages from the repository root
(cd circuloop_codec && dart analyze)
(cd circuloop_server && dart analyze)
# Compose config sanity check
docker compose -f circuloop_server/docker-compose.yaml config
# Full image build (needs network for base image/pub cache if not cached)
docker build -f circuloop_server/Dockerfile .
```
