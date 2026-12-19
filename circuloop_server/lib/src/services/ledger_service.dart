import 'dart:convert';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/future_calls.dart';
import '../generated/protocol.dart';
import 'credit_service.dart';
import 'dispute_service.dart';
import 'domain.dart';
import 'ledger_projection_service.dart';
import 'lot_service.dart';
import 'market_service.dart';
import 'mappers.dart';

class _LedgerTxResult {
  _LedgerTxResult({
    required this.result,
    required this.signed,
    this.outcome,
    this.projections,
    this.duplicate = false,
  });

  final LedgerSubmitResult result;
  final SignedMessage? signed;
  final HandlerOutcome? outcome;
  final AcceptedProjections? projections;
  final bool duplicate;
}

class LedgerService {
  /// Maximum number of messages accepted by one `submitBatch` call.
  static const int maxBatchSize = 100;

  /// Maximum number of automatic retries for an out-of-order message waiting
  /// on a missing dependency.
  static const int maxPendingRetries = 5;

  /// Delay before a scheduled pending-message retry is eligible to run.
  static const Duration pendingRetryDelay = Duration(milliseconds: 500);

  static Future<LedgerSubmitResult> accept(
    Session session,
    Uint8List bytes,
  ) async {
    SignedMessage signed;
    try {
      signed = SignedMessage.decode(bytes);
    } on CodecException catch (error) {
      return _reject(
        code: error.code,
        detail: error.message,
        messageType: _guessMessageType(bytes),
      );
    }

    try {
      final actor = await dbQueryOne(
        session,
        'SELECT * FROM actors WHERE actor_id = @actorId',
        params: {'actorId': signed.actorId},
      );
      if (actor == null) {
        return _reject(
          code: RejectCode.unknownActor,
          detail: 'actor is not registered',
          msgId: signed.msgId,
          messageType: signed.type.wireName,
        );
      }
      final publicKey = asString(actor['public_key']);
      final expectedActorId = P256Crypto.actorIdFromPublicKey(publicKey);
      if (expectedActorId != signed.actorId) {
        return _reject(
          code: RejectCode.badPublicKey,
          detail: 'registered actor key does not derive the actor id',
          msgId: signed.msgId,
          messageType: signed.type.wireName,
        );
      }
      if (!signed.verify(publicKey)) {
        return _reject(
          code: RejectCode.badSignature,
          detail: 'signature verification failed',
          msgId: signed.msgId,
          messageType: signed.type.wireName,
        );
      }
    } on CodecException catch (error) {
      return _reject(
        code: error.code,
        detail: error.message,
        msgId: signed.msgId,
        messageType: signed.type.wireName,
      );
    }

    _LedgerTxResult txResult;
    try {
      txResult = await _acceptTransaction(session, signed);
    } on LedgerPending catch (pending) {
      return _queuePending(session, signed, pending.missingDependency);
    } on LedgerReject catch (reject) {
      return _reject(
        code: reject.code,
        detail: reject.detail,
        msgId: signed.msgId,
        messageType: signed.type.wireName,
      );
    } catch (error) {
      session.log('Ledger submit failed: $error');
      return _reject(
        code: RejectCode.internalError,
        detail: 'internal error while processing the message',
        msgId: signed.msgId,
        messageType: signed.type.wireName,
      );
    }

    if (!txResult.duplicate &&
        txResult.outcome != null &&
        txResult.projections != null &&
        txResult.signed != null) {
      await _postCommit(
        session,
        signed: txResult.signed!,
        outcome: txResult.outcome!,
        projections: txResult.projections!,
        entityId: txResult.result.entityId,
      );
    }
    return txResult.result;
  }

