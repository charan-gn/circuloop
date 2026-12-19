import 'package:serverpod/serverpod.dart';

import 'domain.dart';
import 'reputation_service.dart';

class SettlementService {
  static const settlementStatusSettled = 'SETTLED';
  static const settlementStatusResolved = 'RESOLVED';

  static Future<Map<String, dynamic>> settleOrder(
    LedgerContext ctx, {
    required Map<String, dynamic> order,
    required Map<String, dynamic> transfer,
    required int settledGrams,
  }) async {
    final orderId = asString(order['order_id']);
    final orderQty = asInt(order['quantity_grams']);
    final price = asInt(order['price_per_kg_paise']);
    final total = asInt(order['total_paise']);
    final buyer = asString(order['buyer_actor_id']);
    final seller = asString(order['seller_actor_id']);
    final sourceLotId = asString(order['lot_id']);
    final listingId = asString(order['listing_id']);

    final sourceLot = await _lockLot(ctx, sourceLotId);
    final sourceStatus = asString(sourceLot['status']);
    final listing = await dbQueryOne(
      ctx.session,
      'SELECT * FROM listings WHERE listing_id = @listingId FOR UPDATE',
      params: {'listingId': listingId},
      tx: ctx.tx,
    );
    if (listing == null) {
      throw StateError('listing $listingId missing for order $orderId');
    }

    final shipped = asInt(transfer['grams']);
    if (asInt(sourceLot['in_transit_grams']) < shipped ||
        asInt(sourceLot['grams']) < shipped) {
      throw StateError('lot $sourceLotId lacks in-transit grams for order');
    }

    final releaseReserved = orderQty;
    final lotReservedAfter = _subNonNegative(
      asInt(sourceLot['reserved_grams']),
      releaseReserved,
    );
    final listingReservedAfter = _subNonNegative(
      asInt(listing['reserved_grams']),
      releaseReserved,
    );

    final wholeLot =
        settledGrams == shipped &&
        asInt(sourceLot['grams']) == shipped &&
        asInt(sourceLot['held_grams']) == 0 &&
        lotReservedAfter == 0;
    final materialCode = asInt(sourceLot['material_code']);

    String? buyerLotId;
    String? sellerLotId;
    if (wholeLot) {
      await dbExecute(
        ctx.session,
        'UPDATE lots SET owner_actor_id = @buyer, held_grams = grams, '
        'in_transit_grams = 0, reserved_grams = 0, updated_at = @now '
        'WHERE lot_id = @lotId',
        params: {
          'buyer': buyer,
          'now': ctx.now,
          'lotId': sourceLotId,
        },
        tx: ctx.tx,
      );
      buyerLotId = sourceLotId;
      sellerLotId = null;
    } else {
      final remaining = asInt(sourceLot['grams']) - shipped;
      await dbExecute(
        ctx.session,
        'UPDATE lots SET grams = grams - @shipped, '
        'in_transit_grams = in_transit_grams - @shipped, '
        'reserved_grams = @reserved, '
        "status = CASE WHEN grams - @shipped = 0 THEN 'CONSUMED' ELSE status END, "
        'updated_at = @now WHERE lot_id = @lotId',
        params: {
          'shipped': shipped,
          'reserved': lotReservedAfter,
          'now': ctx.now,
          'lotId': sourceLotId,
        },
        tx: ctx.tx,
      );
      final derivedLotId = deterministicId('lot', 'settle:$orderId');
      await _insertDerivedLot(
        ctx,
        lotId: derivedLotId,
        owner: buyer,
        sourceLotId: sourceLotId,
        grams: settledGrams,
        status: sourceStatus,
      );
      buyerLotId = derivedLotId;
      sellerLotId = remaining > 0 ? sourceLotId : null;
    }

    final listingSold = asInt(listing['sold_grams']) + settledGrams;
    final listingQty = asInt(listing['quantity_grams']);
    final listingStatus = listingSold >= listingQty
        ? ListingStatus.sold
        : asString(listing['status']);
    await dbExecute(
      ctx.session,
      'UPDATE listings SET sold_grams = @sold, reserved_grams = @reserved, '
      'status = @status, updated_at = @now WHERE listing_id = @listingId',
      params: {
        'sold': listingSold,
        'reserved': listingReservedAfter,
        'status': listingStatus,
        'now': ctx.now,
        'listingId': listingId,
      },
      tx: ctx.tx,
    );

    await dbExecute(
      ctx.session,
      "UPDATE lot_transfers SET status = 'RECEIVED', updated_at = @now "
      'WHERE transfer_id = @transferId',
      params: {
        'now': ctx.now,
        'transferId': asString(transfer['transfer_id']),
      },
      tx: ctx.tx,
    );

    final settlementId = deterministicId('settlement', 'order:$orderId');
    final sellerPayable = amountPaise(settledGrams, price);
    final buyerRefund = total - sellerPayable;
    await dbExecute(
      ctx.session,
      'INSERT INTO settlements (settlement_id, order_id, lot_id, '
      'buyer_actor_id, seller_actor_id, quantity_grams, price_per_kg_paise, '
      'total_paise, seller_payable_paise, buyer_refund_paise, buyer_lot_id, '
      'seller_lot_id, status, created_at, updated_at) '
      'VALUES (@sid, @orderId, @lotId, @buyer, @seller, @qty, @price, @total, '
      '@payable, @refund, @buyerLot, @sellerLot, @status, @now, @now)',
      params: {
        'sid': settlementId,
        'orderId': orderId,
        'lotId': sourceLotId,
        'buyer': buyer,
        'seller': seller,
        'qty': settledGrams,
        'price': price,
        'total': total,
        'payable': sellerPayable,
        'refund': buyerRefund < 0 ? 0 : buyerRefund,
        'buyerLot': buyerLotId,
        'sellerLot': sellerLotId,
        'status': settlementStatusSettled,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );

    await dbExecute(
      ctx.session,
      "UPDATE orders SET status = 'SETTLED', settlement_id = @sid, "
      'updated_at = @now WHERE order_id = @orderId',
      params: {'sid': settlementId, 'now': ctx.now, 'orderId': orderId},
      tx: ctx.tx,
    );

    await recordPriceSample(
      ctx.session,
      ctx.tx,
      materialCode: materialCode,
      pricePerKgPaise: price,
      quantityGrams: settledGrams,
      orderId: orderId,
      settlementId: settlementId,
      now: ctx.now,
    );

    await ReputationService.adjust(
      ctx.session,
      ctx.tx,
      buyer,
      ctx.now,
      completedDelta: 1,
    );
    await ReputationService.adjust(
      ctx.session,
      ctx.tx,
      seller,
      ctx.now,
      completedDelta: 1,
    );

    final saved = await dbQueryOne(
      ctx.session,
      'SELECT * FROM settlements WHERE settlement_id = @sid',
      params: {'sid': settlementId},
      tx: ctx.tx,
    );
    return saved!;
  }

  /// Applies the material, listing, settlement, price table and reputation
  /// side effects of resolving an open dispute.
  static Future<Map<String, dynamic>> resolveDispute(
    LedgerContext ctx, {
    required Map<String, dynamic> dispute,
    required Map<String, dynamic> order,
    required int awardBuyerGrams,
    required int awardSellerGrams,
  }) async {
    final disputeId = asString(dispute['dispute_id']);
    final orderId = asString(order['order_id']);
    final orderQty = asInt(order['quantity_grams']);
    final price = asInt(order['price_per_kg_paise']);
    final total = asInt(order['total_paise']);
    final buyer = asString(order['buyer_actor_id']);
    final seller = asString(order['seller_actor_id']);
    final sourceLotId = asString(order['lot_id']);
    final listingId = asString(order['listing_id']);

    if (awardBuyerGrams < 0 ||
        awardSellerGrams < 0 ||
        awardBuyerGrams + awardSellerGrams != orderQty) {
      throw LedgerReject(
        RejectCode.badAwardSplit,
        'awards must be non-negative and sum to the ordered grams',
      );
    }

    final sourceLot = await _lockLot(ctx, sourceLotId);
    final listing = await dbQueryOne(
      ctx.session,
      'SELECT * FROM listings WHERE listing_id = @listingId FOR UPDATE',
      params: {'listingId': listingId},
      tx: ctx.tx,
    );
    if (listing == null) {
      throw StateError('listing $listingId missing for dispute $disputeId');
    }
    final transfer = await dbQueryOne(
      ctx.session,
      'SELECT * FROM lot_transfers WHERE order_id = @orderId '
      "AND status IN ('DISPUTED', 'IN_TRANSIT') "
      'ORDER BY created_at DESC, transfer_id DESC LIMIT 1 FOR UPDATE',
      params: {'orderId': orderId},
      tx: ctx.tx,
    );

    final heldBefore = asInt(sourceLot['held_grams']);
    final transitBefore = asInt(sourceLot['in_transit_grams']);
    final gramsBefore = asInt(sourceLot['grams']);
    final reservedAfter = _subNonNegative(
      asInt(sourceLot['reserved_grams']),
      orderQty,
    );
    final listingReservedAfter = _subNonNegative(
      asInt(listing['reserved_grams']),
      orderQty,
    );
    final materialCode = asInt(sourceLot['material_code']);
    final sourceStatus = asString(sourceLot['status']);

    int heldAfter;
    int transitAfter;
    int gramsAfter;
    if (transfer != null) {
      final shipped = asInt(transfer['grams']);
      if (transitBefore < shipped || gramsBefore < shipped) {
        throw StateError('lot $sourceLotId lacks in-transit grams for dispute');
      }
      heldAfter = heldBefore + awardSellerGrams;
      transitAfter = transitBefore - shipped;
      gramsAfter = gramsBefore - shipped + awardSellerGrams;
      await dbExecute(
        ctx.session,
        "UPDATE lot_transfers SET status = 'RESOLVED', updated_at = @now "
        'WHERE transfer_id = @transferId',
        params: {
          'now': ctx.now,
          'transferId': asString(transfer['transfer_id']),
        },
        tx: ctx.tx,
      );
    } else {
      if (heldBefore < awardBuyerGrams) {
        throw StateError('lot $sourceLotId lacks held grams for dispute');
      }
      heldAfter = heldBefore - awardBuyerGrams;
      transitAfter = transitBefore;
      gramsAfter = gramsBefore - awardBuyerGrams;
    }

    if (heldAfter < 0 || transitAfter < 0 || gramsAfter < 0) {
      throw StateError('negative lot accounting while resolving dispute');
    }
    final statusAfter = gramsAfter == 0 ? LotStatus.consumed : sourceStatus;
    await dbExecute(
      ctx.session,
      'UPDATE lots SET grams = @grams, held_grams = @held, '
      'reserved_grams = @reserved, in_transit_grams = @transit, '
      'status = @status, updated_at = @now WHERE lot_id = @lotId',
      params: {
        'grams': gramsAfter,
        'held': heldAfter,
        'reserved': reservedAfter,
        'transit': transitAfter,
        'status': statusAfter,
        'now': ctx.now,
        'lotId': sourceLotId,
      },
      tx: ctx.tx,
    );

    String? buyerLotId;
    if (awardBuyerGrams > 0) {
      final derivedLotId = deterministicId('lot', 'dispute:$disputeId');
      await _insertDerivedLot(
        ctx,
        lotId: derivedLotId,
        owner: buyer,
        sourceLotId: sourceLotId,
        grams: awardBuyerGrams,
        status: sourceStatus,
      );
      buyerLotId = derivedLotId;
    }
    final sellerLotId = awardSellerGrams > 0 && gramsAfter > 0
        ? sourceLotId
        : null;

    final listingSold = asInt(listing['sold_grams']) + awardBuyerGrams;
    final listingQty = asInt(listing['quantity_grams']);
    final listingStatus = listingSold >= listingQty
        ? ListingStatus.sold
        : asString(listing['status']);
    await dbExecute(
      ctx.session,
      'UPDATE listings SET sold_grams = @sold, reserved_grams = @reserved, '
      'status = @status, updated_at = @now WHERE listing_id = @listingId',
      params: {
        'sold': listingSold,
        'reserved': listingReservedAfter,
        'status': listingStatus,
        'now': ctx.now,
        'listingId': listingId,
      },
      tx: ctx.tx,
    );

    final settlementId = deterministicId('settlement', 'order:$orderId');
    final sellerPayable = amountPaise(awardBuyerGrams, price);
    final buyerRefund = total - sellerPayable;
    await dbExecute(
      ctx.session,
      'INSERT INTO settlements (settlement_id, order_id, lot_id, '
      'buyer_actor_id, seller_actor_id, quantity_grams, price_per_kg_paise, '
      'total_paise, seller_payable_paise, buyer_refund_paise, buyer_lot_id, '
      'seller_lot_id, status, created_at, updated_at) '
      'VALUES (@sid, @orderId, @lotId, @buyer, @seller, @qty, @price, @total, '
      '@payable, @refund, @buyerLot, @sellerLot, @status, @now, @now)',
      params: {
        'sid': settlementId,
        'orderId': orderId,
        'lotId': sourceLotId,
        'buyer': buyer,
        'seller': seller,
        'qty': awardBuyerGrams,
        'price': price,
        'total': total,
        'payable': sellerPayable,
        'refund': buyerRefund < 0 ? 0 : buyerRefund,
        'buyerLot': buyerLotId,
        'sellerLot': sellerLotId,
        'status': settlementStatusResolved,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );

    if (awardBuyerGrams > 0) {
      await recordPriceSample(
        ctx.session,
        ctx.tx,
        materialCode: materialCode,
        pricePerKgPaise: price,
        quantityGrams: awardBuyerGrams,
        orderId: orderId,
        settlementId: settlementId,
        now: ctx.now,
      );
    }

    if (awardBuyerGrams == orderQty) {
      await ReputationService.adjust(
        ctx.session,
        ctx.tx,
        buyer,
        ctx.now,
        wonDelta: 1,
      );
      await ReputationService.adjust(
        ctx.session,
        ctx.tx,
        seller,
        ctx.now,
        lostDelta: 1,
      );
    } else if (awardBuyerGrams == 0) {
      await ReputationService.adjust(
        ctx.session,
        ctx.tx,
        buyer,
        ctx.now,
        lostDelta: 1,
      );
      await ReputationService.adjust(
        ctx.session,
        ctx.tx,
        seller,
        ctx.now,
        wonDelta: 1,
      );
    } else {
      await ReputationService.adjust(
        ctx.session,
        ctx.tx,
        buyer,
        ctx.now,
        partialDelta: 1,
      );
      await ReputationService.adjust(
        ctx.session,
        ctx.tx,
        seller,
        ctx.now,
        partialDelta: 1,
      );
    }

    final saved = await dbQueryOne(
      ctx.session,
      'SELECT * FROM settlements WHERE settlement_id = @sid',
      params: {'sid': settlementId},
      tx: ctx.tx,
    );
    return saved!;
  }

  static Future<void> recordPriceSample(
    Session session,
    Transaction tx, {
    required int materialCode,
    required int pricePerKgPaise,
    required int quantityGrams,
    required String orderId,
    required String settlementId,
    required int now,
  }) async {
    await dbExecute(
      session,
      'INSERT INTO price_samples (material_code, price_per_kg_paise, '
      'quantity_grams, order_id, settlement_id, created_at) '
      'VALUES (@material, @price, @grams, @orderId, @settlementId, @now)',
      params: {
        'material': materialCode,
        'price': pricePerKgPaise,
        'grams': quantityGrams,
        'orderId': orderId,
        'settlementId': settlementId,
        'now': now,
      },
      tx: tx,
    );
    final rows = await dbQuery(
      session,
      'SELECT price_per_kg_paise FROM price_samples '
      'WHERE material_code = @material ORDER BY id DESC LIMIT @window',
      params: {
        'material': materialCode,
        'window': priceMedianWindow,
      },
      tx: tx,
    );
    final prices = [for (final row in rows) asInt(row['price_per_kg_paise'])]
      ..sort();
    final count = prices.length;
    if (count == 0) return;
    final median = count.isOdd
        ? prices[count ~/ 2]
        : (prices[count ~/ 2 - 1] + prices[count ~/ 2]) ~/ 2;
    await dbExecute(
      session,
      'INSERT INTO price_tables (material_code, median_price_per_kg_paise, '
      'sample_count, window_size, updated_at) '
      "VALUES (@material, @median, @count, @window, @now) "
      'ON CONFLICT (material_code) DO UPDATE SET '
      'median_price_per_kg_paise = EXCLUDED.median_price_per_kg_paise, '
      'sample_count = EXCLUDED.sample_count, '
      'window_size = EXCLUDED.window_size, '
      'updated_at = EXCLUDED.updated_at',
      params: {
        'material': materialCode,
        'median': median,
        'count': count,
        'window': priceMedianWindow,
        'now': now,
      },
      tx: tx,
    );
  }

  static Future<Map<String, dynamic>> _lockLot(
    LedgerContext ctx,
    String lotId,
  ) async {
    final lot = await dbQueryOne(
      ctx.session,
      'SELECT * FROM lots WHERE lot_id = @lotId FOR UPDATE',
      params: {'lotId': lotId},
      tx: ctx.tx,
    );
    if (lot == null) {
      throw LedgerReject(RejectCode.lotNotFound, 'lot $lotId does not exist');
    }
    return lot;
  }

  static Future<void> _insertDerivedLot(
    LedgerContext ctx, {
    required String lotId,
    required String owner,
    required String sourceLotId,
    required int grams,
    required String status,
  }) async {
    await dbExecute(
      ctx.session,
      'INSERT INTO lots (lot_id, owner_actor_id, material_code, grade, '
      'contamination_bps, grams, held_grams, reserved_grams, in_transit_grams, '
      'status, source_lot_id, created_at, updated_at) '
      'SELECT @lotId, @owner, material_code, grade, contamination_bps, '
      '@grams, @grams, 0, 0, @status, @sourceLotId, @now, @now '
      'FROM lots WHERE lot_id = @sourceLotId',
      params: {
        'lotId': lotId,
        'owner': owner,
        'grams': grams,
        'status': status,
        'sourceLotId': sourceLotId,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
  }

  static int _subNonNegative(int value, int amount) {
    final result = value - amount;
    return result < 0 ? 0 : result;
  }
}
