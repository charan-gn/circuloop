import 'package:serverpod/serverpod.dart';

import '../services/ledger_service.dart';

/// Retries messages that arrived before a dependency (a lot or handover) was
/// on the ledger. Retries are bounded by the persistence row's `max_retries`.
class PendingMessageRetryFutureCall extends FutureCall {
  Future<void> retryPending(Session session, String msgId) async {
    await LedgerService.retryPendingMessage(session, msgId);
  }

  Future<void> retryAll(Session session) async {
    await LedgerService.retryPendingMessages(session);
  }
}
