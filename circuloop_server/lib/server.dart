import 'src/generated/serverpod.dart';

export 'src/generated/protocol.dart';
export 'src/generated/serverpod.dart';

/// Starts the CircuLoop Part A ledger server and schedules the periodic
/// pending-message sweep.
///
/// Run with `dart run bin/main.dart --apply-migrations` against a fresh
/// PostgreSQL database (see README "Part A: running and API").
Future<void> run(List<String> args) async {
  final pod = Serverpod(args);
  await pod.start();
  await pod.futureCalls
      .callRecurring(identifier: 'circuloop-pending-sweep')
      .every(const Duration(seconds: 5))
      .retryPending
      .sweep();
}
