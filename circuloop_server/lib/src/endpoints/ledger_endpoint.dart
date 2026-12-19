import 'dart:typed_data';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../ledger/ledger_service.dart';

/// Write/read API for the CircuLoop Part A ledger.
class LedgerEndpoint extends Endpoint {
  /// Submits one signed wire message (at most 198 bytes) and returns its
  /// signed receipt.
  Future<Receipt> submit(Session session, ByteData message) =>
      LedgerService.submit(session, message);

  /// Submits up to 64 messages in order. Throws a `LedgerException` with code
  /// `batch_too_large` when given more than 64 messages.
  Future<List<Receipt>> submitBatch(
    Session session,
    List<ByteData> messages,
  ) =>
      LedgerService.submitBatch(session, messages);

  /// Returns the stored receipt for a 12-byte message id, or null.
  Future<Receipt?> getReceipt(Session session, ByteData msgId) =>
      LedgerService.getReceipt(session, msgId);

  /// Returns ledger entries with `seq > sinceSeq` (ascending, limit 1..500).
  Future<SyncPage> syncSince(Session session, int sinceSeq, int limit) =>
      LedgerService.syncSince(session, sinceSeq, limit);

  /// Returns the newest signed checkpoint, creating one for any uncovered
  /// ledger entries first.
  Future<Checkpoint> latestCheckpoint(Session session) =>
      LedgerService.latestCheckpoint(session);
}
