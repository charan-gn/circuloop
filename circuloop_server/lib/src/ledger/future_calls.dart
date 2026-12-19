import 'package:serverpod/serverpod.dart';

import 'ledger_service.dart';

/// Serverpod FutureCalls that drive pending-message retries.
///
/// * `retryPending.retryOne(msgId)` retries a single pending message now and
///   counts as one attempt.
/// * `retryPending.sweep()` retries every pending message whose backoff has
///   elapsed; `run()` in `lib/server.dart` schedules it every 5 seconds.
class RetryPendingFutureCall extends FutureCall {
  Future<void> retryOne(Session session, String msgId) =>
      LedgerService.retryPendingOne(session, msgId);

  Future<void> sweep(Session session) async {
    await LedgerService.sweepPending(session);
  }
}
