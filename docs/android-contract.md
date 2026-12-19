# CircuLoop Android client contract (Part B)

This document is the integration contract between the CircuLoop Android app
and the Part B Serverpod backend (`circuloop_server`) with the shared wire
codec (`circuloop_codec`). It covers transport configuration, P-256 signing
with Android Keystore, the exact message layouts, endpoint and model contracts,
offline outbox behaviour, reconciliation, reject codes and notice types.

Every user-initiated economic action in Part B is a signed wire message
processed by the single sequencer transaction. The one exception to
signed-only mutation is automatic time-based expiry: listings/orders past
`expires_at` are transitioned to `EXPIRED` and their reservations released by
a scheduled future call, inline cleanup on accepted messages, and `market`
read endpoints without a ledger entry or `ORDER_EXPIRED` notice. All other
mutations of lots, listings, orders, settlements, credits, disputes and
reputation happen only from a valid signed message. Read endpoints and actor
registration are open HTTP endpoints; no user login token is required by the
Part B contract.

## 1. Transport and endpoint configuration

The Serverpod backend exposes three ports:

| Port | Server | Android use |
| --- | --- | --- |
| `8080` | API / WebSocket server | All `actor`, `ledger`, `market`, `credit`, `reputation`, `dispute` and `lot` endpoint calls |
| `8081` | Insights server | Operations/observability only; do not call from the app |
| `8082` | Web server | Hosted SPA, `/webhooks/sms`, CORS/security middleware; not the API base URL |

Use the generated Serverpod client from `circuloop_client` (`Client`). The
client `host` must include the scheme and is normalised with a trailing slash;
configure it explicitly:

- Android emulator (host loopback): `http://10.0.2.2:8080/`
- Physical device on the same Wi-Fi: `http://<laptop-lan-ip>:8080/`
- Production: an HTTPS URL such as `https://api.circuloop.example/`, never
  plain HTTP; put TLS termination/reverse proxying in front of port 8080.

Keep the base URL out of hard-coded call sites. A debug build variant / build
flavor should default to `http://10.0.2.2:8080/`, while release uses a
configurable production URL (for example `BuildConfig.API_BASE_URL` or a
`--dart-define`/resource value). If cleartext traffic is enabled for emulator
debug builds, restrict it to the debug network-security config; release builds
must require HTTPS.

### Generated client surface

```dart
import 'package:circuloop_client/circuloop_client.dart';

final client = Client('http://10.0.2.2:8080/');
await client.actor.registerActor(publicKeyHex: publicKeyHex);
final result = await client.ledger.submit(ByteData.sublistView(signedBytes));
final batch = await client.ledger.submitBatch([
  for (final bytes in queuedMessages) ByteData.sublistView(bytes),
]);
```

For a native Kotlin/Android transport, mirror the `circuloop_client` generated
Serverpod 4.2 protocol exactly rather than hand-assembling URLs: endpoint names
are `actor`, `ledger`, `market`, `credit`, `reputation`, `dispute` and `lot`;
`ByteData` arguments are serialized as base64 strings (`decode('<base64>',
'base64')` in Serverpod protocol JSON); model responses use the fields listed
in this document. Serverpod streaming endpoints (`watchNotices`, `dispute.watch`)
use the Serverpod WebSocket transport (`/v1/websocket`) established by the
client. Do not invent raw REST paths for streaming.

### API rate limits

- `LedgerEndpoint.submit` / `submitBatch`: default 300 requests/minute keyed by
  client IP (honouring `forwarded`/`x-forwarded-for`) plus the optional
  `x-circuloop-gateway` header. Internal/test sessions without an HTTP request
  are exempt.
- A single `submitBatch` call accepts at most **100** messages. Exceeding the
  cap rejects the whole batch with `error: "batch_too_large"` without
  processing any message.
- When rate limited, batch calls return empty `results` with
  `error: "rate_limited"`; single `submit` returns a rejected result with
  `code: "rate_limited"`. Back off and retry the same signed bytes later.
- The SMS webhook has a separate 60 requests/minute per-IP limiter on port
  8082; it returns HTTP 429 text `ERR rate_limited`.

## 2. Keys, identifiers and signatures

### Key material and actor id

- Curve: NIST P-256 (secp256r1).
- Private key: 32 bytes (64 lowercase hex characters).
- Public key: **uncompressed** point `04 || X || Y`, 65 bytes (130 lowercase
  hex characters). Compressed keys, X.509 SPKI blobs and off-curve points are
  rejected with `bad_public_key`.
- `actorId`: first 8 bytes of `SHA-256(publicKeyBytes)` as 16 lowercase hex
  characters. `P256Crypto.actorIdFromPublicKey(publicKeyHex)` computes it.
- Entity ids (`lotId`, `listingId`, `orderId`, `disputeId`): 12 bytes = 24
  lowercase hex characters, generated once by the client and never reused for
  another entity. Server-derived child lot ids and settlement/dispute ids are
  deterministic SHA-256-based 12-byte ids.

Android Keystore notes:

- Generate an EC key pair on `secp256r1` in the Android Keystore and keep the
  private key non-exportable.
- `ECPublicKey.getEncoded()` on Android returns X.509 SubjectPublicKeyInfo.
  Strip the fixed 26-byte P-256 SPKI header
  (`3059301306072a8648ce3d020106082a8648ce3d030107034200`) and verify the
  remaining 65 bytes start with `04` before sending `publicKeyHex` to
  `ActorEndpoint.register` / `registerActor`.
- Register idempotently with `ActorEndpoint.register` (or `registerActor`).
  Registering the same public key again updates optional `displayName`, `role`
  and `status`; a different public key that hashes to an existing `actorId` is
  rejected with `actor_exists`. Defaults are role `household` and status
  `ACTIVE`.

### Signing and DER conversion

The only accepted wire signature is **raw 64-byte `r || s`** appended directly
after the message body:

```
signedMessage = body || raw_r_s_64_bytes
```

Android Keystore `Signature.getInstance("SHA256withECDSA")` returns an
ASN.1 DER-encoded ECDSA signature. Convert it before sending using the shared
codec helper:

```dart
import 'dart:typed_data';
import 'package:circuloop_codec/circuloop_codec.dart';

final Uint8List der = await keystoreSignature; // SHA256withECDSA output
final Uint8List raw = P256Crypto.derDecodeToRaw(der);
if (raw.length != 64) {
  throw StateError('expected raw r||s signature');
}
final signed = Uint8List.fromList([...body, ...raw]);
```

