import 'dart:convert';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import 'domain.dart';
import 'ledger_signing.dart';

class AcceptedProjections {
  const AcceptedProjections({
    required this.receipt,
    required this.notices,
    required this.checkpoint,
  });

  final ReceiptView receipt;
  final List<NoticeView> notices;
  final CheckpointView checkpoint;
}

class LedgerProjectionService {
  static String receiptStringFor(String type, String msgId, String entityId) {
    final prefix = msgId.length >= 8 ? msgId.substring(0, 8) : msgId;
    final entity = entityId.isEmpty ? '-' : entityId;
    return 'OK $type $entity $prefix';
  }

  static String pendingReceiptStringFor(String msgId, String dependency) {
    final prefix = msgId.length >= 8 ? msgId.substring(0, 8) : msgId;
    return 'PENDING $prefix $dependency';
  }

  static Future<ReceiptView> writePendingReceipt(
    Session session,
    Transaction tx, {
    required SignedMessage signed,
    required String missingDependency,
    required int now,
  }) async {
    final receiptText = pendingReceiptStringFor(
      signed.msgId,
      missingDependency,
    );
    final payload = jsonEncode(<String, Object?>{
      'status': PendingStatus.pending,
      'seq': 0,
      'msgId': signed.msgId,
      'messageType': signed.type.wireName,
      'actorId': signed.actorId,
      'entityId': '',
      'receipt': receiptText,
      'notices': const <String>[],
      'missingDependency': missingDependency,
      'createdAt': now,
    });
    final signature = LedgerSigning.sign(session, payload);
    final signerPublicKey = LedgerSigning.publicKeyHex(session);
    await _upsertReceipt(
      session,
      tx,
      msgId: signed.msgId,
      seq: 0,
      status: PendingStatus.pending,
      messageType: signed.type.wireName,
      actorId: signed.actorId,
      entityId: '',
      receipt: receiptText,
      noticesJson: '[]',
      payload: payload,
      signature: signature,
      signerPublicKey: signerPublicKey,
      createdAt: now,
    );
    return ReceiptView(
      msgId: signed.msgId,
      seq: 0,
      status: PendingStatus.pending,
      messageType: signed.type.wireName,
      actorId: signed.actorId,
      entityId: '',
      receipt: receiptText,
      notices: const [],
      payload: payload,
      signature: signature,
      signerPublicKey: signerPublicKey,
      createdAt: now,
    );
  }

  static Future<ReceiptView> writeFailedReceipt(
    Session session,
    Transaction tx, {
    required SignedMessage signed,
    required String code,
    required String detail,
    required int seq,
    required int now,
    List<String> notices = const [],
  }) async {
    final receiptText = 'ERR $code';
    final payload = jsonEncode(<String, Object?>{
      'status': PendingStatus.failed,
      'seq': seq,
      'msgId': signed.msgId,
      'messageType': signed.type.wireName,
      'actorId': signed.actorId,
      'entityId': '',
      'receipt': receiptText,
      'notices': notices,
      'detail': detail,
      'createdAt': now,
    });
    final signature = LedgerSigning.sign(session, payload);
    final signerPublicKey = LedgerSigning.publicKeyHex(session);
    await _upsertReceipt(
      session,
      tx,
      msgId: signed.msgId,
      seq: seq,
      status: PendingStatus.failed,
      messageType: signed.type.wireName,
      actorId: signed.actorId,
      entityId: '',
      receipt: receiptText,
      noticesJson: jsonEncode(notices),
      payload: payload,
      signature: signature,
      signerPublicKey: signerPublicKey,
      createdAt: now,
    );
    return ReceiptView(
      msgId: signed.msgId,
      seq: seq,
      status: PendingStatus.failed,
      messageType: signed.type.wireName,
      actorId: signed.actorId,
      entityId: '',
      receipt: receiptText,
      notices: notices,
      payload: payload,
      signature: signature,
      signerPublicKey: signerPublicKey,
      createdAt: now,
    );
  }

