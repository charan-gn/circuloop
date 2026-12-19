import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'dispute_service.dart';
import 'domain.dart';
import 'mappers.dart';
import 'settlement_service.dart';

class LotService {
  static Future<Map<String, dynamic>> _lockLot(
    LedgerContext ctx,
    String lotId, {
    String? pendingDependency,
  }) async {
    final lot = await dbQueryOne(
      ctx.session,
      'SELECT * FROM lots WHERE lot_id = @lotId FOR UPDATE',
      params: {'lotId': lotId},
      tx: ctx.tx,
    );
    if (lot == null) {
      if (pendingDependency != null) {
        throw LedgerPending(pendingDependency);
      }
      throw LedgerReject(RejectCode.lotNotFound, 'lot $lotId does not exist');
    }
    return lot;
  }

  static void _requireOwner(Map<String, dynamic> lot, String actorId) {
    if (asString(lot['owner_actor_id']) != actorId) {
      throw LedgerReject(
        RejectCode.notLotOwner,
        'only the current holder of the lot can do this',
      );
    }
  }

  static void _requireLive(Map<String, dynamic> lot) {
    if (asString(lot['status']) == LotStatus.consumed ||
        asInt(lot['grams']) <= 0) {
      throw LedgerReject(RejectCode.lotNotHeld, 'lot has no held material');
    }
  }

