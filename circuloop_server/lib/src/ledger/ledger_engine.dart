import 'dart:collection';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'ledger_crypto.dart';
import 'ledger_rules.dart';
import 'ledger_support.dart';
import 'rate_limiter.dart';

/// Internal single-transaction sequencer for the Part A ledger.
class LedgerEngine {
  LedgerEngine._();

  // ---------------------------------------------------------------- head

  /// Ensures the singleton `ledger_head` row exists and locks it `FOR UPDATE`.
  ///
  /// Every submit and pending retry takes this lock first, so sequence
  /// numbers are assigned only inside the database transaction that inserts
  /// the corresponding ledger entry.
  static Future<({int seq, Uint8List hash})> lockHead(LedgerCtx ctx) async {
    await ctx.execute(
      'INSERT INTO "ledger_head" ("id", "seq", "headHash") '
      'VALUES (1, 0, @genesis) ON CONFLICT ("id") DO NOTHING',
      {'genesis': hexEncode(kGenesisHash)},
    );
    final rows = await ctx.select(
      'SELECT "seq", "headHash" FROM "ledger_head" WHERE "id" = 1 FOR UPDATE',
    );
    final row = rows.first;
    return (
      seq: asInt(row['seq']),
      hash: hexDecode(asString(row['headHash'])),
    );
  }

  static Future<Uint8List> readHeadHash(Session session) async {
    final rows = await selectNoTx(
      session,
      'SELECT "headHash" FROM "ledger_head" WHERE "id" = 1',
    );
    if (rows.isEmpty) return kGenesisHash;
    return hexDecode(asString(rows.first['headHash']));
  }

  static Future<void> updateHead(
    LedgerCtx ctx,
    int seq,
    Uint8List hash,
  ) async {
    await ctx.execute(
      'UPDATE "ledger_head" SET "seq" = @seq, "headHash" = @hash, '
      '"updatedAt" = CURRENT_TIMESTAMP WHERE "id" = 1',
      {'seq': seq, 'hash': hexEncode(hash)},
    );
  }

  static Future<int> readHeadSeq(Session session) async {
    final rows = await selectNoTx(
      session,
      'SELECT "seq" FROM "ledger_head" WHERE "id" = 1',
    );
    return rows.isEmpty ? 0 : asInt(rows.first['seq']);
  }

  // ------------------------------------------------------------ receipts

  /// Builds and returns an unpersisted rejection receipt (seq = 0).
  ///
  /// Used for frames rejected before sequencing: oversize, undecodable,
  /// DER signatures, bad signatures, unknown/suspended actors, ledger-signed
  /// types, and rate-limited requests.
  static Future<Receipt> unsequencedReject(
    Session session,
    LedgerKeys keys, {
    required Uint8List msgIdBytes,
    required int type,
    required Uint8List fromId,
    required int reason,
  }) async {
    final headHash = await readHeadHash(session);
    final head8 = Uint8List.sublistView(headHash, 0, 8);
    final signed = buildReceiptFrame(
      keys,
      msgId: msgIdBytes,
      status: kStatusRejected,
      reason: reason,
      seq: 0,
      head8: head8,
      recipientActorId: fromId,
    );
    return Receipt(
      msgId: hexEncode(msgIdBytes),
      status: kStatusRejected,
      reason: reason,
      seq: 0,
      head8: hexEncode(head8),
      type: type,
      actorId: hexEncode(fromId),
      signedBytes: hexEncode(signed),
      updatedAt: DateTime.now().toUtc(),
    );
  }

  /// Inserts a new receipt row and returns it.
  static Future<Receipt> storeReceipt(
    LedgerCtx ctx,
    LedgerKeys keys, {
    required Uint8List msgIdBytes,
    required int status,
    required int reason,
    required int seq,
    required Uint8List head8,
    required int type,
    required String actorIdHex,
  }) async {
    final signed = buildReceiptFrame(
      keys,
      msgId: msgIdBytes,
      status: status,
      reason: reason,
      seq: seq,
      head8: head8,
      recipientActorId: hexDecode(actorIdHex),
    );
    final rows = await ctx.select(
      'INSERT INTO "receipt" ("msgId", "status", "reason", "seq", "head8", '
      '"type", "actorId", "signedBytes") '
      'VALUES (@msgId, @status, @reason, @seq, @head8, @type, @actorId, '
      '@signedBytes) RETURNING *',
      {
        'msgId': hexEncode(msgIdBytes),
        'status': status,
        'reason': reason,
        'seq': seq,
        'head8': hexEncode(head8),
        'type': type,
        'actorId': actorIdHex,
        'signedBytes': hexEncode(signed),
      },
    );
    return receiptFromRow(rows.first);
  }