Alternatively, in pure Dart/test tooling, sign with
`P256Crypto.signBody(body, privateKeyHex)` (deterministic RFC-6979, SHA-256,
low-s normalised) or `SignedMessage.sign(message, privateKeyHex)`.

- The codec rejects DER signatures explicitly with `der_signature` and also
  rejects wrong-length/off-curve/invalid signatures.
- The signature is over the **body bytes** (SHA-256 is the ECDSA digest inside
  `SHA256withECDSA`). Never sign the hex string; sign the raw bytes.
- `msgId` is deterministic and independent of the signature: first 12 bytes of
  `SHA-256(body)` as 24 lowercase hex characters. Re-signing the same body
  yields the same `msgId`, so idempotency is preserved.
- `SignedMessage.decode` enforces all checks; `P256Crypto.verifyBody` rejects
  DER-looking 64-byte tails, wrong lengths, zero/out-of-range `r`/`s`,
  malformed/off-curve public keys and invalid signatures.

### Wire primitives and limits

- Version byte: `1`.
- All integers are big-endian. No floats anywhere.
- Grams are `u32` (unsigned 32-bit) and must be `> 0` for quantities, prices
  and mint/transfer/retire amounts; `claimedGrams` in `DISPUTE` may be `0`.
- Money is integer **paise** (`pricePerKgPaise`, `maxPricePerKgPaise`); `u32`.
- Timestamps are `u64` seconds since the Unix epoch (must fit the Dart signed
  64-bit non-negative range; `expiresAt` must be `> 0`, server requires future
  expiry at submission time).
- `ids` and `actorIds` are raw fixed-width bytes of their lowercase hex values.
- Optional `orderId` in `LOT_RECEIVE`: encode `null` as 12 zero bytes
  (`000000000000000000000000`). All-zero is decoded as `null` (direct transfer);
  any non-zero value enters the order settlement path.
- Maximum **signed** message size is **198 bytes**; larger messages return
  `message_too_large`. Every defined body is at most 55 bytes (signed at most
  119 bytes), but clients must still enforce the cap.
- Material codes: `PET=1`, `CARDBOARD=2`, `METAL=3`, `EWASTE=4`,
  `USED_COOKING_OIL=5`, `TEXTILES=6`, `FURNITURE=7`, `AGRI_RESIDUE=8`,
  `MIXED=255`.

## 3. Signed message layouts

Every body starts with the common 10-byte header:

```
offset  size  field
0       1     version = 1
1       1     type code
2       8     actorId (sender)
10      ...   type-specific fields
```

The signed message appends the 64-byte raw signature after the full body.
Body lengths below exclude the signature; add 64 for the signed message.

| Message type | Code | Body bytes | Fields after the 10-byte header (in order) |
| --- | --- | --- | --- |
| `LOT_CREATE` | `0x01` | 30 | `lotId(12)`, `grams(u32)`, `materialCode(u8)`, `grade(u8)`, `contaminationBps(u16)` |
| `LOT_HANDOVER` | `0x02` | 34 | `lotId(12)`, `toActorId(8)`, `grams(u32)` |
| `LOT_RECEIVE` | `0x03` | 46 | `lotId(12)`, `fromActorId(8)`, `grams(u32)`, `orderId(12; zeros = null)` |
| `LOT_SPLIT` | `0x04` | 38 | `lotId(12)`, `childLotId(12)`, `grams(u32)` |
| `LOT_MERGE` | `0x05` | 50 | `outputLotId(12)`, `parent1LotId(12)`, `parent2LotId(12)`, `grams(u32)` |
| `LOT_PROCESS` | `0x06` | 44 | `inputLotId(12)`, `outputLotId(12)`, `inputGrams(u32)`, `outputGrams(u32)`, `yieldBps(u16)` |
| `LISTING` | `0x10` | 50 | `listingId(12)`, `lotId(12)`, `quantityGrams(u32)`, `pricePerKgPaise(u32)`, `expiresAt(u64)` |
| `ORDER` | `0x11` | 50 | `orderId(12)`, `listingId(12)`, `quantityGrams(u32)`, `maxPricePerKgPaise(u32)`, `expiresAt(u64)` |
| `ORDER_CANCEL` | `0x12` | 22 | `orderId(12)` |
| `CREDIT_MINT` | `0x13` | 38 | `lotId(12)`, `grams(u32)`, `vestingStart(u64)`, `vestingDurationSecs(u32)` |
| `CREDIT_TRANSFER` | `0x14` | 22 | `toActorId(8)`, `grams(u32)` |
| `CREDIT_RETIRE` | `0x15` | 14 | `grams(u32)` |
| `DISPUTE` | `0x16` | 55 | `disputeId(12)`, `orderId(12)`, `reasonCode(u8)`, `claimedGrams(u32)`, `evidenceHash(16)` |
| `DISPUTE_RESOLVE` | `0x17` | 30 | `disputeId(12)`, `awardBuyerGrams(u32)`, `awardSellerGrams(u32)` |

Codec-level validation (construction and decode):

- `LOT_CREATE`: `grams > 0`; material code must be one of the codes above;
  `grade` in `1..4`; `contaminationBps` in `0..10000`.
- `LOT_HANDOVER`: `grams > 0`; recipient differs from sender (`bad_actor`).
- `LOT_RECEIVE`: `grams > 0`; receiver differs from sender (`bad_actor`).
- `LOT_SPLIT`: `grams > 0`; child lot differs from parent (`bad_lot`).
- `LOT_MERGE`: `grams > 0`; parent lots differ (`bad_lot`).
- `LOT_PROCESS`: `inputGrams > 0`, `outputGrams > 0`, `yieldBps` in
  `1..10000`; output lot differs from input (`bad_lot`).
- `LISTING` / `ORDER`: quantity > 0; price > 0; `expiresAt > 0` (`bad_expiry`).
- `CREDIT_MINT`: `grams > 0`; `vestingStart >= 0` (`bad_vesting`); duration may
  be `0` (fully vested immediately).
- `CREDIT_TRANSFER`: `grams > 0`; recipient differs from sender (`bad_actor`).
- `CREDIT_RETIRE`: `grams > 0`.
- `DISPUTE`: `reasonCode` in `1..255` at codec level (`bad_reason`); server
  restricts to `1..4` (`bad_reason_code`); `claimedGrams` in `0..0xffffffff`
  (`bad_claimed`); `evidenceHash` must be exactly 16 bytes (32 hex chars).
- `DISPUTE_RESOLVE`: only width/range limits at decode; server validates the
  award split.
