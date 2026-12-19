import 'package:circuloop_codec/circuloop_codec.dart' show MaterialCode;

import '../generated/protocol.dart';
import 'domain.dart';

LotView lotViewFromRow(Map<String, dynamic> row) {
  final held = asInt(row['held_grams']);
  final reserved = asInt(row['reserved_grams']);
  final inTransit = asInt(row['in_transit_grams']);
  final directInTransit = asInt(row['direct_in_transit_grams']);
  final materialCode = asInt(row['material_code']);
  return LotView(
    lotId: asString(row['lot_id']),
    ownerActorId: asString(row['owner_actor_id']),
    materialCode: materialCode,
    material: materialWireName(materialCode),
    grade: asInt(row['grade']),
    contaminationBps: asInt(row['contamination_bps']),
    grams: asInt(row['grams']),
    heldGrams: held,
    reservedGrams: reserved,
    inTransitGrams: inTransit,
    availableGrams: computeAvailableHeld(
      row,
      directInTransitGrams: directInTransit,
    ),
    status: asString(row['status']),
    createdAt: asInt(row['created_at']),
    updatedAt: asInt(row['updated_at']),
  );
}

ListingView listingViewFromRow(Map<String, dynamic> row) {
  final materialCode = asInt(row['material_code']);
  final quantity = asInt(row['quantity_grams']);
  final sold = asInt(row['sold_grams']);
  final reserved = asInt(row['reserved_grams']);
  final available = quantity - sold - reserved;
  return ListingView(
    listingId: asString(row['listing_id']),
    lotId: asString(row['lot_id']),
    ownerActorId: asString(row['owner_actor_id']),
    materialCode: materialCode,
    material: materialWireName(materialCode),
    grade: asInt(row['grade']),
    quantityGrams: quantity,
    soldGrams: sold,
    reservedGrams: reserved,
    availableGrams: available < 0 ? 0 : available,
    pricePerKgPaise: asInt(row['price_per_kg_paise']),
    expiresAt: asInt(row['expires_at']),
    status: asString(row['status']),
    createdAt: asInt(row['created_at']),
    updatedAt: asInt(row['updated_at']),
  );
}

OrderView orderViewFromRow(Map<String, dynamic> row) {
  return OrderView(
    orderId: asString(row['order_id']),
    listingId: asString(row['listing_id']),
    lotId: asString(row['lot_id']),
    buyerActorId: asString(row['buyer_actor_id']),
    sellerActorId: asString(row['seller_actor_id']),
    quantityGrams: asInt(row['quantity_grams']),
    pricePerKgPaise: asInt(row['price_per_kg_paise']),
    totalPaise: asInt(row['total_paise']),
    status: asString(row['status']),
    expiresAt: asInt(row['expires_at']),
    settlementId: asStringOrNull(row['settlement_id']),
    disputeId: asStringOrNull(row['dispute_id']),
    createdAt: asInt(row['created_at']),
    updatedAt: asInt(row['updated_at']),
  );
}

SettlementView settlementViewFromRow(Map<String, dynamic> row) {
  return SettlementView(
    settlementId: asString(row['settlement_id']),
    orderId: asString(row['order_id']),
    lotId: asString(row['lot_id']),
    buyerActorId: asString(row['buyer_actor_id']),
    sellerActorId: asString(row['seller_actor_id']),
    quantityGrams: asInt(row['quantity_grams']),
    pricePerKgPaise: asInt(row['price_per_kg_paise']),
    totalPaise: asInt(row['total_paise']),
    sellerPayablePaise: asInt(row['seller_payable_paise']),
    buyerRefundPaise: asInt(row['buyer_refund_paise']),
    status: asString(row['status']),
    buyerLotId: asStringOrNull(row['buyer_lot_id']),
    sellerLotId: asStringOrNull(row['seller_lot_id']),
    createdAt: asInt(row['created_at']),
    updatedAt: asInt(row['updated_at']),
  );
}

PriceTableView priceTableViewFromRow(Map<String, dynamic> row) {
  final materialCode = asInt(row['material_code']);
  return PriceTableView(
    materialCode: materialCode,
    material: materialWireName(materialCode),
    medianPricePerKgPaise: asInt(row['median_price_per_kg_paise']),
    sampleCount: asInt(row['sample_count']),
    windowSize: asInt(row['window_size']),
    updatedAt: asInt(row['updated_at']),
  );
}