  // ------------------------------------------------------------- notices

  /// Signs a NOTICE frame, persists it, and enqueues it in the outbox for the
  /// recipient's `watchNotices` stream.
  static Future<Notice> writeNotice(
    LedgerCtx ctx,
    LedgerKeys keys, {
    required int kind,
    required List<int> refId,
    required int seq,
    required int qtyG,
    required int detail,
    required String toActorIdHex,
  }) async {
    final signed = buildNoticeFrame(
      keys,
      kind: kind,
      refId: refId,
      seq: seq,
      qtyG: qtyG,
      detail: detail,
      recipientActorId: hexDecode(toActorIdHex),
    );
    final signedHex = hexEncode(signed);
    final inserted = await ctx.select(
      'INSERT INTO "notice" ("kind", "refId", "seq", "qtyG", "detail", '
      '"toActorId", "fromActorId", "signedBytes") '
      'VALUES (@kind, @refId, @seq, @qtyG, @detail, @toActorId, @fromActorId, '
      '@signedBytes) RETURNING *',
      {
        'kind': kind,
        'refId': hexEncode(refId),
        'seq': seq,
        'qtyG': qtyG,
        'detail': detail,
        'toActorId': toActorIdHex,
        'fromActorId': hexEncode(keys.actorId),
        'signedBytes': signedHex,
      },
    );
    final notice = noticeFromRow(inserted.first);
    await ctx.execute(
      'INSERT INTO "outbox" ("noticeId", "actorId", "kind", "payload") '
      'VALUES (@noticeId, @actorId, @kind, @payload)',
      {
        'noticeId': notice.id,
        'actorId': toActorIdHex,
        'kind': kind,
        'payload': signedHex,
      },
    );
    return notice;
  }

  // ------------------------------------------------------------- effects

  /// Applies accepted-effects to `lot`, `lot_event` and `notice`/`outbox`.
  static Future<void> applyEffects(
    LedgerCtx ctx,
    LedgerKeys keys,
    List<LedgerEffect> effects,
    int seq,
  ) async {
    for (final effect in effects) {
      switch (effect) {
        case InsertLotEffect e:
          await ctx.execute(
            'INSERT INTO "lot" ("lotId", "material", "condition", "grade", '
            '"contaminationBps", "weightG", "ownerId", "status", '
            '"pendingReceiverId", "pendingSenderId", "originMsgId") '
            'VALUES (@lotId, @material, @condition, @grade, @contaminationBps, '
            '@weightG, @ownerId, @status, NULL, NULL, @originMsgId)',
            {
              'lotId': e.lotId,
              'material': e.material,
              'condition': e.condition,
              'grade': e.grade,
              'contaminationBps': e.contaminationBps,
              'weightG': e.weightG,
              'ownerId': e.ownerId,
              'status': e.status,
              'originMsgId': e.originMsgId,
            },
          );
        case UpdateLotEffect e:
          final sets = <String>[];
          final params = <String, Object?>{'lotId': e.lotId};
          if (e.status != null) {
            sets.add('"status" = @status');
            params['status'] = e.status;
          }
          if (e.ownerId != null) {
            sets.add('"ownerId" = @ownerId');
            params['ownerId'] = e.ownerId;
          }
          if (e.clearPendingReceiver) {
            sets.add('"pendingReceiverId" = NULL');
          } else if (e.pendingReceiverId != null) {
            sets.add('"pendingReceiverId" = @pendingReceiverId');
            params['pendingReceiverId'] = e.pendingReceiverId;
          }
          if (e.clearPendingSender) {
            sets.add('"pendingSenderId" = NULL');
          } else if (e.pendingSenderId != null) {
            sets.add('"pendingSenderId" = @pendingSenderId');
            params['pendingSenderId'] = e.pendingSenderId;
          }
          if (sets.isEmpty) continue;
          sets.add('"updatedAt" = CURRENT_TIMESTAMP');
          await ctx.execute(
            'UPDATE "lot" SET ${sets.join(', ')} WHERE "lotId" = @lotId',
            params,
          );
        case InsertEventEffect e:
          await ctx.execute(
            'INSERT INTO "lot_event" ("lotId", "eventType", "actorId", '
            '"seq", "msgId", "parentLotIds", "childLotIds", "weightG") '
            'VALUES (@lotId, @eventType, @actorId, @seq, @msgId, '
            'CAST(@parentLotIds AS json), CAST(@childLotIds AS json), '
            '@weightG)',
            {
              'lotId': e.lotId,
              'eventType': e.eventType,
              'actorId': e.actorId,
              'seq': e.seq,
              'msgId': e.msgId,
              'parentLotIds': encodeJsonList(e.parentLotIds),
              'childLotIds': encodeJsonList(e.childLotIds),
              'weightG': e.weightG,
            },
          );
        case NoticeEffect e:
          await writeNotice(
            ctx,
            keys,
            kind: e.kind,
            refId: e.refId,
            seq: seq,
            qtyG: e.qtyG,
            detail: e.detail,
            toActorIdHex: e.toActorId,
          );
      }
    }
  }

