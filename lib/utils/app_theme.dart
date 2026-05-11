import 'package:flutter/material.dart';

/// Dark-mode theme with neon accents.
///
/// The visual identity is: deep near-black backgrounds, soft elevated surfaces,
/// and electric cyan / magenta highlights for primary actions and focus states.
class AppTheme {
  AppTheme._();

  // Backgrounds
  static const Color background = Color(0xFF0A0A0F); // near-black
  static const Color surface = Color(0xFF14141C); // card surface
  static const Color surfaceElevated = Color(0xFF1C1C28); // input fields, tiles
  static const Color border = Color(0xFF2A2A38);

  // Neon palette
  static const Color neonCyan = Color(0xFF00F0FF);
  static const Color neonMagenta = Color(0xFFFF2D95);
  static const Color neonPurple = Color(0xFFB14BFF);
  static const Color neonGreen = Color(0xFF00FFA3);
  static const Color neonOrange = Color(0xFFFF8A3D);

  // Primary = neon cyan; accent = neon magenta
  static const Color primary = neonCyan;
  static const Color accent = neonMagenta;

  // Text
  static const Color textPrimary = Color(0xFFF4F4FA);
  static const Color textSecondary = Color(0xFF8E8EA8);
  static const Color textMuted = Color(0xFF5C5C72);

  // Feedback
  static const Color error = Color(0xFFFF5C72);
  static const Color success = neonGreen;

  // Signature gradient — cyan -> magenta sweep
  static const LinearGradient neonGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [neonCyan, neonPurple, neonMagenta],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient cyanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00F0FF), Color(0xFF0085FF)],
  );

  static const LinearGradient magentaGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF2D95), Color(0xFFB14BFF)],
  );

  static const LinearGradient greenGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00FFA3), Color(0xFF00C2FF)],
  );

  /// Subtle radial vignette used behind hero sections.
  static const RadialGradient ambientGlow = RadialGradient(
    center: Alignment.topCenter,
    radius: 1.1,
    colors: [Color(0x4000F0FF), Color(0x000A0A0F)],
    stops: [0.0, 1.0],
  );

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        error: error,
        surface: surface,
        onPrimary: Color(0xFF001318),
        onSecondary: Colors.white,
        onSurface: textPrimary,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: background,
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textPrimary),
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceElevated,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: neonCyan, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: error, width: 1.6),
        ),
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: textMuted),
        prefixIconColor: textSecondary,
        suffixIconColor: textSecondary,
        floatingLabelStyle: const TextStyle(color: neonCyan),
        errorStyle: const TextStyle(color: error, fontSize: 12),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStateProperty.all(surfaceElevated),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: neonCyan,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return neonCyan;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(const Color(0xFF001318)),
        side: const BorderSide(color: textSecondary, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: const TextStyle(
          color: textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(color: textSecondary, fontSize: 14),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        contentTextStyle: TextStyle(color: Colors.white),
      ),
    );
  }

  /// Soft neon glow used for buttons, logos and focus indicators.
  static List<BoxShadow> glow(Color color, {double intensity = 0.5}) {
    return [
      BoxShadow(
        color: color.withOpacity(intensity * 0.6),
        blurRadius: 24,
        spreadRadius: -4,
      ),
      BoxShadow(
        color: color.withOpacity(intensity * 0.3),
        blurRadius: 48,
        spreadRadius: -8,
      ),
    ];
  }
}
