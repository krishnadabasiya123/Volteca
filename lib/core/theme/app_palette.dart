import 'package:flutter/material.dart';

abstract final class AppPalette {
  // Brand (Mapped from current theme)
  static const Color primary = Color(0xFF4338CA);
  static const Color primaryDark = Color(0xFF1E1B4B);
  static const Color primaryLight = Color(0xFFE0E7FF);

  static const Color secondary = Color(0xFF312E81);
  static const Color secondaryLight = Color(0xFFE0E7FF);

  static const Color tertiary = Color(0xFF4338CA);
  static const Color tertiaryLight = Color(0xFFE0E7FF);

  // Status
  static const Color success = Color(0xFF047857);
  static const Color warning = Color(0xFF92400E);
  static const Color error = Color(0xFFB91C1C);
  static const Color info = Color(0xFF0369A1);
  static const Color dispatched = Color(0xFFF97316);

  // Light theme
  static const Color lightScaffold = Color(0xFFF6F7FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF8FAFC);
  static const Color lightSurfaceHigh = Color(0xFFF1F5F9);
  static const Color lightNavigation = Color(0xFFFFFFFF);

  static const Color lightTextPrimary = Color(0xFF000000); // pure black
  static const Color lightTextSecondary = Color(0xFF374151);
  static const Color lightTextMuted = Color(0xFF64748B);
  static const Color lightTextDisabled = Color(0xFFCBD5E1);

  static const Color lightOutline = Color(0xFFE2E8F0);
  static const Color lightOutlineVariant = Color(0xFFEDF0F5);

  // Dark theme
  static const Color darkScaffold = Color(0xFF0B0D17);
  static const Color darkSurface = Color(0xFF151826);
  static const Color darkSurfaceLow = Color(0xFF11131F);
  static const Color darkSurfaceHigh = Color(0xFF1E2235);
  static const Color darkNavigation = Color(0xFF11131F);

  static const Color darkTextPrimary = Color(0xFFFFFFFF); // pure white
  static const Color darkTextSecondary = Color(0xFFE2E8F0);
  static const Color darkTextMuted = Color(0xFF94A3B8);
  static const Color darkTextDisabled = Color(0xFF64748B);

  static const Color darkOutline = Color(0xFF262B40);
  static const Color darkOutlineVariant = Color(0xFF20364A);

  // Fixed colours
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);
}

// ============================================================
// APPLICATION SEMANTIC COLOURS
// ============================================================
// No ThemeExtension, no copyWith and no lerp.
// All standard and custom colours are available from context.colors.
// ============================================================

extension AppColorScheme on ColorScheme {
  // Fixed colours: never change with the active theme.
  static const Color fixedWhite = AppPalette.white;
  static const Color fixedBlack = AppPalette.black;
  static const Color transparent = Color(0x00000000);

  // ----------------------------------------------------------
  // TWO MAIN THEME-AWARE TEXT COLOURS
  // ----------------------------------------------------------

  /// Light theme: dark text
  /// Dark theme: light/white text
  ///
  /// Use for normal headings, body text, cards and page content.
  Color get textDark => _resolve(
    light: AppPalette.lightTextPrimary,
    dark: AppPalette.darkTextPrimary,
  );

  /// Light theme: white text
  /// Dark theme: dark text
  ///
  /// Use when the design needs the opposite text colour.
  Color get textLight => _resolve(light: AppPalette.white, dark: AppPalette.black);

  // Helpful aliases. Existing UI code can keep these names.
  Color get textPrimary => textDark;

  Color get textWhite => textLight;

  Color get textBlack => textDark;

  Color get textSecondary => _resolve(
    light: AppPalette.lightTextSecondary,
    dark: AppPalette.darkTextSecondary,
  );

  Color get textMuted => _resolve(
    light: AppPalette.lightTextMuted,
    dark: AppPalette.darkTextMuted,
  );

  Color get textDisabled => _resolve(
    light: AppPalette.lightTextDisabled,
    dark: AppPalette.darkTextDisabled,
  );

  // ----------------------------------------------------------
  // SURFACES AND STRUCTURE
  // ----------------------------------------------------------

  Color get scaffold => _resolve(light: AppPalette.lightScaffold, dark: AppPalette.darkScaffold);

  Color get navigationBackground => _resolve(
    light: AppPalette.lightNavigation,
    dark: AppPalette.darkNavigation,
  );

  Color get fill => _resolve(
    light: AppPalette.lightSurfaceHigh,
    dark: AppPalette.darkSurfaceHigh,
  );

  Color get appContainer => _resolve(light: AppPalette.primaryLight, dark: const Color(0xFF25234D));

  Color get border => _resolve(light: AppPalette.lightOutline, dark: AppPalette.darkOutline);

  Color get borderVariant => _resolve(
    light: AppPalette.lightOutlineVariant,
    dark: AppPalette.darkOutlineVariant,
  );

  Color get link => _resolve(light: AppPalette.primary, dark: const Color(0xFFA5B4FC));

  // ----------------------------------------------------------
  // SEMANTIC COLOURS
  // ----------------------------------------------------------

  Color get success => _resolve(light: AppPalette.success, dark: AppPalette.success);

  Color get warning => _resolve(light: AppPalette.warning, dark: const Color(0xFFFCD34D));

  Color get info => _resolve(light: AppPalette.info, dark: const Color(0xFF7DD3FC));

  Color get pending => warning;

  Color get confirmed => _resolve(light: AppPalette.primary, dark: const Color(0xFFA5B4FC));

  Color get processing => info;

  Color get dispatched => _resolve(light: AppPalette.dispatched, dark: const Color(0xFFFB923C));

  Color get delivered => success;

  Color get cancelled => _resolve(light: AppPalette.error, dark: const Color(0xFFFCA5A5));

  // ----------------------------------------------------------
  // SEMANTIC CONTAINERS
  // ----------------------------------------------------------

  Color get successContainer => _resolve(light: const Color(0xFFD1FAE5), dark: const Color(0xFF064E3B));

  Color get onSuccessContainer => _resolve(light: const Color(0xFF047857), dark: const Color(0xFF6EE7B7));

  Color get warningContainer => _resolve(light: const Color(0xFFFEF3C7), dark: const Color(0xFF451A03));

  Color get onWarningContainer => _resolve(light: const Color(0xFF92400E), dark: const Color(0xFFFCD34D));

  Color get infoContainer => _resolve(light: const Color(0xFFE0F2FE), dark: const Color(0xFF0C2E45));

  Color get onInfoContainer => _resolve(light: const Color(0xFF0369A1), dark: const Color(0xFF7DD3FC));

  Color _resolve({required Color light, required Color dark}) {
    return brightness == Brightness.light ? light : dark;
  }
}

extension AppContextExtension on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
