import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'domain.dart';
import 'mappers.dart';
import 'reputation_service.dart';

class MarketService {
  static const _listingSelect =
      'SELECT l.*, lot.material_code AS material_code, '
      'lot.grade AS grade, lot.owner_actor_id AS lot_owner_actor_id '
      'FROM listings l JOIN lots lot ON lot.lot_id = l.lot_id';

  static Future<void> expireListings(
    Session session,
    Transaction tx,
    int now,
  ) async {
    await dbExecute(
      session,
      "UPDATE listings SET status = 'EXPIRED', updated_at = @now "
      "WHERE status = 'ACTIVE' AND expires_at <= @now",
      params: {'now': now},
      tx: tx,
    );
  }

  static Future<void> expireOrderRow(
    Session session,
    Transaction tx,
    Map<String, dynamic> order,
    int now,
  ) async {
    final orderId = asString(order['order_id']);
    final listingId = asString(order['listing_id']);
    final lotId = asString(order['lot_id']);
    final quantity = asInt(order['quantity_grams']);
    await dbExecute(
      session,
      'UPDATE lots SET reserved_grams = GREATEST(0, reserved_grams - @qty), '
      'updated_at = @now WHERE lot_id = @lotId',
      params: {'qty': quantity, 'now': now, 'lotId': lotId},
      tx: tx,
    );
    await dbExecute(
      session,
      'UPDATE listings SET reserved_grams = '
      'GREATEST(0, reserved_grams - @qty), updated_at = @now '
      'WHERE listing_id = @listingId',
      params: {'qty': quantity, 'now': now, 'listingId': listingId},
      tx: tx,
    );
    await dbExecute(
      session,
      "UPDATE orders SET status = 'EXPIRED', updated_at = @now "
      'WHERE order_id = @orderId',
      params: {'now': now, 'orderId': orderId},
      tx: tx,
    );
  }

  static Future<void> expireOverdueOrders(
    Session session,
    Transaction tx,
    int now,
  ) async {
    final rows = await dbQuery(
      session,
      "SELECT * FROM orders WHERE status = 'RESERVED' AND expires_at <= @now "
      'ORDER BY expires_at ASC, order_id ASC FOR UPDATE',
      params: {'now': now},
      tx: tx,
    );
    for (final order in rows) {
      await expireOrderRow(session, tx, order, now);
    }
  }

  static Future<bool> expireOrderById(
    Session session,
    String orderId, {
    int? atSeconds,
    bool onlyIfExpired = true,
  }) async {
    return session.db.transaction((tx) async {
      await advisoryLedgerLock(session, tx);
      final now = atSeconds ?? nowSeconds();
      final order = await dbQueryOne(
        session,
        'SELECT * FROM orders WHERE order_id = @orderId FOR UPDATE',
        params: {'orderId': orderId},
        tx: tx,
      );
      if (order == null) return false;
      if (asString(order['status']) != OrderStatus.reserved) return false;
      if (onlyIfExpired && asInt(order['expires_at']) > now) return false;
      await expireOrderRow(session, tx, order, now);
      return true;
    });
  }