- Every type is also checked for exact body length (`bad_length`) and a known
  type code (`unknown_message_type`).

### Message semantics and preconditions

- `LOT_CREATE` creates a lot owned by sender with status `HELD`; all grams held
  and available. Emits `LOT_CREATED`.
- `LOT_HANDOVER` moves grams from the current holder's held bucket into
  in-transit for the recipient. For non-order transfers only unreserved held
  grams may move; for an order, the seller may hand over grams matching a
  `RESERVED` order for that buyer/lot/quantity, which transitions the order to
  `IN_TRANSIT` and emits `LOT_HANDOVER_RECORDED` plus `ORDER_IN_TRANSIT`.
- `LOT_RECEIVE` with `orderId == null` receives a direct in-transit handover:
  if it consumes the whole lot, ownership changes on the existing lot; a partial
  receipt derives a new lot for the receiver and leaves the remainder with the
  sender. Direct receive with no matching handover is queued as pending
  (`handover:<lotId>:<fromActorId>:<toActorId>`). With `orderId != null`, only
  the buyer may receive, the lot/seller must match the order, the order must be
  `IN_TRANSIT`, and the received grams must not exceed the handed-over amount.
  If the shortfall is `<= 200 bps` (2%) of the handed-over quantity, the order
  settles; if the shortfall is `> 200 bps`, an automatic weight dispute opens
  with reason `1`, `autoOpened = true`, and the order becomes `DISPUTED`.
- `LOT_SPLIT` creates `childLotId` with `grams` taken from the parent's
  unreserved held grams; the child inherits the parent's status (`HELD` or
  `PROCESSED`) and parent becomes `CONSUMED` if emptied.
- `LOT_MERGE` combines two lots owned by sender with identical material and
  grade, no reserved/in-transit grams, and `grams` equal to the sum of parent
  grams. Contamination is the gram-weighted integer average
  (`(c1*g1 + c2*g2) ~/ (g1 + g2)`). Output status is `PROCESSED` only when
  both parents were `PROCESSED`, otherwise `HELD`. Parents become `CONSUMED`.
- `LOT_PROCESS` consumes `inputGrams` from unreserved held grams of sender's
  live lot and creates `outputLotId` owned by sender with status `PROCESSED`;
  server requires `outputGrams == floor(inputGrams * yieldBps / 10000)` and
  `outputGrams > 0` (`yield_mismatch` otherwise).
- `LISTING` lists `quantityGrams` of sender's lot at `pricePerKgPaise` until
  future `expiresAt`; quantity cannot exceed unreserved held lot grams, a lot
  may have only one `ACTIVE` listing, and listing ids are unique.
- `ORDER` reserves `quantityGrams` of an `ACTIVE`, unexpired listing (not
  owned by buyer) at the listing price, requiring
  `maxPricePerKgPaise >= listing price`; reserves grams on both listing and lot;
  expiry must be in the future. `totalPaise = (grams * pricePerKgPaise + 500) ~/ 1000`
  (halves round up). Emits `ORDER_RESERVED`.
- `ORDER_CANCEL` is allowed only for the buyer or seller on a `RESERVED` order;
  releases both reservations, marks the order `CANCELLED`, and increments the
  cancelling actor's `canceledOrders` reputation counter.
- `CREDIT_MINT` can be submitted once per `PROCESSED` lot by its current owner,
  for `grams <= lot.grams`; credits vest linearly from `vestingStart` over
  `vestingDurationSecs` (duration `0` vests immediately). Creates a credit
  bucket and `MINT` event.
- `CREDIT_TRANSFER` moves sender's vested, unspent credits FIFO to a registered
  recipient; creates recipient bucket with duration `0`, emits `TRANSFER_OUT`
  for sender and `TRANSFER_IN` for recipient. Sender cannot transfer to self
  (codec `bad_actor`; server also returns `bad_payload`).
- `CREDIT_RETIRE` burns sender's vested, unspent credits FIFO and records a
  `RETIRE` event. Insufficient vested credit returns `insufficient_vested_credit`.
- `DISPUTE` can be opened by buyer or seller on a `RESERVED` or `IN_TRANSIT`
  order that is not already disputed; `reasonCode` is `1` weight, `2` quality,
  `3` non-delivery, `4` other; `claimedGrams <= order.quantityGrams`; unique
  `disputeId`; transitions order and any in-transit transfer to `DISPUTED`.
- `DISPUTE_RESOLVE` can only be submitted by the configured arbiter
  (`CIRCULOOP_ARBITER_ACTOR_ID` or passwords `arbiterActorId`; a value starting
  with `REPLACE_WITH` counts as unconfigured). The dispute must be `OPEN` and
  the order `DISPUTED`; awards must be non-negative and sum to the ordered
  grams. The order becomes `RESOLVED`; a settlement is written with status
  `RESOLVED`, `quantityGrams = awardBuyerGrams`,
  `sellerPayablePaise = amountPaise(awardBuyerGrams, price)` and
  `buyerRefundPaise = max(0, totalPaise - sellerPayablePaise)`; reputation
  updates as winner/loser for full awards or partial for split awards.

### Status and event strings

| Entity | Allowed status values |
| --- | --- |
| Lot | `HELD`, `PROCESSED`, `CONSUMED` |
| Listing | `ACTIVE`, `SOLD`, `EXPIRED` |
| Order | `RESERVED`, `IN_TRANSIT`, `SETTLED`, `CANCELLED`, `EXPIRED`, `DISPUTED`, `RESOLVED` |
| Dispute | `OPEN`, `RESOLVED` |
| Lot transfer | `IN_TRANSIT`, `RECEIVED`, `DISPUTED`, `RESOLVED` |
| Settlement | `SETTLED`, `RESOLVED` |
| Credit event type | `MINT`, `TRANSFER_OUT`, `TRANSFER_IN`, `RETIRE` |
| Dispute reason code | `1` weight, `2` quality, `3` non-delivery, `4` other |

Reputation score is
`clamp(500 + 10*completedOrders + 20*disputesWon + 5*disputesPartial - 25*disputesLost - 5*canceledOrders, 0, 1000)`.
The price table for each material keeps the median of the latest 20 settled
price samples (window size 20).

## 4. Endpoints and models

### Endpoints

All methods below are exposed by the generated `circuloop_client` `Client`.

#### `ActorEndpoint` (`client.actor`)

