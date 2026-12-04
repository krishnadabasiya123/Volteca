import 'package:voltaca/core/constants/app_images.dart';

/// Represents a single partial delivery entry for an order item.
class OrderDeliveryLog {
  const OrderDeliveryLog({
    required this.qty,
    required this.date,
    this.note = '',
  });

  final int qty;
  final String date;
  final String note;
}

/// Simple order line-item model with quantity & partial delivery tracking.
class OrderItemModel {
  const OrderItemModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.image,
    required this.unitName,
    required this.unitPrice,
    required this.orderedQty,
    this.deliveries = const [],
  });

  final String id;
  final String name;
  final String sku;
  final String image;
  final String unitName;
  final double unitPrice;
  final int orderedQty;
  final List<OrderDeliveryLog> deliveries;

  int get deliveredQty => deliveries.fold(0, (sum, log) => sum + log.qty);

  int get pendingQty => (orderedQty - deliveredQty).clamp(0, orderedQty);

  bool get isFullyDelivered => orderedQty > 0 && pendingQty == 0;

  double get deliveryProgress => orderedQty <= 0 ? 0 : (deliveredQty / orderedQty).clamp(0.0, 1.0);

  double get lineTotal => orderedQty * unitPrice;

  OrderItemModel copyWith({
    int? orderedQty,
    double? unitPrice,
    List<OrderDeliveryLog>? deliveries,
  }) {
    return OrderItemModel(
      id: id,
      name: name,
      sku: sku,
      image: image,
      unitName: unitName,
      unitPrice: unitPrice ?? this.unitPrice,
      orderedQty: orderedQty ?? this.orderedQty,
      deliveries: deliveries ?? this.deliveries,
    );
  }

  /// Formats an amount in clean Indian comma grouping, e.g. ₹2,77,500.
  static String formatAmount(num amount) {
    final rounded = amount.round();
    final digits = rounded.abs().toString();
    final prefix = rounded < 0 ? '-₹' : '₹';

    if (digits.length <= 3) return '$prefix$digits';

    final lastThree = digits.substring(digits.length - 3);
    final rest = digits.substring(0, digits.length - 3);
    final formattedRest = rest.replaceAllMapped(
      RegExp(r'\B(?=(\d{2})+(?!\d))'),
      (_) => ',',
    );
    return '$prefix$formattedRest,$lastThree';
  }

  /// Dummy order items showing partial, complete, and pending deliveries.
  static List<OrderItemModel> dummyItems() => const [
    OrderItemModel(
      id: '1',
      name: 'Siemens S7-1200 PLC Controller',
      sku: 'SKU-PLC-1200',
      image: AppImage.product,
      unitName: 'Pcs',
      unitPrice: 18500,
      orderedQty: 15,
      deliveries: [
        OrderDeliveryLog(qty: 4, date: '29-11-2026', note: '1st Dispatch'),
        OrderDeliveryLog(qty: 3, date: '01-12-2026', note: '2nd Dispatch'),
      ],
    ),
    OrderItemModel(
      id: '2',
      name: 'Schneider Altivar 320 VFD Drive 2.2kW',
      sku: 'SKU-VFD-320',
      image: AppImage.product,
      unitName: 'Box',
      unitPrice: 14200,
      orderedQty: 10,
      deliveries: [
        OrderDeliveryLog(qty: 10, date: '30-11-2026', note: 'Full Dispatch'),
      ],
    ),
    OrderItemModel(
      id: '3',
      name: 'Polycab 4-Core Armoured Copper Cable',
      sku: 'SKU-CBL-4C',
      image: AppImage.product,
      unitName: 'Roll',
      unitPrice: 8600,
      orderedQty: 20,
    ),
  ];
}
