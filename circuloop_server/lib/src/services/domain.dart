import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as crypto;
import 'package:serverpod/serverpod.dart';

import 'package:circuloop_codec/circuloop_codec.dart'
    show MaterialCode, SignedMessage;

/// Tolerance (in basis points) for delivery weight variance. A variance
/// strictly greater than 200 bps (2%) automatically opens a dispute instead
/// of settling.
const int deliveryToleranceBps = 200;

/// Price table window size.
const int priceMedianWindow = 20;

/// Reputation baseline and clamp bounds.
const int reputationBase = 500;
const int reputationMin = 0;
const int reputationMax = 1000;

/// Stable status strings persisted in the database.
class ListingStatus {
  static const active = 'ACTIVE';
  static const sold = 'SOLD';
  static const expired = 'EXPIRED';
}

class OrderStatus {
  static const reserved = 'RESERVED';
  static const inTransit = 'IN_TRANSIT';
  static const settled = 'SETTLED';
  static const cancelled = 'CANCELLED';
  static const expired = 'EXPIRED';
  static const disputed = 'DISPUTED';
  static const resolved = 'RESOLVED';
}

class DisputeStatus {
  static const open = 'OPEN';
  static const resolved = 'RESOLVED';
}

class LotStatus {
  static const held = 'HELD';
  static const processed = 'PROCESSED';
  static const consumed = 'CONSUMED';
}

class TransferStatus {
  static const inTransit = 'IN_TRANSIT';
  static const received = 'RECEIVED';
  static const disputed = 'DISPUTED';
  static const resolved = 'RESOLVED';
}

class CreditEventType {
  static const mint = 'MINT';
  static const transferOut = 'TRANSFER_OUT';
  static const transferIn = 'TRANSFER_IN';
  static const retire = 'RETIRE';
}

class DisputeReason {
  static const weight = 1;
  static const quality = 2;
  static const nonDelivery = 3;
  static const other = 4;

  static const allowed = {weight, quality, nonDelivery, other};
}

/// Notice types included in [LedgerSubmitResult.notices].
class NoticeType {
  static const lotCreated = 'LOT_CREATED';
  static const lotHandoverRecorded = 'LOT_HANDOVER_RECORDED';
  static const lotReceived = 'LOT_RECEIVED';
  static const lotSplit = 'LOT_SPLIT';
  static const lotMerged = 'LOT_MERGED';
  static const lotProcessed = 'LOT_PROCESSED';
  static const listingCreated = 'LISTING_CREATED';
  static const orderReserved = 'ORDER_RESERVED';
  static const orderInTransit = 'ORDER_IN_TRANSIT';
  static const orderCancelled = 'ORDER_CANCELLED';
  static const orderExpired = 'ORDER_EXPIRED';
  static const settlementCompleted = 'SETTLEMENT_COMPLETED';
  static const disputeOpened = 'DISPUTE_OPENED';
  static const disputeResolved = 'DISPUTE_RESOLVED';
  static const creditMinted = 'CREDIT_MINTED';
  static const creditTransferred = 'CREDIT_TRANSFERRED';
  static const creditRetired = 'CREDIT_RETIRED';
}

