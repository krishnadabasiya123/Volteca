import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/core/constants/app_labels.dart';

enum QuotationPdfType {
  withDiscount('with_discount', AppLabels.withDiscount, Icons.discount_outlined),
  withoutDiscount('without_discount', AppLabels.withoutDiscount, Icons.receipt_long_outlined);

  const QuotationPdfType(this.key, this.labelKey, this.icon);

  final String key;
  final String labelKey;
  final IconData icon;

  String get label => labelKey.tr;
}