| Method | Parameters | Returns |
| --- | --- | --- |
| `registerActor` | `required String publicKeyHex`, `String? displayName`, `String? role`, `String? status` | `ActorView` |
| `register` | `required String publicKeyHex`, `String? role`, `String? displayName` | `ActorView` |
| `getActor` | `required String actorId` | `ActorView?` |
| `listActors` | `int? limit` | `List<ActorView>` |
| `watchNotices` (stream) | `required String actorId` | `Stream<NoticeView>` |

`watchNotices` creates the subscription first, yields a snapshot of the first
500 persisted notices addressed to `actorId` ordered by ascending `seq`, then
yields live updates. (`LedgerQueryService.noticesForActor` supports up to
1000; the stream calls it with its default limit.) Clients must deduplicate by
`noticeId` and reconcile with `syncSince` when reconnecting.

#### `LedgerEndpoint` (`client.ledger`)

| Method | Parameters | Returns |
| --- | --- | --- |
| `submit` | `ByteData signedMessage` | `LedgerSubmitResult` |
| `submitBatch` | `List<ByteData> signedMessages` | `LedgerBatchResult` |
| `getReceipt` | `required String msgId` | `ReceiptView?` |
| `syncSince` | `required int seq`, `int? limit` | `LedgerSyncView` |
| `latestCheckpoint` | none | `CheckpointView?` |

`submitBatch` processes messages sequentially in the given order. At most 100
messages are allowed; a larger list returns empty `results`, zero counts and
`error = "batch_too_large"` without processing anything. A rate-limited batch
returns empty `results` and `error = "rate_limited"`. Otherwise each result is
aligned 1:1 with the input list, and counts classify results in this order:
not accepted -> `rejectedCount`; accepted+duplicate -> `duplicateCount`;
accepted non-duplicate pending -> `pendingCount`; else -> `acceptedCount`.
`headSeq` is the ledger head after processing.

#### `MarketEndpoint` (`client.market`, read-only)

| Method | Parameters | Returns |
| --- | --- | --- |
| `listings` | `String? ownerActorId`, `String? material`, `int? materialCode`, `String? status`, `int? limit` | `List<ListingView>` |
| `listing` | `required String listingId` | `ListingView?` |
| `orders` | `String? buyerActorId`, `String? sellerActorId`, `String? status`, `String? listingId`, `int? limit` | `List<OrderView>` |
| `order` | `required String orderId` | `OrderView?` |
| `priceTables` | none | `List<PriceTableView>` |
| `priceTable` | `required int materialCode` | `PriceTableView?` |
| `settlements` | `String? buyerActorId`, `String? sellerActorId`, `String? orderId`, `int? limit` | `List<SettlementView>` |
| `settlement` | `required String settlementId` | `SettlementView?` |
| `settlementForOrder` | `required String orderId` | `SettlementView?` |
| `lots` | `String? ownerActorId`, `String? status`, `int? materialCode`, `String? material`, `int? limit` | `List<LotView>` |
| `lot` | `required String lotId` | `LotView?` |

`material` filters accept wire names or enum names case-insensitively, or a
numeric material code; unknown filters return an empty list.

#### `CreditEndpoint` (`client.credit`)

| Method | Parameters | Returns |
| --- | --- | --- |
| `balance` | `required String actorId`, `int? asOf` | `CreditBalanceView` |
| `history` | `required String actorId`, `int? limit` | `List<CreditEventView>` |
| `vesting` | `required String actorId`, `int? asOf` | `VestingView` |

`asOf` is epoch seconds; omit it to use server current time. Balances are
computed from unspent buckets with linear vesting (`asOf` inside the vesting
window gives `floor(total * elapsed / duration)` vested; before start is `0`;
at/after end is `total`).

#### `ReputationEndpoint` (`client.reputation`)

| Method | Parameters | Returns |
| --- | --- | --- |
| `score` | `required String actorId` | `ReputationView` |
| `leaderboard` | `int? limit` | `List<ReputationView>` |

Unrated actors return a baseline score of 500 with zero counters.

#### `DisputeEndpoint` (`client.dispute`)

| Method | Parameters | Returns |
| --- | --- | --- |
| `list` | `String? orderId`, `String? status`, `String? openedByActorId`, `int? limit` | `List<DisputeView>` |
| `get` | `required String disputeId` | `DisputeView?` |
| `watch` (stream) | none | `Stream<DisputeView>` |

`watch` yields a snapshot of up to 500 disputes followed by live updates;
updates are deduplicated by increasing `version`.

#### `LotEndpoint` (`client.lot`)

| Method | Parameters | Returns |
| --- | --- | --- |
| `getLot` | `required String lotId` | `LotView?` |
| `lineage` | `required String lotId` | `LotLineageView?` |
| `lotsHeldBy` | `required String actorId`, `int? limit` | `List<LotView>` |

### Models