  static Future<_LedgerTxResult> _acceptTransaction(
    Session session,
    SignedMessage signed,
  ) {
    return session.db.transaction((tx) async {
      await advisoryLedgerLock(session, tx);
      // The single ledger_head row is the sequencer lock. Every accepted
      // message updates it inside this transaction, so concurrent submits are
      // serialized and sequence numbers are gapless.
      final headRow = await dbQueryOne(
        session,
        'SELECT seq FROM ledger_head WHERE id = 1 FOR UPDATE',
        tx: tx,
      );
      if (headRow == null) {
        throw StateError('ledger_head row is missing');
      }

      final duplicate = await _findDuplicate(session, tx, signed);
      if (duplicate != null) return duplicate;

      final existingPending = await dbQueryOne(
        session,
        'SELECT * FROM pending_message WHERE msg_id = @msgId FOR UPDATE',
        params: {'msgId': signed.msgId},
        tx: tx,
      );
      if (existingPending != null) {
        final pendingStatus = asString(existingPending['status']);
        if (pendingStatus == PendingStatus.pending) {
          return _duplicatePendingResult(session, tx, signed, existingPending);
        }
        if (pendingStatus == PendingStatus.failed) {
          final receipt = await _receiptRow(session, tx, signed.msgId);
          return _failedPendingDuplicate(signed, existingPending, receipt);
        }
      }

      final now = nowSeconds();
      await MarketService.expireListings(session, tx, now);
      await MarketService.expireOverdueOrders(session, tx, now);

      final seq = asInt(headRow['seq']) + 1;
      final ctx = LedgerContext(
        session: session,
        tx: tx,
        signed: signed,
        now: now,
        seq: seq,
      );
      final outcome = await _dispatch(ctx);
      final receiptText = LedgerProjectionService.receiptStringFor(
        signed.type.wireName,
        signed.msgId,
        outcome.entityId,
      );
      final recipients = await _noticeRecipients(ctx, outcome);
      final projections = await LedgerProjectionService.writeAccepted(
        ctx,
        outcome,
        noticeRecipients: recipients,
      );

      await _writeLedgerEntry(
        ctx,
        outcome,
        receiptText: receiptText,
      );
      await dbExecute(
        session,
        'UPDATE ledger_head SET seq = @seq, updated_at = @now WHERE id = 1',
        params: {'seq': seq, 'now': now},
        tx: tx,
      );
      if (existingPending != null) {
        await dbExecute(
          session,
          "UPDATE pending_message SET status = 'RESOLVED', resolved_seq = @seq, "
          'receipt = @receipt, retry_count = retry_count, updated_at = @now '
          'WHERE msg_id = @msgId',
          params: {
            'seq': seq,
            'receipt': receiptText,
            'now': now,
            'msgId': signed.msgId,
          },
          tx: tx,
        );
      }
      return _LedgerTxResult(
        result: LedgerSubmitResult(
          accepted: true,
          duplicate: false,
          msgId: signed.msgId,
          messageType: signed.type.wireName,
          code: 'ok',
          detail: 'accepted',
          entityId: outcome.entityId,
          receipt: receiptText,
          notices: outcome.notices,
          seq: seq,
          status: LedgerEntryStatus.accepted,
          receiptSignature: projections.receipt.signature,
          signerPublicKey: projections.receipt.signerPublicKey,
        ),
        signed: signed,
        outcome: outcome,
        projections: projections,
      );
    });
  }

  static Future<_LedgerTxResult?> _findDuplicate(
    Session session,
    Transaction tx,
    SignedMessage signed,
  ) async {
    final entry = await dbQueryOne(
      session,
      'SELECT * FROM ledger_entry WHERE msg_id = @msgId',
      params: {'msgId': signed.msgId},
      tx: tx,
    );
    if (entry != null) {
      return _duplicateFromEntry(session, tx, signed, entry);
    }
    final legacy = await dbQueryOne(
      session,
      'SELECT * FROM ledger_messages WHERE msg_id = @msgId',
      params: {'msgId': signed.msgId},
      tx: tx,
    );
    if (legacy != null) {
      final receipt = await _receiptRow(session, tx, signed.msgId);
      final notices = receipt != null
          ? decodeNoticesJson(receipt['notices_json'])
          : decodeNoticesJson(legacy['notices_json']);
      final entityId = asString(legacy['entity_id']);
      final receiptText = asString(legacy['receipt']);
      return _LedgerTxResult(
        result: LedgerSubmitResult(
          accepted: true,
          duplicate: true,
          msgId: signed.msgId,
          messageType: asString(legacy['message_type']),
          code: 'duplicate',
          detail: 'message was already accepted',
          entityId: entityId,
          receipt: receiptText,
          notices: notices,
          seq: receipt == null ? 0 : asInt(receipt['seq']),
          status: LedgerEntryStatus.accepted,
          receiptSignature: receipt == null
              ? ''
              : asString(receipt['signature']),
          signerPublicKey: receipt == null
              ? ''
              : asString(receipt['signer_public_key']),
        ),
        signed: signed,
        duplicate: true,
      );
    }
    return null;
  }

