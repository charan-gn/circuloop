import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'l10n.dart';
import 'language.dart';
import 'screens/shell.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
  ));
  runApp(const CircuLoopApp());
}

class CircuLoopApp extends StatelessWidget {
  const CircuLoopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CircuLoop',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // Keyed by language so every screen rebuilds when it changes.
      home: ValueListenableBuilder<Lang?>(
        valueListenable: appLang,
        builder: (_, l, __) =>
            l == null ? const LanguageScreen(first: true) : Shell(key: ValueKey(l)),
      ),
    );
  }
}
