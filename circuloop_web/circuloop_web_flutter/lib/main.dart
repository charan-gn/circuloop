// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'client.dart';
import 'listings_repository.dart';
import 'market/market_app.dart';

/// Entry point: new CircuLoop marketplace UI on the Serverpod client.
/// (The previous board UI is still available as `CircuLoopApp` in app.dart.)
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(
    CircuLoopMarketApp(
      repository: ServerpodListingsRepository(client),
    ),
  );
}