  static Future<_LedgerTxResult> _duplicateFromEntry(
    Session session,
    Transaction tx,
    SignedMessage signed,
    Map<String, dynamic> entry,
  ) async {
    final receipt = await _receiptRow(session, tx, signed.msgId);
    final notices = receipt != null
        ? decodeNoticesJson(receipt['notices_json'])
        : decodeNoticesJson(entry['notices_json']);
    return _LedgerTxResult(
      result: LedgerSubmitResult(
        accepted: true,
        duplicate: true,
        msgId: signed.msgId,
        messageType: asString(entry['message_type']),
        code: 'duplicate',
        detail: 'message was already accepted',
        entityId: asString(entry['entity_id']),
        receipt: asString(entry['receipt']),
        notices: notices,
        seq: asInt(entry['seq']),
        status: asString(entry['status']),
        receiptSignature: receipt == null ? '' : asString(receipt['signature']),
        signerPublicKey: receipt == null
            ? ''
            : asString(receipt['signer_public_key']),
      ),
      signed: signed,
      duplicate: true,
    );
  }

  static Future<_LedgerTxResult> _duplicatePendingResult(
    Session session,
    Transaction tx,
    SignedMessage signed,
    Map<String, dynamic> pendingRow,
  ) async {
    final msgId = asString(pendingRow['msg_id']);
    final receipt = await _receiptRow(session, tx, msgId);
    final receiptText = receipt != null
        ? asString(receipt['receipt'])
        : asString(pendingRow['receipt']);
    return _LedgerTxResult(
      result: LedgerSubmitResult(
        accepted: true,
        duplicate: true,
        msgId: msgId,
        messageType: asString(pendingRow['message_type']),
        code: RejectCode.pending,
        detail:
            'message is pending dependency ${asString(pendingRow['missing_dependency'])}',
        entityId: '',
        receipt: receiptText,
        notices: const [],
        seq: 0,
        status: PendingStatus.pending,
        receiptSignature: receipt == null
            ? ''
            : asString(receipt['signature']),
        signerPublicKey: receipt == null
            ? ''
            : asString(receipt['signer_public_key']),
      ),
      signed: signed,
      duplicate: true,
    );
  }

  static _LedgerTxResult _failedPendingDuplicate(
    SignedMessage signed,
    Map<String, dynamic> pendingRow,
    Map<String, dynamic>? receipt,
  ) {
    final receiptText = receipt != null
        ? asString(receipt['receipt'])
        : asString(pendingRow['receipt']);
    final code = receiptText.startsWith('ERR ')
        ? receiptText.substring(4)
        : RejectCode.dependencyTimeout;
    return _LedgerTxResult(
      result: LedgerSubmitResult(
        accepted: false,
        duplicate: true,
        msgId: signed.msgId,
        messageType: asString(pendingRow['message_type']),
        code: code,
        detail: receipt == null
            ? 'pending message exhausted its retries'
            : asString(receipt['payload']),
        entityId: '',
        receipt: receiptText,
        notices: const [],
        seq: 0,
        status: PendingStatus.failed,
        receiptSignature: receipt == null
            ? ''
            : asString(receipt['signature']),
        signerPublicKey: receipt == null
            ? ''
            : asString(receipt['signer_public_key']),
      ),
      signed: signed,
      duplicate: true,
    );
  }

  static Future<Map<String, dynamic>?> _receiptRow(
    Session session,
    Transaction tx,
    String msgId,
  ) {
    return dbQueryOne(
      session,
      'SELECT * FROM receipt WHERE msg_id = @msgId',
      params: {'msgId': msgId},
      tx: tx,
    );
  }

