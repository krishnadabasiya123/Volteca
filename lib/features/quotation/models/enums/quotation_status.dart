import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/core/constants/app_labels.dart';

enum QuotationStatus {
  hold('hold', Color(0xFF64748B), AppLabels.hold, Icons.edit_note_rounded), // Slate 500 — Neutral/Paused
  inprogress('inprogress', Color(0xFFD97706), AppLabels.inProgress, Icons.schedule_rounded), // Amber 600 — Active/Warning
  partiallyorder('partially_order', Color(0xFF0284C7), AppLabels.partialOrder, Icons.pie_chart_outline_rounded), // Sky 600 — Partial/In-transit
  done('done', Color(0xFF16A34A), AppLabels.done, Icons.check_circle_outline_rounded), // Green 600 — Completed/Success
  cancel('cancel', Color(0xFFDC2626), AppLabels.cancel, Icons.cancel_outlined); // Red 600 — Cancelled/Destructive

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
