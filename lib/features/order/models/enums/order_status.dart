import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:voltaca/core/constants/app_labels.dart';

enum OrderStatus {
  pending('pending', Color(0xFF1976D2), AppLabels.pending, Icons.schedule_rounded),
  approved('approved', Color(0xFF388E3C), AppLabels.approved, Icons.check_circle_outline_rounded),
  delivered('delivered', Color(0xFFFF9800), AppLabels.delivered, Icons.local_shipping_outlined),
  partiallyDelivered('Partially Delivered', Color.fromARGB(255, 255, 60, 0), AppLabels.partiallyDelivered, Icons.local_shipping_outlined),
  cancelled('cancelled', Color(0xFFF44336), AppLabels.cancelled, Icons.cancel_outlined),
  reset('reset', Colors.transparent, AppLabels.reset, Icons.cancel_outlined);

  const OrderStatus(this.key, this.color, this.labelKey, this.icon);

  final String key;
  final Color color;
  final String labelKey;
  final IconData icon;

  String get label => labelKey.tr;

  static List<OrderStatus> get selectableValues =>
      OrderStatus.values.where((status) => status != OrderStatus.reset).toList();

  static OrderStatus fromKey(String key) {
    return OrderStatus.values.firstWhere(
      (status) => status.key.toLowerCase() == key.trim().toLowerCase(),
      orElse: () => OrderStatus.pending,
    );
  }
}