| Model | Fields |
| --- | --- |
| `ActorView` | `String actorId`, `String publicKeyHex`, `String displayName`, `String role`, `String status`, `int createdAt` |
| `LotView` | `String lotId`, `String ownerActorId`, `int materialCode`, `String material`, `int grade`, `int contaminationBps`, `int grams`, `int heldGrams`, `int reservedGrams`, `int inTransitGrams`, `int availableGrams`, `String status`, `int createdAt`, `int updatedAt` |
| `ListingView` | `String listingId`, `String lotId`, `String ownerActorId`, `int materialCode`, `String material`, `int grade`, `int quantityGrams`, `int soldGrams`, `int reservedGrams`, `int availableGrams`, `int pricePerKgPaise`, `int expiresAt`, `String status`, `int createdAt`, `int updatedAt` |
| `OrderView` | `String orderId`, `String listingId`, `String lotId`, `String buyerActorId`, `String sellerActorId`, `int quantityGrams`, `int pricePerKgPaise`, `int totalPaise`, `String status`, `int expiresAt`, `String? settlementId`, `String? disputeId`, `int createdAt`, `int updatedAt` |
| `PriceTableView` | `int materialCode`, `String material`, `int medianPricePerKgPaise`, `int sampleCount`, `int windowSize`, `int updatedAt` |
| `SettlementView` | `String settlementId`, `String orderId`, `String lotId`, `String buyerActorId`, `String sellerActorId`, `int quantityGrams`, `int pricePerKgPaise`, `int totalPaise`, `int sellerPayablePaise`, `int buyerRefundPaise`, `String status`, `String? buyerLotId`, `String? sellerLotId`, `int createdAt`, `int updatedAt` |
| `CreditBalanceView` | `String actorId`, `int totalGrams`, `int vestedGrams`, `int availableGrams`, `int unvestedGrams`, `int asOf` |
| `CreditEventView` | `String eventId`, `String type`, `String actorId`, `String? counterpartyActorId`, `int grams`, `String? lotId`, `String msgId`, `int createdAt` |
| `CreditBucketView` | `String bucketId`, `String ownerActorId`, `String? lotId`, `int totalGrams`, `int remainingGrams`, `int vestedGrams`, `int availableGrams`, `int vestingStart`, `int vestingDurationSecs`, `int vestsAt`, `int createdAt` |
| `VestingView` | `String actorId`, `int asOf`, `int totalGrams`, `int vestedGrams`, `int availableGrams`, `int unvestedGrams`, `List<CreditBucketView> buckets` |
| `DisputeView` | `String disputeId`, `String orderId`, `String openedByActorId`, `int reasonCode`, `int claimedGrams`, `String evidenceHash`, `String status`, `bool autoOpened`, `int? receivedGrams`, `int? awardBuyerGrams`, `int? awardSellerGrams`, `String? resolvedByActorId`, `int? resolvedAt`, `int createdAt`, `int updatedAt`, `int version` |
| `ReputationView` | `String actorId`, `int score`, `int completedOrders`, `int disputesWon`, `int disputesPartial`, `int disputesLost`, `int canceledOrders`, `int updatedAt` |
| `LedgerSubmitResult` | `bool accepted`, `bool duplicate`, `String msgId`, `String messageType`, `String code`, `String detail`, `String entityId`, `String receipt`, `List<String> notices`, `int seq`, `String status`, `String receiptSignature`, `String signerPublicKey` |
| `LedgerBatchResult` | `List<LedgerSubmitResult> results`, `int acceptedCount`, `int duplicateCount`, `int pendingCount`, `int rejectedCount`, `int headSeq`, `String? error` |
| `ReceiptView` | `String msgId`, `int seq`, `String status`, `String messageType`, `String actorId`, `String entityId`, `String receipt`, `List<String> notices`, `String payload`, `String signature`, `String signerPublicKey`, `int createdAt` |
| `NoticeView` | `String noticeId`, `int seq`, `String msgId`, `String actorId`, `String type`, `String messageType`, `String entityId`, `String sourceActorId`, `String payload`, `String signature`, `String signerPublicKey`, `int createdAt` |
| `CheckpointView` | `int seq`, `String prevHash`, `String headHash`, `String msgId`, `String payload`, `String signature`, `String signerPublicKey`, `int createdAt` |
| `LedgerSyncView` | `List<LedgerEntryView> entries`, `int fromSeq`, `int nextSeq`, `int headSeq`, `bool hasMore`, `CheckpointView? checkpoint` |
| `LedgerEntryView` | `int seq`, `String msgId`, `String type`, `String messageType`, `String actorId`, `List<int> bytes`, `String bytesHex`, `int receivedAt`, `String status`, `String entityId`, `String receipt` |
| `LotEventView` | `String eventId`, `int seq`, `String msgId`, `String lotId`, `String? relatedLotId`, `String type`, `String eventType`, `String actorId`, `int grams`, `String payload`, `int createdAt` |
| `LotLineageView` | `String lotId`, `String rootLotId`, `List<String> ancestors`, `List<String> descendants`, `List<LotView> lots`, `List<LotEventView> events` |

### Result, receipt and signing semantics

`LedgerSubmitResult.status` is one of `ACCEPTED`, `PENDING`, `FAILED`,
`REJECTED`. `FAILED` applies only when a previously queued pending message is
resubmitted after it failed; direct rejections use `REJECTED`.
`LedgerSubmitResult.code` is:
- `ok` for a newly accepted message (`accepted=true`, `duplicate=false`,
  `status=ACCEPTED`, `seq > 0`).
- `duplicate` for an already accepted `msgId` (`accepted=true`,
  `duplicate=true`, `status=ACCEPTED`, original `seq`, `receipt` and
  `notices`).
- `pending` for a newly queued or already pending message waiting on a missing
  dependency (`accepted=true`, `status=PENDING`, `seq=0`, `entityId=""`;
  duplicate pending has `duplicate=true`).
- A codec/server reject code from section 8 for a direct rejection
  (`accepted=false`, `duplicate=false`, `status=REJECTED`, `seq=0`,
  `entityId=""`, `receipt="ERR <code>"`, no signed receipt).
- A duplicate failed pending resubmission returns `accepted=false`,
  `duplicate=true`, `status=FAILED` with the failed receipt/code from the
  signed pending receipt.

Receipt text formats:
- Accepted: `OK <TYPE> <entityId|-> <first 8 hex of msgId>`
- Pending: `PENDING <first 8 hex of msgId> <missingDependency>`
- Failed/rejected: `ERR <code>`

The result also carries `receiptSignature` and `signerPublicKey`. The full
signed receipt is available from `ReceiptView` (returned by `getReceipt` and
inside `LedgerSyncView` entries). Receipt `payload` is a JSON string; `signature`
is 128 lowercase hex chars = 64-byte raw P-256 `r || s` over the UTF-8 bytes of
`payload`; `signerPublicKey` is 130 hex chars = 65-byte uncompressed server key.
Verify with `P256Crypto.verifyBody(body: utf8.encode(payload), signature:
WireBytes.fromHex(signature), publicKeyHex: signerPublicKey)` or convert the
server raw signature to DER (`P256Crypto.rawToDer`) for Android's `Signature`
verifier.

Signed payload fields:
- Approved receipt payload: `status`, `seq`, `msgId`, `messageType`, `actorId`,
  `entityId`, `receipt`, `notices`, `createdAt`.
- Pending receipt payload: same shape with `status="PENDING"`, `seq=0`,
  `entityId=""`, empty `notices`, plus `missingDependency`.
- Failed pending receipt payload: same shape with `status="FAILED"`, empty
  `entityId`, `seq=0`, plus `detail`. Direct rejects do not persist a signed
  receipt (`receiptSignature`/`signerPublicKey` are empty).
- Notice payload: `noticeId`, `seq`, `msgId`, `actorId`, `type`,
  `messageType`, `entityId`, `sourceActorId`, `createdAt`.
  `noticeId = deterministicId('notice', '<msgId>:<type>:<actorId>')` (first 12
  bytes of SHA-256 of the namespaced seed, lowercase hex).
