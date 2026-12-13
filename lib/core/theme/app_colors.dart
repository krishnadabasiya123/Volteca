// import 'package:flutter/material.dart';

// class AppColors extends ThemeExtension<AppColors> {
//   const AppColors({
//     required this.primary,
//     required this.onPrimary,
//     required this.secondary,
//     required this.onSecondary,
//     required this.tertiary,
//     required this.onTertiary,
//     required this.primaryBg,
//     required this.onPrimaryBg,
//     required this.bg,
//     required this.onBg,
//     required this.surface,
//     required this.onSurface,
//     required this.card,
//     required this.border,
//     required this.navBarBg,
//     required this.snackBarBg,
//     required this.onGradientButton,
//     required this.textPrimary,
//     required this.textSecondary,
//     required this.textHint,
//     required this.success,
//     required this.onSuccess,
//     required this.successBg,
//     required this.warning,
//     required this.onWarning,
//     required this.warningBg,
//     required this.info,
//     required this.onInfo,
//     required this.infoBg,
//     required this.error,
//     required this.onError,
//     required this.errorBg,
//     required this.heroGradientBg,
//     required this.gradientButtonBg,
//     required this.linearProgressBarGradient,
//   });
//   // Brand
//   final Color primary; // filled buttons, FAB, main action
//   final Color onPrimary;
//   final Color secondary; // selected chips, badges, deep fills
//   final Color onSecondary;
//   final Color tertiary; // links, icons, outlined buttons, active text
//   final Color onTertiary;
//   final Color primaryBg; // light tint: icon boxes, selected rows, active tab pill
//   final Color onPrimaryBg;

//   // Surfaces
//   final Color bg; // scaffold
//   final Color onBg;
//   final Color surface; // input fields, inner rows
//   final Color onSurface;
//   final Color card;
//   final Color border;
//   final Color navBarBg;
//   final Color snackBarBg;
//   final Color onGradientButton;

//   // Text
//   final Color textPrimary;
//   final Color textSecondary;
//   final Color textHint;

//   // Status (stock + order): use `xxx` as text/icon on `xxxBg`
//   final Color success; // In stock, Approved, Synced
//   final Color onSuccess;
//   final Color successBg;
//   final Color warning; // Low stock, Pending, Sent
//   final Color onWarning;
//   final Color warningBg;
//   final Color info;
//   final Color onInfo;
//   final Color infoBg;
//   final Color error; // Out of stock, Failed, Delete
//   final Color onError;
//   final Color errorBg;

//   // Gradients
//   final List<Color> heroGradientBg; // splash, login header, workspace card
//   final List<Color> gradientButtonBg;
//   final List<Color> linearProgressBarGradient;

//   // LIGHT PALETTE (Indigo)
//   static const light = AppColors(
//     primary: Color(0xFF4338CA),
//     onPrimary: Colors.white,
//     secondary: Color(0xFF312E81),
//     onSecondary: Colors.white,
//     tertiary: Color(0xFF4338CA),
//     onTertiary: Colors.white,
//     primaryBg: Color(0xFFE0E7FF),
//     onPrimaryBg: Color(0xFF312E81),
//     bg: Color(0xFFF6F7FF),
//     onBg: Color(0xFF000000),
//     surface: Color(0xFFF1F5F9),
//     onSurface: Color(0xFF000000),
//     card: Colors.white,
//     border: Color(0xFFE2E8F0),
//     navBarBg: Colors.white,
//     snackBarBg: Color(0xFF1E1B4B),
//     onGradientButton: Colors.white,
//     textPrimary: Color(0xFF000000),
//     textSecondary: Color(0xFF374151),
//     textHint: Color(0xFF64748B),
//     success: Color(0xFF047857),
//     onSuccess: Colors.white,
//     successBg: Color(0xFFD1FAE5),
//     warning: Color(0xFF92400E),
//     onWarning: Colors.white,
//     warningBg: Color(0xFFFEF3C7),
//     info: Color(0xFF0369A1),
//     onInfo: Colors.white,
//     infoBg: Color(0xFFE0F2FE),
//     error: Color(0xFFB91C1C),
//     onError: Colors.white,
//     errorBg: Color(0xFFFEE2E2),
//     heroGradientBg: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
//     gradientButtonBg: [Color(0xFF4338CA), Color(0xFF6366F1)],
//     linearProgressBarGradient: [Color(0xFF312E81), Color(0xFF4338CA)],
//   );

