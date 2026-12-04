import 'package:flutter/widgets.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

/// Context-aware responsive text sizes.
///
/// Replaces the old static `AppTextSize` class that depended on sizer/screenutil
/// without needing BuildContext in constructor by exposing clean context methods
/// or context-wrapped getters.
class AppTextSize {
  const AppTextSize(this.context);
  final BuildContext context;

  double get t8 => 8.rf(context);
  double get t9 => 9.rf(context);
  double get t10 => 10.rf(context);
  double get t11 => 11.rf(context);
  double get t12 => 12.rf(context); // mapped to 14 in original constants
  double get t13 => 13.rf(context);
  double get t14 => 14.rf(context);
  double get t15 => 15.rf(context);
  double get t16 => 16.rf(context);
  double get t17 => 17.rf(context);
  double get t18 => 18.rf(context);
  double get t19 => 19.rf(context);
  double get t20 => 20.rf(context);
  double get t21 => 21.rf(context);
  double get t22 => 22.rf(context);
  double get t23 => 23.rf(context);
  double get t24 => 21.rf(context); // mapped to 21 in original constants
  double get t28 => 24.rf(context); // mapped to 24 in original constants
  double get t30 => 30.rf(context);
  double get t32 => 32.rf(context);
  double get t34 => 34.rf(context);
}

/// Helper extension to easily access responsive sizes directly from context:
/// `context.textSize.t16`
extension AppTextSizeExtension on BuildContext {
  AppTextSize get textSize => AppTextSize(this);
}