/// Stable reject codes beyond the codec's own codes.
class RejectCode {
  static const unknownActor = 'unknown_actor';
  static const badSignature = 'bad_signature';
  static const badPayload = 'bad_payload';
  static const internalError = 'internal_error';
  static const actorExists = 'actor_exists';
  static const badPublicKey = 'bad_public_key';
  static const lotExists = 'lot_exists';
  static const lotNotFound = 'lot_not_found';
  static const notLotOwner = 'not_lot_owner';
  static const lotNotHeld = 'lot_not_held';
  static const insufficientAvailableGrams = 'insufficient_available_grams';
  static const lotNotProcessed = 'lot_not_processed';
  static const noPendingTransfer = 'no_pending_transfer';
  static const orderIdRequired = 'order_id_required';
  static const transferOrderMismatch = 'transfer_order_mismatch';
  static const receivedExceedsHandover = 'received_exceeds_handover';
  static const orderNotFound = 'order_not_found';
  static const orderExpired = 'order_expired';
  static const orderNotFoundOrWrongState = 'order_wrong_state';
  static const orderAlreadySettled = 'order_already_settled';
  static const orderDisputed = 'order_disputed';
  static const orderNotInTransit = 'order_not_in_transit';
  static const orderNotCancellable = 'order_not_cancellable';
  static const orderInTransit = 'order_in_transit';
  static const notOrderBuyer = 'not_order_buyer';
  static const orderNotResolved = 'order_not_resolved';
  static const listingExists = 'listing_exists';
  static const listingNotFound = 'listing_not_found';
  static const listingNotActive = 'listing_not_active';
  static const listingExpired = 'listing_expired';
  static const expiryInPast = 'expiry_in_past';
  static const selfOrder = 'self_order';
  static const priceAboveMax = 'price_above_max';
  static const insufficientListingGrams = 'insufficient_listing_grams';
  static const insufficientLotGrams = 'insufficient_lot_grams';
  static const lotOwnerChanged = 'lot_owner_changed';
  static const orderExists = 'order_exists';
  static const materialMismatch = 'material_mismatch';
  static const mergeGramsMismatch = 'merge_grams_mismatch';
  static const yieldMismatch = 'yield_mismatch';
  static const alreadyMinted = 'already_minted';
  static const mintExceedsLot = 'mint_exceeds_lot';
  static const insufficientVestedCredit = 'insufficient_vested_credit';
  static const disputeNotFound = 'dispute_not_found';
  static const disputeExists = 'dispute_exists';
  static const disputeNotOpen = 'dispute_not_open';
  static const orderNotDisputable = 'order_not_disputable';
  static const notOrderParty = 'not_order_party';
  static const badReasonCode = 'bad_reason_code';
  static const claimedExceedsOrder = 'claimed_exceeds_order';
  static const notArbiter = 'not_arbiter';
  static const arbiterNotConfigured = 'arbiter_not_configured';
  static const badAwardSplit = 'bad_award_split';
  static const rateLimited = 'rate_limited';
  static const batchTooLarge = 'batch_too_large';
  static const dependencyTimeout = 'dependency_timeout';
  static const pending = 'pending';
}

class PendingStatus {
  static const pending = 'PENDING';
  static const resolved = 'RESOLVED';
  static const failed = 'FAILED';
}

class LedgerEntryStatus {
  static const accepted = 'ACCEPTED';
  static const pending = 'PENDING';
  static const rejected = 'REJECTED';
}

/// Thrown by a lot handler when a message references a dependency that has not
/// arrived yet. The surrounding transaction is rolled back and the message is
/// queued in `pending_message` for retry instead of being rejected.
class LedgerPending implements Exception {
  LedgerPending(this.missingDependency);

  final String missingDependency;

  @override
  String toString() => 'LedgerPending($missingDependency)';
}

class LedgerReject implements Exception {
  LedgerReject(this.code, this.detail);

  final String code;
  final String detail;

  @override
  String toString() => 'LedgerReject($code): $detail';
}

/// The channel used to push dispute snapshots and changes to watchers.
const String disputeWatchChannel = 'circuloop.disputes';

/// The channel used to push signed notices to a specific actor.
String noticeWatchChannel(String actorId) => 'circuloop.notices.$actorId';

/// Execution context shared by signed-message handlers. All database work must
/// use [tx] so a rejection rolls back every side effect.
class LedgerContext {
  LedgerContext({
    required this.session,
    required this.tx,
    required this.signed,
    required this.now,
    required this.seq,
  });

  final Session session;
  final Transaction tx;
  final SignedMessage signed;
  final int now;
  final int seq;

  String get actorId => signed.actorId;
  String get msgId => signed.msgId;
}

class HandlerOutcome {
  HandlerOutcome({
    required this.entityId,
    List<String>? notices,
    this.scheduleOrderExpiry,
    this.changedDisputeIds = const [],
  }) : notices = notices ?? const [];

  final String entityId;
  final List<String> notices;
  final ({String orderId, int expiresAt})? scheduleOrderExpiry;
  final List<String> changedDisputeIds;
}

String materialWireName(int code) {
  try {
    return MaterialCode.fromCode(code).wireName;
  } catch (_) {
    return 'UNKNOWN_$code';
  }
}

int? materialCodeFromFilter(String? filter) {
  if (filter == null || filter.trim().isEmpty) return null;
  final normalized = filter.trim().toLowerCase();
  final asInt = int.tryParse(normalized);
  if (asInt != null) {
    try {
      return MaterialCode.fromCode(asInt).code;
    } catch (_) {
      return -1;
    }
  }
  for (final material in MaterialCode.values) {
    if (material.wireName.toLowerCase() == normalized ||
        material.name.toLowerCase() == normalized) {
      return material.code;
    }
  }
  return -1;
}

int nowSeconds() => DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;

String bytesToHex(Iterable<int> bytes) =>
    bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

String sha256Hex(String value) =>
    bytesToHex(crypto.sha256.convert(utf8.encode(value)).bytes);

/// Deterministically derives a 24-hex-character (12-byte) entity id.
String deterministicId(String namespace, String seed) {
  final digest = crypto.sha256.convert(utf8.encode('$namespace:$seed')).bytes;
  return digest
      .sublist(0, 12)
      .map((b) => b.toRadixString(16).padLeft(2, '0'))
      .join();
}