  /// Writes lot events, the signed receipt, signed notices, a signed chain
  /// checkpoint and an outbox row. All writes share the sequencer transaction.
  static Future<AcceptedProjections> writeAccepted(
    LedgerContext ctx,
    HandlerOutcome outcome, {
    required Set<String> noticeRecipients,
  }) async {
    final signed = ctx.signed;
    final entityId = outcome.entityId;
    final receiptText = receiptStringFor(
      signed.type.wireName,
      signed.msgId,
      entityId,
    );

    await recordLotEvents(ctx, outcome);

    final receiptPayload = jsonEncode(<String, Object?>{
      'status': LedgerEntryStatus.accepted,
      'seq': ctx.seq,
      'msgId': signed.msgId,
      'messageType': signed.type.wireName,
      'actorId': signed.actorId,
      'entityId': entityId,
      'receipt': receiptText,
      'notices': outcome.notices,
      'createdAt': ctx.now,
    });
    final receiptSignature = LedgerSigning.sign(ctx.session, receiptPayload);
    final signerPublicKey = LedgerSigning.publicKeyHex(ctx.session);
    await _upsertReceipt(
      ctx.session,
      ctx.tx,
      msgId: signed.msgId,
      seq: ctx.seq,
      status: LedgerEntryStatus.accepted,
      messageType: signed.type.wireName,
      actorId: signed.actorId,
      entityId: entityId,
      receipt: receiptText,
      noticesJson: jsonEncode(outcome.notices),
      payload: receiptPayload,
      signature: receiptSignature,
      signerPublicKey: signerPublicKey,
      createdAt: ctx.now,
    );
    final receipt = ReceiptView(
      msgId: signed.msgId,
      seq: ctx.seq,
      status: LedgerEntryStatus.accepted,
      messageType: signed.type.wireName,
      actorId: signed.actorId,
      entityId: entityId,
      receipt: receiptText,
      notices: outcome.notices,
      payload: receiptPayload,
      signature: receiptSignature,
      signerPublicKey: signerPublicKey,
      createdAt: ctx.now,
    );

    final notices = await _writeNotices(
      ctx,
      outcome,
      noticeRecipients: noticeRecipients,
    );
    final checkpoint = await _writeCheckpoint(ctx, outcome);
    await _writeOutbox(
      ctx,
      outcome,
      receipt: receipt,
      recipients: noticeRecipients,
    );

    return AcceptedProjections(
      receipt: receipt,
      notices: notices,
      checkpoint: checkpoint,
    );
  }

  static Future<void> recordLotEvents(
    LedgerContext ctx,
    HandlerOutcome outcome,
  ) async {
    final message = ctx.signed.message;
    Future<void> insert({
      required String eventType,
      required String lotId,
      String? relatedLotId,
      required int grams,
      Map<String, Object?> extra = const {},
    }) async {
      final eventId = deterministicId(
        'le',
        '${ctx.msgId}:$eventType:$lotId:${relatedLotId ?? ''}',
      );
      final payload = jsonEncode(<String, Object?>{
        'eventId': eventId,
        'seq': ctx.seq,
        'msgId': ctx.msgId,
        'eventType': eventType,
        'lotId': lotId,
        if (relatedLotId != null) 'relatedLotId': relatedLotId,
        'actorId': ctx.actorId,
        'grams': grams,
        'entityId': outcome.entityId,
        ...extra,
      });
      await dbExecute(
        ctx.session,
        'INSERT INTO lot_event (event_id, seq, msg_id, lot_id, '
        'related_lot_id, event_type, actor_id, grams, payload, created_at) '
        'VALUES (@eventId, @seq, @msgId, @lotId, @relatedLotId, @eventType, '
        '@actorId, @grams, @payload, @now) '
        'ON CONFLICT (event_id) DO NOTHING',
        params: {
          'eventId': eventId,
          'seq': ctx.seq,
          'msgId': ctx.msgId,
          'lotId': lotId,
          'relatedLotId': relatedLotId,
          'eventType': eventType,
          'actorId': ctx.actorId,
          'grams': grams,
          'payload': payload,
          'now': ctx.now,
        },
        tx: ctx.tx,
      );
    }

    switch (message) {
      case LotCreateMessage m:
        await insert(
          eventType: NoticeType.lotCreated,
          lotId: m.lotId,
          grams: m.grams,
          extra: {
            'materialCode': m.materialCode,
            'grade': m.grade,
            'contaminationBps': m.contaminationBps,
          },
        );
      case LotHandoverMessage m:
        await insert(
          eventType: NoticeType.lotHandoverRecorded,
          lotId: m.lotId,
          grams: m.grams,
          extra: {'toActorId': m.toActorId},
        );
      case LotReceiveMessage m:
        final related = m.orderId == null && outcome.entityId != m.lotId
            ? outcome.entityId
            : null;
        await insert(
          eventType: NoticeType.lotReceived,
          lotId: m.lotId,
          relatedLotId: related,
          grams: m.grams,
          extra: {
            'fromActorId': m.fromActorId,
            if (m.orderId != null) 'orderId': m.orderId,
            'resultEntityId': outcome.entityId,
          },
        );
      case LotSplitMessage m:
        await insert(
          eventType: NoticeType.lotSplit,
          lotId: m.lotId,
          relatedLotId: m.childLotId,
          grams: m.grams,
          extra: {'childLotId': m.childLotId},
        );
      case LotMergeMessage m:
        await insert(
          eventType: NoticeType.lotMerged,
          lotId: m.outputLotId,
          relatedLotId: m.parent1LotId,
          grams: m.grams,
          extra: {
            'outputLotId': m.outputLotId,
            'parentLotIds': [m.parent1LotId, m.parent2LotId],
          },
        );
      case LotProcessMessage m:
        await insert(
          eventType: NoticeType.lotProcessed,
          lotId: m.inputLotId,
          relatedLotId: m.outputLotId,
          grams: m.inputGrams,
          extra: {
            'outputLotId': m.outputLotId,
            'inputGrams': m.inputGrams,
            'outputGrams': m.outputGrams,
            'yieldBps': m.yieldBps,
          },
        );
      default:
        break;
    }
  }