  // ---------------------------------------------------------- checkpoints

  /// Creates and persists a checkpoint covering ledger entries
  /// `fromSeq..toSeq` with the given Merkle root and chain head.
  static Future<Checkpoint> createCheckpoint(
    LedgerCtx ctx,
    LedgerKeys keys, {
    required int fromSeq,
    required int toSeq,
    required Uint8List headHash,
  }) async {
    final rows = await ctx.select(
      'SELECT "ledgerHash" FROM "ledger_entry" '
      'WHERE "seq" >= @fromSeq AND "seq" <= @toSeq ORDER BY "seq" ASC',
      {'fromSeq': fromSeq, 'toSeq': toSeq},
    );
    if (rows.isEmpty) {
      throw StateError('no ledger entries in range $fromSeq..$toSeq');
    }
    final hashes = <Uint8List>[
      for (final row in rows) hexDecode(asString(row['ledgerHash'])),
    ];
    final root = computeMerkleRoot(hashes);
    final issuedAt = nowSeconds();
    final signed = buildCheckpointFrame(
      keys,
      seq: toSeq,
      fromSeq: fromSeq,
      merkleRoot: root,
      headHash: headHash,
      issuedAt: issuedAt,
    );
    final inserted = await ctx.select(
      'INSERT INTO "checkpoint" ("seq", "fromSeq", "merkleRoot", "headHash", '
      '"signedBytes") VALUES (@seq, @fromSeq, @root, @headHash, @signed) '
      'ON CONFLICT ("seq") DO NOTHING RETURNING *',
      {
        'seq': toSeq,
        'fromSeq': fromSeq,
        'root': hexEncode(root),
        'headHash': hexEncode(headHash),
        'signed': hexEncode(signed),
      },
    );
    if (inserted.isNotEmpty) return checkpointFromRow(inserted.first);
    final existing = await ctx.select(
      'SELECT * FROM "checkpoint" WHERE "seq" = @seq',
      {'seq': toSeq},
    );
    return checkpointFromRow(existing.first);
  }

  /// Creates an automatic checkpoint whenever [seq] is a multiple of
  /// [kCheckpointIntervalEntries].
  static Future<Checkpoint?> maybeCheckpoint(
    LedgerCtx ctx,
    LedgerKeys keys, {
    required int seq,
    required Uint8List headHash,
  }) async {
    if (seq == 0 || seq % kCheckpointIntervalEntries != 0) return null;
    final rows = await ctx.select(
      'SELECT COALESCE(MAX("seq"), 0) AS "maxSeq" FROM "checkpoint"',
    );
    final lastSeq = asInt(rows.first['maxSeq']);
    if (lastSeq >= seq) return null;
    return createCheckpoint(
      ctx,
      keys,
      fromSeq: lastSeq + 1,
      toSeq: seq,
      headHash: headHash,
    );
  }

  // --------------------------------------------------------- pending retry