  static Future<void> _writeLedgerEntry(
    LedgerContext ctx,
    HandlerOutcome outcome, {
    required String receiptText,
  }) async {
    final signed = ctx.signed;
    await dbExecute(
      ctx.session,
      'INSERT INTO ledger_entry (seq, msg_id, type, message_type, actor_id, '
      'bytes, received_at, status, entity_id, receipt, notices_json) '
      'VALUES (@seq, @msgId, @type, @type, @actorId, decode(@rawHex, \'hex\'), '
      '@now, @status, @entityId, @receipt, @notices)',
      params: {
        'seq': ctx.seq,
        'msgId': signed.msgId,
        'type': signed.type.wireName,
        'actorId': signed.actorId,
        'rawHex': WireBytes.toHex(signed.raw),
        'now': ctx.now,
        'status': LedgerEntryStatus.accepted,
        'entityId': outcome.entityId,
        'receipt': receiptText,
        'notices': jsonEncode(outcome.notices),
      },
      tx: ctx.tx,
    );
    // Keep the legacy audit table in sync for existing readers and tests.
    await dbExecute(
      ctx.session,
      'INSERT INTO ledger_messages (msg_id, message_type, actor_id, body, '
      'signature, raw, receipt, entity_id, notices_json, created_at) '
      'VALUES (@msgId, @type, @actorId, decode(@bodyHex, \'hex\'), '
      'decode(@sigHex, \'hex\'), decode(@rawHex, \'hex\'), @receipt, '
      '@entityId, @notices, @now) '
      'ON CONFLICT (msg_id) DO NOTHING',
      params: {
        'msgId': signed.msgId,
        'type': signed.type.wireName,
        'actorId': signed.actorId,
        'bodyHex': WireBytes.toHex(signed.body),
        'sigHex': WireBytes.toHex(signed.signature),
        'rawHex': WireBytes.toHex(signed.raw),
        'receipt': receiptText,
        'entityId': outcome.entityId,
        'notices': jsonEncode(outcome.notices),
        'now': ctx.now,
      },
      tx: ctx.tx,
    );
  }

  static Future<Set<String>> _noticeRecipients(
    LedgerContext ctx,
    HandlerOutcome outcome,
  ) async {
    final recipients = <String>{ctx.actorId};
    final message = ctx.signed.message;
    switch (message) {
      case LotHandoverMessage m:
        recipients.add(m.toActorId);
      case LotReceiveMessage m:
        recipients.add(m.fromActorId);
      case CreditTransferMessage m:
        recipients.add(m.toActorId);
      case OrderMessage m:
        final listing = await dbQueryOne(
          ctx.session,
          'SELECT owner_actor_id FROM listings WHERE listing_id = @id',
          params: {'id': m.listingId},
          tx: ctx.tx,
        );
        if (listing != null) {
          recipients.add(asString(listing['owner_actor_id']));
        }
      case OrderCancelMessage m:
        final order = await dbQueryOne(
          ctx.session,
          'SELECT buyer_actor_id, seller_actor_id FROM orders '
          'WHERE order_id = @id',
          params: {'id': m.orderId},
          tx: ctx.tx,
        );
        if (order != null) {
          recipients.add(asString(order['buyer_actor_id']));
          recipients.add(asString(order['seller_actor_id']));
        }
      case DisputeResolveMessage m:
        final dispute = await dbQueryOne(
          ctx.session,
          'SELECT order_id FROM disputes WHERE dispute_id = @id',
          params: {'id': m.disputeId},
          tx: ctx.tx,
        );
        if (dispute != null) {
          final order = await dbQueryOne(
            ctx.session,
            'SELECT buyer_actor_id, seller_actor_id FROM orders '
            'WHERE order_id = @id',
            params: {'id': asString(dispute['order_id'])},
            tx: ctx.tx,
          );
          if (order != null) {
            recipients.add(asString(order['buyer_actor_id']));
            recipients.add(asString(order['seller_actor_id']));
          }
        }
      default:
        break;
    }
    recipients.remove('');
    return recipients;
  }