  static Future<HandlerOutcome> handleCreate(
    LedgerContext ctx,
    LotCreateMessage message,
  ) async {
    final existing = await dbQueryOne(
      ctx.session,
      'SELECT lot_id FROM lots WHERE lot_id = @lotId',
      params: {'lotId': message.lotId},
      tx: ctx.tx,
    );
    if (existing != null) {
      throw LedgerReject(RejectCode.lotExists, 'lot id already exists');
    }
    await dbExecute(
      ctx.session,
      'INSERT INTO lots (lot_id, owner_actor_id, material_code, grade, '
      'contamination_bps, grams, held_grams, reserved_grams, in_transit_grams, '
      'status, source_lot_id, created_at, updated_at) '
      'VALUES (@lotId, @actorId, @material, @grade, @contamination, @grams, '
      "@grams, 0, 0, 'HELD', NULL, @now, @now)",
      params: {
        'lotId': message.lotId,
        'actorId': ctx.actorId,
        'material': message.materialCode,
        'grade': message.grade,
        'contamination': message.contaminationBps,
        'grams': message.grams,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    return HandlerOutcome(
      entityId: message.lotId,
      notices: [NoticeType.lotCreated],
    );
  }

  static Future<HandlerOutcome> handleHandover(
    LedgerContext ctx,
    LotHandoverMessage message,
  ) async {
    final lot = await _lockLot(
      ctx,
      message.lotId,
      pendingDependency: 'lot:${message.lotId}',
    );
    _requireOwner(lot, ctx.actorId);
    _requireLive(lot);
    final recipient = await dbQueryOne(
      ctx.session,
      'SELECT actor_id FROM actors WHERE actor_id = @actorId',
      params: {'actorId': message.toActorId},
      tx: ctx.tx,
    );
    if (recipient == null) {
      throw LedgerReject(
        RejectCode.unknownActor,
        'handover recipient is not registered',
      );
    }

    // A seller may ship grams that are reserved for a matching order. Other
    // handovers can only move unreserved held grams.
    final order = await dbQueryOne(
      ctx.session,
      'SELECT * FROM orders WHERE lot_id = @lotId '
      "AND seller_actor_id = @seller AND buyer_actor_id = @buyer "
      "AND status = 'RESERVED' AND quantity_grams = @grams "
      'AND expires_at > @now '
      'ORDER BY expires_at ASC, order_id ASC LIMIT 1 FOR UPDATE',
      params: {
        'lotId': message.lotId,
        'seller': ctx.actorId,
        'buyer': message.toActorId,
        'grams': message.grams,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    final movable = order != null
        ? asInt(lot['held_grams'])
        : await availableHeldForLot(ctx.session, ctx.tx, lot);
    if (message.grams > movable) {
      throw LedgerReject(
        RejectCode.insufficientAvailableGrams,
        order != null
            ? 'handover exceeds the held grams of the lot'
            : 'handover exceeds unreserved held grams',
      );
    }

    await dbExecute(
      ctx.session,
      'UPDATE lots SET held_grams = held_grams - @grams, '
      'in_transit_grams = in_transit_grams + @grams, updated_at = @now '
      'WHERE lot_id = @lotId',
      params: {
        'grams': message.grams,
        'now': ctx.now,
        'lotId': message.lotId,
      },
      tx: ctx.tx,
    );

    final transferId = deterministicId('transfer', ctx.msgId);
    await dbExecute(
      ctx.session,
      'INSERT INTO lot_transfers (transfer_id, msg_id, lot_id, from_actor_id, '
      'to_actor_id, grams, status, order_id, created_at, updated_at) '
      "VALUES (@transferId, @msgId, @lotId, @fromActor, @toActor, @grams, "
      "'IN_TRANSIT', NULL, @now, @now)",
      params: {
        'transferId': transferId,
        'msgId': ctx.msgId,
        'lotId': message.lotId,
        'fromActor': ctx.actorId,
        'toActor': message.toActorId,
        'grams': message.grams,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );

    final notices = <String>[NoticeType.lotHandoverRecorded];
    if (order != null) {
      final orderId = asString(order['order_id']);
      await dbExecute(
        ctx.session,
        'UPDATE lot_transfers SET order_id = @orderId, updated_at = @now '
        'WHERE transfer_id = @transferId',
        params: {
          'orderId': orderId,
          'now': ctx.now,
          'transferId': transferId,
        },
        tx: ctx.tx,
      );
      await dbExecute(
        ctx.session,
        "UPDATE orders SET status = 'IN_TRANSIT', updated_at = @now "
        'WHERE order_id = @orderId',
        params: {'now': ctx.now, 'orderId': orderId},
        tx: ctx.tx,
      );
      notices.add(NoticeType.orderInTransit);
    }

    return HandlerOutcome(
      entityId: message.lotId,
      notices: notices,
      changedDisputeIds: const [],
    );
  }

  static Future<HandlerOutcome> handleReceive(
    LedgerContext ctx,
    LotReceiveMessage message,
  ) async {
    if (message.orderId != null) {
      return _receiveForOrder(ctx, message, message.orderId!);
    }
    return _receiveDirect(ctx, message);
  }

  static Future<HandlerOutcome> _receiveDirect(
    LedgerContext ctx,
    LotReceiveMessage message,
  ) async {
    final lot = await _lockLot(
      ctx,
      message.lotId,
      pendingDependency: 'lot:${message.lotId}',
    );
    final transfer = await dbQueryOne(
      ctx.session,
      'SELECT * FROM lot_transfers WHERE lot_id = @lotId '
      'AND from_actor_id = @fromActor AND to_actor_id = @toActor '
      "AND order_id IS NULL AND status = 'IN_TRANSIT' "
      'ORDER BY created_at ASC, transfer_id ASC LIMIT 1 FOR UPDATE',
      params: {
        'lotId': message.lotId,
        'fromActor': message.fromActorId,
        'toActor': ctx.actorId,
      },
      tx: ctx.tx,
    );
    if (transfer == null) {
      throw LedgerPending(
        'handover:${message.lotId}:${message.fromActorId}:${ctx.actorId}',
      );
    }
    final pending = asInt(transfer['grams']);
    if (message.grams > pending) {
      throw LedgerReject(
        RejectCode.receivedExceedsHandover,
        'received grams exceed the pending handover',
      );
    }

    _requireOwner(lot, message.fromActorId);
    _requireLive(lot);
    if (asInt(lot['in_transit_grams']) < message.grams) {
      throw LedgerReject(
        RejectCode.noPendingTransfer,
        'lot has insufficient in-transit grams',
      );
    }

    final transferId = asString(transfer['transfer_id']);
    final wholeLot =
        message.grams == asInt(lot['grams']) &&
        asInt(lot['reserved_grams']) == 0 &&
        asInt(lot['in_transit_grams']) == message.grams;

    if (wholeLot) {
      await dbExecute(
        ctx.session,
        'UPDATE lots SET owner_actor_id = @toActor, '
        'held_grams = held_grams + @grams, '
        'in_transit_grams = in_transit_grams - @grams, updated_at = @now '
        'WHERE lot_id = @lotId',
        params: {
          'toActor': ctx.actorId,
          'grams': message.grams,
          'now': ctx.now,
          'lotId': message.lotId,
        },
        tx: ctx.tx,
      );
      await dbExecute(
        ctx.session,
        "UPDATE lot_transfers SET status = 'RECEIVED', grams = 0, "
        'updated_at = @now WHERE transfer_id = @transferId',
        params: {'now': ctx.now, 'transferId': transferId},
        tx: ctx.tx,
      );
      return HandlerOutcome(
        entityId: message.lotId,
        notices: [NoticeType.lotReceived],
      );
    }

    await dbExecute(
      ctx.session,
      'UPDATE lots SET grams = grams - @grams, '
      'in_transit_grams = in_transit_grams - @grams, updated_at = @now '
      'WHERE lot_id = @lotId',
      params: {
        'grams': message.grams,
        'now': ctx.now,
        'lotId': message.lotId,
      },
      tx: ctx.tx,
    );
    final childLotId = deterministicId('lot', 'rcv:${ctx.msgId}');
    final parentStatus = asString(lot['status']);
    await dbExecute(
      ctx.session,
      'INSERT INTO lots (lot_id, owner_actor_id, material_code, grade, '
      'contamination_bps, grams, held_grams, reserved_grams, in_transit_grams, '
      'status, source_lot_id, created_at, updated_at) '
      'SELECT @childLotId, @toActor, material_code, grade, contamination_bps, '
      '@grams, @grams, 0, 0, @status, @parentLotId, @now, @now '
      'FROM lots WHERE lot_id = @parentLotId',
      params: {
        'childLotId': childLotId,
        'toActor': ctx.actorId,
        'grams': message.grams,
        'status': parentStatus,
        'parentLotId': message.lotId,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      'UPDATE lot_transfers SET grams = grams - @grams, '
      "status = CASE WHEN grams = @grams THEN 'RECEIVED' ELSE 'IN_TRANSIT' END, "
      'updated_at = @now WHERE transfer_id = @transferId',
      params: {
        'grams': message.grams,
        'now': ctx.now,
        'transferId': transferId,
      },
      tx: ctx.tx,
    );
    return HandlerOutcome(
      entityId: childLotId,
      notices: [NoticeType.lotReceived],
    );
  }

  static Future<HandlerOutcome> _receiveForOrder(
    LedgerContext ctx,
    LotReceiveMessage message,
    String orderId,
  ) async {
    final order = await dbQueryOne(
      ctx.session,
      'SELECT * FROM orders WHERE order_id = @orderId FOR UPDATE',
      params: {'orderId': orderId},
      tx: ctx.tx,
    );
    if (order == null) {
      throw LedgerReject(RejectCode.orderNotFound, 'order does not exist');
    }
    if (asString(order['buyer_actor_id']) != ctx.actorId) {
      throw LedgerReject(
        RejectCode.notOrderBuyer,
        'only the buyer named in the order can receive it',
      );
    }
    if (asString(order['lot_id']) != message.lotId ||
        asString(order['seller_actor_id']) != message.fromActorId) {
      throw LedgerReject(
        RejectCode.transferOrderMismatch,
        'receive lot or sender does not match the order',
      );
    }
    final status = asString(order['status']);
    if (status == OrderStatus.disputed) {
      throw LedgerReject(
        RejectCode.orderDisputed,
        'order already has an open dispute',
      );
    }
    if (status == OrderStatus.settled) {
      throw LedgerReject(
        RejectCode.orderAlreadySettled,
        'order is already settled',
      );
    }
    if (status == OrderStatus.reserved) {
      throw LedgerReject(
        RejectCode.orderNotInTransit,
        'seller has not handed over the order yet',
      );
    }
    if (status != OrderStatus.inTransit) {
      throw LedgerReject(
        RejectCode.orderNotFoundOrWrongState,
        'order is not awaiting delivery',
      );
    }

    final transfer = await dbQueryOne(
      ctx.session,
      'SELECT * FROM lot_transfers WHERE order_id = @orderId '
      'ORDER BY created_at DESC, transfer_id DESC LIMIT 1 FOR UPDATE',
      params: {'orderId': orderId},
      tx: ctx.tx,
    );
    if (transfer == null) {
      throw LedgerReject(
        RejectCode.noPendingTransfer,
        'order has no handover transfer',
      );
    }
    final transferStatus = asString(transfer['status']);
    if (transferStatus == TransferStatus.disputed) {
      throw LedgerReject(
        RejectCode.orderDisputed,
        'order already has an open dispute',
      );
    }
    if (transferStatus != TransferStatus.inTransit) {
      throw LedgerReject(
        RejectCode.noPendingTransfer,
        'order transfer is not in transit',
      );
    }
    if (asString(transfer['lot_id']) != message.lotId ||
        asString(transfer['from_actor_id']) != message.fromActorId ||
        asString(transfer['to_actor_id']) != ctx.actorId) {
      throw LedgerReject(
        RejectCode.transferOrderMismatch,
        'receive message does not match the order transfer',
      );
    }
    final expected = asInt(transfer['grams']);
    if (message.grams > expected) {
      throw LedgerReject(
        RejectCode.receivedExceedsHandover,
        'received grams exceed the handed-over quantity',
      );
    }

    final shortfall = expected - message.grams;
    final beyondTolerance = shortfall * 10000 > expected * deliveryToleranceBps;
    if (beyondTolerance) {
      final dispute = await DisputeService.openAutomatic(
        ctx,
        order: order,
        transfer: transfer,
        receivedGrams: message.grams,
        shortfallGrams: shortfall,
      );
      return HandlerOutcome(
        entityId: orderId,
        notices: [NoticeType.disputeOpened],
        changedDisputeIds: [dispute.disputeId],
      );
    }

    await SettlementService.settleOrder(
      ctx,
      order: order,
      transfer: transfer,
      settledGrams: message.grams,
    );
    return HandlerOutcome(
      entityId: orderId,
      notices: [NoticeType.settlementCompleted],
    );
  }

  static Future<HandlerOutcome> handleSplit(
    LedgerContext ctx,
    LotSplitMessage message,
  ) async {
    final lot = await _lockLot(
      ctx,
      message.lotId,
      pendingDependency: 'lot:${message.lotId}',
    );
    _requireOwner(lot, ctx.actorId);
    _requireLive(lot);
    if (message.grams > await availableHeldForLot(ctx.session, ctx.tx, lot)) {
      throw LedgerReject(
        RejectCode.insufficientAvailableGrams,
        'split exceeds unreserved held grams',
      );
    }
    final childExists = await dbQueryOne(
      ctx.session,
      'SELECT lot_id FROM lots WHERE lot_id = @lotId',
      params: {'lotId': message.childLotId},
      tx: ctx.tx,
    );
    if (childExists != null) {
      throw LedgerReject(RejectCode.lotExists, 'child lot id already exists');
    }
    final parentStatus = asString(lot['status']);
    await dbExecute(
      ctx.session,
      'UPDATE lots SET grams = grams - @grams, '
      'held_grams = held_grams - @grams, '
      "status = CASE WHEN grams - @grams = 0 THEN 'CONSUMED' ELSE status END, "
      'updated_at = @now WHERE lot_id = @lotId',
      params: {
        'grams': message.grams,
        'now': ctx.now,
        'lotId': message.lotId,
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      'INSERT INTO lots (lot_id, owner_actor_id, material_code, grade, '
      'contamination_bps, grams, held_grams, reserved_grams, in_transit_grams, '
      'status, source_lot_id, created_at, updated_at) '
      'SELECT @childLotId, @actorId, material_code, grade, contamination_bps, '
      '@grams, @grams, 0, 0, @status, @parentLotId, @now, @now '
      'FROM lots WHERE lot_id = @parentLotId',
      params: {
        'childLotId': message.childLotId,
        'actorId': ctx.actorId,
        'grams': message.grams,
        'status': parentStatus,
        'parentLotId': message.lotId,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    return HandlerOutcome(
      entityId: message.childLotId,
      notices: [NoticeType.lotSplit],
    );
  }

  static Future<HandlerOutcome> handleMerge(
    LedgerContext ctx,
    LotMergeMessage message,
  ) async {
    final parent1 = await _lockLot(
      ctx,
      message.parent1LotId,
      pendingDependency: 'lot:${message.parent1LotId}',
    );
    final parent2 = await _lockLot(
      ctx,
      message.parent2LotId,
      pendingDependency: 'lot:${message.parent2LotId}',
    );
    _requireOwner(parent1, ctx.actorId);
    _requireOwner(parent2, ctx.actorId);
    _requireLive(parent1);
    _requireLive(parent2);
    for (final parent in [parent1, parent2]) {
      if (asInt(parent['reserved_grams']) > 0 ||
          asInt(parent['in_transit_grams']) > 0) {
        throw LedgerReject(
          RejectCode.lotNotHeld,
          'parent lots must have no reserved or in-transit grams',
        );
      }
    }
    if (asInt(parent1['material_code']) != asInt(parent2['material_code']) ||
        asInt(parent1['grade']) != asInt(parent2['grade'])) {
      throw LedgerReject(
        RejectCode.materialMismatch,
        'merge requires the same material and grade',
      );
    }
    final total = asInt(parent1['grams']) + asInt(parent2['grams']);
    if (message.grams != total) {
      throw LedgerReject(
        RejectCode.mergeGramsMismatch,
        'output grams must equal the sum of parent grams',
      );
    }
    final exists = await dbQueryOne(
      ctx.session,
      'SELECT lot_id FROM lots WHERE lot_id = @lotId',
      params: {'lotId': message.outputLotId},
      tx: ctx.tx,
    );
    if (exists != null) {
      throw LedgerReject(RejectCode.lotExists, 'output lot id exists');
    }
    final contamination =
        (asInt(parent1['contamination_bps']) * asInt(parent1['grams']) +
            asInt(parent2['contamination_bps']) * asInt(parent2['grams'])) ~/
        total;
    final outputStatus =
        asString(parent1['status']) == LotStatus.processed &&
            asString(parent2['status']) == LotStatus.processed
        ? LotStatus.processed
        : LotStatus.held;
    await dbExecute(
      ctx.session,
      "UPDATE lots SET grams = 0, held_grams = 0, reserved_grams = 0, "
      "in_transit_grams = 0, status = 'CONSUMED', updated_at = @now "
      'WHERE lot_id IN (@p1, @p2)',
      params: {
        'now': ctx.now,
        'p1': message.parent1LotId,
        'p2': message.parent2LotId,
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      'INSERT INTO lots (lot_id, owner_actor_id, material_code, grade, '
      'contamination_bps, grams, held_grams, reserved_grams, in_transit_grams, '
      'status, source_lot_id, created_at, updated_at) '
      "VALUES (@outId, @actorId, @material, @grade, @contamination, @grams, "
      "@grams, 0, 0, @status, @p1, @now, @now)",
      params: {
        'outId': message.outputLotId,
        'actorId': ctx.actorId,
        'material': asInt(parent1['material_code']),
        'grade': asInt(parent1['grade']),
        'contamination': contamination,
        'grams': message.grams,
        'status': outputStatus,
        'p1': message.parent1LotId,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    return HandlerOutcome(
      entityId: message.outputLotId,
      notices: [NoticeType.lotMerged],
    );
  }

  static Future<HandlerOutcome> handleProcess(
    LedgerContext ctx,
    LotProcessMessage message,
  ) async {
    final input = await _lockLot(
      ctx,
      message.inputLotId,
      pendingDependency: 'lot:${message.inputLotId}',
    );
    _requireOwner(input, ctx.actorId);
    _requireLive(input);
    if (message.inputGrams >
        await availableHeldForLot(ctx.session, ctx.tx, input)) {
      throw LedgerReject(
        RejectCode.insufficientAvailableGrams,
        'processing input exceeds unreserved held grams',
      );
    }
    final exists = await dbQueryOne(
      ctx.session,
      'SELECT lot_id FROM lots WHERE lot_id = @lotId',
      params: {'lotId': message.outputLotId},
      tx: ctx.tx,
    );
    if (exists != null) {
      throw LedgerReject(RejectCode.lotExists, 'output lot id exists');
    }
    final expectedOutput = message.inputGrams * message.yieldBps ~/ 10000;
    if (expectedOutput <= 0 || message.outputGrams != expectedOutput) {
      throw LedgerReject(
        RejectCode.yieldMismatch,
        'output grams must equal floor(inputGrams * yieldBps / 10000)',
      );
    }
    await dbExecute(
      ctx.session,
      'UPDATE lots SET grams = grams - @inputGrams, '
      'held_grams = held_grams - @inputGrams, '
      "status = CASE WHEN grams - @inputGrams = 0 THEN 'CONSUMED' ELSE status END, "
      'updated_at = @now WHERE lot_id = @lotId',
      params: {
        'inputGrams': message.inputGrams,
        'now': ctx.now,
        'lotId': message.inputLotId,
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      'INSERT INTO lots (lot_id, owner_actor_id, material_code, grade, '
      'contamination_bps, grams, held_grams, reserved_grams, in_transit_grams, '
      'status, source_lot_id, created_at, updated_at) '
      'SELECT @outId, @actorId, material_code, grade, contamination_bps, '
      "@outputGrams, @outputGrams, 0, 0, 'PROCESSED', @inputLotId, @now, @now "
      'FROM lots WHERE lot_id = @inputLotId',
      params: {
        'outId': message.outputLotId,
        'actorId': ctx.actorId,
        'outputGrams': message.outputGrams,
        'inputLotId': message.inputLotId,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    return HandlerOutcome(
      entityId: message.outputLotId,
      notices: [NoticeType.lotProcessed],
    );
  }

  static Future<List<LotView>> lots(
    Session session, {
    String? ownerActorId,
    String? status,
    int? materialCode,
    String? material,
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
    if (status != null && status.trim().isNotEmpty) {
      filters.add('l.status = @status');
      params['status'] = status.trim().toUpperCase();
    }
    if (code != null) {
      filters.add('l.material_code = @materialCode');
      params['materialCode'] = code;
    }
    params['limit'] = normalizeLimit(limit ?? 0);
    final where = filters.isEmpty ? '' : ' WHERE ${filters.join(' AND ')}';
    final rows = await dbQuery(
      session,
      'SELECT l.*, COALESCE((SELECT SUM(t.grams) FROM lot_transfers t '
      'WHERE t.lot_id = l.lot_id AND t.order_id IS NULL '
      "AND t.status = 'IN_TRANSIT'), 0) AS direct_in_transit_grams "
      'FROM lots l$where ORDER BY l.created_at DESC, l.lot_id ASC '
      'LIMIT @limit',
      params: params,
    );
    return rows.map(lotViewFromRow).toList();
  }

  static Future<LotView?> lot(Session session, String lotId) async {
    final row = await dbQueryOne(
      session,
      'SELECT l.*, COALESCE((SELECT SUM(t.grams) FROM lot_transfers t '
      'WHERE t.lot_id = l.lot_id AND t.order_id IS NULL '
      "AND t.status = 'IN_TRANSIT'), 0) AS direct_in_transit_grams "
      'FROM lots l WHERE l.lot_id = @lotId',
      params: {'lotId': lotId},
    );
    return row == null ? null : lotViewFromRow(row);
  }

  static Future<List<LotView>> lotsHeldBy(
    Session session,
    String actorId, {
    int? limit,
  }) async {
    final rows = await dbQuery(
      session,
      'SELECT l.*, COALESCE((SELECT SUM(t.grams) FROM lot_transfers t '
      'WHERE t.lot_id = l.lot_id AND t.order_id IS NULL '
      "AND t.status = 'IN_TRANSIT'), 0) AS direct_in_transit_grams "
      'FROM lots l WHERE l.owner_actor_id = @actorId AND l.grams > 0 '
      'ORDER BY l.created_at DESC, l.lot_id ASC LIMIT @limit',
      params: {
        'actorId': actorId,
        'limit': normalizeLimit(limit ?? 0),
      },
    );
    return rows.map(lotViewFromRow).toList();
  }
}
