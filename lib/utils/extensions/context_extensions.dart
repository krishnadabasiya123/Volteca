import 'package:flutter/material.dart';

extension CustomContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  double get topPadding => MediaQuery.paddingOf(this).top;
  double get bottomPadding => MediaQuery.paddingOf(this).bottom;
  double get viewInsetsBottom => MediaQuery.viewInsetsOf(this).bottom;

  ColorScheme get color => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;

  /// Returns true if the active theme brightness is dark.
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
}
