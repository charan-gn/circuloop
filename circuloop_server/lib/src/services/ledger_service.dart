import 'dart:convert';
import 'dart:typed_data';

import 'package:circuloop_codec/circuloop_codec.dart';
import 'package:serverpod/serverpod.dart';

import '../generated/future_calls.dart';
import '../generated/protocol.dart';
import 'credit_service.dart';
import 'dispute_service.dart';
import 'domain.dart';
import 'lot_service.dart';
import 'market_service.dart';
import 'mappers.dart';

class _LedgerTxResult {
  _LedgerTxResult({
    required this.result,
    required this.outcome,
    required this.duplicate,
  });

  final LedgerSubmitResult result;
  final HandlerOutcome? outcome;
  final bool duplicate;
}

class LedgerService {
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
      txResult = await session.db.transaction((tx) async {
        await advisoryLedgerLock(session, tx);
        final duplicateRow = await dbQueryOne(
          session,
          'SELECT * FROM ledger_messages WHERE msg_id = @msgId',
          params: {'msgId': signed.msgId},
          tx: tx,
        );
        if (duplicateRow != null) {
          final notices = _decodeNotices(
            asString(duplicateRow['notices_json']),
          );
          return _LedgerTxResult(
            result: LedgerSubmitResult(
              accepted: true,
              duplicate: true,
              msgId: signed.msgId,
              messageType: asString(duplicateRow['message_type']),
              code: 'duplicate',
              detail: 'message was already accepted',
              entityId: asString(duplicateRow['entity_id']),
              receipt: asString(duplicateRow['receipt']),
              notices: notices,
            ),
            outcome: null,
            duplicate: true,
          );
        }

        final now = nowSeconds();
        await MarketService.expireListings(session, tx, now);
        await MarketService.expireOverdueOrders(session, tx, now);

        final ctx = LedgerContext(
          session: session,
          tx: tx,
          signed: signed,
          now: now,
        );
        final outcome = await _dispatch(ctx);
        final receipt = _receiptFor(
          signed.type.wireName,
          signed.msgId,
          outcome.entityId,
        );
        await dbExecute(
          session,
          'INSERT INTO ledger_messages (msg_id, message_type, actor_id, body, '
          'signature, raw, receipt, entity_id, notices_json, created_at) '
          "VALUES (@msgId, @type, @actorId, decode(@bodyHex, 'hex'), "
          "decode(@sigHex, 'hex'), decode(@rawHex, 'hex'), @receipt, "
          '@entityId, @notices, @now)',
          params: {
            'msgId': signed.msgId,
            'type': signed.type.wireName,
            'actorId': signed.actorId,
            'bodyHex': WireBytes.toHex(signed.body),
            'sigHex': WireBytes.toHex(signed.signature),
            'rawHex': WireBytes.toHex(signed.raw),
            'receipt': receipt,
            'entityId': outcome.entityId,
            'notices': jsonEncode(outcome.notices),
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
            code: 'ok',
            detail: 'accepted',
            entityId: outcome.entityId,
            receipt: receipt,
            notices: outcome.notices,
          ),
          outcome: outcome,
          duplicate: false,
        );
      });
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

    if (!txResult.duplicate && txResult.outcome != null) {
      final outcome = txResult.outcome!;
      final schedule = outcome.scheduleOrderExpiry;
      if (schedule != null) {
        await _scheduleExpiry(session, schedule.orderId, schedule.expiresAt);
      }
      for (final disputeId in outcome.changedDisputeIds) {
        await _publishDispute(session, disputeId);
      }
    }
    return txResult.result;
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

  static String _receiptFor(String type, String msgId, String entityId) {
    final prefix = msgId.length >= 8 ? msgId.substring(0, 8) : msgId;
    final entity = entityId.isEmpty ? '-' : entityId;
    return 'OK $type $entity $prefix';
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

  static List<String> _decodeNotices(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return [for (final item in decoded) item.toString()];
      }
    } catch (_) {
      // Fall through to empty notices.
    }
    return const [];
  }
}