- Checkpoint payload: `seq`, `prevHash`, `headHash`, `msgId`, `messageType`,
  `actorId`, `entityId`, `createdAt`. The chain hash is
  `headHash = sha256Hex('<prevHash>|<seq>|<msgId>|<type>|<actorId>|<entityId>|<rawHex>')`
  where `rawHex` is the full signed message bytes in lowercase hex, and
  `prevHash` is `''` for the first checkpoint.
- The server signing key is derived deterministically from
  `CIRCULOOP_SERVICE_SECRET` / passwords `serviceSecret` (falling back to
  `smsWebhookSecret`), so every server instance sharing the secret produces the
  same `signerPublicKey`; pin/verify that key from the server deployment config.

### Pending and duplicate handling

Messages with an out-of-order dependency are stored in `pending_message` and
retried automatically up to 5 times with a 500 ms delay; they are also retried
inline when a dependency-producing message is accepted. A pending message that
exhausts retries is marked `FAILED` with receipt `ERR dependency_timeout`. A
pending retry that hits a business rejection is marked `FAILED` with that
reject code. Always use the original `msgId` to poll `getReceipt(msgId)` until
its status is no longer `PENDING`.

## 5. Offline outbox and idempotent submission

The Android client should keep an append-only local outbox (Room/SQLite or
equivalent) so actions work offline and sync safely:

1. On a user action, generate every client-supplied id once (lots, child
   lots, listings, orders, disputes). Encode the body once with integer paise,
   u32 grams and absolute epoch-second expiries. Choose expiry values far
   enough in the future for an offline queue; an already-expired message will
   be rejected with `expiry_in_past`/`listing_expired` when it finally reaches
   the server.
2. Sign the raw body bytes with the actor's P-256 key. Convert Android Keystore
   DER output with `P256Crypto.derDecodeToRaw`; reject anything that is not
   exactly 64 bytes. Build `signed = body || raw[64]`; enforce `<= 198` bytes.
   Compute `msgId` from the body and verify locally with
   `SignedMessage.decode(signed)`.
3. Persist `{msgId, rawSignedBytes, messageType, entityId, createdAt, status}`
   atomically before any network call. Persisted bytes are immutable: never
   re-encode or re-order fields on retry. Re-signing the same body is safe
   because `msgId` is body-derived, but reusing the persisted bytes is simpler.
4. Flush queued entries in dependency order (for example: `LOT_CREATE` before
   `LOT_HANDOVER`/`LISTING`; `LOT_HANDOVER` before `LOT_RECEIVE`;
   `LISTING` before `ORDER`; `ORDER` + handover before order receive;
   `LOT_PROCESS` before `CREDIT_MINT`). Send chunks of at most 100 (20-50 is a
   practical mobile batch size) through `submitBatch`, or single messages with
   `submit`.
5. Apply each `LedgerSubmitResult` to its corresponding outbox entry:
   - `status=ACCEPTED`, `code=ok` -> mark acknowledged with `seq`, receipt and
     notices; update local projections/UI.
   - `status=ACCEPTED`, `duplicate=true` -> mark acknowledged (already
     applied); use the returned receipt/seq, never create a second local
     projection for the same `msgId`.
   - `status=PENDING` (`code=pending`) -> keep queued as pending; the server
     holds it and retries when the dependency arrives. Do not mark it failed.
   - `accepted=false` -> mark failed/rejected with `code` and `detail`; surface
     the error and stop auto-retrying that entry. If the user corrects the
     cause, build a **new** body with a new `msgId` (or deliberately idempotent
     same body only when retrying a transport error).
   - Batch-level `error="batch_too_large"` or `error="rate_limited"` means no
     input message was processed; keep all entries queued and retry with
     backoff (and fix the chunk size for `batch_too_large`).
6. Network timeouts/5xx are ambiguous: leave entries queued and retry the same
   signed bytes. Because the server deduplicates by `msgId` inside the
   sequencer transaction, a retry after a lost response returns `duplicate`
   with the original receipt instead of applying the action twice.
7. After a flush (and periodically/in foreground), reconcile against the
   ledger as described below. Store the last applied `seq` in the same local
   transaction that applies pulled projections so crashes cannot skip or
   replay entries.

Useful server rules for ordering:
- A `LOT_HANDOVER` or `LOT_RECEIVE` for an unknown lot is pending on
  `lot:<lotId>`; a direct `LOT_RECEIVE` without a matching handover is pending
  on `handover:<lotId>:<fromActorId>:<toActorId>`.
- A pending `LOT_RECEIVE` becomes accepted when the matching handover/lot
  arrives; a pending handover becomes accepted when the lot is created.
- `submitBatch` does not wrap the whole batch in one database transaction;
  earlier messages can commit even if later messages reject. Always process
  results individually and rely on `msgId` idempotency when retrying the batch.

## 6. Reconciliation with `syncSince`, `watchNotices` and `latestCheckpoint`

The ledger is a single gapless sequence of accepted messages assigned by the
server. Use both a pull cursor and live streams:

1. Maintain `lastSeq` (initially `0`) and local projections keyed by entity id
   and `msgId`.
2. Call `syncSince(seq: lastSeq, limit: 100)` (default 100, maximum 500). It
   returns accepted ledger entries with `seq > lastSeq` in ascending order,
   `fromSeq`, `nextSeq` (last returned entry's seq, or clamped `fromSeq` when
   empty; negative input is clamped to `0`), `headSeq`, `hasMore`, and the
   latest signed `checkpoint` (or null on an empty ledger). Apply entries in
   order, with their `bytesHex`/signed receipt/notices, then update `lastSeq`
   to `nextSeq`. Repeat while `hasMore` until `lastSeq == headSeq`; do not
   assume one call returns the whole backlog.
3. `latestCheckpoint()` returns the latest `CheckpointView` (or null). Verify
   its signature and hash-chain link to the previously stored checkpoint
   (`prevHash` equals prior `headHash`, and `headHash` recomputes from the
   fields and `rawHex` as above). If a stored checkpoint's seq or hash does not
   match the server chain, treat local state as stale/corrupt and resync from
   `seq: 0`.
4. Subscribe to `actor.watchNotices(actorId: myActorId)` while the app is
   active. The stream first replays persisted notices for that actor and then
   pushes new notices. Deduplicate by `noticeId`, verify payload signatures,
   apply them to UI, and use the notice's `seq` as a hint for the next
   `syncSince` cursor. Live delivery is best-effort (notices are persisted
   transactionally), so on every connect/reconnect perform `syncSince(lastSeq)`
   as well.
5. Subscribe to `dispute.watch()` for the dispute board/arbiter screen; it
   sends a snapshot followed by versioned updates. Reconnect and fall back to
   `dispute.list`/`dispute.get`/`syncSince` as needed.