  static const List<String> _backoffSeconds = ['2', '4', '8', '16', '32'];

  /// Time a pending message waits before the background sweep retries it
  /// again, based on its current [retryCount] (0-based).
  static Duration pendingRetryBackoff(int retryCount) {
    final index =
        retryCount < 0 ? 0 : (retryCount >= _backoffSeconds.length
            ? _backoffSeconds.length - 1
            : retryCount);
    return Duration(seconds: int.parse(_backoffSeconds[index]));
  }

  /// Retries one pending message inside the current transaction (the caller
  /// must hold the `ledger_head` lock). Returns the lot ids touched when the
  /// message was accepted and applied.
  static Future<Set<String>> retryPendingMessage(
    LedgerCtx ctx,
    LedgerKeys keys,
    String msgIdHex,
  ) async {
    final pendingRow = firstRow(await ctx.select(
      'SELECT * FROM "pending_message" WHERE "msgId" = @msgId',
      {'msgId': msgIdHex},
    ));
    final entryRow = firstRow(await ctx.select(
      'SELECT * FROM "ledger_entry" WHERE "msgId" = @msgId',
      {'msgId': msgIdHex},
    ));
    final receiptRow = firstRow(await ctx.select(
      'SELECT * FROM "receipt" WHERE "msgId" = @msgId',
      {'msgId': msgIdHex},
    ));
    if (pendingRow == null) return {};
    if (entryRow == null || receiptRow == null) {
      await ctx.execute(
        'DELETE FROM "pending_message" WHERE "msgId" = @msgId',
        {'msgId': msgIdHex},
      );
      return {};
    }
    final entry = ledgerEntryFromRow(entryRow);
    final receipt = receiptFromRow(receiptRow);
    if (entry.status != 'pending' || receipt.status != kStatusPending) {
      await ctx.execute(
        'DELETE FROM "pending_message" WHERE "msgId" = @msgId',
        {'msgId': msgIdHex},
      );
      return {};
    }
    final retryCount = asInt(pendingRow['retryCount']);
    final seq = entry.seq;
    final head8 = hexDecode(receipt.head8);

    LedgerVerdict verdict;
    try {
      final message = decode(hexDecode(entry.bytes));
      final body = decodeBody(message.type, message.body);
      verdict = await evaluateRules(
        ctx: ctx,
        message: message,
        body: body,
        msgIdHex: msgIdHex,
        seq: seq,
      );
    } on CodecException {
      verdict = const RejectedVerdict(kReasonBadFormat);
    }

    switch (verdict) {
      case PendingVerdict(:final missingDependency):
        final nextCount = retryCount + 1;
        if (nextCount >= kMaxPendingRetries) {
          return _finalizePending(
            ctx,
            keys,
            entry,
            receipt,
            status: kStatusRejected,
            reason: kReasonDependencyMissing,
            effects: const [],
            head8: head8,
          );
        }
        await ctx.execute(
          'UPDATE "pending_message" SET "retryCount" = @count, '
          '"missingDependency" = @dep, "updatedAt" = CURRENT_TIMESTAMP '
          'WHERE "msgId" = @msgId',
          {
            'count': nextCount,
            'dep': missingDependency,
            'msgId': msgIdHex,
          },
        );
        return {};
      case RejectedVerdict(:final reason, :final qtyG):
        return _finalizePending(
          ctx,
          keys,
          entry,
          receipt,
          status: kStatusRejected,
          reason: reason,
          qtyG: qtyG,
          effects: const [],
          head8: head8,
        );
      case AcceptedVerdict(:final effects, :final touchedLotIds):
        return _finalizePending(
          ctx,
          keys,
          entry,
          receipt,
          status: kStatusAccepted,
          reason: kReasonNone,
          effects: effects,
          touched: touchedLotIds,
          head8: head8,
        );
    }
  }

