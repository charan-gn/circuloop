// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'listings_repository.dart';
import 'screens/board_screen.dart';

class CircuLoopApp extends StatelessWidget {
  const CircuLoopApp({
    super.key,
    required this.repository,
    this.pollInterval = const Duration(seconds: 3),
  });

  final ListingsRepository repository;
  final Duration? pollInterval;

  static const _brandGreen = Color(0xFF1B7F5C);

  ThemeData _buildTheme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _brandGreen,
      brightness: brightness,
    );
    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF4F7F2)
          : colorScheme.surface,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CircuLoop',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      themeMode: ThemeMode.light,
      home: BoardScreen(
        repository: repository,
        pollInterval: pollInterval,
      ),
    );
  }
}
