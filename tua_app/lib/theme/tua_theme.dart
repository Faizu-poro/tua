import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../state/tua_state.dart' show ThemeVibe;

class TuaColors {
  static const Color cream = Color(0xFFFFF7F0);
  static const Color blush = Color(0xFFF7D6DC);
  static const Color lavender = Color(0xFFD9CCF0);
  static const Color sage = Color(0xFFCFE0CF);
  static const Color peach = Color(0xFFFFDCC2);
  static const Color butter = Color(0xFFFFF1B8);
  static const Color ink = Color(0xFF3B3340);
  static const Color muted = Color(0xFF766B7D);
  static const Color darkBase = Color(0xFF1F1B24);
  static const Color darkSurface = Color(0xFF2B2533);
}

/// One colour set per vibe, with a light and a dark variant.
class TuaPalette {
  const TuaPalette({
    required this.name,
    required this.emoji,
    required this.accent,
    required this.lightBackground,
    required this.lightSurface,
    required this.lightInk,
    required this.lightPrimary,
    required this.lightSecondary,
    required this.lightTertiary,
    required this.darkBackground,
    required this.darkSurface,
    required this.darkPrimary,
    required this.darkSecondary,
    required this.darkTertiary,
  });

  final String name;
  final String emoji;
  final Color accent;

  final Color lightBackground;
  final Color lightSurface;
  final Color lightInk;
  final Color lightPrimary;
  final Color lightSecondary;
  final Color lightTertiary;

  final Color darkBackground;
  final Color darkSurface;
  final Color darkPrimary;
  final Color darkSecondary;
  final Color darkTertiary;

  static const creamBlush = TuaPalette(
    name: 'Cream & Blush',
    emoji: '🌸',
    accent: TuaColors.blush,
    lightBackground: TuaColors.cream,
    lightSurface: Colors.white,
    lightInk: TuaColors.ink,
    lightPrimary: TuaColors.ink,
    lightSecondary: TuaColors.lavender,
    lightTertiary: TuaColors.blush,
    darkBackground: TuaColors.darkBase,
    darkSurface: TuaColors.darkSurface,
    darkPrimary: TuaColors.lavender,
    darkSecondary: TuaColors.blush,
    darkTertiary: TuaColors.sage,
  );

  static const lavenderDusk = TuaPalette(
    name: 'Lavender Dusk',
    emoji: '🌙',
    accent: TuaColors.lavender,
    lightBackground: Color(0xFFF1ECFA),
    lightSurface: Color(0xFFFAF7FF),
    lightInk: Color(0xFF3A3156),
    lightPrimary: Color(0xFF5B4A8B),
    lightSecondary: Color(0xFFD9CCF0),
    lightTertiary: Color(0xFFF2C9DD),
    darkBackground: Color(0xFF17132A),
    darkSurface: Color(0xFF241E3D),
    darkPrimary: Color(0xFFC9B8F5),
    darkSecondary: Color(0xFFF2C9DD),
    darkTertiary: Color(0xFFB8D8EA),
  );

  static const sageCottage = TuaPalette(
    name: 'Sage Cottage',
    emoji: '🌿',
    accent: TuaColors.sage,
    lightBackground: Color(0xFFF2F6EC),
    lightSurface: Color(0xFFFCFEF9),
    lightInk: Color(0xFF2F4034),
    lightPrimary: Color(0xFF4A6B52),
    lightSecondary: Color(0xFFCFE0CF),
    lightTertiary: Color(0xFFFFDCC2),
    darkBackground: Color(0xFF141C16),
    darkSurface: Color(0xFF1F2B22),
    darkPrimary: Color(0xFFB5D6BB),
    darkSecondary: Color(0xFFFFDCC2),
    darkTertiary: Color(0xFFD9CCF0),
  );

  static TuaPalette of(ThemeVibe vibe) {
    switch (vibe) {
      case ThemeVibe.creamBlush:
        return creamBlush;
      case ThemeVibe.lavenderDusk:
        return lavenderDusk;
      case ThemeVibe.sageCottage:
        return sageCottage;
    }
  }
}

