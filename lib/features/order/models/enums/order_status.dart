import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/core/constants/app_labels.dart';

enum OrderStatus {
  pending('pending', Color(0xFF1976D2), AppLabels.pending, Icons.schedule_rounded),
  confirm('confirm', Color(0xFF388E3C), AppLabels.confirm, Icons.check_circle_outline_rounded),
  partiallyOrder('partially_order', Color(0xFFFF9800), AppLabels.partialOrder, Icons.local_shipping_outlined),
  cancel('cancel', Color(0xFFF44336), AppLabels.cancel, Icons.cancel_outlined);

  const OrderStatus(this.key, this.color, this.labelKey, this.icon);

  final String key;
  final Color color;
  final String labelKey;
  final IconData icon;

  String get label => labelKey.tr;

  static OrderStatus fromKey(String key) {
    return OrderStatus.values.firstWhere(
      (status) => status.key.toLowerCase() == key.trim().toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }
}
