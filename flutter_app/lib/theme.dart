import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// CircuLoop palette: deep forest, lime accent, warm cream canvas.
class C {
  static const forest = Color(0xFF0C3B2E);
  static const forest2 = Color(0xFF145A45);
  static const moss = Color(0xFF2E7D5B);
  static const lime = Color(0xFFC8F169);
  static const cream = Color(0xFFF5F3EA);
  static const ink = Color(0xFF10201A);
  static const muted = Color(0xFF6B7A72);
  static const line = Color(0xFFE6E3D6);
  static const amber = Color(0xFFC77A0A);
  static const danger = Color(0xFFD9363E);
  static const sky = Color(0xFF2F7FD1);
}

enum Tone { good, warn, bad, info, neutral }

extension ToneX on Tone {
  Color get color {
    switch (this) {
      case Tone.good:
        return C.moss;
      case Tone.warn:
        return C.amber;
      case Tone.bad:
        return C.danger;
      case Tone.info:
        return C.sky;
      case Tone.neutral:
        return C.muted;
    }
  }
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: C.forest,
    brightness: Brightness.light,
  ).copyWith(
    primary: C.forest,
    onPrimary: Colors.white,
    secondary: C.lime,
    onSecondary: C.forest,
    surface: C.cream,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: C.cream,
  );
  final text = GoogleFonts.plusJakartaSansTextTheme(base.textTheme)
      .apply(bodyColor: C.ink, displayColor: C.ink);

  return base.copyWith(
    textTheme: text,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.forest,
      contentTextStyle: GoogleFonts.plusJakartaSans(
        color: Colors.white,
        fontWeight: FontWeight.w600,
        fontSize: 14,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? C.forest : Colors.white,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected)
            ? C.lime
            : const Color(0xFFD9D6C8),
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: C.forest,
      inactiveTrackColor: const Color(0xFFE2DFD1),
      thumbColor: C.lime,
      overlayColor: C.lime.withValues(alpha: .25),
      trackHeight: 6,
    ),
  );
}