/// Converts integer paise for [grams] at [pricePerKgPaise] per 1000 grams,
/// rounding halves up.
int amountPaise(int grams, int pricePerKgPaise) {
  if (grams <= 0) return 0;
  return (grams * pricePerKgPaise + 500) ~/ 1000;
}

int rotationForDispute(int reasonCode, int claimedGrams) =>
    (reasonCode * 31 + claimedGrams) & 0x7fffffff;

Future<List<Map<String, dynamic>>> dbQuery(
  Session session,
  String sql, {
  Map<String, Object?> params = const {},
  Transaction? tx,
}) async {
  final result = await session.db.unsafeQuery(
    sql,
    parameters: QueryParameters.named(params),
    transaction: tx,
  );
  return [for (final row in result) row.toColumnMap()];
}

Future<Map<String, dynamic>?> dbQueryOne(
  Session session,
  String sql, {
  Map<String, Object?> params = const {},
  Transaction? tx,
}) async {
  final rows = await dbQuery(session, sql, params: params, tx: tx);
  return rows.isEmpty ? null : rows.first;
}

Future<int> dbExecute(
  Session session,
  String sql, {
  Map<String, Object?> params = const {},
  Transaction? tx,
}) {
  return session.db.unsafeExecute(
    sql,
    parameters: QueryParameters.named(params),
    transaction: tx,
  );
}

String asString(dynamic value) => value?.toString() ?? '';
String? asStringOrNull(dynamic value) => value?.toString();
int asInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.parse(value.toString());
}

int? asIntOrNull(dynamic value) => value == null ? null : asInt(value);
bool asBool(dynamic value) {
  if (value is bool) return value;
  if (value is String) return value == 't' || value == 'true';
  return value == 1;
}

int clampInt(int value, int low, int high) =>
    value < low ? low : (value > high ? high : value);

int normalizeLimit(int limit, {int defaultValue = 100, int max = 500}) {
  if (limit <= 0) return defaultValue;
  return limit > max ? max : limit;
}

Future<void> advisoryLedgerLock(Session session, Transaction tx) async {
  await dbQuery(session, 'SELECT pg_advisory_xact_lock(731923441)', tx: tx);
}

/// Computes unreserved held grams for [lot].
///
/// `reserved_grams` keeps counting grams shipped for order-linked transfers
/// until the order settles, cancels or expires. Direct (order-less) in-transit
/// grams are not reserved, so only reserved order grams that have actually
/// shipped are subtracted from `reserved_grams` before subtracting the still
/// held reservation from `held_grams`.
int computeAvailableHeld(
  Map<String, dynamic> lot, {
  int directInTransitGrams = 0,
}) {
  final held = asInt(lot['held_grams']);
  final reserved = asInt(lot['reserved_grams']);
  final inTransit = asInt(lot['in_transit_grams']);
  final shippedReserved = inTransit > directInTransitGrams
      ? inTransit - directInTransitGrams
      : 0;
  final reservedHeld = reserved > shippedReserved
      ? reserved - shippedReserved
      : 0;
  final available = held - reservedHeld;
  return available < 0 ? 0 : available;
}

/// Same as [computeAvailableHeld] but derives the direct in-transit component
/// from open direct transfers for [lot].
Future<int> availableHeldForLot(
  Session session,
  Transaction tx,
  Map<String, dynamic> lot,
) async {
  final row = await dbQueryOne(
    session,
    'SELECT COALESCE(SUM(grams), 0) AS grams FROM lot_transfers '
    'WHERE lot_id = @lotId AND order_id IS NULL '
    "AND status = 'IN_TRANSIT'",
    params: {'lotId': asString(lot['lot_id'])},
    tx: tx,
  );
  return computeAvailableHeld(
    lot,
    directInTransitGrams: asInt(row?['grams']),
  );
}

/// Constant-time string comparison for signatures and secrets.
bool constantTimeEquals(String a, String b) {
  final aBytes = utf8.encode(a);
  final bBytes = utf8.encode(b);
  var diff = aBytes.length ^ bBytes.length;
  final maxLength = aBytes.length > bBytes.length
      ? aBytes.length
      : bBytes.length;
  for (var i = 0; i < maxLength; i++) {
    final av = i < aBytes.length ? aBytes[i] : 0;
    final bv = i < bBytes.length ? bBytes[i] : 0;
    diff |= av ^ bv;
  }
  return diff == 0;
}

Uint8List sha256Bytes(List<int> data) =>
    Uint8List.fromList(crypto.sha256.convert(data).bytes);
