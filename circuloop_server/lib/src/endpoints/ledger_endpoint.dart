import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../services/domain.dart';
import '../services/ledger_query_service.dart';
import '../services/ledger_service.dart';
import '../services/rate_limit_service.dart';

class LedgerEndpoint extends Endpoint {
  Future<LedgerSubmitResult> submit(
    Session session,
    ByteData signedMessage,
  ) async {
    final bytes = signedMessage.buffer.asUint8List(
      signedMessage.offsetInBytes,
      signedMessage.lengthInBytes,
    );
    if (!ApiRateLimiter.allow(session)) {
      return LedgerService.rateLimitedResult(bytes);
    }
    return LedgerService.accept(session, bytes);
  }

  /// Submits a batch of signed messages in order. Batches over the hard cap
  /// are rejected as a whole without processing any message.
  Future<LedgerBatchResult> submitBatch(
    Session session,
    List<ByteData> signedMessages,
  ) async {
    if (signedMessages.length > LedgerService.maxBatchSize) {
      return LedgerBatchResult(
        results: const [],
        acceptedCount: 0,
        duplicateCount: 0,
        pendingCount: 0,
        rejectedCount: 0,
        headSeq: await LedgerQueryService.headSeq(session),
        error: RejectCode.batchTooLarge,
      );
    }
    if (!ApiRateLimiter.allow(session)) {
      return LedgerBatchResult(
        results: const [],
        acceptedCount: 0,
        duplicateCount: 0,
        pendingCount: 0,
        rejectedCount: 0,
        headSeq: await LedgerQueryService.headSeq(session),
        error: RejectCode.rateLimited,
      );
    }
    final results = <LedgerSubmitResult>[];
    var acceptedCount = 0;
    var duplicateCount = 0;
    var pendingCount = 0;
    var rejectedCount = 0;
    for (final message in signedMessages) {
      final bytes = message.buffer.asUint8List(
        message.offsetInBytes,
        message.lengthInBytes,
      );
      final result = await LedgerService.accept(session, bytes);
      results.add(result);
      if (!result.accepted) {
        rejectedCount++;
      } else if (result.duplicate) {
        duplicateCount++;
      } else if (result.status == PendingStatus.pending) {
        pendingCount++;
      } else {
        acceptedCount++;
      }
    }
    return LedgerBatchResult(
      results: results,
      acceptedCount: acceptedCount,
      duplicateCount: duplicateCount,
      pendingCount: pendingCount,
      rejectedCount: rejectedCount,
      headSeq: await LedgerQueryService.headSeq(session),
      error: null,
    );
  }

  Future<ReceiptView?> getReceipt(
    Session session, {
    required String msgId,
  }) {
    return LedgerQueryService.getReceipt(session, msgId);
  }

  Future<LedgerSyncView> syncSince(
    Session session, {
    required int seq,
    int? limit,
  }) {
    return LedgerQueryService.syncSince(session, seq: seq, limit: limit);
  }

  Future<CheckpointView?> latestCheckpoint(Session session) {
    return LedgerQueryService.latestCheckpoint(session);
  }
}
