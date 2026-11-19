import 'package:flutter/material.dart';

/// Warm "temple at dawn" palette used across the Nimit redesign.
class NimitColors {
  static const Color cream = Color(0xFFF8F2EA);
  static const Color creamDeep = Color(0xFFF1E7DA);
  static const Color card = Color(0xFFFFFCF8);
  static const Color border = Color(0xFFEBDFD0);

  static const Color gold = Color(0xFFC09A62);
  static const Color goldDeep = Color(0xFF9C7A45);
  static const Color goldSoft = Color(0xFFE8D3AE);
  static const Color goldWash = Color(0xFFF6EBDA);

  static const Color ink = Color(0xFF3B2A1F);
  static const Color inkSoft = Color(0xFF6E5C4E);
  static const Color inkMuted = Color(0xFFA39383);

  // Dark surfaces (splash + settings)
  static const Color night = Color(0xFF1C2229);
  static const Color nightDeep = Color(0xFF12171C);
  static const Color nightCard = Color(0xFF262D35);

  // Feature tile colors
  static const Color teal = Color(0xFF2F9C9A);
  static const Color violet = Color(0xFF8A6FD8);
  static const Color amber = Color(0xFFE88B3A);
  static const Color peach = Color(0xFFF0A040);
  static const Color rose = Color(0xFFC97BA8);
  static const Color jade = Color(0xFF3FA27A);

  // Five elements
  static const Color wood = Color(0xFF3FA27A);
  static const Color fire = Color(0xFFE4654F);
  static const Color earth = Color(0xFFD4A245);
  static const Color metal = Color(0xFFB4ACA3);
  static const Color water = Color(0xFF5B8FD1);
}

const String kSerif = 'Georgia';
const List<String> kScriptFallback = [
  'Khmer Sangam MN',
  'Noto Sans Khmer',
  'PingFang SC',
  'Hiragino Sans GB',
  'Noto Sans CJK SC',
];
const List<String> kSerifFallback = [
  'Times New Roman',
  'Noto Serif',
  'serif',
  ...kScriptFallback,
];

class NimitText {
  static const TextStyle brand = TextStyle(
    fontFamily: kSerif,
    fontFamilyFallback: kSerifFallback,
    fontSize: 34,
    letterSpacing: 8,
    fontWeight: FontWeight.w400,
    color: NimitColors.ink,
  );

  static const TextStyle title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: NimitColors.ink,
  );

  static const TextStyle section = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: NimitColors.ink,
  );

  static const TextStyle body = TextStyle(
    fontSize: 13.5,
    height: 1.55,
    color: NimitColors.inkSoft,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11.5,
    height: 1.35,
    color: NimitColors.inkMuted,
  );
}

class NimitTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: NimitColors.gold,
        brightness: Brightness.light,
        primary: NimitColors.gold,
        onPrimary: Colors.white,
        surface: NimitColors.card,
        onSurface: NimitColors.ink,
      ),
      scaffoldBackgroundColor: NimitColors.cream,
    );
    return base.copyWith(
      // Khmer (និមិត្ត) and Chinese (BaZi) glyphs.
      textTheme: base.textTheme.apply(fontFamilyFallback: kScriptFallback),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: NimitColors.ink,
        titleTextStyle: NimitText.title,
      ),
      dividerColor: NimitColors.border,
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: NimitColors.card,
        labelStyle: const TextStyle(color: NimitColors.inkSoft),
        hintStyle: const TextStyle(color: NimitColors.inkMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NimitColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NimitColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: NimitColors.gold, width: 1.6),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: NimitColors.ink,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: NimitColors.cream,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: NimitColors.cream,
        surfaceTintColor: Colors.transparent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? Colors.white : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? NimitColors.gold : null,
        ),
      ),
    );
  }
}
