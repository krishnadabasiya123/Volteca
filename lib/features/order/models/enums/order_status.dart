import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/core/constants/app_labels.dart';

enum OrderStatus {
  pending(
    'pending',
    Color(0xFF64748B), // Slate
    AppLabels.pending,
    Icons.schedule_rounded,
  ),

  partiallyDelivered(
    'partially_delivered',
    Color(0xFFE69A24), // Amber
    AppLabels.partiallyDelivered,
    Icons.local_shipping_outlined,
  ),

  delivered(
    'delivered',
    Color(0xFF16A34A), // Green
    AppLabels.delivered,
    Icons.local_shipping_rounded,
  ),

  approved(
    'approve',
    Color(0xFF2563EB), // Blue
    AppLabels.approved,
    Icons.check_circle_outline_rounded,
  ),

  cancel(
    'cancel',
    Color(0xFFDC2626), // Red
    AppLabels.cancel,
    Icons.cancel_outlined,
  );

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
