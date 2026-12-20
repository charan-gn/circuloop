import 'dart:async';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import 'client.dart';
import 'listings_repository.dart';
import 'market/market_app.dart';
import 'mesh/mesh_engine.dart';
import 'mesh/transports/browser_channel_mesh_transport.dart';
import 'mesh/transports/lan_mesh_transport.dart';
import 'mesh/transports/serverpod_mesh_transport.dart';
import 'mesh_sync.dart';

/// Entry point: new CircuLoop marketplace UI on the Serverpod client.
/// (The previous board UI is still available as `CircuLoopApp` in app.dart.)
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  final repository = ServerpodListingsRepository(client);
  final meshEngine = MeshEngine(
    selfId: 'app-${Uuid().v4()}',
    transports: [
      ServerpodMeshTransport(repository),
      LanMeshTransport(),
      BrowserChannelMeshTransport(),
    ],
  );
  final meshSync = MeshSync(repository, engine: meshEngine);
  // Start every medium concurrently; Serverpod remains the source of truth
  // while LAN/browser/native links relay and bridge in parallel.
  unawaited(meshSync.startMesh());
  runApp(
    CircuLoopMarketApp(
      repository: repository,
      meshSync: meshSync,
    ),
  );
}
