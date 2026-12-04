import 'package:flutter/material.dart';
import 'package:voltaca/core/theme/app_palette.dart';

abstract final class AppTheme {
  static const String fontFamily = 'PrimaryFont';

  static const ColorScheme _lightScheme = ColorScheme.light(
    primary: AppPalette.primary,
    primaryContainer: AppPalette.primaryLight,
    onPrimaryContainer: AppPalette.primaryDark,
    secondary: AppPalette.secondary,
    onSecondary: AppPalette.white,
    secondaryContainer: AppPalette.secondaryLight,
    onSecondaryContainer: Color(0xFF1E1B4B),
    tertiary: AppPalette.tertiary,
    onTertiary: AppPalette.white,
    tertiaryContainer: AppPalette.tertiaryLight,
    onTertiaryContainer: Color(0xFF1E1B4B),
    error: AppPalette.error,
    errorContainer: Color(0xFFFEE2E2),
    onErrorContainer: Color(0xFF7F1D1D),
    onSurfaceVariant: AppPalette.lightTextSecondary,
    surfaceContainerLowest: AppPalette.white,
    surfaceContainerLow: AppPalette.lightSurfaceLow,
    surfaceContainer: AppPalette.lightSurfaceHigh,
    surfaceContainerHigh: AppPalette.lightSurfaceHigh,
    surfaceContainerHighest: Color(0xFFE9EEF5),
    outline: AppPalette.lightOutline,
    outlineVariant: AppPalette.lightOutlineVariant,
    shadow: Color(0x1A000000),
    scrim: Color(0x99000000),
    inverseSurface: AppPalette.primaryDark,
    onInverseSurface: AppPalette.white,
    inversePrimary: Color(0xFFA5B4FC),
  );

  static const ColorScheme _darkScheme = ColorScheme.dark(
    primary: AppPalette.primary,
    onPrimary: AppPalette.white,
    primaryContainer: Color(0xFF25234D),
    onPrimaryContainer: Color(0xFFC7D2FE),
    secondary: Color(0xFF3730A3),
    onSecondary: AppPalette.white,
    secondaryContainer: Color(0xFF25234D),
    onSecondaryContainer: Color(0xFFC7D2FE),
    tertiary: Color(0xFFA5B4FC),
    onTertiary: Color(0xFF1E1B4B),
    tertiaryContainer: Color(0xFF25234D),
    onTertiaryContainer: Color(0xFFC7D2FE),
    error: Color(0xFFFCA5A5),
    onError: Color(0xFF450A0A),
    errorContainer: Color(0xFF4C1D1D),
    onErrorContainer: Color(0xFFFECACA),
    surface: AppPalette.darkSurface,
    onSurfaceVariant: AppPalette.darkTextSecondary,
    surfaceContainerLowest: AppPalette.darkScaffold,
    surfaceContainerLow: AppPalette.darkSurfaceLow,
    surfaceContainer: AppPalette.darkSurfaceHigh,
    surfaceContainerHigh: Color(0xFF1E2235),
    surfaceContainerHighest: Color(0xFF262B40),
    outline: AppPalette.darkOutline,
    outlineVariant: AppPalette.darkOutlineVariant,
    shadow: Color(0x80000000),
    scrim: Color(0xCC000000),
    inverseSurface: AppPalette.lightSurface,
    onInverseSurface: AppPalette.lightTextPrimary,
    inversePrimary: AppPalette.primary,
  );

  static ThemeData get light {
    return _buildTheme(
      scheme: _lightScheme,
      scaffoldColor: AppPalette.lightScaffold,
    );
  }