//   // DARK PALETTE (Indigo)
//   static const dark = AppColors(
//     // primary: Color(0xFF4F46E5),
//     primary: Color(0xFF4338CA),
//     onPrimary: Colors.white,
//     secondary: Color(0xFF3730A3),
//     onSecondary: Colors.white,
//     tertiary: Color(0xFFA5B4FC),
//     onTertiary: Color(0xFF1E1B4B),
//     primaryBg: Color(0xFF25234D),
//     onPrimaryBg: Color(0xFFC7D2FE),
//     bg: Color(0xFF0B0D17),
//     onBg: Color(0xFFFFFFFF),
//     surface: Color(0xFF1E2235),
//     onSurface: Color(0xFFFFFFFF),
//     card: Color(0xFF151826),
//     border: Color(0xFF262B40),
//     navBarBg: Color(0xFF11131F),
//     snackBarBg: Color(0xFF1E2235),
//     onGradientButton: Colors.white,
//     textPrimary: Color(0xFFFFFFFF),
//     textSecondary: Color(0xFFE2E8F0),
//     textHint: Color(0xFF94A3B8),
//     success: Color(0xFF6EE7B7),
//     onSuccess: Color(0xFF064E3B),
//     successBg: Color(0xFF064E3B),
//     warning: Color(0xFFFCD34D),
//     onWarning: Color(0xFF451A03),
//     warningBg: Color(0xFF451A03),
//     info: Color(0xFF7DD3FC),
//     onInfo: Color(0xFF0C2E45),
//     infoBg: Color(0xFF0E2A3D),
//     error: Color(0xFFFCA5A5),
//     onError: Color(0xFF450A0A),
//     errorBg: Color(0xFF450A0A),
//     heroGradientBg: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
//     gradientButtonBg: [Color(0xFF4F46E5), Color(0xFF818CF8)],
//     linearProgressBarGradient: [Color(0xFF4F46E5), Color(0xFF818CF8)],
//   );

//   @override
//   AppColors copyWith({
//     Color? primary,
//     Color? onPrimary,
//     Color? secondary,
//     Color? onSecondary,
//     Color? tertiary,
//     Color? onTertiary,
//     Color? primaryBg,
//     Color? onPrimaryBg,
//     Color? bg,
//     Color? onBg,
//     Color? surface,
//     Color? onSurface,
//     Color? card,
//     Color? border,
//     Color? navBarBg,
//     Color? snackBarBg,
//     Color? onGradientButton,
//     Color? textPrimary,
//     Color? textSecondary,
//     Color? textHint,
//     Color? success,
//     Color? onSuccess,
//     Color? successBg,
//     Color? warning,
//     Color? onWarning,
//     Color? warningBg,
//     Color? info,
//     Color? onInfo,
//     Color? infoBg,
//     Color? error,
//     Color? onError,
//     Color? errorBg,
//     List<Color>? heroGradientBg,
//     List<Color>? gradientButtonBg,
//     List<Color>? linearProgressBarGradient,
//   }) {
//     return AppColors(
//       primary: primary ?? this.primary,
//       onPrimary: onPrimary ?? this.onPrimary,
//       secondary: secondary ?? this.secondary,
//       onSecondary: onSecondary ?? this.onSecondary,
//       tertiary: tertiary ?? this.tertiary,
//       onTertiary: onTertiary ?? this.onTertiary,
//       primaryBg: primaryBg ?? this.primaryBg,
//       onPrimaryBg: onPrimaryBg ?? this.onPrimaryBg,
//       bg: bg ?? this.bg,
//       onBg: onBg ?? this.onBg,
//       surface: surface ?? this.surface,
//       onSurface: onSurface ?? this.onSurface,
//       card: card ?? this.card,
//       border: border ?? this.border,
//       navBarBg: navBarBg ?? this.navBarBg,
//       snackBarBg: snackBarBg ?? this.snackBarBg,
//       onGradientButton: onGradientButton ?? this.onGradientButton,
//       textPrimary: textPrimary ?? this.textPrimary,
//       textSecondary: textSecondary ?? this.textSecondary,
//       textHint: textHint ?? this.textHint,
//       success: success ?? this.success,
//       onSuccess: onSuccess ?? this.onSuccess,
//       successBg: successBg ?? this.successBg,
//       warning: warning ?? this.warning,
//       onWarning: onWarning ?? this.onWarning,
//       warningBg: warningBg ?? this.warningBg,
//       info: info ?? this.info,
//       onInfo: onInfo ?? this.onInfo,
//       infoBg: infoBg ?? this.infoBg,
//       error: error ?? this.error,
//       onError: onError ?? this.onError,
//       errorBg: errorBg ?? this.errorBg,
//       heroGradientBg: heroGradientBg ?? this.heroGradientBg,
//       gradientButtonBg: gradientButtonBg ?? this.gradientButtonBg,
//       linearProgressBarGradient: linearProgressBarGradient ?? this.linearProgressBarGradient,
//     );
//   }