6. For any message whose `ReceiptView` is not yet final (pending or desired
   proof), call `ledger.getReceipt(msgId: msgId)` to fetch the latest signed
   receipt. A null result means the server has no record (for example it was
   never received); resubmit the same signed bytes.

`LedgerEntryView.bytes`/`bytesHex` contain the full signed wire message; verify
that its `msgId` equals the entry's `msgId` and that its signature verifies
against the actor's registered public key when consuming pulled entries.

## 7. Notice types

The server persists signed notices and emits them in `LedgerSubmitResult.notices`
(and via `watchNotices`, `ReceiptView.notices`, and `LedgerEntryView`). All 17
defined notice types:

| Notice type | Emitted when | Recipients |
| --- | --- | --- |
| `LOT_CREATED` | `LOT_CREATE` accepted | submitting actor |
| `LOT_HANDOVER_RECORDED` | `LOT_HANDOVER` accepted | sender and handover recipient |
| `LOT_RECEIVED` | Direct `LOT_RECEIVE` or order `LOT_RECEIVE` accepted | receiver and sender |
| `LOT_SPLIT` | `LOT_SPLIT` accepted | submitting actor |
| `LOT_MERGED` | `LOT_MERGE` accepted | submitting actor |
| `LOT_PROCESSED` | `LOT_PROCESS` accepted | submitting actor |
| `LISTING_CREATED` | `LISTING` accepted | submitting actor (seller) |
| `ORDER_RESERVED` | `ORDER` accepted | buyer and listing owner (seller) |
| `ORDER_IN_TRANSIT` | Order-linked `LOT_HANDOVER` accepted alongside `LOT_HANDOVER_RECORDED` | buyer and seller |
| `ORDER_CANCELLED` | `ORDER_CANCEL` accepted | buyer and seller |
| `ORDER_EXPIRED` | Defined notice type reserved for order expiry. Current expiry handling (scheduled future call, inline overdue cleanup and `market` read endpoints) transitions the order to `EXPIRED` and releases reservations without a ledger entry or this notice, so `syncSince` does not report it; reconcile expiry via `market.order`/`orders` | order parties if emitted in a future revision |
| `SETTLEMENT_COMPLETED` | Order `LOT_RECEIVE` within the 200 bps delivery tolerance settles the order | buyer and seller |
| `DISPUTE_OPENED` | Explicit `DISPUTE` accepted, or automatic weight dispute from order receive shortfall > 200 bps | submitting actor; for automatic disputes buyer and seller |
| `DISPUTE_RESOLVED` | `DISPUTE_RESOLVE` accepted | arbiter and both order parties |
| `CREDIT_MINTED` | `CREDIT_MINT` accepted | submitting actor (minter) |
| `CREDIT_TRANSFERRED` | `CREDIT_TRANSFER` accepted | sender and recipient |
| `CREDIT_RETIRED` | `CREDIT_RETIRE` accepted | submitting actor |

When a message emits multiple notices (for example handover producing
`LOT_HANDOVER_RECORDED` and `ORDER_IN_TRANSIT`), each recipient gets a separate
signed `NoticeView` per notice type, and the notice ids are deterministic from
`msgId`, notice type and recipient.

## 8. Reject codes

A rejected `LedgerSubmitResult` has `accepted=false`, `status="REJECTED"`
(a resubmitted failed pending message returns `status="FAILED"`,
`duplicate=true`), `receipt="ERR <code>"`, and `code` set to one of the codes
below.

### Codec and decode reject codes

These come from `circuloop_codec` and are returned by `submit`/`submitBatch`
(or the SMS webhook as `ERR <code>`).

| Code | Meaning |
| --- | --- |
| `bad_actor` | Self handover/receive/credit transfer (sender equals recipient) |
| `bad_claimed` | `DISPUTE.claimedGrams` outside `0..0xffffffff` |
| `bad_contamination` | `LOT_CREATE.contaminationBps` outside `0..10000` |
| `bad_der` | Malformed ASN.1 DER input to `P256Crypto.derDecodeToRaw`/`rawToDer` |
| `bad_expiry` | `LISTING`/`ORDER` `expiresAt <= 0` |
| `bad_grade` | `LOT_CREATE.grade` outside `1..4` |
| `bad_int` | Big-endian `u64` timestamp exceeds signed 64-bit range |
| `bad_length` | Signed message or body length does not match; truncated or extra trailing bytes |
| `bad_lot` | Split child equals parent, merge parents equal, or process output equals input |
| `bad_private_key` | Private key outside P-256 scalar range or malformed |
| `bad_public_key` | Public key is not the 65-byte uncompressed `04||X||Y` point / not on curve |
| `bad_reason` | `DISPUTE.reasonCode` outside `1..255` |
| `bad_seed` | Seed shorter than 32 bytes passed to key generation |
| `bad_signature` | Raw signature failed cryptographic verification |
| `bad_signature_length` | Raw signature length is not exactly 64 bytes (for codec raw/DER helpers) |
| `bad_vesting` | `CREDIT_MINT.vestingStart < 0` |
| `bad_yield` | `LOT_PROCESS.yieldBps` outside `1..10000` |
| `der_signature` | A DER-encoded ECDSA signature was sent instead of raw 64-byte `r||s` |
| `message_too_large` | Signed message exceeds 198 bytes |
| `unknown_material` | `LOT_CREATE.materialCode` is not a defined material |
| `unknown_message_type` | Type code is not one of the 14 defined types |
| `unsupported_version` | Version byte is not `1` |
| `bad_hex` | Odd-length or non-hex string passed to hex decoding |
| `bad_<field>` | Malformed fixed-width hex/positive value, for example `bad_actor_id`, `bad_lot_id`, `bad_to_actor_id`, `bad_from_actor_id`, `bad_order_id`, `bad_child_lot_id`, `bad_output_lot_id`, `bad_parent1_lot_id`, `bad_parent2_lot_id`, `bad_input_lot_id`, `bad_listing_id`, `bad_dispute_id`, `bad_evidence_hash`, `bad_grams`, `bad_input_grams`, `bad_output_grams`, `bad_quantity_grams`, `bad_price_per_kg_paise`, `bad_max_price_per_kg_paise` |

### Server reject codes

