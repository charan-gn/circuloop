import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';
import '../listings/ledger_client.dart';

/// Flutter-facing mesh feed and relay endpoints.
///
/// The Python ledger owns the mesh feed cursor and idempotent relay batch
/// endpoint. Serverpod proxies both calls so connected apps and mesh devices
/// share the same source of truth.
class MeshEndpoint extends Endpoint {
  MeshEndpoint({LedgerClient? ledger})
    : _ledger = ledger ?? LedgerClient.fromEnvironment();

  final LedgerClient _ledger;

  Future<MeshFeedView> feed(Session session, {int? since, int? limit}) {
    return _ledger.fetchMeshFeed(
      since: since ?? 0,
      limit: limit ?? 100,
    );
  }

  Future<MeshRelayResult> relay(Session session, MeshRelayRequest request) {
    return _ledger.relayMesh(request);
  }
}
