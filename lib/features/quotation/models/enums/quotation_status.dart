import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/core/constants/app_labels.dart';

enum QuotationStatus {
  draft('draft', Color(0xFF64748B), AppLabels.draft, Icons.edit_note_rounded),
  pending('pending', Color(0xFFFF9800), AppLabels.pending, Icons.schedule_rounded),
  approved('approved', Color(0xFF388E3C), AppLabels.approved, Icons.check_circle_outline_rounded),
  rejected('rejected', Color(0xFFF44336), AppLabels.rejected, Icons.cancel_outlined),
  reset('reset', Colors.transparent, AppLabels.reset, Icons.cancel_outlined);

  const QuotationStatus(this.key, this.color, this.labelKey, this.icon);

  final String key;
  final Color color;
  final String labelKey;
  final IconData icon;

  String get label => labelKey.tr;

  static List<QuotationStatus> get selectableValues =>
      QuotationStatus.values.where((status) => status != QuotationStatus.reset).toList();

  static QuotationStatus fromKey(String key) {
    return QuotationStatus.values.firstWhere(
      (status) => status.key.toLowerCase() == key.trim().toLowerCase(),
      orElse: () => QuotationStatus.pending,
    );
  }
}