  /// Rewrites the ledger entry and receipt of a previously pending message
  /// with its final outcome, removes the pending marker and writes notices.
  static Future<Set<String>> _finalizePending(
    LedgerCtx ctx,
    LedgerKeys keys,
    LedgerEntry entry,
    Receipt receipt, {
    required int status,
    required int reason,
    required List<LedgerEffect> effects,
    required Uint8List head8,
    int qtyG = 0,
    Set<String> touched = const {},
  }) async {
    final msgIdHex = entry.msgId;
    final seq = entry.seq;
    final actorIdHex = entry.actorId;
    await ctx.execute(
      'UPDATE "ledger_entry" SET "status" = @status, "statusCode" = @statusCode, '
      '"reasonCode" = @reasonCode WHERE "msgId" = @msgId',
      {
        'status': status == kStatusAccepted ? 'accepted' : 'rejected',
        'statusCode': status,
        'reasonCode': reason,
        'msgId': msgIdHex,
      },
    );
    await ctx.execute(
      'DELETE FROM "pending_message" WHERE "msgId" = @msgId',
      {'msgId': msgIdHex},
    );
    if (effects.isNotEmpty) {
      await applyEffects(ctx, keys, effects, seq);
    }
    final signed = buildReceiptFrame(
      keys,
      msgId: hexDecode(msgIdHex),
      status: status,
      reason: reason,
      seq: seq,
      head8: head8,
      recipientActorId: hexDecode(actorIdHex),
    );
    await ctx.execute(
      'UPDATE "receipt" SET "status" = @status, "reason" = @reason, '
      '"signedBytes" = @signedBytes, "updatedAt" = CURRENT_TIMESTAMP '
      'WHERE "msgId" = @msgId',
      {
        'status': status,
        'reason': reason,
        'signedBytes': hexEncode(signed),
        'msgId': msgIdHex,
      },
    );
    if (status == kStatusRejected) {
      await writeNotice(
        ctx,
        keys,
        kind: kNoticeRejected,
        refId: hexDecode(msgIdHex),
        seq: seq,
        qtyG: qtyG,
        detail: reason,
        toActorIdHex: actorIdHex,
      );
    }
    return touched;
  }

  /// Retries, in FIFO pending order, every pending message whose missing
  /// dependency is one of [touchedLotIds], including lots touched by messages
  /// that resolve during this loop.
  static Future<void> retryPendingForLots(
    LedgerCtx ctx,
    LedgerKeys keys,
    Set<String> touchedLotIds,
  ) async {
    final queue = Queue<String>()..addAll(touchedLotIds);
    var guard = 0;
    while (queue.isNotEmpty) {
      if (++guard > 10000) break;
      final dependency = queue.removeFirst();
      final rows = await ctx.select(
        'SELECT "msgId" FROM "pending_message" '
        'WHERE "missingDependency" = @dep ORDER BY "id" ASC',
        {'dep': dependency},
      );
      for (final row in rows) {
        final touched = await retryPendingMessage(
          ctx,
          keys,
          asString(row['msgId']),
        );
        queue.addAll(touched);
      }
    }
  }

  // --------------------------------------------------------------- submit

  static String clientIp(Session session) {
    try {
      return session.request?.remoteInfo ?? 'local';
    } catch (_) {
      return 'local';
    }
  }

