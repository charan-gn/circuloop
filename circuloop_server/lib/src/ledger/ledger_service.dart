import 'dart:async';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'ledger_crypto.dart';
import 'ledger_engine.dart';
import 'ledger_support.dart';

/// Public Part A ledger operations used by endpoints and future calls.
class LedgerService {
  LedgerService._();

  // ------------------------------------------------------------- submitting

  /// Submits one signed wire message and returns its receipt.
  static Future<Receipt> submit(Session session, ByteData message) {
    final keys = LedgerKeys.fromSession(session);
    return LedgerEngine.submitBytes(session, keys, bytesOf(message));
  }

  /// Submits up to [kMaxSubmitBatchSize] messages sequentially and returns
  /// their receipts in order. Throws [LedgerException] with code
  /// `batch_too_large` when the hard cap is exceeded.
  static Future<List<Receipt>> submitBatch(
    Session session,
    List<ByteData> messages,
  ) async {
    if (messages.length > kMaxSubmitBatchSize) {
      throw LedgerException(
        message: 'submitBatch accepts at most $kMaxSubmitBatchSize messages '
            '(got ${messages.length})',
        code: 'batch_too_large',
      );
    }
    final keys = LedgerKeys.fromSession(session);
    final receipts = <Receipt>[];
    for (final message in messages) {
      receipts.add(
        await LedgerEngine.submitBytes(session, keys, bytesOf(message)),
      );
    }
    return receipts;
  }

  /// Returns the stored receipt for [msgId] (12 bytes), or null.
  static Future<Receipt?> getReceipt(Session session, ByteData msgIdData) async {
    final msgIdHex = hexEncode(bytesOf(msgIdData));
    final row = firstRow(await selectNoTx(
      session,
      'SELECT * FROM "receipt" WHERE "msgId" = @msgId',
      {'msgId': msgIdHex},
    ));
    return row == null ? null : receiptFromRow(row);
  }

  /// Returns ledger entries with `seq > sinceSeq` in ascending order.
  ///
  /// [limit] is clamped to 1..500. Members of the page are all ledger entries,
  /// including rejected and still-pending ones, so clients can replay the
  /// complete sequencer history.
  static Future<SyncPage> syncSince(
    Session session,
    int sinceSeq,
    int limit,
  ) async {
    if (sinceSeq < 0) {
      throw LedgerException(
        message: 'sinceSeq must be >= 0',
        code: 'invalid_argument',
      );
    }
    final cap = limit < 1 ? 1 : (limit > 500 ? 500 : limit);
    final rows = await selectNoTx(
      session,
      'SELECT * FROM "ledger_entry" WHERE "seq" > @sinceSeq '
      'ORDER BY "seq" ASC LIMIT @lim',
      {'sinceSeq': sinceSeq, 'lim': cap},
    );
    final entries = [for (final row in rows) ledgerEntryFromRow(row)];
    final nextSeq = entries.isEmpty ? sinceSeq : entries.last.seq;
    final headSeq = await LedgerEngine.readHeadSeq(session);
    return SyncPage(
      entries: entries,
      nextSeq: nextSeq,
      headSeq: headSeq,
      hasMore: headSeq > nextSeq,
    );
  }

  /// Returns the newest checkpoint. If the ledger head has advanced past the
  /// newest stored checkpoint (and the ledger is not empty), a fresh
  /// checkpoint covering the uncovered entries is created, signed and stored.
  static Future<Checkpoint> latestCheckpoint(Session session) async {
    final keys = LedgerKeys.fromSession(session);
    return session.db.transaction((tx) async {
      final ctx = LedgerCtx(session, tx);
      final head = await LedgerEngine.lockHead(ctx);
      if (head.seq == 0) {
        throw LedgerException(
          message: 'The ledger has no entries yet',
          code: 'no_entries',
        );
      }
      final rows = await ctx.select(
        'SELECT * FROM "checkpoint" ORDER BY "seq" DESC LIMIT 1',
      );
      if (rows.isNotEmpty) {
        final latest = checkpointFromRow(rows.first);
        if (latest.seq == head.seq) return latest;
      }
      final lastSeq = rows.isEmpty ? 0 : asInt(rows.first['seq']);
      return LedgerEngine.createCheckpoint(
        ctx,
        keys,
        fromSeq: lastSeq + 1,
        toSeq: head.seq,
        headHash: head.hash,
      );
    });
  }

