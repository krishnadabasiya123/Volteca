import 'package:flutter/material.dart';
import 'package:voltaca/core/theme/app_palette.dart';

extension ThemeContext on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  // Semantic AppColorScheme access
  ColorScheme get colors => Theme.of(this).colorScheme;
  ColorScheme get scheme => Theme.of(this).colorScheme;

  // Standard shortcuts mapped to AppColorScheme
  Color get primary => colors.primary;
  Color get onPrimary => colors.onPrimary;
  Color get secondary => colors.secondary;
  Color get tertiary => colors.tertiary;
  Color get primaryBg => colors.appContainer;
  Color get onPrimaryBg => colors.onPrimaryContainer;
  Color get bg => colors.scaffold;
  Color get scaffold => colors.scaffold;
  Color get surface => colors.surface;
  Color get card => colors.surface;
  Color get navBarBg => colors.navigationBackground;
  Color get border => colors.border;
  Color get outline => colors.outline;
  Color get textPrimary => colors.textPrimary;
  Color get textSecondary => colors.textSecondary;
  Color get textHint => colors.textMuted;
  Color get success => colors.success;
  Color get successBg => colors.successContainer;
  Color get warning => colors.warning;
  Color get warningBg => colors.warningContainer;
  Color get info => colors.info;
  Color get infoBg => colors.infoContainer;
  Color get error => colors.error;
  Color get errorBg => colors.errorContainer;
  Color get onGradientButton => Colors.white;

  // Gradients
  List<Color> get heroGradientBg => [const Color(0xFF1E1B4B), const Color(0xFF312E81), const Color(0xFF4338CA)];
  List<Color> get gradientButtonBg => [colors.primary, colors.tertiary];
  List<Color> get linearProgressBarGradient => [colors.primary, colors.tertiary];
}