  static Future<HandlerOutcome> handleListing(
    LedgerContext ctx,
    ListingMessage message,
  ) async {
    if (message.expiresAt <= ctx.now) {
      throw LedgerReject(
        RejectCode.expiryInPast,
        'listing expiry must be in the future',
      );
    }
    await expireListings(ctx.session, ctx.tx, ctx.now);
    final lot = await dbQueryOne(
      ctx.session,
      'SELECT * FROM lots WHERE lot_id = @lotId FOR UPDATE',
      params: {'lotId': message.lotId},
      tx: ctx.tx,
    );
    if (lot == null) {
      throw LedgerReject(RejectCode.lotNotFound, 'lot does not exist');
    }
    if (asString(lot['owner_actor_id']) != ctx.actorId) {
      throw LedgerReject(
        RejectCode.notLotOwner,
        'only the current holder of the lot can list it',
      );
    }
    if (asString(lot['status']) == LotStatus.consumed ||
        asInt(lot['grams']) <= 0) {
      throw LedgerReject(RejectCode.lotNotHeld, 'lot has no held material');
    }
    final available = await availableHeldForLot(ctx.session, ctx.tx, lot);
    if (message.quantityGrams > available) {
      throw LedgerReject(
        RejectCode.insufficientLotGrams,
        'listing quantity exceeds unreserved held grams',
      );
    }
    final existingId = await dbQueryOne(
      ctx.session,
      'SELECT listing_id FROM listings WHERE listing_id = @listingId',
      params: {'listingId': message.listingId},
      tx: ctx.tx,
    );
    if (existingId != null) {
      throw LedgerReject(RejectCode.listingExists, 'listing id already exists');
    }
    final active = await dbQueryOne(
      ctx.session,
      "SELECT listing_id FROM listings WHERE lot_id = @lotId "
      "AND status = 'ACTIVE'",
      params: {'lotId': message.lotId},
      tx: ctx.tx,
    );
    if (active != null) {
      throw LedgerReject(
        RejectCode.listingExists,
        'lot already has an active listing',
      );
    }
    await dbExecute(
      ctx.session,
      'INSERT INTO listings (listing_id, lot_id, owner_actor_id, '
      'quantity_grams, sold_grams, reserved_grams, price_per_kg_paise, '
      'expires_at, status, created_at, updated_at) '
      "VALUES (@listingId, @lotId, @actorId, @qty, 0, 0, @price, @expiresAt, 'ACTIVE', @now, @now)",
      params: {
        'listingId': message.listingId,
        'lotId': message.lotId,
        'actorId': ctx.actorId,
        'qty': message.quantityGrams,
        'price': message.pricePerKgPaise,
        'expiresAt': message.expiresAt,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    return HandlerOutcome(
      entityId: message.listingId,
      notices: [NoticeType.listingCreated],
    );
  }

  static Future<HandlerOutcome> handleOrder(
    LedgerContext ctx,
    OrderMessage message,
  ) async {
    if (message.expiresAt <= ctx.now) {
      throw LedgerReject(
        RejectCode.expiryInPast,
        'order expiry must be in the future',
      );
    }
    await expireListings(ctx.session, ctx.tx, ctx.now);
    await expireOverdueOrders(ctx.session, ctx.tx, ctx.now);

    final listing = await dbQueryOne(
      ctx.session,
      '$_listingSelect WHERE l.listing_id = @listingId FOR UPDATE OF l',
      params: {'listingId': message.listingId},
      tx: ctx.tx,
    );
    if (listing == null) {
      throw LedgerReject(RejectCode.listingNotFound, 'listing does not exist');
    }
    final listingStatus = asString(listing['status']);
    if (asInt(listing['expires_at']) <= ctx.now &&
        listingStatus == ListingStatus.active) {
      await dbExecute(
        ctx.session,
        "UPDATE listings SET status = 'EXPIRED', updated_at = @now "
        'WHERE listing_id = @listingId',
        params: {'now': ctx.now, 'listingId': message.listingId},
        tx: ctx.tx,
      );
      throw LedgerReject(RejectCode.listingExpired, 'listing has expired');
    }
    if (listingStatus == ListingStatus.expired) {
      throw LedgerReject(RejectCode.listingExpired, 'listing has expired');
    }
    if (listingStatus != ListingStatus.active) {
      throw LedgerReject(
        RejectCode.listingNotActive,
        'listing is not active',
      );
    }
    final seller = asString(listing['owner_actor_id']);
    if (seller == ctx.actorId) {
      throw LedgerReject(RejectCode.selfOrder, 'seller cannot order own lot');
    }
    final listingPrice = asInt(listing['price_per_kg_paise']);
    if (message.maxPricePerKgPaise < listingPrice) {
      throw LedgerReject(
        RejectCode.priceAboveMax,
        'listing price exceeds buyer max price',
      );
    }
    final listingAvailable =
        asInt(listing['quantity_grams']) -
        asInt(listing['sold_grams']) -
        asInt(listing['reserved_grams']);
    if (message.quantityGrams > listingAvailable) {
      throw LedgerReject(
        RejectCode.insufficientListingGrams,
        'order quantity exceeds unreserved listing quantity',
      );
    }
    final lot = await dbQueryOne(
      ctx.session,
      'SELECT * FROM lots WHERE lot_id = @lotId FOR UPDATE',
      params: {'lotId': asString(listing['lot_id'])},
      tx: ctx.tx,
    );
    if (lot == null) {
      throw LedgerReject(RejectCode.lotNotFound, 'lot does not exist');
    }
    final lotId = asString(lot['lot_id']);
    if (asString(lot['owner_actor_id']) != seller) {
      throw LedgerReject(
        RejectCode.lotOwnerChanged,
        'lot owner no longer matches listing owner',
      );
    }
    if (asString(lot['status']) == LotStatus.consumed) {
      throw LedgerReject(RejectCode.lotNotHeld, 'lot is consumed');
    }
    final lotAvailable = await availableHeldForLot(
      ctx.session,
      ctx.tx,
      lot,
    );
    if (message.quantityGrams > lotAvailable) {
      throw LedgerReject(
        RejectCode.insufficientLotGrams,
        'order quantity exceeds unreserved lot grams',
      );
    }
    final existing = await dbQueryOne(
      ctx.session,
      'SELECT order_id FROM orders WHERE order_id = @orderId',
      params: {'orderId': message.orderId},
      tx: ctx.tx,
    );
    if (existing != null) {
      throw LedgerReject(RejectCode.orderExists, 'order id already exists');
    }

    final total = amountPaise(message.quantityGrams, listingPrice);
    await dbExecute(
      ctx.session,
      'UPDATE listings SET reserved_grams = reserved_grams + @qty, '
      'updated_at = @now WHERE listing_id = @listingId',
      params: {
        'qty': message.quantityGrams,
        'now': ctx.now,
        'listingId': message.listingId,
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      'UPDATE lots SET reserved_grams = reserved_grams + @qty, '
      'updated_at = @now WHERE lot_id = @lotId',
      params: {
        'qty': message.quantityGrams,
        'now': ctx.now,
        'lotId': lotId,
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      'INSERT INTO orders (order_id, msg_id, listing_id, lot_id, '
      'buyer_actor_id, seller_actor_id, quantity_grams, price_per_kg_paise, '
      'total_paise, status, expires_at, created_at, updated_at) '
      "VALUES (@orderId, @msgId, @listingId, @lotId, @buyer, @seller, @qty, "
      "@price, @total, 'RESERVED', @expiresAt, @now, @now)",
      params: {
        'orderId': message.orderId,
        'msgId': ctx.msgId,
        'listingId': message.listingId,
        'lotId': lotId,
        'buyer': ctx.actorId,
        'seller': seller,
        'qty': message.quantityGrams,
        'price': listingPrice,
        'total': total,
        'expiresAt': message.expiresAt,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    return HandlerOutcome(
      entityId: message.orderId,
      notices: [NoticeType.orderReserved],
      scheduleOrderExpiry: (
        orderId: message.orderId,
        expiresAt: message.expiresAt,
      ),
    );
  }

  static Future<HandlerOutcome> handleOrderCancel(
    LedgerContext ctx,
    OrderCancelMessage message,
  ) async {
    final order = await dbQueryOne(
      ctx.session,
      'SELECT * FROM orders WHERE order_id = @orderId FOR UPDATE',
      params: {'orderId': message.orderId},
      tx: ctx.tx,
    );
    if (order == null) {
      throw LedgerReject(RejectCode.orderNotFound, 'order does not exist');
    }
    final buyer = asString(order['buyer_actor_id']);
    final seller = asString(order['seller_actor_id']);
    if (ctx.actorId != buyer && ctx.actorId != seller) {
      throw LedgerReject(
        RejectCode.notOrderParty,
        'only buyer or seller can cancel the order',
      );
    }
    if (asString(order['status']) != OrderStatus.reserved) {
      throw LedgerReject(
        RejectCode.orderNotCancellable,
        'only RESERVED orders can be cancelled',
      );
    }
    final quantity = asInt(order['quantity_grams']);
    await dbExecute(
      ctx.session,
      'UPDATE lots SET reserved_grams = GREATEST(0, reserved_grams - @qty), '
      'updated_at = @now WHERE lot_id = @lotId',
      params: {
        'qty': quantity,
        'now': ctx.now,
        'lotId': asString(order['lot_id']),
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      'UPDATE listings SET reserved_grams = '
      'GREATEST(0, reserved_grams - @qty), updated_at = @now '
      'WHERE listing_id = @listingId',
      params: {
        'qty': quantity,
        'now': ctx.now,
        'listingId': asString(order['listing_id']),
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      "UPDATE orders SET status = 'CANCELLED', updated_at = @now "
      'WHERE order_id = @orderId',
      params: {'now': ctx.now, 'orderId': message.orderId},
      tx: ctx.tx,
    );
    await ReputationService.adjust(
      ctx.session,
      ctx.tx,
      ctx.actorId,
      ctx.now,
      canceledDelta: 1,
    );
    return HandlerOutcome(
      entityId: message.orderId,
      notices: [NoticeType.orderCancelled],
    );
  }

  static Future<List<ListingView>> listings(
    Session session, {
    String? ownerActorId,
    int? materialCode,
    String? material,
    String? status,
    int? limit,
  }) async {
    var code = materialCode;
    if (material != null && material.trim().isNotEmpty) {
      code = materialCodeFromFilter(material);
      if (code == -1) return [];
    }
    final filters = <String>[];
    final params = <String, Object?>{};
    if (ownerActorId != null && ownerActorId.isNotEmpty) {
      filters.add('l.owner_actor_id = @owner');
      params['owner'] = ownerActorId;
    }
    if (code != null) {
      filters.add('lot.material_code = @materialCode');
      params['materialCode'] = code;
    }
    if (status != null && status.trim().isNotEmpty) {
      filters.add('l.status = @status');
      params['status'] = status.trim().toUpperCase();
    }
    params['limit'] = normalizeLimit(limit ?? 0);
    final where = filters.isEmpty ? '' : ' WHERE ${filters.join(' AND ')}';
    return session.db.transaction((tx) async {
      await advisoryLedgerLock(session, tx);
      await expireListings(session, tx, nowSeconds());
      final rows = await dbQuery(
        session,
        '$_listingSelect$where ORDER BY l.created_at DESC, l.listing_id ASC '
        'LIMIT @limit',
        params: params,
        tx: tx,
      );
      return rows.map(listingViewFromRow).toList();
    });
  }

  static Future<ListingView?> listing(Session session, String listingId) async {
    return session.db.transaction((tx) async {
      await advisoryLedgerLock(session, tx);
      await expireListings(session, tx, nowSeconds());
      final row = await dbQueryOne(
        session,
        '$_listingSelect WHERE l.listing_id = @listingId',
        params: {'listingId': listingId},
        tx: tx,
      );
      return row == null ? null : listingViewFromRow(row);
    });
  }

  static Future<List<OrderView>> orders(
    Session session, {
    String? buyerActorId,
    String? sellerActorId,
    String? status,
    String? listingId,
    int? limit,
  }) async {
    final filters = <String>[];
    final params = <String, Object?>{};
    if (buyerActorId != null && buyerActorId.isNotEmpty) {
      filters.add('buyer_actor_id = @buyer');
      params['buyer'] = buyerActorId;
    }
    if (sellerActorId != null && sellerActorId.isNotEmpty) {
      filters.add('seller_actor_id = @seller');
      params['seller'] = sellerActorId;
    }
    if (status != null && status.trim().isNotEmpty) {
      filters.add('status = @status');
      params['status'] = status.trim().toUpperCase();
    }
    if (listingId != null && listingId.isNotEmpty) {
      filters.add('listing_id = @listingId');
      params['listingId'] = listingId;
    }
    params['limit'] = normalizeLimit(limit ?? 0);
    final where = filters.isEmpty ? '' : ' WHERE ${filters.join(' AND ')}';
    return session.db.transaction((tx) async {
      await advisoryLedgerLock(session, tx);
      await expireOverdueOrders(session, tx, nowSeconds());
      final rows = await dbQuery(
        session,
        'SELECT * FROM orders$where ORDER BY created_at DESC, order_id ASC '
        'LIMIT @limit',
        params: params,
        tx: tx,
      );
      return rows.map(orderViewFromRow).toList();
    });
  }

  static Future<OrderView?> order(Session session, String orderId) async {
    await expireOrderById(session, orderId);
    final row = await dbQueryOne(
      session,
      'SELECT * FROM orders WHERE order_id = @orderId',
      params: {'orderId': orderId},
    );
    return row == null ? null : orderViewFromRow(row);
  }

  static Future<List<PriceTableView>> priceTables(Session session) async {
    final rows = await dbQuery(
      session,
      'SELECT * FROM price_tables ORDER BY material_code ASC',
    );
    return rows.map(priceTableViewFromRow).toList();
  }

  static Future<PriceTableView?> priceTable(
    Session session,
    int materialCode,
  ) async {
    final row = await dbQueryOne(
      session,
      'SELECT * FROM price_tables WHERE material_code = @code',
      params: {'code': materialCode},
    );
    return row == null ? null : priceTableViewFromRow(row);
  }

  static Future<List<SettlementView>> settlements(
    Session session, {
    String? buyerActorId,
    String? sellerActorId,
    String? orderId,
    int? limit,
  }) async {
    final filters = <String>[];
    final params = <String, Object?>{};
    if (buyerActorId != null && buyerActorId.isNotEmpty) {
      filters.add('buyer_actor_id = @buyer');
      params['buyer'] = buyerActorId;
    }
    if (sellerActorId != null && sellerActorId.isNotEmpty) {
      filters.add('seller_actor_id = @seller');
      params['seller'] = sellerActorId;
    }
    if (orderId != null && orderId.isNotEmpty) {
      filters.add('order_id = @orderId');
      params['orderId'] = orderId;
    }
    params['limit'] = normalizeLimit(limit ?? 0);
    final where = filters.isEmpty ? '' : ' WHERE ${filters.join(' AND ')}';
    final rows = await dbQuery(
      session,
      'SELECT * FROM settlements$where ORDER BY created_at DESC, '
      'settlement_id ASC LIMIT @limit',
      params: params,
    );
    return rows.map(settlementViewFromRow).toList();
  }

  static Future<SettlementView?> settlement(
    Session session,
    String settlementId,
  ) async {
    final row = await dbQueryOne(
      session,
      'SELECT * FROM settlements WHERE settlement_id = @id',
      params: {'id': settlementId},
    );
    return row == null ? null : settlementViewFromRow(row);
  }

  static Future<SettlementView?> settlementForOrder(
    Session session,
    String orderId,
  ) async {
    final row = await dbQueryOne(
      session,
      'SELECT * FROM settlements WHERE order_id = @orderId',
      params: {'orderId': orderId},
    );
    return row == null ? null : settlementViewFromRow(row);
  }
}