/// Builds a Nunito text theme from Flutter's own [TextTheme].
///
/// `GoogleFonts.nunitoTextTheme()` can return a different `TextTheme` class
/// than the one `ThemeData` expects (depending on the google_fonts and Flutter
/// versions), which breaks the build. Styling each slot with
/// `GoogleFonts.nunito(textStyle: ...)` only uses `TextStyle`, which is
/// the same type everywhere.
TextTheme _nunito(TextTheme t) => TextTheme(
      displayLarge: GoogleFonts.nunito(textStyle: t.displayLarge),
      displayMedium: GoogleFonts.nunito(textStyle: t.displayMedium),
      displaySmall: GoogleFonts.nunito(textStyle: t.displaySmall),
      headlineLarge: GoogleFonts.nunito(textStyle: t.headlineLarge),
      headlineMedium: GoogleFonts.nunito(textStyle: t.headlineMedium),
      headlineSmall: GoogleFonts.nunito(textStyle: t.headlineSmall),
      titleLarge: GoogleFonts.nunito(textStyle: t.titleLarge),
      titleMedium: GoogleFonts.nunito(textStyle: t.titleMedium),
      titleSmall: GoogleFonts.nunito(textStyle: t.titleSmall),
      bodyLarge: GoogleFonts.nunito(textStyle: t.bodyLarge),
      bodyMedium: GoogleFonts.nunito(textStyle: t.bodyMedium),
      bodySmall: GoogleFonts.nunito(textStyle: t.bodySmall),
      labelLarge: GoogleFonts.nunito(textStyle: t.labelLarge),
      labelMedium: GoogleFonts.nunito(textStyle: t.labelMedium),
      labelSmall: GoogleFonts.nunito(textStyle: t.labelSmall),
    );

class TuaTheme {
  static ThemeData light([ThemeVibe vibe = ThemeVibe.creamBlush]) {
    final p = TuaPalette.of(vibe);
    final baseText = _nunito(
      ThemeData.light()
          .textTheme
          .apply(bodyColor: p.lightInk, displayColor: p.lightInk),
    );
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: p.lightBackground,
      colorScheme: ColorScheme.light(
        surface: p.lightSurface,
        primary: p.lightPrimary,
        secondary: p.lightSecondary,
        tertiary: p.lightTertiary,
        onSurface: p.lightInk,
      ),
      textTheme: baseText.copyWith(
        headlineLarge: GoogleFonts.fraunces(
          color: p.lightInk,
          fontWeight: FontWeight.w600,
        ),
        headlineMedium: GoogleFonts.fraunces(
          color: p.lightInk,
          fontWeight: FontWeight.w600,
        ),
        titleLarge: GoogleFonts.fraunces(
          color: p.lightInk,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.lightSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.lightSurface,
        indicatorColor: p.accent,
      ),
      chipTheme: ChipThemeData(selectedColor: p.accent),
    );
  }

  static ThemeData dark([ThemeVibe vibe = ThemeVibe.creamBlush]) {
    final p = TuaPalette.of(vibe);
    const lightText = Color(0xFFF5EEF8);
    final baseText = _nunito(ThemeData.dark().textTheme);
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: p.darkBackground,
      colorScheme: ColorScheme.dark(
        surface: p.darkSurface,
        primary: p.darkPrimary,
        secondary: p.darkSecondary,
        tertiary: p.darkTertiary,
        onSurface: lightText,
      ),
      textTheme: baseText.copyWith(
        headlineLarge: GoogleFonts.fraunces(
          color: lightText,
          fontWeight: FontWeight.w600,
        ),
        headlineMedium: GoogleFonts.fraunces(
          color: lightText,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.darkSurface,
        indicatorColor: p.darkPrimary.withValues(alpha: 0.35),
      ),
    );
  }
}
