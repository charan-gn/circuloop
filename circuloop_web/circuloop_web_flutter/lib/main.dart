// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app.dart';
import 'client.dart';
import 'listings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  runApp(
    CircuLoopApp(
      repository: ServerpodListingsRepository(client),
    ),
  );
}