  // ------------------------------------------------------------------ lots

  static Future<Lot?> getLot(Session session, ByteData lotIdData) async {
    final lotIdHex = hexEncode(bytesOf(lotIdData));
    final row = firstRow(await selectNoTx(
      session,
      'SELECT * FROM "lot" WHERE "lotId" = @lotId',
      {'lotId': lotIdHex},
    ));
    return row == null ? null : lotFromRow(row);
  }

  /// Lots currently held (status `held`) by [actorId].
  static Future<List<Lot>> lotsHeldBy(
    Session session,
    ByteData actorIdData,
  ) async {
    final actorIdHex = hexEncode(bytesOf(actorIdData));
    final rows = await selectNoTx(
      session,
      'SELECT * FROM "lot" WHERE "ownerId" = @actorId AND "status" = \'held\' '
      'ORDER BY "id" ASC',
      {'actorId': actorIdHex},
    );
    return [for (final row in rows) lotFromRow(row)];
  }

  /// Returns ancestors, descendants and the event history of [lotId].
  static Future<LineageView> lineage(
    Session session,
    ByteData lotIdData,
  ) async {
    final lotIdHex = hexEncode(bytesOf(lotIdData));
    final lotRows = await selectNoTx(
      session,
      'SELECT * FROM "lot" ORDER BY "id" ASC',
    );
    final lotsById = <String, Lot>{};
    for (final row in lotRows) {
      final lot = lotFromRow(row);
      lotsById[lot.lotId] = lot;
    }
    if (!lotsById.containsKey(lotIdHex)) {
      throw LedgerException(
        message: 'lot $lotIdHex not found',
        code: 'lot_not_found',
      );
    }
    final eventRows = await selectNoTx(
      session,
      'SELECT * FROM "lot_event" ORDER BY "seq" ASC, "id" ASC',
    );
    final events = [for (final row in eventRows) lotEventFromRow(row)];

    final parentsOf = <String, Set<String>>{};
    final childrenOf = <String, Set<String>>{};
    void addEdge(String parent, String child) {
      childrenOf.putIfAbsent(parent, () => <String>{}).add(child);
      parentsOf.putIfAbsent(child, () => <String>{}).add(parent);
    }

    for (final event in events) {
      for (final parent in event.parentLotIds ?? const <String>[]) {
        addEdge(parent, event.lotId);
      }
      for (final child in event.childLotIds ?? const <String>[]) {
        addEdge(event.lotId, child);
      }
    }

    Set<String> reachable(String start, Map<String, Set<String>> edges) {
      final seen = <String>{};
      final stack = <String>[start];
      while (stack.isNotEmpty) {
        final current = stack.removeLast();
        for (final next in edges[current] ?? const <String>{}) {
          if (seen.add(next)) stack.add(next);
        }
      }
      return seen;
    }

    final ancestorIds = reachable(lotIdHex, parentsOf)..remove(lotIdHex);
    final descendantIds = reachable(lotIdHex, childrenOf)..remove(lotIdHex);
    final lineageIds = <String>{...ancestorIds, lotIdHex, ...descendantIds};
    final lineageEvents = [
      for (final event in events)
        if (lineageIds.contains(event.lotId)) event,
    ];

    List<Lot> lotsFor(Set<String> ids) {
      final lots = <Lot>[
        for (final id in ids)
          if (lotsById[id] != null) lotsById[id]!,
      ]..sort((a, b) => (a.id ?? 0).compareTo(b.id ?? 0));
      return lots;
    }

    return LineageView(
      lotId: lotIdHex,
      ancestors: lotsFor(ancestorIds),
      descendants: lotsFor(descendantIds),
      events: lineageEvents,
    );
  }

  // ---------------------------------------------------------------- actors