| Code | Meaning |
| --- | --- |
| `actor_exists` | Registering a public key that derives an existing actor id already owned by a different key |
| `already_minted` | Credits were already minted for this lot |
| `arbiter_not_configured` | `DISPUTE_RESOLVE` when no arbiter actor id is configured |
| `bad_award_split` | Dispute awards negative or do not sum to ordered grams |
| `bad_payload` | Malformed or semantically invalid payload (for example self credit transfer) |
| `bad_public_key` | Registered actor key does not derive actor id / invalid public key |
| `bad_reason_code` | Dispute reason code is not `1..4` |
| `bad_signature` | Signature verification failed against the registered actor key |
| `batch_too_large` | `submitBatch` received more than 100 messages; nothing processed |
| `claimed_exceeds_order` | `DISPUTE.claimedGrams` exceeds order quantity |
| `dependency_timeout` | Pending message exhausted automatic retries without its dependency |
| `dispute_exists` | Duplicate dispute id, or order already has an open dispute |
| `dispute_not_found` | Referenced dispute does not exist |
| `dispute_not_open` | Resolving a dispute that is not `OPEN` |
| `expiry_in_past` | `LISTING`/`ORDER` expiry is not in the future |
| `insufficient_available_grams` | Split/handover/process exceeds unreserved held grams |
| `insufficient_listing_grams` | Order quantity exceeds listing's unreserved available grams |
| `insufficient_lot_grams` | Listing/order quantity exceeds lot's unreserved held grams |
| `insufficient_vested_credit` | Transfer/retire exceeds sender's vested, unspent credits |
| `internal_error` | Unexpected server error while processing/queueing the message |
| `listing_exists` | Duplicate listing id, or lot already has an active listing |
| `listing_expired` | Listing expiry reached |
| `listing_not_active` | Listing is SOLD or otherwise not ACTIVE |
| `listing_not_found` | Referenced listing does not exist |
| `lot_exists` | Duplicate lot id (create/split/merge/process output) |
| `lot_not_found` | Referenced lot does not exist |
| `lot_not_held` | Lot is consumed/empty, or merge parent has reserved/in-transit grams |
| `lot_not_processed` | Credit mint attempted on a non-PROCESSED lot |
| `lot_owner_changed` | Listing owner no longer matches the lot owner |
| `material_mismatch` | Merge lots differ in material or grade |
| `merge_grams_mismatch` | Merge output grams does not equal parent grams sum |
| `mint_exceeds_lot` | Credit mint grams exceed processed lot grams |
| `no_pending_transfer` | Order receive has no in-transit matching transfer / insufficient in-transit grams |
| `not_arbiter` | `DISPUTE_RESOLVE` sender is not the configured arbiter |
| `not_lot_owner` | Sender is not the current lot holder for a lot action/listing/mint |
| `not_order_buyer` | Order receive sender is not the order buyer |
| `not_order_party` | Cancel/dispute sender is neither buyer nor seller |
| `order_already_settled` | Receive against an already SETTLED order |
| `order_disputed` | Receive against an order with an open dispute |
| `order_exists` | Duplicate order id |
| `order_expired` | Defined server reject code for order expiry; not currently emitted by a handler (expired orders surface as `order_wrong_state`/status changes) |
| `order_id_required` | Defined server reject code for operations requiring an order id; not currently emitted by a handler |
| `order_in_transit` | Defined server reject code for order state expecting IN_TRANSIT; not currently emitted by a handler |
| `order_not_cancellable` | Cancel attempted on a non-RESERVED order |
| `order_not_disputable` | Dispute/open resolve attempted on an order not eligible (only RESERVED/IN_TRANSIT can open; resolve requires DISPUTED) |
| `order_not_found` | Referenced order does not exist |
| `order_not_in_transit` | Order receive attempted before seller handover (order still RESERVED) |
| `order_not_resolved` | Defined server reject code for operations expecting a RESOLVED order; not currently emitted by a handler |
| `order_wrong_state` | Order receive attempted when order is not RESERVED, IN_TRANSIT, SETTLED or DISPUTED (for example CANCELLED/EXPIRED/RESOLVED) |
| `pending` | Message is queued waiting on a missing dependency (result status `PENDING`, not a terminal rejection) |
| `price_above_max` | Listing price exceeds buyer's `maxPricePerKgPaise` |
| `rate_limited` | API rate limit exceeded; back off and retry |
| `received_exceeds_handover` | Receive grams exceed the handed-over quantity |
| `self_order` | Seller attempted to order their own listing/lot |
| `transfer_order_mismatch` | Order receive lot/sender/recipient does not match the order transfer |
| `unknown_actor` | Submitting actor, or a handover/credit-transfer recipient, is not registered |
| `yield_mismatch` | Process output grams do not equal floor(inputGrams * yieldBps / 10000), or zero output |

Result codes `ok` and `duplicate` indicate success (newly accepted and
already-accepted idempotent replay respectively); `pending` indicates queued
work awaiting a dependency.

## 9. Android implementation checklist

- [ ] Use `http://10.0.2.2:8080/` for emulator debug; inject production HTTPS
      URL via build configuration; never hardcode production HTTP.
- [ ] Generate P-256 key in Android Keystore; extract 65-byte uncompressed
      public key (`04||X||Y`); register via `actor.registerActor`/`register`.
- [ ] Convert every `SHA256withECDSA` DER signature with
      `P256Crypto.derDecodeToRaw`; assert 64 bytes; append to body; enforce
      <= 198-byte signed message; never send DER (`der_signature`).
- [ ] `msgId = first 12 bytes SHA-256(body)` as 24 lowercase hex; keep it
      stable across retries; persist raw signed bytes in the outbox first.
- [ ] Use integer grams (`u32`) and integer paise (`u32`) only; no floating
      point or decimal strings on the wire.
- [ ] Submit in dependency order through `submitBatch` with <= 100 messages;
      handle per-message `ok`/`duplicate`/`pending`/`ERR` results and top-level
      `batch_too_large`/`rate_limited`; retry transport failures with identical
      bytes.
- [ ] Keep `PENDING` entries queued; poll `getReceipt(msgId)` and rely on
      server retries + inline dependency retry; only mark `FAILED` on a terminal
      rejection or `dependency_timeout`.
- [ ] Reconcile from persisted `lastSeq` with `syncSince` until `hasMore` is
      false; verify checkpoints (`latestCheckpoint`) and signatures; resync from
      0 on chain mismatch.
- [ ] Subscribe to `watchNotices(actorId)` and `dispute.watch()`; dedupe notices
      by `noticeId`, verify signed payloads, and refresh via `syncSince` on
      reconnect.
- [ ] Handle every codec/server reject code and notice type above in logging,
      user messaging and local state transitions.