  static Future<LedgerSubmitResult> _queuePending(
    Session session,
    SignedMessage signed,
    String missingDependency,
  ) async {
    _LedgerTxResult queueResult;
    try {
      queueResult = await session.db.transaction((tx) async {
        await advisoryLedgerLock(session, tx);
        final duplicate = await _findDuplicate(session, tx, signed);
        if (duplicate != null) return duplicate;
        final existing = await dbQueryOne(
          session,
          'SELECT * FROM pending_message WHERE msg_id = @msgId FOR UPDATE',
          params: {'msgId': signed.msgId},
          tx: tx,
        );
        if (existing != null) {
          final pendingStatus = asString(existing['status']);
          if (pendingStatus == PendingStatus.pending) {
            return _duplicatePendingResult(session, tx, signed, existing);
          }
          if (pendingStatus == PendingStatus.failed) {
            final receipt = await _receiptRow(session, tx, signed.msgId);
            return _failedPendingDuplicate(signed, existing, receipt);
          }
        }
        final now = nowSeconds();
        final receipt = await LedgerProjectionService.writePendingReceipt(
          session,
          tx,
          signed: signed,
          missingDependency: missingDependency,
          now: now,
        );
        await dbExecute(
          session,
          'INSERT INTO pending_message (msg_id, message_type, actor_id, bytes, '
          'missing_dependency, retry_count, max_retries, status, receipt, '
          'created_at, updated_at) '
          'VALUES (@msgId, @messageType, @actorId, decode(@rawHex, \'hex\'), '
          '@dependency, 0, @maxRetries, @status, @receipt, @now, @now)',
          params: {
            'msgId': signed.msgId,
            'messageType': signed.type.wireName,
            'actorId': signed.actorId,
            'rawHex': WireBytes.toHex(signed.raw),
            'dependency': missingDependency,
            'maxRetries': maxPendingRetries,
            'status': PendingStatus.pending,
            'receipt': receipt.receipt,
            'now': now,
          },
          tx: tx,
        );
        return _LedgerTxResult(
          result: LedgerSubmitResult(
            accepted: true,
            duplicate: false,
            msgId: signed.msgId,
            messageType: signed.type.wireName,
            code: RejectCode.pending,
            detail: 'waiting for dependency $missingDependency',
            entityId: '',
            receipt: receipt.receipt,
            notices: const [],
            seq: 0,
            status: PendingStatus.pending,
            receiptSignature: receipt.signature,
            signerPublicKey: receipt.signerPublicKey,
          ),
          signed: signed,
          duplicate: false,
        );
      });
    } catch (error) {
      session.log('Failed to queue pending message: $error');
      return _reject(
        code: RejectCode.internalError,
        detail: 'internal error while queueing the message',
        msgId: signed.msgId,
        messageType: signed.type.wireName,
      );
    }

    if (!queueResult.duplicate) {
      await _schedulePendingRetry(session, signed.msgId, attempt: 0);
    }
    return queueResult.result;
  }

  static Future<void> _schedulePendingRetry(
    Session session,
    String msgId, {
    required int attempt,
  }) async {
    try {
      final time = DateTime.now().toUtc().add(pendingRetryDelay);
      await session.serverpod.futureCalls
          .callAtTime(
            time,
            identifier: 'pending-retry-$msgId-$attempt',
          )
          .pendingMessageRetry
          .retryPending(msgId);
    } catch (error) {
      session.log('Failed to schedule pending retry for $msgId: $error');
    }
  }

  /// Retries one pending message. Called by the scheduled future call and
  /// also inline after a dependency-producing message is accepted.
  static Future<void> retryPendingMessage(Session session, String msgId) async {
    _LedgerTxResult? accepted;
    try {
      accepted = await _attemptPending(session, msgId);
    } on LedgerPending catch (pending) {
      final nextAttempt = await _recordPendingMiss(
        session,
        msgId,
        pending.missingDependency,
      );
      if (nextAttempt != null) {
        await _schedulePendingRetry(session, msgId, attempt: nextAttempt);
      }
      return;
    } on LedgerReject catch (reject) {
      await _recordPendingFailure(
        session,
        msgId,
        code: reject.code,
        detail: reject.detail,
      );
      return;
    } catch (error) {
      session.log('Pending message retry failed for $msgId: $error');
      final nextAttempt = await _recordPendingMiss(
        session,
        msgId,
        'retry_error',
      );
      if (nextAttempt != null) {
        await _schedulePendingRetry(session, msgId, attempt: nextAttempt);
      }
      return;
    }

    if (accepted != null &&
        accepted.outcome != null &&
        accepted.projections != null &&
        accepted.signed != null) {
      await _postCommit(
        session,
        signed: accepted.signed!,
        outcome: accepted.outcome!,
        projections: accepted.projections!,
        entityId: accepted.result.entityId,
      );
    }
  }

  /// Retries all pending messages, optionally restricted to a dependency
  /// prefix such as `lot:<id>` or `handover:<lotId>`.
  static Future<int> retryPendingMessages(
    Session session, {
    String? dependencyPrefix,
  }) async {
    final params = <String, Object?>{};
    var where = "status = 'PENDING'";
    if (dependencyPrefix != null && dependencyPrefix.isNotEmpty) {
      where += ' AND missing_dependency LIKE @pattern';
      params['pattern'] = '$dependencyPrefix%';
    }
    final rows = await dbQuery(
      session,
      'SELECT msg_id FROM pending_message WHERE $where '
      'ORDER BY created_at ASC, msg_id ASC',
      params: params,
    );
    var resolved = 0;
    for (final row in rows) {
      final msgId = asString(row['msg_id']);
      await retryPendingMessage(session, msgId);
      final updated = await dbQueryOne(
        session,
        'SELECT status FROM pending_message WHERE msg_id = @msgId',
        params: {'msgId': msgId},
      );
      if (updated != null &&
          asString(updated['status']) == PendingStatus.resolved) {
        resolved++;
      }
    }
    return resolved;
  }