//   @override
//   AppColors lerp(ThemeExtension<AppColors>? other, double t) {
//     if (other is! AppColors) return this;
//     Color c(Color a, Color b) => Color.lerp(a, b, t)!;
//     return AppColors(
//       primary: c(primary, other.primary),
//       onPrimary: c(onPrimary, other.onPrimary),
//       secondary: c(secondary, other.secondary),
//       onSecondary: c(onSecondary, other.onSecondary),
//       tertiary: c(tertiary, other.tertiary),
//       onTertiary: c(onTertiary, other.onTertiary),
//       primaryBg: c(primaryBg, other.primaryBg),
//       onPrimaryBg: c(onPrimaryBg, other.onPrimaryBg),
//       bg: c(bg, other.bg),
//       onBg: c(onBg, other.onBg),
//       surface: c(surface, other.surface),
//       onSurface: c(onSurface, other.onSurface),
//       card: c(card, other.card),
//       border: c(border, other.border),
//       navBarBg: c(navBarBg, other.navBarBg),
//       snackBarBg: c(snackBarBg, other.snackBarBg),
//       onGradientButton: c(onGradientButton, other.onGradientButton),
//       textPrimary: c(textPrimary, other.textPrimary),
//       textSecondary: c(textSecondary, other.textSecondary),
//       textHint: c(textHint, other.textHint),
//       success: c(success, other.success),
//       onSuccess: c(onSuccess, other.onSuccess),
//       successBg: c(successBg, other.successBg),
//       warning: c(warning, other.warning),
//       onWarning: c(onWarning, other.onWarning),
//       warningBg: c(warningBg, other.warningBg),
//       info: c(info, other.info),
//       onInfo: c(onInfo, other.onInfo),
//       infoBg: c(infoBg, other.infoBg),
//       error: c(error, other.error),
//       onError: c(onError, other.onError),
//       errorBg: c(errorBg, other.errorBg),
//       heroGradientBg: t < 0.5 ? heroGradientBg : other.heroGradientBg,
//       gradientButtonBg: t < 0.5 ? gradientButtonBg : other.gradientButtonBg,
//       linearProgressBarGradient: t < 0.5 ? linearProgressBarGradient : other.linearProgressBarGradient,
//     );
//   }
// }
import 'package:flutter/material.dart';

