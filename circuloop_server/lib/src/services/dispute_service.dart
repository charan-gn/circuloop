import 'dart:io';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'domain.dart';
import 'mappers.dart';
import 'settlement_service.dart';

class DisputeService {
  static String? configuredArbiter(Session session) {
    final env = Platform.environment['CIRCULOOP_ARBITER_ACTOR_ID'];
    final raw = (env != null && env.trim().isNotEmpty)
        ? env.trim()
        : (session.passwords['arbiterActorId'] ?? '').trim();
    if (raw.isEmpty || raw.startsWith('REPLACE_WITH')) return null;
    return raw.toLowerCase();
  }

  static Future<DisputeView> openAutomatic(
    LedgerContext ctx, {
    required Map<String, dynamic> order,
    required Map<String, dynamic> transfer,
    required int receivedGrams,
    required int shortfallGrams,
  }) async {
    final orderId = asString(order['order_id']);
    final disputeId = deterministicId('dispute', 'auto:$orderId');
    final evidence = sha256Hex(
      'auto-weight:$orderId:$receivedGrams:$shortfallGrams',
    ).substring(0, 32);
    await dbExecute(
      ctx.session,
      'INSERT INTO disputes (dispute_id, order_id, opened_by_actor_id, '
      'reason_code, claimed_grams, evidence_hash, status, auto_opened, '
      'received_grams, msg_id, created_at, updated_at, version) '
      "VALUES (@disputeId, @orderId, @openedBy, @reason, @claimed, @evidence, "
      "'OPEN', TRUE, @received, @msgId, @now, @now, 1)",
      params: {
        'disputeId': disputeId,
        'orderId': orderId,
        'openedBy': ctx.actorId,
        'reason': DisputeReason.weight,
        'claimed': shortfallGrams,
        'evidence': evidence,
        'received': receivedGrams,
        'msgId': ctx.msgId,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      "UPDATE lot_transfers SET status = 'DISPUTED', updated_at = @now "
      'WHERE transfer_id = @transferId',
      params: {
        'now': ctx.now,
        'transferId': asString(transfer['transfer_id']),
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      "UPDATE orders SET status = 'DISPUTED', dispute_id = @disputeId, "
      'updated_at = @now WHERE order_id = @orderId',
      params: {
        'disputeId': disputeId,
        'now': ctx.now,
        'orderId': orderId,
      },
      tx: ctx.tx,
    );
    final row = await _getRow(ctx.session, ctx.tx, disputeId);
    return disputeViewFromRow(row!);
  }

  static Future<HandlerOutcome> handleExplicit(
    LedgerContext ctx,
    DisputeMessage message,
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
        'only the buyer or seller can open a dispute',
      );
    }
    final status = asString(order['status']);
    if (status == OrderStatus.disputed) {
      throw LedgerReject(
        RejectCode.disputeExists,
        'order already has an open dispute',
      );
    }
    if (status != OrderStatus.reserved && status != OrderStatus.inTransit) {
      throw LedgerReject(
        RejectCode.orderNotDisputable,
        'only RESERVED or IN_TRANSIT orders can be disputed',
      );
    }
    if (!DisputeReason.allowed.contains(message.reasonCode)) {
      throw LedgerReject(
        RejectCode.badReasonCode,
        'reason code must be 1 (weight), 2 (quality), 3 (non-delivery) or 4 (other)',
      );
    }
    final orderQty = asInt(order['quantity_grams']);
    if (message.claimedGrams > orderQty) {
      throw LedgerReject(
        RejectCode.claimedExceedsOrder,
        'claimed grams exceed the ordered grams',
      );
    }
    final existingById = await dbQueryOne(
      ctx.session,
      'SELECT dispute_id FROM disputes WHERE dispute_id = @disputeId',
      params: {'disputeId': message.disputeId},
      tx: ctx.tx,
    );
    if (existingById != null) {
      throw LedgerReject(RejectCode.disputeExists, 'dispute id already exists');
    }
    final openForOrder = await dbQueryOne(
      ctx.session,
      "SELECT dispute_id FROM disputes WHERE order_id = @orderId "
      "AND status = 'OPEN'",
      params: {'orderId': message.orderId},
      tx: ctx.tx,
    );
    if (openForOrder != null) {
      throw LedgerReject(
        RejectCode.disputeExists,
        'order already has an open dispute',
      );
    }

    await dbExecute(
      ctx.session,
      'INSERT INTO disputes (dispute_id, order_id, opened_by_actor_id, '
      'reason_code, claimed_grams, evidence_hash, status, auto_opened, '
      'received_grams, msg_id, created_at, updated_at, version) '
      "VALUES (@disputeId, @orderId, @openedBy, @reason, @claimed, @evidence, "
      "'OPEN', FALSE, NULL, @msgId, @now, @now, 1)",
      params: {
        'disputeId': message.disputeId,
        'orderId': message.orderId,
        'openedBy': ctx.actorId,
        'reason': message.reasonCode,
        'claimed': message.claimedGrams,
        'evidence': message.evidenceHash,
        'msgId': ctx.msgId,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      "UPDATE orders SET status = 'DISPUTED', dispute_id = @disputeId, "
      'updated_at = @now WHERE order_id = @orderId',
      params: {
        'disputeId': message.disputeId,
        'now': ctx.now,
        'orderId': message.orderId,
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      "UPDATE lot_transfers SET status = 'DISPUTED', updated_at = @now "
      "WHERE order_id = @orderId AND status = 'IN_TRANSIT'",
      params: {'now': ctx.now, 'orderId': message.orderId},
      tx: ctx.tx,
    );
    return HandlerOutcome(
      entityId: message.disputeId,
      notices: [NoticeType.disputeOpened],
      changedDisputeIds: [message.disputeId],
    );
  }

  static Future<HandlerOutcome> handleResolve(
    LedgerContext ctx,
    DisputeResolveMessage message,
  ) async {
    final arbiter = configuredArbiter(ctx.session);
    if (arbiter == null) {
      throw LedgerReject(
        RejectCode.arbiterNotConfigured,
        'no arbiter actor id is configured on the server',
      );
    }
    if (ctx.actorId != arbiter) {
      throw LedgerReject(
        RejectCode.notArbiter,
        'only the configured arbiter can resolve disputes',
      );
    }
    final dispute = await dbQueryOne(
      ctx.session,
      'SELECT * FROM disputes WHERE dispute_id = @disputeId FOR UPDATE',
      params: {'disputeId': message.disputeId},
      tx: ctx.tx,
    );
    if (dispute == null) {
      throw LedgerReject(RejectCode.disputeNotFound, 'dispute does not exist');
    }
    if (asString(dispute['status']) != DisputeStatus.open) {
      throw LedgerReject(
        RejectCode.disputeNotOpen,
        'dispute is not open',
      );
    }
    final order = await dbQueryOne(
      ctx.session,
      'SELECT * FROM orders WHERE order_id = @orderId FOR UPDATE',
      params: {'orderId': asString(dispute['order_id'])},
      tx: ctx.tx,
    );
    if (order == null) {
      throw LedgerReject(RejectCode.orderNotFound, 'order does not exist');
    }
    if (asString(order['status']) != OrderStatus.disputed) {
      throw LedgerReject(
        RejectCode.orderNotDisputable,
        'order is not in DISPUTED state',
      );
    }

    await SettlementService.resolveDispute(
      ctx,
      dispute: dispute,
      order: order,
      awardBuyerGrams: message.awardBuyerGrams,
      awardSellerGrams: message.awardSellerGrams,
    );

    await dbExecute(
      ctx.session,
      "UPDATE disputes SET status = 'RESOLVED', award_buyer_grams = @buyer, "
      'award_seller_grams = @seller, resolved_by_actor_id = @arbiter, '
      'resolved_at = @now, resolution_msg_id = @msgId, version = version + 1, '
      'updated_at = @now WHERE dispute_id = @disputeId',
      params: {
        'buyer': message.awardBuyerGrams,
        'seller': message.awardSellerGrams,
        'arbiter': ctx.actorId,
        'now': ctx.now,
        'msgId': ctx.msgId,
        'disputeId': message.disputeId,
      },
      tx: ctx.tx,
    );
    final settlementId = deterministicId(
      'settlement',
      'order:${asString(order['order_id'])}',
    );
    await dbExecute(
      ctx.session,
      "UPDATE orders SET status = 'RESOLVED', settlement_id = @sid, "
      'updated_at = @now WHERE order_id = @orderId',
      params: {
        'sid': settlementId,
        'now': ctx.now,
        'orderId': asString(order['order_id']),
      },
      tx: ctx.tx,
    );

    return HandlerOutcome(
      entityId: message.disputeId,
      notices: [NoticeType.disputeResolved],
      changedDisputeIds: [message.disputeId],
    );
  }

  static Future<Map<String, dynamic>?> _getRow(
    Session session,
    Transaction? tx,
    String disputeId,
  ) {
    return dbQueryOne(
      session,
      'SELECT * FROM disputes WHERE dispute_id = @disputeId',
      params: {'disputeId': disputeId},
      tx: tx,
    );
  }

  static Future<DisputeView?> get(Session session, String disputeId) async {
    final row = await _getRow(session, null, disputeId);
    return row == null ? null : disputeViewFromRow(row);
  }

  static Future<List<DisputeView>> list(
    Session session, {
    String? orderId,
    String? status,
    String? openedByActorId,
    int? limit,
  }) async {
    final filters = <String>[];
    final params = <String, Object?>{};
    if (orderId != null && orderId.isNotEmpty) {
      filters.add('order_id = @orderId');
      params['orderId'] = orderId;
    }
    if (status != null && status.trim().isNotEmpty) {
      filters.add('status = @status');
      params['status'] = status.trim().toUpperCase();
    }
    if (openedByActorId != null && openedByActorId.isNotEmpty) {
      filters.add('opened_by_actor_id = @openedBy');
      params['openedBy'] = openedByActorId;
    }
    params['limit'] = normalizeLimit(limit ?? 0);
    final where = filters.isEmpty ? '' : ' WHERE ${filters.join(' AND ')}';
    final rows = await dbQuery(
      session,
      'SELECT * FROM disputes$where ORDER BY created_at DESC, dispute_id ASC '
      'LIMIT @limit',
      params: params,
    );
    return rows.map(disputeViewFromRow).toList();
  }

  /// Snapshot of recent disputes followed by live updates. The subscription is
  /// created before the snapshot query so updates emitted during the query are
  /// buffered, and versions are deduplicated.
  static Stream<DisputeView> watch(Session session) async* {
    final updates = session.messages.createStream<DisputeView>(
      disputeWatchChannel,
    );
    final seenVersions = <String, int>{};
    final snapshot = await list(session, limit: 500);
    for (final dispute in snapshot) {
      seenVersions[dispute.disputeId] = dispute.version;
      yield dispute;
    }
    await for (final update in updates) {
      final seen = seenVersions[update.disputeId] ?? 0;
      if (update.version <= seen) continue;
      seenVersions[update.disputeId] = update.version;
      yield update;
    }
  }
}