  /// Registers a compressed P-256 public key under an actor role. Idempotent
  /// when called again with the same key and role.
  static Future<Actor> registerActor(
    Session session,
    ByteData pubkeyData,
    String role,
  ) async {
    final pubkey = bytesOf(pubkeyData);
    if (!isValidPublicKey(pubkey)) {
      throw LedgerException(
        message: 'pubkey must be a 33-byte compressed P-256 point',
        code: 'invalid_pubkey',
      );
    }
    if (!kRoleNames.contains(role)) {
      throw LedgerException(
        message: 'role must be one of: ${kRoleNames.join(', ')}',
        code: 'invalid_role',
      );
    }
    final pubkeyHex = hexEncode(pubkey);
    final actorIdHex = hexEncode(actorIdFromPublicKey(pubkey));
    return session.db.transaction((tx) async {
      final ctx = LedgerCtx(session, tx);
      await ctx.execute(
        'INSERT INTO "actor" ("actorId", "pubkey", "role", "status") '
        'VALUES (@actorId, @pubkey, @role, @status) '
        'ON CONFLICT ("actorId") DO NOTHING',
        {
          'actorId': actorIdHex,
          'pubkey': pubkeyHex,
          'role': role,
          'status': 'active',
        },
      );
      final row = firstRow(await ctx.select(
        'SELECT * FROM "actor" WHERE "actorId" = @actorId',
        {'actorId': actorIdHex},
      ));
      final actor = actorFromRow(row!);
      if (actor.pubkey != pubkeyHex || actor.role != role) {
        throw LedgerException(
          message: 'actor $actorIdHex is already registered with a different '
              'key or role',
          code: 'actor_exists',
        );
      }
      return actor;
    });
  }

  // --------------------------------------------------------------- notices

  /// Streams outbox notices for [actorIdData] in publication order.
  ///
  /// The stream polls the `outbox` table every [pollInterval] while idle and
  /// stops polling as soon as the subscription is cancelled.
  static Stream<Notice> watchNotices(
    Session session,
    ByteData actorIdData, {
    Duration pollInterval = const Duration(milliseconds: 100),
  }) {
    final actorIdHex = hexEncode(bytesOf(actorIdData));
    late StreamController<Notice> controller;
    Timer? timer;
    var cursor = 0;
    var polling = false;
    var cancelled = false;

    Future<void> poll() async {
      if (polling || cancelled) return;
      polling = true;
      try {
        while (!cancelled) {
          final rows = await selectNoTx(
            session,
            'SELECT o."id" AS "outboxId", n.* FROM "outbox" o '
            'JOIN "notice" n ON n."id" = o."noticeId" '
            'WHERE o."actorId" = @actorId AND o."id" > @cursor '
            'ORDER BY o."id" ASC LIMIT 100',
            {'actorId': actorIdHex, 'cursor': cursor},
          );
          if (rows.isEmpty) break;
          for (final row in rows) {
            if (cancelled) break;
            cursor = asInt(row['outboxId']);
            final notice = noticeFromRow(row);
            await executeNoTx(
              session,
              'UPDATE "outbox" SET "delivered" = TRUE WHERE "id" = @id',
              {'id': cursor},
            );
            if (!cancelled) controller.add(notice);
          }
        }
      } catch (error, stackTrace) {
        if (!cancelled) controller.addError(error, stackTrace);
      } finally {
        polling = false;
      }
    }

    controller = StreamController<Notice>(
      onListen: () {
        unawaited(poll());
        timer = Timer.periodic(pollInterval, (_) => poll());
      },
      onCancel: () async {
        cancelled = true;
        timer?.cancel();
      },
    );
    return controller.stream;
  }

  // -------------------------------------------------------- pending retry

  /// Retries one pending message immediately (explicit FutureCall retry).
  static Future<void> retryPendingOne(Session session, String msgIdHex) async {
    final keys = LedgerKeys.fromSession(session);
    await session.db.transaction((tx) async {
      final ctx = LedgerCtx(session, tx);
      await LedgerEngine.lockHead(ctx);
      await LedgerEngine.retryPendingMessage(ctx, keys, msgIdHex);
    });
  }

  /// Retries every pending message whose per-message backoff has elapsed and
  /// returns how many retries were attempted.
  static Future<int> sweepPending(Session session) async {
    final rows = await selectNoTx(
      session,
      'SELECT "msgId" FROM "pending_message" '
      'WHERE "updatedAt" + CASE '
      'WHEN "retryCount" <= 0 THEN INTERVAL \'2 seconds\' '
      'WHEN "retryCount" = 1 THEN INTERVAL \'4 seconds\' '
      'WHEN "retryCount" = 2 THEN INTERVAL \'8 seconds\' '
      'WHEN "retryCount" = 3 THEN INTERVAL \'16 seconds\' '
      'ELSE INTERVAL \'32 seconds\' END <= CURRENT_TIMESTAMP '
      'ORDER BY "id" ASC',
    );
    for (final row in rows) {
      await retryPendingOne(session, asString(row['msgId']));
    }
    return rows.length;
  }
}
