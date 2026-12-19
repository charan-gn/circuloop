# CircuLoop — Part A design: signed lot ledger

Status: **Part A implemented** (Serverpod 4.2 + Dart codec + PostgreSQL).

> **Provenance note.** This file was reconstructed while implementing Part A
> because no `docs/circuloop-design.md` existed in the repository. The sections
> below are the normative specification the implementation and tests follow.
> Anything the original brief did not pin down is listed explicitly under
> [Reconstructed assumptions](#14-reconstructed-assumptions) at the end.

Scope of Part A: the pure-Dart wire codec and cryptography, the append-only
sequenced ledger, the lot state machine and transformations, pending-message
retry, checkpoints, signed receipts/notices, and the Serverpod endpoints that
expose them.

Out of scope for Part A (Part B): credits/payments, reputation, and web app
pages.

---

## 1. Units, identifiers and encodings

| Concept | Encoding |
|---|---|
| Actor id | 8 bytes = `SHA-256(compressed P-256 public key)[0..8]` |
| Message id (`msgId`) | 12 bytes = `SHA-256(bytes before signature)[0..12]` |
| Lot id | 12 bytes. `LOT_CREATE`: lot id = the message id. Transform outputs: deterministic child id (section 8.4) |
| Serialized ids in API/DB | lowercase hex (16 / 24 hex characters) |
| Weight / quantity | unsigned 32-bit integer **grams** (`weightG`, `qtyG`) |
| Money / price | integer **paise** (never floats) |
| Contamination / yield / tolerance | basis points, integer; `10000 bps = 100%` |
| Timestamps inside frames | unsigned 32-bit Unix seconds (`ts`, `validUntil`, `issuedAt`) |
| Signature | ECDSA P-256 / SHA-256, **raw 64 bytes** `r (32) || s (32)`, big-endian |
| Public key | 33-byte compressed P-256 point (`0x02`/`0x03 || X`) |
| Private key | 32-byte big-endian scalar |

Integer byte order in frames and hashes is **big-endian**. Floats never appear
on the wire or in ledger tables.

---

## 2. Wire frame and codec

Implemented in `circuloop_codec` (pure Dart, dependencies: `crypto`,
`pointycastle`). Public exports: `encode`, `decode`, `encodeFrame`,
`encodeUnsigned`, `msgId`, `verify`, `signMessage`, `sha256`, `hexEncode`,
`hexDecode`, `signRawP256`, `verifyRawP256`, `derDecodeToRaw`, `rawToDer`,
`isValidPublicKey`, `publicKeyFromPrivateKey`, `actorIdFromPublicKey`, body
builders/decoders (`decodeBody`), and all constants.

### 2.1 Frame layout

```
offset  size  field
0       1     version = 0x01
1       1     type (section 3)
2       1     flags
3       4     ts (u32be)
7       8     fromId (actor id)
15      8     toId (only present when flags bit 0 is set)
+0      1     bodyLen (0..110)
+1      N     body (bodyLen bytes)
+1+N    64    signature (optional on the wire; required by the server for
              client-signed messages). Raw r || s.
```

Minimum unsigned frame length is 16 bytes. Maximum complete signed frame is
`kMaxMessageBytes = 198` bytes (so max unsigned prefix is 134 and
`kMaxBodyBytes = 110`).

### 2.2 Flags

| Bit | Mask | Meaning |
|---|---|---|
| 0 | `0x01` `kFlagHasTo` | `toId` is present. Derived from `toId` on encode; `toId` was present on decode. |
| 1 | `0x02` `kFlagLedgerSigned` | Frame is signed by the ledger key (receipts, notices, checkpoints, legacy ledger types). |
| 2–7 | `0xFC` `kFlagReserved` | Must be zero. |

### 2.3 `msgId`

`msgId = SHA-256(unsigned frame bytes)[0..12]`, where "unsigned frame bytes"
is every byte before the signature. The helper `msgId(bytes)` decodes the
frame and returns the id over its unsigned prefix; when `bytes` cannot be
decoded it falls back to `SHA-256(bytes)[0..12]` (used for receipts of
structurally invalid submissions).

### 2.4 Encoding/decoding rules

`encode` rejects with `CodecException`:

- version != 1, unknown type code, reserved flags non-zero;
- `fromId.length != 8`; `toId` given with length != 8; `kFlagHasTo` set
  without `toId`;
- `body.length > 110`, `ts` outside u32, `bodyLen`/values outside their
  integer widths;
- a signature that is not exactly 64 bytes, or is all zero;
- unsigned prefix + 64 > 198.

`decode` rejects with `CodecException`:

- frame longer than 198 bytes, or shorter than 16 bytes;
- version != 1, unknown type code, reserved flags set;
- truncated header/body/declared lengths;
- `bodyLen > 110`;
- total length that matches neither `unsignedLen` (unsigned frame, decoded
  with `signature == null`) nor `unsignedLen + 64` (signed frame). **This is
  what rejects DER signatures** appended to a frame, trailing bytes, and
  truncated signatures;
- an all-zero 64-byte signature.

An unsigned decodable frame is accepted by `decode`, but the server requires
a signature for client messages and rejects unsigned frames as `bad_format`.

`decodeBody(type, body)` validates each type-specific body layout, counts and
trailing bytes (section 3), throwing `CodecException` on structural errors.
The server maps decode failures to reject reason `bad_format` (1).

### 2.5 Signature verification

- `signRawP256(privateKey32, message)` produces 64-byte raw `r || s` using
  deterministic RFC 6979-style ECDSA P-256/SHA-256.
- `verifyRawP256(pubkeyCompressed, message, sig64)` checks `0 < r, s < n` and
  verifies.
- `verify(pubkeyCompressed, frameBytes)` is `true` only when the frame
  decodes with a 64-byte non-zero signature, `actorIdFromPublicKey(pubkey)`
  equals the frame's `fromId`, and the raw signature verifies over the
  unsigned frame prefix.
- `signMessage` signs an unsigned message whose `fromId` matches the key.
- `derDecodeToRaw(der)` and `rawToDer(raw)` exist for interop/testing only.
  **DER signatures are never accepted in a frame.** A DER blob appended in
  place of the 64-byte suffix fails the length check (`bad_format`).

---

## 3. Message types and body layouts

All multi-byte fields are big-endian. Type codes not listed are unknown and
fail `decode`.

### 3.1 Existing v3 client message types (accepted, no Part A lot effects)

| Code | Name | Body |
|---|---|---|
| `0x01` | `ANNOUNCE` | `pubkey33 \| caps u8 \| nickLen u8 (1..20) \| nick UTF-8` |
| `0x10` | `LISTING` | `crop u8 \| qtyKg u32 \| askPaise u32 \| region u8 \| validUntil u32 \| grade u8 \| batchId 12` |
| `0x11` | `ORDER` | `listingId 12 \| qtyKg u32 \| bidPaise u32 \| validUntil u32` |
| `0x12` | `ORDER_ACCEPT` | `orderId 12` |
| `0x13` | `ORDER_CANCEL` | `orderId 12` |
| `0x14` | `DELIVERED` | `orderId 12` |
| `0x15` | `BARTER_OFFER` | `giveCrop u8 \| giveKg u32 \| wantCrop u8 \| wantKg u32 \| region u8 \| validUntil u32` |
| `0x16` | `BARTER_ACCEPT` | `offerId 12` |
| `0x20` | `TAMPER_ALERT` | `batchId 12 \| kind u8 \| latMicro i32 \| lonMicro i32 \| detectedTs u32` |
| `0x21` | `BATCH_REGISTER` | `crop u8 \| weightKg u32 \| harvestTs u32 \| region u8 \| grade u8` |
| `0x23` | `BIND` | `batchId 12 \| boxId 8` |

The server accepts decodable, signed frames of these types generically as
sequenced **accepted** entries with no lot/notice side effects.

### 3.2 Existing v3 ledger-signed types

| Code | Name | Body |
|---|---|---|
| `0x40` | `PRICE_TABLE` | `region u8 \| version u32 \| asOf u32 \| part u8 \| parts u8 (1<=part<=parts<=255) \| n u8 (1..19) \| n × (crop u8 \| pricePaise u24 \| trades u8)` |
| `0x41` | `PRICE_BEACON` | `region u8 \| version u32 \| hash8 8` |
| `0x42` | `RECEIPT` | `msgId 12 \| status u8 \| reason u8 \| seq u32 \| head8 8` |
| `0x43` | `NOTICE` | `kind u8 \| refId 12 \| seq u32 \| qtyG u32 \| detail u32` |

These types carry `kFlagLedgerSigned`. A client submission of any
ledger-signed type, or of a client type carrying `kFlagLedgerSigned`, is
rejected as `not_authorized` (4).

### 3.3 Part A types

| Code | Name | Body |
|---|---|---|
| `0x44` | `CHECKPOINT` (ledger-signed) | `seq u32 \| fromSeq u32 \| merkleRoot 32 \| headHash 32 \| issuedAt u32` |
| `0x50` | `LOT_CREATE` | `material u8 \| condition u8 \| grade u8 \| contaminationBps u16 \| weightG u32` |
| `0x51` | `LOT_HANDOVER` | `lotId 12` (+ frame `toId` = receiver) |
| `0x52` | `LOT_RECEIVE` | `lotId 12` |
| `0x53` | `LOT_SPLIT` | `parentLotId 12 \| count u8 (2..16) \| weightG u32 × count` |
| `0x54` | `LOT_MERGE` | `outputWeightG u32 \| count u8 (2..8) \| inputLotId 12 × count` |
| `0x55` | `LOT_PROCESS` | `process u8 \| inputLotId 12 \| count u8 (1..8) \| count × (material u8 \| grade u8 \| contaminationBps u16 \| weightG u32)` |

All Part A types are client-signed (`kFlagLedgerSigned` must be clear).
`LOT_CREATE` lot id = `msgId`. Body decoders enforce the count ranges above
and reject trailing bytes; semantic value checks happen in the ledger rules
(section 8).

---

## 4. Enumerations and constants

### 4.1 Materials (`u8`, 0..7)

`0 pet_plastic`, `1 cardboard`, `2 metal_scrap`, `3 ewaste`,
`4 used_cooking_oil`, `5 textiles`, `6 furniture`, `7 agri_residue`.

### 4.2 Conditions (`u8`, 0..2)

`0 reusable`, `1 repairable`, `2 recycle_only`. Higher id = lower quality;
merges inherit the worst (maximum) condition.

### 4.3 Grades (`u8`, 1..4 = A..D) and contamination

| Grade | Name | Contamination band (bps) |
|---|---|---|
| 1 | A | 0..500 |
| 2 | B | 501..1500 |
| 3 | C | 1501..3000 |
| 4 | D | 3001..10000 |

- `gradeForContaminationBps(bps)` maps a value in 0..10000 to 1..4.
- `gradeMatchesContamination(grade, bps)` is true iff `grade` is 1..4, `bps`
  is 0..10000, and `gradeForContaminationBps(bps) == grade`.
- A grade that disagrees with the contamination value is `grade_mismatch`
  (17); a grade outside 1..4 is `invalid_grade` (15); contamination outside
  0..10000 is `invalid_contamination` (16).

### 4.4 Processes (`u8`, 1..7) and yield

| Id | Process | Yield bps |
|---|---|---|
| 1 | `sort` | 9500 |
| 2 | `wash` | 9000 |
| 3 | `shred` | 9800 |
| 4 | `compost` | 4000 |
| 5 | `repair` | 8000 |
| 6 | `remanufacture` | 8000 |
| 7 | `recycle` | 8500 |

Yield limit: `sum(output weights) <= floor(input.weightG * yieldBps / 10000)`.
Exceeding it is `yield_exceeded` (22).

### 4.5 Roles (`ActorEndpoint.register`)

`generator`, `collector`, `processor`, `recycler`, `repairer`,
`remanufacturer`, `municipal`.

### 4.6 Receipt statuses

`0 accepted`, `1 duplicate`, `2 rejected`, `3 pending`.

(`duplicate` is reserved; idempotent resubmission returns the stored receipt
unchanged, as accepted/rejected/pending.)

### 4.7 Reject reasons

| Code | Name | Code | Name |
|---|---|---|---|
| 0 | `none` | 16 | `invalid_contamination` |
| 1 | `bad_format` | 17 | `grade_mismatch` |
| 2 | `bad_signature` | 18 | `invalid_process` |
| 3 | `unknown_actor` | 19 | `invalid_split` (reserved) |
| 4 | `not_authorized` | 20 | `mass_balance_violation` |
| 5 | `expired` | 21 | `merge_variance_exceeded` |
| 6 | `dependency_missing` | 22 | `yield_exceeded` |
| 7 | `insufficient_qty` | 23 | `incompatible_material` |
| 8 | `price_out_of_bounds` | 24 | `lot_not_held` |
| 9 | `self_trade` | 25 | `not_owner` |
| 10 | `rate_limited` | 26 | `wrong_receiver` |
| 11 | `already_final` | 27 | `already_consumed` |
| 12 | `actor_suspended` | 28 | `invalid_weight` |
| 13 | `invalid_material` | 29 | `invalid_addressing` |
| 14 | `invalid_condition` | 30 | `invalid_merge` |
| 15 | `invalid_grade` | 31 | `duplicate_lot` |

Codes 7–11 are the v3 reject codes. `invalid_split` (19) is reserved: a bad
split/merge/process count is a codec error and surfaces as `bad_format`.

### 4.8 Notice kinds

1 `ORDER_RECEIVED`, 2 `ORDER_ACCEPTED`, 3 `ORDER_CANCELLED`, 4 `DELIVERED`,
5 `TAMPER` (v3 kinds; not emitted by Part A lot rules), 16 `LOT_CREATED`,
17 `LOT_HANDOVER`, 18 `LOT_RECEIVED`, 19 `LOT_SPLIT`, 20 `LOT_MERGED`,
21 `LOT_PROCESSED`, 22 `REJECTED`, 23 `PENDING`.

### 4.9 Protocol/ledger constants

- `kMaxMessageBytes = 198`, `kMaxBodyBytes = 110`, `kSignatureBytes = 64`
- `kActorIdBytes = 8`, `kMsgIdBytes = 12`, `kLotIdBytes = 12`
- `kMaxSubmitBatchSize = 64`
- `kMaxPendingRetries = 5`
- `kCheckpointIntervalEntries = 20`
- `kMergeToleranceBps = 50`;
  `mergeToleranceG(sum) = max(1, floor(sum * 50 / 10000))`
- Rate limits (sliding 60-second window, per API process):
  - per client IP: 300 submissions/minute (`RateLimiter.ipLimitPerMinute`)
  - per registered actor: 60 submissions/minute
    (`RateLimiter.actorLimitPerMinute`)

---

## 5. Database model

Tables are created by migration
`circuloop_server/migrations/20261219095607766/definition.sql` and mirrored
by Serverpod models in `circuloop_server/lib/src/models/*.spy.yaml`.

| Table | Purpose | Columns (besides `id` PK) |
|---|---|---|
| `actor` | Registered keys | `actorId` (unique hex), `pubkey` (33-byte hex), `role`, `status` (`active` / `suspended`), `registeredAt` |
| `ledger_head` | Single row (`id = 1`) holding the chain head | `seq` (u32), `hash` (32-byte hex), `updatedAt` |
| `ledger_entry` | Sequenced messages | `seq` (unique), `msgId` (unique), `type`, `actorId`, `bytes` (hex of exact submitted frame), `receivedAt`, `status` (`accepted`/`rejected`/`pending`), `statusCode`, `reasonCode`, `ledgerHash` (hex) |
| `pending_message` | Messages blocked on a missing lot | `msgId` (unique), `missingDependency` (lot id hex), `retryCount`, `createdAt`, `updatedAt` |
| `lot` | Current lot state | `lotId` (unique), `material`, `condition`, `grade`, `contaminationBps`, `weightG`, `ownerId`, `status` (`held`/`in_transit`/`consumed`), `pendingReceiverId`, `pendingSenderId`, `originMsgId`, `createdAt`, `updatedAt` |
| `lot_event` | Append-only lot history | `lotId` (event's lot), `eventType`, `actorId`, `seq`, `msgId`, `parentLotIds` (JSON list or null), `childLotIds` (JSON list or null), `weightG`, `createdAt` |
| `receipt` | Latest stored signed receipt per `msgId` | `msgId` (unique), `status`, `reason`, `seq`, `head8`, `type`, `actorId`, `signedBytes` (hex of full signed RECEIPT frame; updated when a pending message resolves), `updatedAt` |
| `notice` | Signed notice addressed to an actor | `kind`, `refId`, `seq`, `qtyG`, `detail`, `toActorId`, `fromActorId`, `signedBytes`, `createdAt` |
| `checkpoint` | Signed checkpoint | `seq` (unique, to-seq), `fromSeq`, `merkleRoot`, `headHash`, `signedBytes`, `createdAt` |
| `outbox` | Undelivered notices for stream delivery | `noticeId`, `actorId`, `kind`, `payload` (signed NOTICE frame hex), `delivered`, `createdAt` |

List columns (`parentLotIds`, `childLotIds`) are stored as JSON text.

---

## 6. Ledger chain, checkpoints and signatures

### 6.1 Hash chain

```
genesisHash   = SHA-256("circuloop.genesis.v1")
entryHash(i)  = SHA-256("circuloop.entry.v1" || prevHash(32) || msgId(12)
                        || type_u8 || seq_u32be)
```

- `prevHash` for seq 1 is `genesisHash`; otherwise `entryHash(seq-1)`.
- `ledger_head.hash` is the hash of the most recent entry; seq 0 means no
  head row/hash yet and `prevHash = genesisHash`.
- **Application status is not hashed.** A pending entry later resolved to
  accepted/rejected keeps its `seq`, `msgId`, `type` and `ledgerHash`.
- A resolved receipt is re-signed with the same `seq` and `head8`; only
  `status`/`reason` change (both inside the signed RECEIPT body) and the
  stored receipt row is overwritten.

### 6.2 Ledger signing key

The ledger's P-256 private key is read from `config/passwords.yaml` as
`ledgerSigningKey` (32-byte hex, in the active run-mode section or `shared`).
`LedgerKeys.fromSession` derives the compressed public key and the ledger
actor id (`SHA-256(pubkey)[0..8]`).

All ledger-signed frames (`RECEIPT`, `NOTICE`, `CHECKPOINT`, and the legacy
types) are signed with deterministic raw ECDSA P-256/SHA-256, carry
`kFlagLedgerSigned`, and have `fromId = ledger actor id`.

### 6.3 Checkpoints and Merkle root

Checkpoints commit to a contiguous range of entry hashes `fromSeq..seq`
(including rejected and pending entries):

```
leaf(h)     = SHA-256("circuloop.leaf.v1" || h(32))
node(l, r)  = SHA-256("circuloop.node.v1" || l(32) || r(32))
```

At each tree level, if the number of nodes is odd the last node is
duplicated before pairing; the root is the final single node. A
single-entry range has root `leaf(h)`. `headHash` is `entryHash(seq)`.

Checkpoints are created:

- automatically at the end of the transaction that produces an entry with
  `seq % 20 == 0`, covering `(last relevant checkpoint).seq + 1 .. seq`;
- on demand by `LedgerEndpoint.latestCheckpoint`, which locks the head, and:
  - throws `LedgerException(code: 'no_entries')` when `head.seq == 0`;
  - returns the newest stored checkpoint if `latest.seq == head.seq`;
  - otherwise creates and returns a checkpoint covering
    `latest.seq + 1 .. head.seq` (or `1 .. head.seq` if none exists).

The signed CHECKPOINT body is
`seq | fromSeq | merkleRoot | headHash | issuedAt` where `issuedAt` is Unix
seconds at creation.

---

## 7. Sequencer and submission pipeline

### 7.1 Submission pipeline (`LedgerEndpoint.submit`)

For each submitted `ByteData`:

1. **IP rate limit** (`ip:<remoteInfo or 'local'>`, 300/minute). Over limit →
   signed receipt `rejected` / `rate_limited`, `seq = 0`, no entry.
2. **Size check**: length > 198 → receipt `bad_format`, `msgId =
   SHA-256(bytes)[0..12]`, `seq = 0`.
3. **Decode frame** (`decode`). Failure → `bad_format`, `msgId =
   SHA-256(bytes)[0..12]`, `seq = 0`.
4. **Ledger-signed policy**: if the type is a ledger-signed type or the
   frame carries `kFlagLedgerSigned` → `not_authorized`, `seq = 0`.
5. **Signature presence**: unsigned frame → `bad_format`, `seq = 0`.
6. **Decode body** (`decodeBody`): failure → `bad_format`, `seq = 0`.
7. **Actor lookup** by `fromId`: missing → `unknown_actor`, `seq = 0`.
8. **Actor status**: not `active` → `actor_suspended`, `seq = 0`.
9. **Signature verification** with registered pubkey + `fromId` match:
   failure → `bad_signature`, `seq = 0`.
10. **Actor rate limit** (60/minute): over limit → `rate_limited`, `seq = 0`.
11. **Sequencer transaction** (below).

Steps 1–10 are **unsequenced rejects**. They return a signed RECEIPT frame
with `status = 2 (rejected)`, `seq = 0`, `head8 = first 8 bytes of the current
head hash or genesisHash`, and `msgId`/`actorId`/`type` taken from the
decoded frame (or `msgId = SHA-256(bytes)[0..12]`, zero actor id if
undecodable). They are **not persisted**: no `receipt`, `ledger_entry`,
`notice`, or head change. Failed attempts do not count toward the rate
limiter (the rate limiter only records accepted attempts).

### 7.2 Sequencer transaction

Everything from locking the head through writing effects, receipts, notices,
outbox rows, pending rows and an automatic checkpoint happens in **one**
PostgreSQL transaction:

1. Lock/create the single `ledger_head` row (`INSERT ... ON CONFLICT ("id")
   DO NOTHING` then `SELECT ... FOR UPDATE`). This serializes sequencing;
   `seq` is **never kept in memory** — it is always read/incremented inside
   the transaction under this row lock.
2. **Idempotency first**: if a receipt row already exists for `msgId`, return
   its stored `signedBytes`/values immediately (no new entry, no effects). In
   particular a pending or resolved `msgId` resubmitted afterward returns the
   latest stored receipt.
3. `seq = head.seq + 1`.
4. Insert `ledger_entry` (`msgId`, `type`, `actorId`, `bytes` = exact frame
   hex, `seq`, initial status).
5. Evaluate the message against lot rules (section 8), obtaining a verdict:
   - **Accepted**: insert/update lots and `lot_event` rows, create notices,
     entry status `accepted` (statusCode 0, reasonCode 0).
   - **Rejected (sequenced)**: no lot/event effects; entry status `rejected`
     (statusCode 2, reasonCode = reject reason); create a signed `REJECTED`
     notice addressed to the sender with `refId = msgId`, `seq = seq`,
     `qtyG = 0`, `detail = reason`.
   - **Pending**: entry status `pending` (statusCode 3, reasonCode
     `dependency_missing` = 6); insert `pending_message(msgId,
     missingDependency = missing lot id hex, retryCount = 0)`; create a signed
     `PENDING` notice to the sender with `refId = msgId`, `seq = seq`,
     `qtyG = 0`, `detail = 6`.
6. Compute `entryHash` (`prevHash = head.hash`, `msgId`, `type`, `seq`),
   store it on `ledger_entry.ledgerHash`, update `ledger_head` to
   `(seq, entryHash)`.
7. Write the signed RECEIPT frame (status/reason/seq/head8 = first 8 bytes of
   `entryHash`, `fromId` = ledger actor id, `toId` = submitting actor,
   ledger-signed) and upsert the `receipt` row.
8. If `seq % 20 == 0`, create an automatic signed checkpoint covering the
   entries since the previous checkpoint (section 6.3).
9. If the verdict was Accepted or Rejected and lot ids were touched, run the
   inline pending retry (section 9.1).
10. Commit. The returned `Receipt` model corresponds to the stored signed
    RECEIPT frame.

Sequenced rejects (e.g. validation failures after signing) *do* consume a
`seq` because they are recorded in the hash-chained ledger with a signed
receipt and a REJECTED notice.

### 7.3 `submitBatch`

- Hard cap `kMaxSubmitBatchSize = 64`; more than 64 messages throws
  `LedgerException(code: 'batch_too_large')` **before** processing any
  message.
- Otherwise processes messages sequentially via the same pipeline and
  returns receipts in order. Empty list returns `[]`.

---

## 8. Lot rules and state machine

Unknown lot dependencies make the message **pending** (receipt status
`pending`, reason `dependency_missing`, a sequenced ledger entry at the next
`seq`, and a PENDING notice) instead of rejected. A missing actor (sender or
recipient) is a sequenced reject (`unknown_actor`) or pending never applies
to actors. Address checks run before dependency lookups.

Below, "sender" means the frame's `fromId` (the acting actor). `consumed`
lots are never reused.

### 8.1 Addressing (all lot types)

- `LOT_HANDOVER` requires `toId` (flag `kFlagHasTo`) and `toId != fromId`;
  otherwise `invalid_addressing` (29).
- Every other lot type rejects a frame that has `toId` set as
  `invalid_addressing` (29).

### 8.2 `LOT_CREATE`

Evaluation order:

1. `material` in 0..7 else `invalid_material` (13).
2. `condition` in 0..2 else `invalid_condition` (14).
3. `weightG > 0` else `invalid_weight` (28).
4. `contaminationBps` in 0..10000 else `invalid_contamination` (16).
5. `grade` in 1..4 else `invalid_grade` (15).
6. `gradeMatchesContamination(grade, contaminationBps)` else `grade_mismatch`
   (17).
7. Lot id (= `msgId`) already exists in `lot` → `duplicate_lot` (31).

Accept: insert `lot` with `status = 'held'`, `ownerId = fromId`,
`originMsgId = msgId`, weight/material/condition/grade/contamination from the
body. Effects:

- event `created` on the lot (`actorId = fromId`, `weightG = weightG`).
- notice `LOT_CREATED` to sender, `refId = lotId`, `qtyG = weightG`, `detail = 0`.

### 8.3 `LOT_HANDOVER`

1. Load `lotId`; missing → pending on `lotId`.
2. `status == consumed` → `already_consumed` (27).
3. `ownerId != fromId` → `not_owner` (25).
4. `status != held` → `lot_not_held` (24).
5. `toId` actor not registered → `unknown_actor` (3).
6. Receiver not `active` → `actor_suspended` (12).

Accept: lot `status = 'in_transit'`, keep `ownerId = sender`,
`pendingReceiverId = toId`, `pendingSenderId = sender`. Effects:

- event `handover` on the lot.
- notice `LOT_HANDOVER` to the receiver (`toId`), `refId = lotId`,
  `qtyG = lot.weightG`, `detail = 0`.

### 8.4 `LOT_RECEIVE`

1. Load `lotId`; missing → pending on `lotId`.
2. `status == consumed` → `already_consumed` (27).
3. If `status == in_transit`:
   - `pendingReceiverId != fromId` → `wrong_receiver` (26).
   - Accept: `status = 'held'`, `ownerId = fromId`, clear
     `pendingReceiverId` and `pendingSenderId`.
   - event `received`; notice `LOT_RECEIVED` to the sender
     (`pendingSenderId`, falling back to the previous `ownerId`), `refId =
     lotId`, `qtyG = lot.weightG`, `detail = 0`.
4. If `status == held`:
   - `ownerId == fromId` → `lot_not_held` (24) (cannot receive from
     yourself).
   - otherwise → pending on `lotId` (a handover has not arrived).

### 8.5 Deterministic child lot ids (`LOT_SPLIT`, `LOT_MERGE`, `LOT_PROCESS`)

```
childLotId(domain, msgId, index) =
    SHA-256(ascii("circuloop.lot.<domain>.v1") || msgId(12) || index_u8)[0..12]
```

`domain` is `split`, `merge` or `process`; `index` is the 0-based output
index (`merge` always uses index 0). Child ids are therefore fixed once the
signed message id is known.

### 8.6 `LOT_SPLIT`

Body: parent + 2..16 child weights.

1. Load parent; missing → pending on parent.
2. Parent `consumed` → `already_consumed` (27).
3. Parent `ownerId != fromId` → `not_owner` (25).
4. Parent `status != held` → `lot_not_held` (24).
5. Any child weight `<= 0` → `invalid_weight` (28).
6. `sum(childWeights) > parent.weightG` → `mass_balance_violation` (20).
   (Sum less than parent mass is allowed.)
7. Any derived child id already exists in `lot` → `duplicate_lot` (31).

Accept: parent becomes `consumed` (its `weightG` stays unchanged). Create
children `i` with `lotId = childLotId('split', msgId, i)`, inheriting
`material`, `condition`, `grade`, `contaminationBps` from the parent,
`ownerId = fromId`, `status = 'held'`, `originMsgId = msgId`,
`weightG = childWeights[i]`. Effects:

- event `split` on the parent (`weightG = parent.weightG`,
  `childLotIds = [child ids]`).
- event `split_child` on each child (`parentLotIds = [parentId]`,
  `weightG = child weight`).
- notice `LOT_SPLIT` to sender, `refId = parentId`,
  `qtyG = parent.weightG`, `detail = child count`.

### 8.7 `LOT_MERGE`

Body: output weight + 2..8 input lot ids.

1. Duplicate input lot ids in the body → `invalid_merge` (30).
2. Load inputs in body order; first missing input → pending on that input id.
3. Inputs do not all share the same `material` → `incompatible_material` (23).
4. For each input: `consumed` → `already_consumed` (27); `ownerId != fromId`
   → `not_owner` (25); `status != held` → `lot_not_held` (24).
5. `outputWeightG <= 0` → `invalid_weight` (28).
6. `|outputWeightG - sum(input.weightG)| > mergeToleranceG(sum)` →
   `merge_variance_exceeded` (21), where
   `tolerance = max(1, floor(sum * 50 / 10000))`.
7. Derived output id `childLotId('merge', msgId, 0)` already exists →
   `duplicate_lot` (31).

Accept: all inputs become `consumed`. Create output:

- `material` = common input material;
- `condition` = worst (max) input condition;
- `contaminationBps = floor(Σ(input.contaminationBps × input.weightG) /
  Σ(input.weightG))`;
- `grade = gradeForContaminationBps(contaminationBps)`;
- `weightG = outputWeightG`, `ownerId = fromId`, `status = 'held'`,
  `originMsgId = msgId`.

Effects:

- event `merged` on each input (`weightG = input.weightG`,
  `childLotIds = [outputId]`).
- event `merge_child` on the output (`parentLotIds = input ids in body order`,
  `weightG = outputWeightG`).
- notice `LOT_MERGED` to sender, `refId = outputId`,
  `qtyG = outputWeightG`, `detail = input count`.

### 8.8 `LOT_PROCESS`

Body: process id, input lot id, 1..8 output specs `(material, grade,
contaminationBps, weightG)`.

Evaluation order implemented in the rules:

1. `process` in 1..7 else `invalid_process` (18).
2. For each output: `material` in 0..7 (`invalid_material` 13), `grade` in
   1..4 (`invalid_grade` 15), `contaminationBps` in 0..10000
   (`invalid_contamination` 16), `gradeMatchesContamination`
   (`grade_mismatch` 17), `weightG > 0` (`invalid_weight` 28).
3. Load input; missing → pending on input.
4. Input `consumed` → `already_consumed` (27).
5. Input `ownerId != fromId` → `not_owner` (25).
6. Input `status != held` → `lot_not_held` (24).
7. `sum(output weights) > floor(input.weightG * yieldBps(process) / 10000)` →
   `yield_exceeded` (22).
8. Any derived output id `childLotId('process', msgId, i)` already exists →
   `duplicate_lot` (31).

Accept: input becomes `consumed`. For each output `i` create a lot with
`lotId = childLotId('process', msgId, i)`, `material`, `grade`,
`contaminationBps`, `weightG` from the output spec, **`condition` inherited
from the input lot**, `ownerId = fromId`, `status = 'held'`, `originMsgId =
msgId`. Effects:

- event `processed` on the input (`weightG = input.weightG`,
  `childLotIds = [output ids]`).
- event `process_child` on each output (`parentLotIds = [inputId]`,
  `weightG = output weight`).
- notice `LOT_PROCESSED` to sender, `refId = inputId`,
  `qtyG = input.weightG`, `detail = process id`.

### 8.9 Existing v3 client types

Any decodable, properly signed v3 client type (section 3.1) is accepted as a
sequenced entry with no lot effects, events or notices (entry status
`accepted`, reason `none`, normal signed receipt).

---

## 9. Pending messages and retries

### 9.1 Inline retry (same transaction)

After an accepted or rejected entry is applied, the engine retries pending
messages that depended on touched lot ids:

- The work queue is FIFO over dependency lot ids; newly created/touched lots
  are added to it (guarded against runaway loops, cap 10,000 iterations).
- For each dependency, select `pending_message` rows with
  `missingDependency = dep ORDER BY id`.
- Re-evaluate the **stored signed frame bytes** under the head lock (so the
  retried message applies at the current state):
  - **Accepted**: overwrite `ledger_entry` with status `accepted`, statusCode
    0, reasonCode 0 (same `seq`, same `ledgerHash`); apply lot effects/events
    and notices using the entry's original `seq`; delete the pending row;
    overwrite the stored receipt (same `seq` and `head8`, new status/reason,
    re-signed RECEIPT bytes); add the touched lots to the retry queue.
  - **Rejected** (semantic reject only): same bookkeeping, status `rejected`,
    reason, and emit a `REJECTED` notice to the original sender with `refId =
    msgId`, `seq = original seq`, `qtyG = 0`, `detail = reason`.
  - **Still pending** (same or a new missing dependency):
    `retryCount += 1` (and update `missingDependency` if it changed);
    if `newCount >= kMaxPendingRetries` (5), finalize as **rejected** with
    reason `dependency_missing` (6): entry status `rejected`, reasonCode 6,
    receipt re-signed as rejected/dependency_missing with the original `seq`
    and `head8`, delete the pending row, emit `REJECTED` notice (`detail =
    6`) to the sender, and notify waiters on the dependency queue.

Because the entry hash excludes status, resolving a pending entry never
changes `ledgerHash`, `headHash`, or any later entry hash.

### 9.2 Periodic retry (`RetryPendingFutureCall`)

Two generated FutureCall targets (see
`circuloop_server/lib/src/ledger/future_calls.dart`):

- `retryPending.retryOne(msgIdHex)`: locks the head and forces one immediate
  retry evaluation of that pending message.
- `retryPending.sweep()`: selects pending rows whose backoff has elapsed
  (`sweepPending` SQL: `updatedAt + backoff(retryCount)` compared to current
  database time) and retries each in its own transaction under the head lock.
  Backoff per 0-based `retryCount` is 2, 4, 8, 16, 32 seconds (clamped to 32 s
  for higher counts). Returns the number of retried rows.

Backoff mapping (`pendingRetryBackoff(retryCount)`): retryCount 0 → 2 s, 1 → 4
s, 2 → 8 s, 3 → 16 s, 4 → 32 s, ≥5 → 32 s.

Scheduling: `circuloop_server/lib/server.dart` `run()` starts Serverpod and
registers a recurring call:

```
pod.futureCalls
   .callRecurring(identifier: 'circuloop-pending-sweep')
   .every(const Duration(seconds: 5))
   .retryPending.sweep();
```

Note that an online sweep runs every 5 seconds while backoff starts at 2
seconds; a fresh pending row will be retried on the first sweep at/after its
backoff time, and each retry increments `retryCount` until the fifth retry
finalizes it as rejected. Inline retries happen immediately when the missing
dependency appears.

---

## 10. Notices and outbox

For every notice effect the engine:

1. signs a `NOTICE` frame (`kind`, `refId`, `seq`, `qtyG`, `detail`) with the
   ledger key (`fromId = ledger actor id`, `toId = recipient actor id`,
   `kFlagLedgerSigned`);
2. inserts a `notice` row (`kind`, `refId`, `seq`, `qtyG`, `detail`,
   `toActorId`, `fromActorId`, `signedBytes`);
3. inserts an `outbox` row (`noticeId`, `actorId = recipient`, `kind`,
   `payload = signed frame hex`, `delivered = false`).

Notice recipients for Part A lot operations:

| Operation | Kind | Recipient | `refId` | `qtyG` | `detail` |
|---|---|---|---|---|---|
| LOT_CREATE accepted | `LOT_CREATED` (16) | sender | lot id (= msgId) | weight | 0 |
| LOT_HANDOVER accepted | `LOT_HANDOVER` (17) | receiver (`toId`) | lot id | lot weight | 0 |
| LOT_RECEIVE accepted | `LOT_RECEIVED` (18) | sender (`pendingSenderId ?? ownerId`) | lot id | lot weight | 0 |
| LOT_SPLIT accepted | `LOT_SPLIT` (19) | sender | parent lot id | parent weight | child count |
| LOT_MERGE accepted | `LOT_MERGED` (20) | sender | output lot id | output weight | input count |
| LOT_PROCESS accepted | `LOT_PROCESSED` (21) | sender | input lot id | input weight | process id |
| any sequenced reject | `REJECTED` (22) | sender | msgId | 0 | reject reason |
| any pending | `PENDING` (23) | sender | msgId | 0 | 6 (`dependency_missing`) |

`ActorEndpoint.watchNotices(actorId)` returns `Stream<Notice>`: it polls
`outbox JOIN notice` for `o.actorId = actorId AND o.id > cursor ORDER BY
o.id LIMIT 100` every 100 ms (also draining immediately on listen and until
empty), marks each delivered outbox row `delivered = true`, and yields the
corresponding `Notice` model (`kind`, `refId`, `seq`, `qtyG`, `detail`,
`toActorId`, `fromActorId`, `signedBytes`). Cancelling the subscription stops
polling. Unsequenced rejects emit no notice.

---

## 11. API (Serverpod endpoints)

All ids in method arguments/results are `ByteData` on the wire and hex
strings inside models. Errors are `LedgerException(message, code)`.

### 11.1 `LedgerEndpoint`

| Method | Signature | Behaviour |
|---|---|---|
| `submit` | `(ByteData message) -> Receipt` | Full submit pipeline (section 7). Returns stored/new signed receipt model: `msgId`, `status`, `reason`, `seq`, `head8`, `type`, `actorId`, `signedBytes`, timestamps. |
| `submitBatch` | `(List<ByteData> messages) -> List<Receipt>` | Up to 64; > 64 throws `LedgerException('batch_too_large')`; otherwise sequential `submit`. |
| `getReceipt` | `(ByteData msgId) -> Receipt?` | Stored receipt by 12-byte msgId (latest revision after pending resolution), or null. |
| `syncSince` | `(int sinceSeq, int limit) -> SyncPage` | Entries with `seq > sinceSeq` ascending, `limit` clamped to 1..500; `sinceSeq < 0` throws `LedgerException('invalid_argument')`. Includes accepted, rejected and pending entries. `SyncPage { entries, nextSeq, headSeq, hasMore }`, where `nextSeq` = last entry seq or `sinceSeq`, `headSeq` = current head seq, `hasMore = headSeq > nextSeq`. |
| `latestCheckpoint` | `() -> Checkpoint` | Newest signed checkpoint, creating one covering uncovered entries if needed; `no_entries` exception when head seq is 0. `Checkpoint { id, seq, fromSeq, merkleRoot, headHash, signedBytes, createdAt }`. |

`LedgerEntry` model: `seq`, `msgId`, `type`, `actorId`, `bytes` (hex of exact
submitted signed frame), `receivedAt`, `status` (`accepted`/`rejected`/
`pending`), `statusCode`, `reasonCode`, `ledgerHash`.

`Receipt` model: `id`, `msgId`, `status`, `reason`, `seq`, `head8`, `type`,
`actorId`, `signedBytes`, `updatedAt`.

### 11.2 `LotEndpoint`

| Method | Signature | Behaviour |
|---|---|---|
| `getLot` | `(ByteData lotId) -> Lot?` | Current lot state or null. `Lot { id, lotId, material, condition, grade, contaminationBps, weightG, ownerId, status, pendingReceiverId, pendingSenderId, originMsgId, createdAt, updatedAt }`. |
| `lineage` | `(ByteData lotId) -> LineageView` | Throws `LedgerException('lot_not_found')` if missing. Builds ancestor/descendant sets from `lot_event.parentLotIds`/`childLotIds` edges (event's `lotId` is the event lot) via BFS excluding the lot itself; `events` = events attached to the lot and all ancestors/descendants ordered by `seq` then `id`; `lots` in ancestors/descendants ordered by lot id. `LineageView { lotId, ancestors, descendants, events }`. `LotEvent { lotId, eventType, actorId, seq, msgId, parentLotIds, childLotIds, weightG, createdAt }`. |
| `lotsHeldBy` | `(ByteData actorId) -> List<Lot>` | Lots with `ownerId = actorId AND status = 'held'`, ordered by lot id. |

Event types: `created`, `handover`, `received`, `split`, `split_child`,
`merged`, `merge_child`, `processed`, `process_child`.

### 11.3 `ActorEndpoint`

| Method | Signature | Behaviour |
|---|---|---|
| `register` | `(ByteData pubkey, String role) -> Actor` | Validates 33-byte compressed P-256 key via `isValidPublicKey` else `LedgerException('invalid_pubkey')`; role must be one of the seven names else `'invalid_role'`. `actorId = SHA-256(pubkey)[0..8]`. Idempotent for the same key and role (returns the existing row); same key with a different role (or mismatched stored key) throws `'actor_exists'`. `Actor { id, actorId, pubkey, role, status, registeredAt }`. |
| `watchNotices` | `(ByteData actorId) -> Stream<Notice>` | Outbox stream described in section 10. |

### 11.4 Rate limiting

`RateLimiter` is an in-process sliding 60-second window keyed by
`ip:<remoteInfo or 'local'>` (300 submits/min) and `actor:<actorId hex>`
(60 submits/min). Rejected attempts are not recorded. Batch entries count
individually. State is process-local; multi-instance deployments need a
shared store (e.g. Redis). `RateLimiter.instance.reset()` exists for tests
and local administration.

---

## 12. Configuration and running

- `circuloop_server/config/development.yaml`: API on `8080`, insights `8081`,
  web `8082`, PostgreSQL `localhost:8090` database `circuloop` user
  `postgres`; Redis disabled; persistent future calls enabled.
- `circuloop_server/docker-compose.yaml`: PostgreSQL 16 container
  (`ghcr.io/serverpod/postgres:16`) publishing `8090:5432`, database
  `circuloop`, user `postgres`, password from `config/passwords.yaml`
  (`development.database`).
- `circuloop_server/config/passwords.yaml`: `ledgerSigningKey` (development/
  test/staging/production + `shared`) and `database` passwords. Example:
  `config/passwords.example.yaml`.
- `circuloop_server/config/test.yaml`: embedded PostgreSQL (`dataPath:
  .serverpod/test/pgdata`), ephemeral ports `0`, future call scan 100 ms —
  used by `dart test` with no Docker required.
- `circuloop_server/bin/main.dart` calls `circuloop_server/lib/server.dart`
  `run(args)`, which starts `Serverpod` and schedules the recurring pending
  sweep. Migrations are applied with `dart run bin/main.dart
  --apply-migrations` (Serverpod CLI flags) against the configured database.

Client package: `circuloop_client` (generated by `serverpod generate` from the
server models and endpoints). Workspace root `pubspec.yaml` resolves
`circuloop_codec`, `circuloop_client`, `circuloop_server`.

---

## 13. Golden vectors and tests

- `circuloop_codec/test/golden_vectors.json` (22 vectors, regenerated by
  `circuloop_codec/tool/make_golden_vectors.dart`) covers encoding, decoding,
  `msgId` and signature verification for every supported message type
  including all Part A types; `circuloop_codec/test/codec_test.dart` asserts
  them (`dart test` in `circuloop_codec`, 32 tests).
- `circuloop_server/test/integration/` (Serverpod tests against real
  PostgreSQL, 23 tests):
  - `auth_protocol_test.dart`: registration rules, structural/unsigned/
    tampered/DER/oversize/forged-ledger rejects as signed unsequenced
    receipts, hash chain, idempotent resubmit, actor rate limit, batch cap,
    checkpoints/Merkle, `syncSince`, v3 type acceptance.
  - `lot_transfer_test.dart`: create/handover/receive validation and state
    machine, addressing rules, out-of-order receive-before-handover and
    handover/receive-before-create pending flows, forced retries and expiry.
  - `lot_transform_test.dart`: split/merge/process rules, tolerances, yields,
    derived lots/events, and a full `split → process → merge` lineage.
  - `notices_stream_test.dart`: `watchNotices` delivery of signed notices
    and PENDING/REJECTED expiry notices.
  - `concurrency_test.dart`: 50 concurrent distinct submits get gapless
    unique sequences and a consistent hash chain; concurrent duplicate
    submits return one receipt and one entry.
  - `smoke_test.dart`: happy-path end-to-end.

---

## 14. Reconstructed assumptions

The following were not available from the missing original design document
and were chosen while implementing Part A (all are covered by tests and can be
changed if the original spec differs):

1. **Wire frame layout.** Version = 1, exact field order
   `ver|type|flags|ts|fromId|[toId]|bodyLen|body|sig64`, big-endian ints,
   flags bit 0 `hasTo`, bit 1 `ledgerSigned`, bits 2–7 reserved must be zero,
   `msgId = SHA-256(unsigned)[0..12]`, fallback `SHA-256(whole bytes)[0..12]`
   when undecodable. Max signed frame 198 bytes, max body 110.
2. **Signatures.** Raw 64-byte `r || s` only; all-zero signatures rejected;
   DER and any other length rejected as `bad_format`; deterministic RFC 6979
   signing for stable golden vectors.
3. **Type codes and body layouts** listed in section 3 (v3 codes `0x01`–`0x23`
   and `0x40`–`0x43`; Part A adds `0x44` checkpoint and `0x50`–`0x55` lots).
   Exact v3 body layouts were reconstructed from the existing codec and are
   only decoded generically by the server (no v3 business rules).
4. **Enumerations and constants**: materials 0..7, conditions 0..2, grades
   1..4 with bands 500/1500/3000/10000 bps, process yields
   `9500/9000/9800/4000/8000/8000/8500`, merge tolerance
   `max(1, floor(sum*50/10000))`, 5 max pending retries, checkpoint every 20
   entries, batch cap 64, IP 300/min and actor 60/min rate limits.
5. **Reject reason numbering** 0–31 and notice kind numbering 1–5, 16–23 as
   in sections 4.7–4.8; `invalid_split` (19) is reserved because count errors
   are codec errors (`bad_format`).
6. **Receipt `head8`** is the first 8 bytes of the new entry hash for
   sequenced messages and the current head (or genesis) for unsequenced
   rejects. `seq = 0` marks unsequenced rejects; they are signed but not
   persisted.
7. **Ledger hash format** excludes entry status so pending entries resolve
   without rewriting the chain: `SHA-256("circuloop.entry.v1" || prev || msgId
   || type || seq)`; genesis `SHA-256("circuloop.genesis.v1")`. Checkpoint
   Merkle uses `"circuloop.leaf.v1"` / `"circuloop.node.v1"` domain prefixes
   and duplicates odd nodes. Alternative was hashing raw concatenations
   without domain prefixes; domain separation was chosen for safety.
8. **Child lot id derivation** `SHA-256("circuloop.lot.<domain>.v1" || msgId
   || index_u8)[0..12]` for split (0-based child index), merge (index 0), and
   process (0-based output index). Merge output uses the domain `merge`.
9. **Merge aggregation**: output material must equal all inputs and is checked
   before input state checks; condition = worst (max id); contamination =
   weight-weighted floor average; grade derived from the averaged
   contamination via `gradeForContaminationBps` (not taken from inputs).
   Tolerance accepts exactly `± max(1, floor(sum × 50/10000))`. Full check
   order is as implemented in section 8.7.
10. **Process outputs**: each output carries its own material, grade,
    contamination, weight; condition is inherited from the input; grade must
    match its contamination; material need not match the input. Input spec
    validation runs before input lookup, so invalid output specs reject even
    when the input is missing.
11. **Notice recipients**: sender for create/split/merge/process/reject/
    pending; receiver for handover; the handing-over sender for receipt;
    `qtyG`/`detail`/`refId`/`seq` conventions in section 10. PENDING and
    REJECTED notices reference the `msgId` as `refId` (not a lot id) with
    `qtyG = 0`.
12. **Pending policy**: max retries 5 with backoff 2/4/8/16/32 s by
    `retryCount`, inline retry on touched dependencies in FIFO order (cap
    10,000 steps), periodic sweep registered as a recurring FutureCall every
    5 s, plus explicit `retryPending.retryOne`/`sweep` calls. A pending entry
    resolves at its original `seq` with a re-signed receipt; the 5th forced
    failure finalizes as `rejected` / `dependency_missing` (6).
13. **Rate limiter** is in-memory per process with a 60 s sliding window; only
    allowed attempts are recorded. Keyed by IP (`ip:<remoteInfo or 'local'>`)
    for 300/min, then by actor id for 60/min. A distributed/Redis-backed
    limiter was not specified.
14. **Actor registration** assigns `actorId = SHA-256(pubkey)[0..8]`;
    re-registering the same key+role is idempotent, a different role throws
    `actor_exists`. There is no public API to suspend an actor in Part A:
    `actor_suspended` (12) exists in the rule/status checks but is only
    reachable by changing `actor.status` out-of-band (for example in the
    database). `duplicate_lot` (31) and some `already_consumed`/`wrong_receiver`
    branches are defensive and may be unreachable through normal signed
    traffic because derived ids are unique per `msgId` and state checks run
    first.
15. **Legacy v3 client message types** are accepted generically as signed
    ledger entries without lot effects or notices.
16. **API shape**: nested Part A models (`Receipt`, `Lot`, `Notice`,
    `LineageView`, `SyncPage`, `Checkpoint`, `Actor`) are exposed directly by
    endpoints with ids as lowercase hex strings and binary arguments/results
    as `ByteData`; errors use `LedgerException(code, message)`.
17. **Tooling**: `latestCheckpoint` creates checkpoints lazily for leftover
    entries (and throws `no_entries` on an empty ledger); automatic
    checkpoints are taken at multiples of 20 entries.
18. **Docker test note**: the development compose file (PostgreSQL 16 on
    port 8090) was authored for `docker compose up`, but Docker was not
    installed in the build environment; all automated tests ran against
    Serverpod's embedded real PostgreSQL instead.