  static Future<List<NoticeView>> _writeNotices(
    LedgerContext ctx,
    HandlerOutcome outcome, {
    required Set<String> noticeRecipients,
  }) async {
    final views = <NoticeView>[];
    final recipients = noticeRecipients.toList()..sort();
    final noticeTypes = outcome.notices.isEmpty
        ? const <String>[]
        : outcome.notices;
    for (final recipient in recipients) {
      for (var index = 0; index < noticeTypes.length; index++) {
        final noticeType = noticeTypes[index];
        final noticeId = deterministicId(
          'notice',
          '${ctx.msgId}:$noticeType:$recipient',
        );
        final payload = jsonEncode(<String, Object?>{
          'noticeId': noticeId,
          'seq': ctx.seq,
          'msgId': ctx.msgId,
          'actorId': recipient,
          'type': noticeType,
          'messageType': ctx.signed.type.wireName,
          'entityId': outcome.entityId,
          'sourceActorId': ctx.actorId,
          'createdAt': ctx.now,
        });
        final signature = LedgerSigning.sign(ctx.session, payload);
        final signerPublicKey = LedgerSigning.publicKeyHex(ctx.session);
        await dbExecute(
          ctx.session,
          'INSERT INTO notice (notice_id, seq, msg_id, actor_id, type, '
          'message_type, entity_id, source_actor_id, payload, signature, '
          'signer_public_key, created_at) '
          'VALUES (@noticeId, @seq, @msgId, @actorId, @type, @messageType, '
          '@entityId, @sourceActorId, @payload, @signature, @signerPublicKey, '
          '@now) ON CONFLICT (notice_id) DO NOTHING',
          params: {
            'noticeId': noticeId,
            'seq': ctx.seq,
            'msgId': ctx.msgId,
            'actorId': recipient,
            'type': noticeType,
            'messageType': ctx.signed.type.wireName,
            'entityId': outcome.entityId,
            'sourceActorId': ctx.actorId,
            'payload': payload,
            'signature': signature,
            'signerPublicKey': signerPublicKey,
            'now': ctx.now,
          },
          tx: ctx.tx,
        );
        views.add(
          NoticeView(
            noticeId: noticeId,
            seq: ctx.seq,
            msgId: ctx.msgId,
            actorId: recipient,
            type: noticeType,
            messageType: ctx.signed.type.wireName,
            entityId: outcome.entityId,
            sourceActorId: ctx.actorId,
            payload: payload,
            signature: signature,
            signerPublicKey: signerPublicKey,
            createdAt: ctx.now,
          ),
        );
      }
    }
    return views;
  }