  static Future<_LedgerTxResult?> _attemptPending(
    Session session,
    String msgId,
  ) {
    return session.db.transaction((tx) async {
      await advisoryLedgerLock(session, tx);
      final headRow = await dbQueryOne(
        session,
        'SELECT seq FROM ledger_head WHERE id = 1 FOR UPDATE',
        tx: tx,
      );
      if (headRow == null) throw StateError('ledger_head row is missing');
      final pendingRow = await dbQueryOne(
        session,
        'SELECT * FROM pending_message WHERE msg_id = @msgId FOR UPDATE',
        params: {'msgId': msgId},
        tx: tx,
      );
      if (pendingRow == null ||
          asString(pendingRow['status']) != PendingStatus.pending) {
        return null;
      }
      final rawBytes = pendingRow['bytes'];
      final bytes = rawBytes is Uint8List
          ? rawBytes
          : Uint8List.fromList(
              rawBytes is List
                  ? [for (final value in rawBytes) asInt(value)]
                  : const <int>[],
            );
      final signed = SignedMessage.decode(bytes);
      final duplicate = await _findDuplicate(session, tx, signed);
      if (duplicate != null) {
        await dbExecute(
          session,
          "UPDATE pending_message SET status = 'RESOLVED', resolved_seq = @seq, "
          'receipt = @receipt, updated_at = @now WHERE msg_id = @msgId',
          params: {
            'seq': duplicate.result.seq,
            'receipt': duplicate.result.receipt,
            'now': nowSeconds(),
            'msgId': msgId,
          },
          tx: tx,
        );
        return null;
      }

      final now = nowSeconds();
      await MarketService.expireListings(session, tx, now);
      await MarketService.expireOverdueOrders(session, tx, now);
      final seq = asInt(headRow['seq']) + 1;
      final ctx = LedgerContext(
        session: session,
        tx: tx,
        signed: signed,
        now: now,
        seq: seq,
      );
      final outcome = await _dispatch(ctx);
      final receiptText = LedgerProjectionService.receiptStringFor(
        signed.type.wireName,
        signed.msgId,
        outcome.entityId,
      );
      final recipients = await _noticeRecipients(ctx, outcome);
      final projections = await LedgerProjectionService.writeAccepted(
        ctx,
        outcome,
        noticeRecipients: recipients,
      );
      await _writeLedgerEntry(ctx, outcome, receiptText: receiptText);
      await dbExecute(
        session,
        'UPDATE ledger_head SET seq = @seq, updated_at = @now WHERE id = 1',
        params: {'seq': seq, 'now': now},
        tx: tx,
      );
      await dbExecute(
        session,
        "UPDATE pending_message SET status = 'RESOLVED', resolved_seq = @seq, "
        'missing_dependency = missing_dependency, receipt = @receipt, '
        'updated_at = @now WHERE msg_id = @msgId',
        params: {
          'seq': seq,
          'receipt': receiptText,
          'now': now,
          'msgId': msgId,
        },
        tx: tx,
      );
      return _LedgerTxResult(
        result: LedgerSubmitResult(
          accepted: true,
          duplicate: false,
          msgId: signed.msgId,
          messageType: signed.type.wireName,
          code: 'ok',
          detail: 'accepted after retry',
          entityId: outcome.entityId,
          receipt: receiptText,
          notices: outcome.notices,
          seq: seq,
          status: LedgerEntryStatus.accepted,
          receiptSignature: projections.receipt.signature,
          signerPublicKey: projections.receipt.signerPublicKey,
        ),
        signed: signed,
        outcome: outcome,
        projections: projections,
      );
    });
  }

