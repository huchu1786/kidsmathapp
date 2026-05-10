import 'package:flutter/material.dart';

class AppTheme {
  // ── Brand Colors ──────────────────────────────────────────────────
  static const Color skyBlue     = Color(0xFF4DC9F6);
  static const Color mint        = Color(0xFF57D163);
  static const Color softPurple  = Color(0xFFC44DFF);
  static const Color lemonYellow = Color(0xFFFFD93D);
  static const Color coral       = Color(0xFFFF6B9D);
  static const Color orange      = Color(0xFFFF9F43);
  static const Color slate800    = Color(0xFF1E293B);
  static const Color white       = Colors.white;

  // ── Font Family ───────────────────────────────────────────────────
  static const String _font = 'Fredoka';

  // ── Theme ─────────────────────────────────────────────────────────
  static ThemeData get theme {
    return ThemeData(
      primaryColor: skyBlue,
      scaffoldBackgroundColor: Colors.transparent,
      fontFamily: _font,
      colorScheme: ColorScheme.fromSeed(
        seedColor: skyBlue,
        secondary: softPurple,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: slate800,
        titleTextStyle: TextStyle(
          fontFamily: _font,
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: slate800,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: _font, fontWeight: FontWeight.w700),
        displayMedium: TextStyle(fontFamily: _font, fontWeight: FontWeight.w700),
        displaySmall: TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
        headlineLarge: TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
        headlineMedium: TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
        headlineSmall: TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontFamily: _font, fontWeight: FontWeight.w500),
        titleSmall: TextStyle(fontFamily: _font, fontWeight: FontWeight.w500),
        bodyLarge: TextStyle(fontFamily: _font),
        bodyMedium: TextStyle(fontFamily: _font),
        bodySmall: TextStyle(fontFamily: _font),
        labelLarge: TextStyle(fontFamily: _font, fontWeight: FontWeight.w600),
      ),
    );
  }

  // ── Text Styles ───────────────────────────────────────────────────
  static const TextStyle titleStyle = TextStyle(
    fontFamily: _font,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    color: slate800,
    letterSpacing: 0.5,
  );

  static const TextStyle buttonTextStyle = TextStyle(
    fontFamily: _font,
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: white,
    letterSpacing: 0.3,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontFamily: _font,
    fontSize: 18,
    color: slate800,
  );

  // ── Card Gradient Decoration ──────────────────────────────────────
  static BoxDecoration cardDecoration({
    required List<Color> gradient,
    double radius = 28,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: gradient,
      ),
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: gradient.first.withOpacity(0.45),
          blurRadius: 20,
          offset: const Offset(0, 8),
          spreadRadius: 1,
        ),
      ],
    );
  }

  // ── Glass Card Decoration ─────────────────────────────────────────
  static BoxDecoration glassCard({double radius = 24}) {
    return BoxDecoration(
      color: Colors.white.withOpacity(0.75),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: Colors.white.withOpacity(0.9), width: 1.5),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}