class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.tertiary,
    required this.onTertiary,
    required this.primaryBg,
    required this.onPrimaryBg,
    required this.bg,
    required this.onBg,
    required this.surface,
    required this.onSurface,
    required this.card,
    required this.border,
    required this.navBarBg,
    required this.snackBarBg,
    required this.onGradientButton,
    required this.textPrimary,
    required this.textSecondary,
    required this.textHint,
    required this.success,
    required this.onSuccess,
    required this.successBg,
    required this.warning,
    required this.onWarning,
    required this.warningBg,
    required this.info,
    required this.onInfo,
    required this.infoBg,
    required this.error,
    required this.onError,
    required this.errorBg,
    required this.heroGradientBg,
    required this.gradientButtonBg,
    required this.linearProgressBarGradient,
  });
  // Brand
  final Color primary; // filled buttons, FAB, main action
  final Color onPrimary;
  final Color secondary; // selected chips, badges, deep fills
  final Color onSecondary;
  final Color tertiary; // links, icons, outlined buttons, active text
  final Color onTertiary;
  final Color primaryBg; // light tint: icon boxes, selected rows, active tab pill
  final Color onPrimaryBg;

  // Surfaces
  final Color bg; // scaffold
  final Color onBg;
  final Color surface; // input fields, inner rows
  final Color onSurface;
  final Color card;
  final Color border;
  final Color navBarBg;
  final Color snackBarBg;
  final Color onGradientButton;

  // Text
  final Color textPrimary;
  final Color textSecondary;
  final Color textHint;

  // Status (stock + order): use `xxx` as text/icon on `xxxBg`
  final Color success; // In stock, Approved, Synced
  final Color onSuccess;
  final Color successBg;
  final Color warning; // Low stock, Pending, Sent
  final Color onWarning;
  final Color warningBg;
  final Color info;
  final Color onInfo;
  final Color infoBg;
  final Color error; // Out of stock, Failed, Delete
  final Color onError;
  final Color errorBg;

  // Gradients
  final List<Color> heroGradientBg; // splash, login header, workspace card
  final List<Color> gradientButtonBg;
  final List<Color> linearProgressBarGradient;

  // LIGHT PALETTE (Indigo)
  static const light = AppColors(
    primary: Color(0xFF4338CA),
    onPrimary: Colors.white,
    secondary: Color(0xFF312E81),
    onSecondary: Colors.white,
    tertiary: Color(0xFF4338CA),
    onTertiary: Colors.white,
    primaryBg: Color(0xFFE0E7FF),
    onPrimaryBg: Color(0xFF312E81),
    bg: Color(0xFFF6F7FF),
    onBg: Color(0xFF000000),
    surface: Color(0xFFF1F5F9),
    onSurface: Color(0xFF000000),
    card: Colors.white,
    border: Color(0xFFE2E8F0),
    navBarBg: Colors.white,
    snackBarBg: Color(0xFF1E1B4B),
    onGradientButton: Colors.white,
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF374151),
    textHint: Color(0xFF64748B),
    success: Color(0xFF047857),
    onSuccess: Colors.white,
    successBg: Color(0xFFD1FAE5),
    warning: Color(0xFF92400E),
    onWarning: Colors.white,
    warningBg: Color(0xFFFEF3C7),
    info: Color(0xFF0369A1),
    onInfo: Colors.white,
    infoBg: Color(0xFFE0F2FE),
    error: Color(0xFFB91C1C),
    onError: Colors.white,
    errorBg: Color(0xFFFEE2E2),
    heroGradientBg: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
    gradientButtonBg: [Color(0xFF4338CA), Color(0xFF6366F1)],
    linearProgressBarGradient: [Color(0xFF312E81), Color(0xFF4338CA)],
  );

  // DARK PALETTE (Indigo)
  static const dark = AppColors(
    // Brand: lighter indigo so buttons/FAB stand out on dark surfaces
    primary: Color(0xFF818CF8), // indigo-400
    onPrimary: Color(0xFF1E1B4B), // dark text on light primary
    secondary: Color(0xFF6366F1), // indigo-500
    onSecondary: Colors.white,
    tertiary: Color(0xFFA5B4FC), // links, outlined buttons
    onTertiary: Color(0xFF1E1B4B),
    primaryBg: Color(0xFF2A2862), // selected rows / icon boxes
    onPrimaryBg: Color(0xFFC7D2FE),
    bg: Color(0xFF0B0D17),
    onBg: Color(0xFFFFFFFF),
    surface: Color(0xFF1E2235),
    onSurface: Color(0xFFFFFFFF),
    card: Color(0xFF151826),
    border: Color(0xFF262B40),
    navBarBg: Color(0xFF11131F),
    snackBarBg: Color(0xFF1E2235),
    onGradientButton: Colors.white,
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFE2E8F0),
    textHint: Color(0xFF94A3B8),
    success: Color(0xFF6EE7B7),
    onSuccess: Color(0xFF064E3B),
    successBg: Color(0xFF064E3B),
    warning: Color(0xFFFCD34D),
    onWarning: Color(0xFF451A03),
    warningBg: Color(0xFF451A03),
    info: Color(0xFF7DD3FC),
    onInfo: Color(0xFF0C2E45),
    infoBg: Color(0xFF0E2A3D),
    error: Color(0xFFFCA5A5),
    onError: Color(0xFF450A0A),
    errorBg: Color(0xFF450A0A),
    heroGradientBg: [Color(0xFF1E1B4B), Color(0xFF312E81), Color(0xFF4338CA)],
    gradientButtonBg: [Color(0xFF4F46E5), Color(0xFF6366F1)],
    linearProgressBarGradient: [Color(0xFF6366F1), Color(0xFFA5B4FC)],
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? secondary,
    Color? onSecondary,
    Color? tertiary,
    Color? onTertiary,
    Color? primaryBg,
    Color? onPrimaryBg,
    Color? bg,
    Color? onBg,
    Color? surface,
    Color? onSurface,
    Color? card,
    Color? border,
    Color? navBarBg,
    Color? snackBarBg,
    Color? onGradientButton,
    Color? textPrimary,
    Color? textSecondary,
    Color? textHint,
    Color? success,
    Color? onSuccess,
    Color? successBg,
    Color? warning,
    Color? onWarning,
    Color? warningBg,
    Color? info,
    Color? onInfo,
    Color? infoBg,
    Color? error,
    Color? onError,
    Color? errorBg,
    List<Color>? heroGradientBg,
    List<Color>? gradientButtonBg,
    List<Color>? linearProgressBarGradient,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      tertiary: tertiary ?? this.tertiary,
      onTertiary: onTertiary ?? this.onTertiary,
      primaryBg: primaryBg ?? this.primaryBg,
      onPrimaryBg: onPrimaryBg ?? this.onPrimaryBg,
      bg: bg ?? this.bg,
      onBg: onBg ?? this.onBg,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      card: card ?? this.card,
      border: border ?? this.border,
      navBarBg: navBarBg ?? this.navBarBg,
      snackBarBg: snackBarBg ?? this.snackBarBg,
      onGradientButton: onGradientButton ?? this.onGradientButton,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textHint: textHint ?? this.textHint,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successBg: successBg ?? this.successBg,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningBg: warningBg ?? this.warningBg,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoBg: infoBg ?? this.infoBg,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorBg: errorBg ?? this.errorBg,
      heroGradientBg: heroGradientBg ?? this.heroGradientBg,
      gradientButtonBg: gradientButtonBg ?? this.gradientButtonBg,
      linearProgressBarGradient: linearProgressBarGradient ?? this.linearProgressBarGradient,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      primary: c(primary, other.primary),
      onPrimary: c(onPrimary, other.onPrimary),
      secondary: c(secondary, other.secondary),
      onSecondary: c(onSecondary, other.onSecondary),
      tertiary: c(tertiary, other.tertiary),
      onTertiary: c(onTertiary, other.onTertiary),
      primaryBg: c(primaryBg, other.primaryBg),
      onPrimaryBg: c(onPrimaryBg, other.onPrimaryBg),
      bg: c(bg, other.bg),
      onBg: c(onBg, other.onBg),
      surface: c(surface, other.surface),
      onSurface: c(onSurface, other.onSurface),
      card: c(card, other.card),
      border: c(border, other.border),
      navBarBg: c(navBarBg, other.navBarBg),
      snackBarBg: c(snackBarBg, other.snackBarBg),
      onGradientButton: c(onGradientButton, other.onGradientButton),
      textPrimary: c(textPrimary, other.textPrimary),
      textSecondary: c(textSecondary, other.textSecondary),
      textHint: c(textHint, other.textHint),
      success: c(success, other.success),
      onSuccess: c(onSuccess, other.onSuccess),
      successBg: c(successBg, other.successBg),
      warning: c(warning, other.warning),
      onWarning: c(onWarning, other.onWarning),
      warningBg: c(warningBg, other.warningBg),
      info: c(info, other.info),
      onInfo: c(onInfo, other.onInfo),
      infoBg: c(infoBg, other.infoBg),
      error: c(error, other.error),
      onError: c(onError, other.onError),
      errorBg: c(errorBg, other.errorBg),
      heroGradientBg: t < 0.5 ? heroGradientBg : other.heroGradientBg,
      gradientButtonBg: t < 0.5 ? gradientButtonBg : other.gradientButtonBg,
      linearProgressBarGradient: t < 0.5 ? linearProgressBarGradient : other.linearProgressBarGradient,
    );
  }
}
