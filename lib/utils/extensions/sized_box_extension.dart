import 'package:flutter/material.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

extension NumSizedBoxExtension on num {
  SizedBox rhSizedBox(BuildContext context) => SizedBox(height: rh(context));

  /// Returns a responsive width-based [SizedBox] using rw(context)
  SizedBox rwSizedBox(BuildContext context) => SizedBox(width: rw(context));

  String formatAmount({int fractionDigits = 2}) {
    return toStringAsFixed(fractionDigits).replaceFirst(RegExp(r'\.?0+$'), '');
  }
}