  static Future<CheckpointView> _writeCheckpoint(
    LedgerContext ctx,
    HandlerOutcome outcome,
  ) async {
    final previous = await dbQueryOne(
      ctx.session,
      'SELECT * FROM checkpoint ORDER BY seq DESC LIMIT 1',
      tx: ctx.tx,
    );
    final prevHash = previous == null ? '' : asString(previous['head_hash']);
    final bytesHex = WireBytes.toHex(ctx.signed.raw);
    final headHash = sha256Hex(
      '$prevHash|${ctx.seq}|${ctx.msgId}|${ctx.signed.type.wireName}|'
      '${ctx.actorId}|${outcome.entityId}|$bytesHex',
    );
    final payload = jsonEncode(<String, Object?>{
      'seq': ctx.seq,
      'prevHash': prevHash,
      'headHash': headHash,
      'msgId': ctx.msgId,
      'messageType': ctx.signed.type.wireName,
      'actorId': ctx.actorId,
      'entityId': outcome.entityId,
      'createdAt': ctx.now,
    });
    final signature = LedgerSigning.sign(ctx.session, payload);
    final signerPublicKey = LedgerSigning.publicKeyHex(ctx.session);
    await dbExecute(
      ctx.session,
      'INSERT INTO checkpoint (seq, prev_hash, head_hash, msg_id, payload, '
      'signature, signer_public_key, created_at) '
      'VALUES (@seq, @prevHash, @headHash, @msgId, @payload, @signature, '
      '@signerPublicKey, @now) '
      'ON CONFLICT (seq) DO UPDATE SET prev_hash = EXCLUDED.prev_hash, '
      'head_hash = EXCLUDED.head_hash, msg_id = EXCLUDED.msg_id, '
      'payload = EXCLUDED.payload, signature = EXCLUDED.signature, '
      'signer_public_key = EXCLUDED.signer_public_key, '
      'created_at = EXCLUDED.created_at',
      params: {
        'seq': ctx.seq,
        'prevHash': prevHash,
        'headHash': headHash,
        'msgId': ctx.msgId,
        'payload': payload,
        'signature': signature,
        'signerPublicKey': signerPublicKey,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
    return CheckpointView(
      seq: ctx.seq,
      prevHash: prevHash,
      headHash: headHash,
      msgId: ctx.msgId,
      payload: payload,
      signature: signature,
      signerPublicKey: signerPublicKey,
      createdAt: ctx.now,
    );
  }

  static Future<void> _writeOutbox(
    LedgerContext ctx,
    HandlerOutcome outcome, {
    required ReceiptView receipt,
    required Set<String> recipients,
  }) async {
    final payload = jsonEncode(<String, Object?>{
      'seq': ctx.seq,
      'msgId': ctx.msgId,
      'messageType': ctx.signed.type.wireName,
      'entityId': outcome.entityId,
      'notices': outcome.notices,
      'recipients': (recipients.toList()..sort()),
      'receipt': receipt.receipt,
    });
    await dbExecute(
      ctx.session,
      'INSERT INTO outbox (msg_id, seq, target, payload, status, attempts, '
      "created_at, updated_at) VALUES (@msgId, @seq, 'notices', @payload, "
      "'PENDING', 0, @now, @now)",
      params: {
        'msgId': ctx.msgId,
        'seq': ctx.seq,
        'payload': payload,
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
  }

  static Future<void> _upsertReceipt(
    Session session,
    Transaction tx, {
    required String msgId,
    required int seq,
    required String status,
    required String messageType,
    required String actorId,
    required String entityId,
    required String receipt,
    required String noticesJson,
    required String payload,
    required String signature,
    required String signerPublicKey,
    required int createdAt,
  }) async {
    await dbExecute(
      session,
      'INSERT INTO receipt (msg_id, seq, status, message_type, actor_id, '
      'entity_id, receipt, notices_json, payload, signature, '
      'signer_public_key, created_at) '
      'VALUES (@msgId, @seq, @status, @messageType, @actorId, @entityId, '
      '@receipt, @noticesJson, @payload, @signature, @signerPublicKey, @now) '
      'ON CONFLICT (msg_id) DO UPDATE SET seq = EXCLUDED.seq, '
      'status = EXCLUDED.status, message_type = EXCLUDED.message_type, '
      'actor_id = EXCLUDED.actor_id, entity_id = EXCLUDED.entity_id, '
      'receipt = EXCLUDED.receipt, notices_json = EXCLUDED.notices_json, '
      'payload = EXCLUDED.payload, signature = EXCLUDED.signature, '
      'signer_public_key = EXCLUDED.signer_public_key',
      params: {
        'msgId': msgId,
        'seq': seq,
        'status': status,
        'messageType': messageType,
        'actorId': actorId,
        'entityId': entityId,
        'receipt': receipt,
        'noticesJson': noticesJson,
        'payload': payload,
        'signature': signature,
        'signerPublicKey': signerPublicKey,
        'now': createdAt,
      },
      tx: tx,
    );
  }
}