  /// Full submit pipeline: structural checks, rate limits, signature check,
  /// then the single serialized transaction that assigns `seq`.
  static Future<Receipt> submitBytes(
    Session session,
    LedgerKeys keys,
    Uint8List bytes,
  ) async {
    final ip = clientIp(session);
    if (!RateLimiter.instance.allow(
      'ip:$ip',
      limit: RateLimiter.ipLimitPerMinute,
    )) {
      final sniff = sniffFrameHeader(bytes);
      return unsequencedReject(
        session,
        keys,
        msgIdBytes: codecMsgId(bytes),
        type: sniff.type,
        fromId: sniff.fromId,
        reason: kReasonRateLimited,
      );
    }

    if (bytes.length > kMaxMessageBytes) {
      final sniff = sniffFrameHeader(bytes);
      return unsequencedReject(
        session,
        keys,
        msgIdBytes: codecMsgId(bytes),
        type: sniff.type,
        fromId: sniff.fromId,
        reason: kReasonBadFormat,
      );
    }

    CirculoopMessage message;
    try {
      message = decode(bytes);
    } on CodecException {
      final sniff = sniffFrameHeader(bytes);
      return unsequencedReject(
        session,
        keys,
        msgIdBytes: codecMsgId(bytes),
        type: sniff.type,
        fromId: sniff.fromId,
        reason: kReasonBadFormat,
      );
    }
    final Uint8List msgIdBytes = message.id;

    if (message.signature == null) {
      return unsequencedReject(
        session,
        keys,
        msgIdBytes: msgIdBytes,
        type: message.type,
        fromId: message.fromId,
        reason: kReasonBadFormat,
      );
    }
    if (kLedgerSignedTypes.contains(message.type) ||
        (message.flags & kFlagLedgerSigned) != 0) {
      return unsequencedReject(
        session,
        keys,
        msgIdBytes: msgIdBytes,
        type: message.type,
        fromId: message.fromId,
        reason: kReasonNotAuthorized,
      );
    }

    final Map<String, dynamic> body;
    try {
      body = decodeBody(message.type, message.body);
    } on CodecException {
      return unsequencedReject(
        session,
        keys,
        msgIdBytes: msgIdBytes,
        type: message.type,
        fromId: message.fromId,
        reason: kReasonBadFormat,
      );
    }

    final msgIdHex = hexEncode(msgIdBytes);
    final fromIdHex = hexEncode(message.fromId);

    final actorRow = firstRow(await selectNoTx(
      session,
      'SELECT * FROM "actor" WHERE "actorId" = @actorId',
      {'actorId': fromIdHex},
    ));
    if (actorRow == null) {
      return unsequencedReject(
        session,
        keys,
        msgIdBytes: msgIdBytes,
        type: message.type,
        fromId: message.fromId,
        reason: kReasonUnknownActor,
      );
    }
    final actor = actorFromRow(actorRow);
    if (actor.status != 'active') {
      return unsequencedReject(
        session,
        keys,
        msgIdBytes: msgIdBytes,
        type: message.type,
        fromId: message.fromId,
        reason: kReasonActorSuspended,
      );
    }
    if (!verify(hexDecode(actor.pubkey), bytes)) {
      return unsequencedReject(
        session,
        keys,
        msgIdBytes: msgIdBytes,
        type: message.type,
        fromId: message.fromId,
        reason: kReasonBadSignature,
      );
    }
    if (!RateLimiter.instance.allow(
      'actor:$fromIdHex',
      limit: RateLimiter.actorLimitPerMinute,
    )) {
      return unsequencedReject(
        session,
        keys,
        msgIdBytes: msgIdBytes,
        type: message.type,
        fromId: message.fromId,
        reason: kReasonRateLimited,
      );
    }

    return session.db.transaction((tx) async {
      final ctx = LedgerCtx(session, tx);
      final head = await lockHead(ctx);

      // Idempotency: a sequenced message always returns its stored receipt.
      final existingRow = firstRow(await ctx.select(
        'SELECT * FROM "receipt" WHERE "msgId" = @msgId',
        {'msgId': msgIdHex},
      ));
      if (existingRow != null) return receiptFromRow(existingRow);

      final seq = head.seq + 1;
      final verdict = await evaluateRules(
        ctx: ctx,
        message: message,
        body: body,
        msgIdHex: msgIdHex,
        seq: seq,
      );

      switch (verdict) {
        case PendingVerdict(:final missingDependency):
          final entryHash = computeEntryHash(
            prevHash: head.hash,
            msgIdBytes: msgIdBytes,
            type: message.type,
            seq: seq,
          );
          await _insertEntry(
            ctx,
            seq: seq,
            msgIdHex: msgIdHex,
            type: message.type,
            actorIdHex: fromIdHex,
            bytesHex: hexEncode(bytes),
            status: 'pending',
            statusCode: kStatusPending,
            reasonCode: kReasonDependencyMissing,
            entryHash: entryHash,
          );
          await ctx.execute(
            'INSERT INTO "pending_message" ("msgId", "missingDependency", '
            '"retryCount") VALUES (@msgId, @dep, 0)',
            {'msgId': msgIdHex, 'dep': missingDependency},
          );
          await updateHead(ctx, seq, entryHash);
          await writeNotice(
            ctx,
            keys,
            kind: kNoticePending,
            refId: msgIdBytes,
            seq: seq,
            qtyG: 0,
            detail: kReasonDependencyMissing,
            toActorIdHex: fromIdHex,
          );
          final pendingReceipt = await storeReceipt(
            ctx,
            keys,
            msgIdBytes: msgIdBytes,
            status: kStatusPending,
            reason: kReasonDependencyMissing,
            seq: seq,
            head8: Uint8List.sublistView(entryHash, 0, 8),
            type: message.type,
            actorIdHex: fromIdHex,
          );
          await maybeCheckpoint(
            ctx,
            keys,
            seq: seq,
            headHash: entryHash,
          );
          return pendingReceipt;

        case RejectedVerdict(:final reason, :final qtyG):
          final entryHash = computeEntryHash(
            prevHash: head.hash,
            msgIdBytes: msgIdBytes,
            type: message.type,
            seq: seq,
          );
          await _insertEntry(
            ctx,
            seq: seq,
            msgIdHex: msgIdHex,
            type: message.type,
            actorIdHex: fromIdHex,
            bytesHex: hexEncode(bytes),
            status: 'rejected',
            statusCode: kStatusRejected,
            reasonCode: reason,
            entryHash: entryHash,
          );
          await updateHead(ctx, seq, entryHash);
          await writeNotice(
            ctx,
            keys,
            kind: kNoticeRejected,
            refId: msgIdBytes,
            seq: seq,
            qtyG: qtyG,
            detail: reason,
            toActorIdHex: fromIdHex,
          );
          final rejectedReceipt = await storeReceipt(
            ctx,
            keys,
            msgIdBytes: msgIdBytes,
            status: kStatusRejected,
            reason: reason,
            seq: seq,
            head8: Uint8List.sublistView(entryHash, 0, 8),
            type: message.type,
            actorIdHex: fromIdHex,
          );
          await maybeCheckpoint(
            ctx,
            keys,
            seq: seq,
            headHash: entryHash,
          );
          return rejectedReceipt;

        case AcceptedVerdict(:final effects, :final touchedLotIds):
          final entryHash = computeEntryHash(
            prevHash: head.hash,
            msgIdBytes: msgIdBytes,
            type: message.type,
            seq: seq,
          );
          await _insertEntry(
            ctx,
            seq: seq,
            msgIdHex: msgIdHex,
            type: message.type,
            actorIdHex: fromIdHex,
            bytesHex: hexEncode(bytes),
            status: 'accepted',
            statusCode: kStatusAccepted,
            reasonCode: kReasonNone,
            entryHash: entryHash,
          );
          await updateHead(ctx, seq, entryHash);
          await applyEffects(ctx, keys, effects, seq);
          final acceptedReceipt = await storeReceipt(
            ctx,
            keys,
            msgIdBytes: msgIdBytes,
            status: kStatusAccepted,
            reason: kReasonNone,
            seq: seq,
            head8: Uint8List.sublistView(entryHash, 0, 8),
            type: message.type,
            actorIdHex: fromIdHex,
          );
          await maybeCheckpoint(
            ctx,
            keys,
            seq: seq,
            headHash: entryHash,
          );
          if (touchedLotIds.isNotEmpty) {
            await retryPendingForLots(ctx, keys, touchedLotIds);
          }
          return acceptedReceipt;
      }
    });
  }

  static Future<void> _insertEntry(
    LedgerCtx ctx, {
    required int seq,
    required String msgIdHex,
    required int type,
    required String actorIdHex,
    required String bytesHex,
    required String status,
    required int statusCode,
    required int reasonCode,
    required Uint8List entryHash,
  }) async {
    await ctx.execute(
      'INSERT INTO "ledger_entry" ("seq", "msgId", "type", "actorId", "bytes", '
      '"receivedAt", "status", "statusCode", "reasonCode", "ledgerHash") '
      'VALUES (@seq, @msgId, @type, @actorId, @bytes, CURRENT_TIMESTAMP, '
      '@status, @statusCode, @reasonCode, @ledgerHash)',
      {
        'seq': seq,
        'msgId': msgIdHex,
        'type': type,
        'actorId': actorIdHex,
        'bytes': bytesHex,
        'status': status,
        'statusCode': statusCode,
        'reasonCode': reasonCode,
        'ledgerHash': hexEncode(entryHash),
      },
    );
  }
}

/// Thin wrapper around the codec's fallback message id so raw undecodable
/// frames get a deterministic id.
Uint8List codecMsgId(List<int> bytes) => msgId(bytes);
