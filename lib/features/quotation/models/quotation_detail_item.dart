/// Simple quotation line-item model for Quotation Detail screen.
class QuotationItemModel {
  const QuotationItemModel({
    required this.id,
    required this.name,
    required this.sku,
    required this.unitName,
    required this.unitPrice,
    required this.qty,
  });

  final String id;
  final String name;
  final String sku;
  final String unitName;
  final double unitPrice;
  final int qty;

  double get lineTotal => qty * unitPrice;

  QuotationItemModel copyWith({
    int? qty,
    double? unitPrice,
  }) {
    return QuotationItemModel(
      id: id,
      name: name,
      sku: sku,
      unitName: unitName,
      unitPrice: unitPrice ?? this.unitPrice,
      qty: qty ?? this.qty,
    );
  }

  /// Dummy quotation items matching sample quotation totals.
  static List<QuotationItemModel> dummyItems() => const [
    QuotationItemModel(
      id: '1',
      name: 'Siemens S7-1200 PLC Controller',
      sku: 'SKU-PLC-1200',
      unitName: 'Pcs',
      unitPrice: 18500,
      qty: 2,
    ),
    QuotationItemModel(
      id: '2',
      name: 'Schneider Altivar 320 VFD Drive 2.2kW',
      sku: 'SKU-VFD-320',
      unitName: 'Box',
      unitPrice: 14200,
      qty: 2,
    ),
    QuotationItemModel(
      id: '3',
      name: 'Omron Inductive Proximity Sensor M18',
      sku: 'SKU-SNS-M18',
      unitName: 'Pcs',
      unitPrice: 3930,
      qty: 3,
    ),
  ];
}