  static ThemeData get dark {
    return _buildTheme(
      scheme: _darkScheme,
      scaffoldColor: AppPalette.darkScaffold,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldColor,
  }) {
    final isDark = scheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldColor,
      fontFamily: fontFamily,

      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: AppColorScheme.transparent,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          height: 1.3,
          fontWeight: FontWeight.w600,
          color: scheme.textPrimary,
        ),
        iconTheme: IconThemeData(
          color: scheme.textPrimary,
          size: 22,
        ),
      ),

      cardTheme: CardThemeData(
        color: scheme.surface,
        surfaceTintColor: AppColorScheme.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: scheme.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: scheme.outlineVariant,
          ),
        ),
      ),

      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w400,
          color: scheme.textMuted,
        ),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: scheme.textSecondary,
        ),
        helperStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 11,
          color: scheme.textMuted,
        ),
        errorStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 11,
          color: scheme.error,
        ),
        prefixIconColor: scheme.onSurfaceVariant,
        suffixIconColor: scheme.onSurfaceVariant,
        border: _inputBorder(scheme.outlineVariant),
        enabledBorder: _inputBorder(scheme.outlineVariant),
        focusedBorder: _inputBorder(
          scheme.primary,
          width: 1.5,
        ),
        errorBorder: _inputBorder(scheme.error),
        focusedErrorBorder: _inputBorder(
          scheme.error,
          width: 1.5,
        ),
        disabledBorder: _inputBorder(
          scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          elevation: const WidgetStatePropertyAll(0),
          minimumSize: const WidgetStatePropertyAll(
            Size(48, 48),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 13,
            ),
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) {
              if (states.contains(WidgetState.disabled)) {
                return scheme.primary.withValues(alpha: 0.35);
              }

              return scheme.primary;
            },
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) {
              if (states.contains(WidgetState.disabled)) {
                return scheme.onPrimary.withValues(alpha: 0.7);
              }

              return scheme.onPrimary;
            },
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(
              fontFamily: fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 13,
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.primary,
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 13,
          ),
          side: BorderSide(
            color: scheme.primary,
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.onSurfaceVariant,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        highlightElevation: 4,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: const CircleBorder(),
      ),

      chipTheme: ChipThemeData(
        elevation: 0,
        pressElevation: 0,
        backgroundColor: scheme.surfaceContainerHighest,
        selectedColor: scheme.primaryContainer,
        side: BorderSide(
          color: scheme.outlineVariant,
        ),
        labelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w500,
          color: scheme.onSurfaceVariant,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: scheme.onPrimaryContainer,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        side: BorderSide(
          color: scheme.outline,
          width: 1.4,
        ),
        fillColor: WidgetStateProperty.resolveWith(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primary;
            }

            return AppColorScheme.transparent;
          },
        ),
        checkColor: WidgetStatePropertyAll(
          scheme.onPrimary,
        ),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.primary;
            }

            return scheme.onSurfaceVariant;
          },
        ),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(
          AppPalette.white,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) {
            if (states.contains(WidgetState.selected)) {
              return scheme.success;
            }

            return scheme.outline;
          },
        ),
        trackOutlineColor: const WidgetStatePropertyAll(
          AppColorScheme.transparent,
        ),
      ),

      listTileTheme: ListTileThemeData(
        tileColor: scheme.surface,
        textColor: scheme.textPrimary,
        iconColor: scheme.onSurfaceVariant,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        modalBackgroundColor: scheme.surface,
        surfaceTintColor: AppColorScheme.transparent,
        showDragHandle: true,
        dragHandleColor: scheme.outline,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(20),
          ),
        ),
      ),

      dialogTheme: DialogThemeData(
        elevation: 8,
        backgroundColor: scheme.surface,
        surfaceTintColor: AppColorScheme.transparent,
        shadowColor: scheme.shadow,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: scheme.textPrimary,
        ),
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: scheme.textSecondary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        height: 66,
        elevation: 0,
        backgroundColor: scheme.navigationBackground,
        surfaceTintColor: AppColorScheme.transparent,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) {
            final selected = states.contains(
              WidgetState.selected,
            );

            return IconThemeData(
              size: 21,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            );
          },
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) {
            final selected = states.contains(
              WidgetState.selected,
            );

            return TextStyle(
              fontFamily: fontFamily,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? scheme.primary : scheme.onSurfaceVariant,
            );
          },
        ),
      ),

      snackBarTheme: SnackBarThemeData(
        elevation: 4,
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? scheme.surfaceContainerHighest : AppPalette.primaryDark,
        contentTextStyle: const TextStyle(
          fontFamily: fontFamily,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppPalette.white,
        ),
        actionTextColor: const Color(0xFFA5B4FC),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primaryContainer,
        circularTrackColor: scheme.primaryContainer,
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.primaryContainer,
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
      ),

      iconTheme: IconThemeData(
        color: scheme.onSurfaceVariant,
        size: 21,
      ),

      splashColor: scheme.primary.withValues(alpha: 0.08),
      highlightColor: scheme.primary.withValues(alpha: 0.05),
      focusColor: scheme.primary.withValues(alpha: 0.10),
      hoverColor: scheme.primary.withValues(alpha: 0.05),
    );
  }

  static OutlineInputBorder _inputBorder(
    Color color, {
    double width = 1,
  }) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(
        color: color,
        width: width,
      ),
    );
  }
}