  /// Records a retry miss. Returns the next retry attempt number when another
  /// scheduled retry should be created, or `null` when the message is no longer
  /// pending or has exhausted its retry budget.
  static Future<int?> _recordPendingMiss(
    Session session,
    String msgId,
    String missingDependency,
  ) async {
    try {
      return await session.db.transaction((tx) async {
        await advisoryLedgerLock(session, tx);
        final row = await dbQueryOne(
          session,
          'SELECT * FROM pending_message WHERE msg_id = @msgId FOR UPDATE',
          params: {'msgId': msgId},
          tx: tx,
        );
        if (row == null || asString(row['status']) != PendingStatus.pending) {
          return null;
        }
        final nextRetry = asInt(row['retry_count']) + 1;
        final maxRetries = asInt(row['max_retries']);
        final now = nowSeconds();
        if (nextRetry >= maxRetries) {
          final receipt = await LedgerProjectionService.writeFailedReceipt(
            session,
            tx,
            signed: _signedFromPendingRow(row),
            code: RejectCode.dependencyTimeout,
            detail:
                'dependency $missingDependency was not resolved after '
                '$maxRetries retries',
            seq: 0,
            now: now,
          );
          await dbExecute(
            session,
            "UPDATE pending_message SET status = 'FAILED', retry_count = @retry, "
            'missing_dependency = @dependency, receipt = @receipt, '
            'updated_at = @now WHERE msg_id = @msgId',
            params: {
              'retry': nextRetry,
              'dependency': missingDependency,
              'receipt': receipt.receipt,
              'now': now,
              'msgId': msgId,
            },
            tx: tx,
          );
          return null;
        }
        await dbExecute(
          session,
          'UPDATE pending_message SET retry_count = @retry, '
          'missing_dependency = @dependency, updated_at = @now '
          'WHERE msg_id = @msgId',
          params: {
            'retry': nextRetry,
            'dependency': missingDependency,
            'now': now,
            'msgId': msgId,
          },
          tx: tx,
        );
        return nextRetry;
      });
    } catch (error) {
      session.log('Failed to record pending miss for $msgId: $error');
      return null;
    }
  }

  static Future<void> _recordPendingFailure(
    Session session,
    String msgId, {
    required String code,
    required String detail,
  }) async {
    try {
      await session.db.transaction((tx) async {
        await advisoryLedgerLock(session, tx);
        final row = await dbQueryOne(
          session,
          'SELECT * FROM pending_message WHERE msg_id = @msgId FOR UPDATE',
          params: {'msgId': msgId},
          tx: tx,
        );
        if (row == null || asString(row['status']) != PendingStatus.pending) {
          return;
        }
        final now = nowSeconds();
        final receipt = await LedgerProjectionService.writeFailedReceipt(
          session,
          tx,
          signed: _signedFromPendingRow(row),
          code: code,
          detail: detail,
          seq: 0,
          now: now,
        );
        await dbExecute(
          session,
          "UPDATE pending_message SET status = 'FAILED', receipt = @receipt, "
          'updated_at = @now WHERE msg_id = @msgId',
          params: {'receipt': receipt.receipt, 'now': now, 'msgId': msgId},
          tx: tx,
        );
      });
    } catch (error) {
      session.log('Failed to record pending failure for $msgId: $error');
    }
  }

  static SignedMessage _signedFromPendingRow(Map<String, dynamic> row) {
    final rawBytes = row['bytes'];
    final bytes = rawBytes is Uint8List
        ? rawBytes
        : Uint8List.fromList(
            rawBytes is List
                ? [for (final value in rawBytes) asInt(value)]
                : const <int>[],
          );
    return SignedMessage.decode(bytes);
  }

  static Future<void> _postCommit(
    Session session, {
    required SignedMessage signed,
    required HandlerOutcome outcome,
    required AcceptedProjections projections,
    required String entityId,
  }) async {
    for (final notice in projections.notices) {
      try {
        await session.messages.postMessage(
          noticeWatchChannel(notice.actorId),
          notice,
        );
      } catch (_) {
        // Notices are persisted transactionally; live push is best effort.
      }
    }
    final schedule = outcome.scheduleOrderExpiry;
    if (schedule != null) {
      await _scheduleExpiry(session, schedule.orderId, schedule.expiresAt);
    }
    for (final disputeId in outcome.changedDisputeIds) {
      await _publishDispute(session, disputeId);
    }
    final prefixes = _dependencyPrefixesFor(signed.message, entityId);
    for (final prefix in prefixes) {
      try {
        await retryPendingMessages(session, dependencyPrefix: prefix);
      } catch (error) {
        session.log('Inline pending retry failed for $prefix: $error');
      }
    }
  }

