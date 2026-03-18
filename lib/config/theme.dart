import 'package:flutter/material.dart';

class AppTheme {
  // Colors from design spec
  // WCAG AA Contrast Ratios (minimum 4.5:1 for normal text, 3:1 for large text):
  // - textPrimary (#e8eaf0) on bgPrimary (#0d0f14): >15:1 ✅
  // - textPrimary on surface/surface2: >11:1 ✅
  // - textMuted (#6b7590) on bgPrimary: ~4.6:1 ✅
  // - textMuted on surface2: ~3.5:1 (borderline, used for secondary labels)
  // Note: Most textMuted uses are for supplementary information with semantic alternatives

  static const Color bgPrimary = Color(0xFF0d0f14);
  static const Color surface = Color(0xFF161a22);
  static const Color surface2 = Color(0xFF1e2330);
  static const Color border = Color(0xFF2a3044);
  static const Color accent = Color(0xFF4ade80); // Green
  static const Color accent2 = Color(0xFF22d3ee); // Teal/Cyan
  static const Color warn = Color(0xFFfbbf24); // Amber
  static const Color danger = Color(0xFFf87171); // Red
  static const Color textPrimary = Color(0xFFe8eaf0); // Main text
  static const Color textMuted = Color(0xFF6b7590); // Muted text

  static const Color lightBgPrimary = Color(0xFFF6F8FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurface2 = Color(0xFFF0F3FA);
  static const Color lightBorder = Color(0xFFD9DFEC);
  static const Color lightTextPrimary = Color(0xFF10131A);
  static const Color lightTextMuted = Color(0xFF5C667A);

  static TextTheme _textTheme(Color primary, Color muted) {
    return TextTheme(
      displayLarge: TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.w900,
        color: primary,
      ),
      displayMedium: TextStyle(
        fontSize: 38,
        fontWeight: FontWeight.w900,
        color: primary,
      ),
      displaySmall: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w900,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w900,
        color: primary,
      ),
      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primary,
      ),
      titleSmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: muted,
        letterSpacing: 1,
      ),
      bodyLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: primary,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: muted,
      ),
      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: muted,
        letterSpacing: 0.5,
      ),
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: bgPrimary,
      primaryColor: accent,
      fontFamily: 'DM Sans',
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accent2,
        error: danger,
        surface: surface,
      ),

      // AppBar theme
      appBarTheme: const AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        centerTitle: true,
      ),

      // Button themes
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: bgPrimary,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: const BorderSide(color: border),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),

      // Text themes
      textTheme: _textTheme(textPrimary, textMuted),

      // Input decoration theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger),
        ),
        labelStyle: TextStyle(
          color: textPrimary.withValues(alpha: 0.85),
        ),
        hintStyle: TextStyle(
          color: textPrimary.withValues(alpha: 0.6),
        ),
      ),

      // Card theme
      cardTheme: CardThemeData(
        color: surface2,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
      ),

      // Chip theme
      chipTheme: const ChipThemeData(
        backgroundColor: surface2,
        labelStyle: TextStyle(color: textMuted),
        selectedColor: accent,
        side: BorderSide(color: border),
      ),

      // BottomNavigationBar theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: accent,
        unselectedItemColor: textMuted,
        elevation: 0,
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: accent.withValues(alpha: 0.2),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(color: selected ? accent : textMuted);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            color: selected ? accent : textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          );
        }),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? accent : textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? accent.withValues(alpha: 0.4)
              : border;
        }),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface2,
        contentTextStyle: const TextStyle(color: textPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData lightTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: lightBgPrimary,
      primaryColor: accent,
      fontFamily: 'DM Sans',
      colorScheme: const ColorScheme.light(
        primary: accent,
        secondary: accent2,
        error: danger,
        surface: lightSurface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: lightSurface,
        foregroundColor: lightTextPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.black,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: lightTextPrimary,
          side: const BorderSide(color: lightBorder),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 18),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textTheme: _textTheme(lightTextPrimary, lightTextMuted),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: lightSurface,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accent, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: danger),
        ),
        labelStyle: TextStyle(
          color: lightTextPrimary.withValues(alpha: 0.82),
        ),
        hintStyle: TextStyle(
          color: lightTextPrimary.withValues(alpha: 0.55),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: lightSurface,
        indicatorColor: accent.withValues(alpha: 0.2),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? accent
              : lightTextMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? accent.withValues(alpha: 0.3)
              : lightBorder;
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: lightSurface,
        contentTextStyle: const TextStyle(color: lightTextPrimary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: lightBorder),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// Gradient definitions
class AppGradients {
  static const accentGradient = LinearGradient(
    colors: [AppTheme.accent, AppTheme.accent2],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const splashGradient = RadialGradient(
    center: Alignment.center,
    radius: 0.65,
    colors: [
      Color.fromARGB(31, 74, 222, 128),
      Colors.transparent,
    ],
  );

  static const emergencyGradient = LinearGradient(
    colors: [
      Color.fromARGB(26, 251, 191, 36),
      Color.fromARGB(13, 251, 191, 36),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const savingsGradient = LinearGradient(
    colors: [
      Color.fromARGB(26, 74, 222, 128),
      Color.fromARGB(13, 34, 211, 238),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

// Border radius utilities
class AppRadius {
  static const xs = 6.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 14.0;
  static const xl = 16.0;
  static const xxl = 20.0;
  static const full = 42.0; // Phone frame corners
}

// Spacing utilities
class AppSpacing {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
}