CreditEventView creditEventViewFromRow(Map<String, dynamic> row) {
  return CreditEventView(
    eventId: asString(row['event_id']),
    type: asString(row['event_type']),
    actorId: asString(row['actor_id']),
    counterpartyActorId: asStringOrNull(row['counterparty_actor_id']),
    grams: asInt(row['grams']),
    lotId: asStringOrNull(row['lot_id']),
    msgId: asString(row['msg_id']),
    createdAt: asInt(row['created_at']),
  );
}

int linearVestedGrams({
  required int totalGrams,
  required int vestingStart,
  required int vestingDurationSecs,
  required int asOf,
}) {
  if (totalGrams <= 0) return 0;
  if (vestingDurationSecs <= 0) return totalGrams;
  if (asOf >= vestingStart + vestingDurationSecs) return totalGrams;
  if (asOf <= vestingStart) return 0;
  final elapsed = asOf - vestingStart;
  return (totalGrams * elapsed) ~/ vestingDurationSecs;
}

CreditBucketView creditBucketViewFromRow(
  Map<String, dynamic> row, {
  required int asOf,
}) {
  final total = asInt(row['grams_total']);
  final remaining = asInt(row['grams_remaining']);
  final released = asInt(row['released_grams']);
  final start = asInt(row['vesting_start']);
  final duration = asInt(row['vesting_duration_secs']);
  final vested = linearVestedGrams(
    totalGrams: total,
    vestingStart: start,
    vestingDurationSecs: duration,
    asOf: asOf,
  );
  final vestedRemaining = vested - released;
  var available = vestedRemaining < 0 ? 0 : vestedRemaining;
  if (available > remaining) available = remaining;
  return CreditBucketView(
    bucketId: asString(row['bucket_id']),
    ownerActorId: asString(row['owner_actor_id']),
    lotId: asStringOrNull(row['lot_id']),
    totalGrams: total,
    remainingGrams: remaining,
    vestedGrams: available,
    availableGrams: available,
    vestingStart: start,
    vestingDurationSecs: duration,
    vestsAt: start + duration,
    createdAt: asInt(row['created_at']),
  );
}

ReputationView reputationViewFromRow(Map<String, dynamic> row) {
  return ReputationView(
    actorId: asString(row['actor_id']),
    score: asInt(row['score']),
    completedOrders: asInt(row['completed_orders']),
    disputesWon: asInt(row['disputes_won']),
    disputesPartial: asInt(row['disputes_partial']),
    disputesLost: asInt(row['disputes_lost']),
    canceledOrders: asInt(row['canceled_orders']),
    updatedAt: asInt(row['updated_at']),
  );
}

DisputeView disputeViewFromRow(Map<String, dynamic> row) {
  return DisputeView(
    disputeId: asString(row['dispute_id']),
    orderId: asString(row['order_id']),
    openedByActorId: asString(row['opened_by_actor_id']),
    reasonCode: asInt(row['reason_code']),
    claimedGrams: asInt(row['claimed_grams']),
    evidenceHash: asString(row['evidence_hash']),
    status: asString(row['status']),
    autoOpened: asBool(row['auto_opened']),
    receivedGrams: asIntOrNull(row['received_grams']),
    awardBuyerGrams: asIntOrNull(row['award_buyer_grams']),
    awardSellerGrams: asIntOrNull(row['award_seller_grams']),
    resolvedByActorId: asStringOrNull(row['resolved_by_actor_id']),
    resolvedAt: asIntOrNull(row['resolved_at']),
    createdAt: asInt(row['created_at']),
    updatedAt: asInt(row['updated_at']),
    version: asInt(row['version']),
  );
}

ActorView actorViewFromRow(Map<String, dynamic> row) {
  return ActorView(
    actorId: asString(row['actor_id']),
    publicKeyHex: asString(row['public_key']),
    displayName: asString(row['display_name']),
    createdAt: asInt(row['created_at']),
  );
}

String materialNameOrUnknown(int code) {
  try {
    return MaterialCode.fromCode(code).wireName;
  } catch (_) {
    return 'UNKNOWN_$code';
  }
}