  static List<String> _dependencyPrefixesFor(
    WireMessage message,
    String entityId,
  ) {
    final prefixes = <String>{};
    switch (message) {
      case LotCreateMessage m:
        prefixes.add('lot:${m.lotId}');
      case LotHandoverMessage m:
        prefixes.add('handover:${m.lotId}:');
      case LotSplitMessage m:
        prefixes.add('lot:${m.childLotId}');
      case LotMergeMessage m:
        prefixes.add('lot:${m.outputLotId}');
      case LotProcessMessage m:
        prefixes.add('lot:${m.outputLotId}');
      case LotReceiveMessage m:
        if (entityId.isNotEmpty && entityId != m.lotId) {
          prefixes.add('lot:$entityId');
        }
      default:
        break;
    }
    if (entityId.isNotEmpty) prefixes.add('lot:$entityId');
    return prefixes.toList();
  }

  static Future<HandlerOutcome> _dispatch(LedgerContext ctx) {
    return switch (ctx.signed.message) {
      LotCreateMessage m => LotService.handleCreate(ctx, m),
      LotHandoverMessage m => LotService.handleHandover(ctx, m),
      LotReceiveMessage m => LotService.handleReceive(ctx, m),
      LotSplitMessage m => LotService.handleSplit(ctx, m),
      LotMergeMessage m => LotService.handleMerge(ctx, m),
      LotProcessMessage m => LotService.handleProcess(ctx, m),
      ListingMessage m => MarketService.handleListing(ctx, m),
      OrderMessage m => MarketService.handleOrder(ctx, m),
      OrderCancelMessage m => MarketService.handleOrderCancel(ctx, m),
      CreditMintMessage m => CreditService.handleMint(ctx, m),
      CreditTransferMessage m => CreditService.handleTransfer(ctx, m),
      CreditRetireMessage m => CreditService.handleRetire(ctx, m),
      DisputeMessage m => DisputeService.handleExplicit(ctx, m),
      DisputeResolveMessage m => DisputeService.handleResolve(ctx, m),
    };
  }

  static Future<void> _scheduleExpiry(
    Session session,
    String orderId,
    int expiresAt,
  ) async {
    final time = DateTime.fromMillisecondsSinceEpoch(
      expiresAt * 1000,
      isUtc: true,
    );
    await session.serverpod.futureCalls
        .callAtTime(time, identifier: 'order-expiry-$orderId')
        .orderExpiry
        .expireOrder(orderId);
  }

  static Future<void> _publishDispute(Session session, String disputeId) async {
    try {
      final row = await dbQueryOne(
        session,
        'SELECT * FROM disputes WHERE dispute_id = @disputeId',
        params: {'disputeId': disputeId},
      );
      if (row == null) return;
      await session.messages.postMessage(
        disputeWatchChannel,
        disputeViewFromRow(row),
      );
    } catch (_) {
      // The ledger decision is already committed; live stream publication is
      // best effort and watchers can resubscribe to get the snapshot.
    }
  }

  static LedgerSubmitResult _reject({
    required String code,
    required String detail,
    String msgId = '',
    String messageType = '',
  }) {
    return LedgerSubmitResult(
      accepted: false,
      duplicate: false,
      msgId: msgId,
      messageType: messageType,
      code: code,
      detail: detail,
      entityId: '',
      receipt: 'ERR $code',
      notices: const [],
      seq: 0,
      status: LedgerEntryStatus.rejected,
      receiptSignature: '',
      signerPublicKey: '',
    );
  }

  /// Rejected result returned when the API rate limiter blocks a request.
  static LedgerSubmitResult rateLimitedResult(Uint8List bytes) {
    var msgId = '';
    var messageType = _guessMessageType(bytes);
    try {
      final signed = SignedMessage.decode(bytes);
      msgId = signed.msgId;
      messageType = signed.type.wireName;
    } catch (_) {
      // Keep the best-effort message type for malformed input.
    }
    return _reject(
      code: RejectCode.rateLimited,
      detail: 'too many requests; retry later',
      msgId: msgId,
      messageType: messageType,
    );
  }

  static String _guessMessageType(Uint8List bytes) {
    if (bytes.length < 2) return '';
    try {
      return MessageType.fromCode(bytes[1]).wireName;
    } catch (_) {
      return '';
    }
  }
}
