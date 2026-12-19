import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'domain.dart';
import 'mappers.dart';

class CreditService {
  static Future<HandlerOutcome> handleMint(
    LedgerContext ctx,
    CreditMintMessage message,
  ) async {
    final lotId = message.lotId;
    final grams = message.grams;
    final vestingStart = message.vestingStart;
    final vestingDurationSecs = message.vestingDurationSecs;

    final lot = await dbQueryOne(
      ctx.session,
      'SELECT * FROM lots WHERE lot_id = @lotId FOR UPDATE',
      params: {'lotId': lotId},
      tx: ctx.tx,
    );
    if (lot == null) {
      throw LedgerReject(RejectCode.lotNotFound, 'lot does not exist');
    }
    if (asString(lot['owner_actor_id']) != ctx.actorId) {
      throw LedgerReject(
        RejectCode.notLotOwner,
        'only the current holder of the processed lot can mint',
      );
    }
    if (asString(lot['status']) != LotStatus.processed) {
      throw LedgerReject(
        RejectCode.lotNotProcessed,
        'credits can only be minted for processed lots',
      );
    }
    final existingMint = await dbQueryOne(
      ctx.session,
      'SELECT lot_id FROM credit_mints WHERE lot_id = @lotId',
      params: {'lotId': lotId},
      tx: ctx.tx,
    );
    if (existingMint != null) {
      throw LedgerReject(
        RejectCode.alreadyMinted,
        'credits were already minted for this lot',
      );
    }
    if (grams > asInt(lot['grams'])) {
      throw LedgerReject(
        RejectCode.mintExceedsLot,
        'mint amount exceeds the processed lot grams',
      );
    }

    final bucketId = deterministicId('bucket', 'mint:$lotId');
    final eventId = deterministicId('ce', '${ctx.msgId}:mint');
    await dbExecute(
      ctx.session,
      'INSERT INTO credit_mints (lot_id, msg_id, actor_id, grams, created_at) '
      'VALUES (@lotId, @msgId, @actorId, @grams, @now)',
      params: {
        'lotId': lotId,
        'msgId': ctx.msgId,
        'actorId': ctx.actorId,
        'grams': grams,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    await dbExecute(
      ctx.session,
      'INSERT INTO credit_buckets (bucket_id, owner_actor_id, lot_id, '
      'source_bucket_id, mint_msg_id, grams_total, grams_remaining, '
      'released_grams, vesting_start, vesting_duration_secs, created_at) '
      'VALUES (@bucketId, @owner, @lotId, NULL, @msgId, @grams, @grams, 0, '
      '@vestingStart, @vestingDuration, @now)',
      params: {
        'bucketId': bucketId,
        'owner': ctx.actorId,
        'lotId': lotId,
        'msgId': ctx.msgId,
        'grams': grams,
        'vestingStart': vestingStart,
        'vestingDuration': vestingDurationSecs,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    await _insertEvent(
      ctx,
      eventId: eventId,
      type: CreditEventType.mint,
      actorId: ctx.actorId,
      counterpartyActorId: null,
      grams: grams,
      lotId: lotId,
    );
    return HandlerOutcome(
      entityId: bucketId,
      notices: [NoticeType.creditMinted],
    );
  }

  static Future<HandlerOutcome> handleTransfer(
    LedgerContext ctx,
    CreditTransferMessage message,
  ) async {
    final toActorId = message.toActorId;
    final grams = message.grams;
    if (toActorId == ctx.actorId) {
      throw LedgerReject(
        RejectCode.badPayload,
        'transfer recipient must differ from sender',
      );
    }
    final recipient = await dbQueryOne(
      ctx.session,
      'SELECT actor_id FROM actors WHERE actor_id = @actorId',
      params: {'actorId': toActorId},
      tx: ctx.tx,
    );
    if (recipient == null) {
      throw LedgerReject(
        RejectCode.unknownActor,
        'transfer recipient is not registered',
      );
    }

    final buckets = await _lockAvailableBuckets(ctx, ctx.actorId);
    _consumeBuckets(buckets, grams, ctx.now);
    await _persistBucketConsumption(ctx, buckets);

    final newBucketId = deterministicId('bucket', 'xfer:${ctx.msgId}:in');
    await dbExecute(
      ctx.session,
      'INSERT INTO credit_buckets (bucket_id, owner_actor_id, lot_id, '
      'source_bucket_id, mint_msg_id, grams_total, grams_remaining, '
      'released_grams, vesting_start, vesting_duration_secs, created_at) '
      'VALUES (@bucketId, @owner, NULL, NULL, NULL, @grams, @grams, 0, @now, '
      '0, @now)',
      params: {
        'bucketId': newBucketId,
        'owner': toActorId,
        'grams': grams,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    final outEventId = deterministicId('ce', '${ctx.msgId}:out');
    final inEventId = deterministicId('ce', '${ctx.msgId}:in');
    await _insertEvent(
      ctx,
      eventId: outEventId,
      type: CreditEventType.transferOut,
      actorId: ctx.actorId,
      counterpartyActorId: toActorId,
      grams: grams,
      lotId: null,
    );
    await _insertEvent(
      ctx,
      eventId: inEventId,
      type: CreditEventType.transferIn,
      actorId: toActorId,
      counterpartyActorId: ctx.actorId,
      grams: grams,
      lotId: null,
    );
    return HandlerOutcome(
      entityId: outEventId,
      notices: [NoticeType.creditTransferred],
    );
  }

  static Future<HandlerOutcome> handleRetire(
    LedgerContext ctx,
    CreditRetireMessage message,
  ) async {
    final grams = message.grams;
    final buckets = await _lockAvailableBuckets(ctx, ctx.actorId);
    _consumeBuckets(buckets, grams, ctx.now);
    await _persistBucketConsumption(ctx, buckets);
    final eventId = deterministicId('ce', '${ctx.msgId}:retire');
    await _insertEvent(
      ctx,
      eventId: eventId,
      type: CreditEventType.retire,
      actorId: ctx.actorId,
      counterpartyActorId: null,
      grams: grams,
      lotId: null,
    );
    return HandlerOutcome(
      entityId: eventId,
      notices: [NoticeType.creditRetired],
    );
  }

  static Future<List<Map<String, dynamic>>> _lockAvailableBuckets(
    LedgerContext ctx,
    String actorId,
  ) async {
    return dbQuery(
      ctx.session,
      'SELECT * FROM credit_buckets WHERE owner_actor_id = @actorId '
      'AND grams_remaining > 0 '
      'ORDER BY created_at ASC, bucket_id ASC FOR UPDATE',
      params: {'actorId': actorId},
      tx: ctx.tx,
    );
  }

  /// Spends up to [grams] from the vested, unspent portion of [buckets] in
  /// FIFO order, updating the buckets in place and in the database.
  static void _consumeBuckets(
    List<Map<String, dynamic>> buckets,
    int grams,
    int now,
  ) {
    var remainingToSpend = grams;
    for (final bucket in buckets) {
      if (remainingToSpend <= 0) break;
      final total = asInt(bucket['grams_total']);
      final remaining = asInt(bucket['grams_remaining']);
      final released = asInt(bucket['released_grams']);
      final start = asInt(bucket['vesting_start']);
      final duration = asInt(bucket['vesting_duration_secs']);
      final vested = linearVestedGrams(
        totalGrams: total,
        vestingStart: start,
        vestingDurationSecs: duration,
        asOf: now,
      );
      var available = vested - released;
      if (available < 0) available = 0;
      if (available > remaining) available = remaining;
      if (available <= 0) continue;
      final take = available < remainingToSpend ? available : remainingToSpend;
      bucket['grams_remaining'] = remaining - take;
      bucket['released_grams'] = released + take;
      remainingToSpend -= take;
    }
    if (remainingToSpend > 0) {
      throw LedgerReject(
        RejectCode.insufficientVestedCredit,
        'not enough vested, unspent credits are available',
      );
    }
  }

  static Future<void> _persistBucketConsumption(
    LedgerContext ctx,
    List<Map<String, dynamic>> originalBuckets,
  ) async {
    // _consumeBuckets mutates the row maps; compare with DB and write all
    // buckets that were touched by passing the mutated maps.
    for (final bucket in originalBuckets) {
      await dbExecute(
        ctx.session,
        'UPDATE credit_buckets SET grams_remaining = @remaining, '
        'released_grams = @released WHERE bucket_id = @bucketId',
        params: {
          'remaining': asInt(bucket['grams_remaining']),
          'released': asInt(bucket['released_grams']),
          'bucketId': asString(bucket['bucket_id']),
        },
        tx: ctx.tx,
      );
    }
  }

  static Future<void> _insertEvent(
    LedgerContext ctx, {
    required String eventId,
    required String type,
    required String actorId,
    required String? counterpartyActorId,
    required int grams,
    required String? lotId,
  }) async {
    await dbExecute(
      ctx.session,
      'INSERT INTO credit_events (event_id, event_type, actor_id, '
      'counterparty_actor_id, grams, lot_id, msg_id, created_at) '
      'VALUES (@eventId, @type, @actorId, @counterparty, @grams, @lotId, '
      '@msgId, @now)',
      params: {
        'eventId': eventId,
        'type': type,
        'actorId': actorId,
        'counterparty': counterpartyActorId,
        'grams': grams,
        'lotId': lotId,
        'msgId': ctx.msgId,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
  }

  static Future<CreditBalanceView> balance(
    Session session, {
    required String actorId,
    int? asOf,
  }) async {
    final at = asOf ?? nowSeconds();
    final rows = await dbQuery(
      session,
      'SELECT * FROM credit_buckets WHERE owner_actor_id = @actorId '
      'ORDER BY created_at ASC, bucket_id ASC',
      params: {'actorId': actorId},
    );
    var total = 0;
    var available = 0;
    for (final row in rows) {
      final view = creditBucketViewFromRow(row, asOf: at);
      total += view.remainingGrams;
      available += view.availableGrams;
    }
    return CreditBalanceView(
      actorId: actorId,
      totalGrams: total,
      vestedGrams: available,
      availableGrams: available,
      unvestedGrams: total - available,
      asOf: at,
    );
  }

  static Future<VestingView> vesting(
    Session session, {
    required String actorId,
    int? asOf,
  }) async {
    final at = asOf ?? nowSeconds();
    final rows = await dbQuery(
      session,
      'SELECT * FROM credit_buckets WHERE owner_actor_id = @actorId '
      'ORDER BY created_at ASC, bucket_id ASC',
      params: {'actorId': actorId},
    );
    final buckets = [
      for (final row in rows) creditBucketViewFromRow(row, asOf: at),
    ];
    var total = 0;
    var available = 0;
    for (final bucket in buckets) {
      total += bucket.remainingGrams;
      available += bucket.availableGrams;
    }
    return VestingView(
      actorId: actorId,
      asOf: at,
      totalGrams: total,
      vestedGrams: available,
      availableGrams: available,
      unvestedGrams: total - available,
      buckets: buckets,
    );
  }

  static Future<List<CreditEventView>> history(
    Session session, {
    required String actorId,
    int? limit,
  }) async {
    final rows = await dbQuery(
      session,
      'SELECT * FROM credit_events WHERE actor_id = @actorId '
      'ORDER BY created_at DESC, event_id ASC LIMIT @limit',
      params: {'actorId': actorId, 'limit': normalizeLimit(limit ?? 0)},
    );
    return rows.map(creditEventViewFromRow).toList();
  }
}
