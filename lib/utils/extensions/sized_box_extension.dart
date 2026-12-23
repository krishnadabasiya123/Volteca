import 'package:flutter/material.dart';
import 'package:voltaca/utils/extensions/responsive_size.dart';

extension NumSizedBoxExtension on num {
  SizedBox rhSizedBox(BuildContext context) => SizedBox(height: rh(context));

  /// Returns a responsive width-based [SizedBox] using rw(context)
  SizedBox rwSizedBox(BuildContext context) => SizedBox(width: rw(context));

  String formatAmount({int fractionDigits = 2}) {
    return toStringAsFixed(fractionDigits).replaceFirst(RegExp(r'\.?0+$'), '');
  }

  String formatIndianCompact({
    int decimalDigits = 2,
    String symbol = '',
    bool useTraditionalUnits = true, // true: Ab/Kh/Nl/Pd/Sh, false: L Cr
  }) {
    if (!isFinite) return toString();

    final value = abs();
    final prefix = isNegative ? '-' : '';

    String format(num amount, String suffix) {
      final formatted = amount.toStringAsFixed(decimalDigits);
      final clean = formatted.replaceAll(RegExp(r'\.?0+$'), '');
      final safe = clean.isEmpty ? '0' : clean;
      return '$prefix$symbol$safe$suffix';
    }

    if (useTraditionalUnits) {
      if (value >= 1e17) return format(value / 1e17, 'Sh');
      if (value >= 1e15) return format(value / 1e15, 'Pd');
      if (value >= 1e13) return format(value / 1e13, 'Nl');
      if (value >= 1e11) return format(value / 1e11, 'Kh');
      if (value >= 1e9) return format(value / 1e9, 'Ab');
    } else {
      if (value >= 1e12) return format(value / 1e12, 'L Cr');
    }

    if (value >= 1e7) return format(value / 1e7, 'Cr');
    if (value >= 1e5) return format(value / 1e5, 'L');
    if (value >= 1e3) return format(value / 1e3, 'K');

    if (value == 0) return '$prefix${symbol}0';

    final clean = value.toStringAsFixed(decimalDigits).replaceAll(RegExp(r'\.?0+$'), '');
    if (clean.isNotEmpty && clean != '0') {
      return '$prefix$symbol$clean';
    }

    return '$prefix$symbol$value';
  }
}
