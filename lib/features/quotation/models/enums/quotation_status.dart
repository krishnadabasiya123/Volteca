import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/core/constants/app_labels.dart';

enum QuotationStatus {
  hold('hold', Color(0xFF64748B), AppLabels.hold, Icons.edit_note_rounded),
  inprogress('inprogress', Color(0xFFFF9800), AppLabels.inProgress, Icons.schedule_rounded),
  partiallyorder('partially_order', Color(0xFF388E3C), AppLabels.partialOrder, Icons.check_circle_outline_rounded),
  done('done', Color(0xFFF44336), AppLabels.done, Icons.cancel_outlined),
  cancel('cancel', Colors.transparent, AppLabels.cancel, Icons.cancel_outlined);

  const QuotationStatus(this.key, this.color, this.labelKey, this.icon);

  final String key;
  final Color color;
  final String labelKey;
  final IconData icon;

  String get label => labelKey.tr;

  static QuotationStatus fromKey(String key) {
    return QuotationStatus.values.firstWhere(
      (status) => status.key.toLowerCase() == key.trim().toLowerCase(),
      orElse: () => QuotationStatus.inprogress,
    );
  }
}
