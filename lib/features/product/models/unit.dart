import 'package:equatable/equatable.dart';

class Units extends Equatable {
  const Units({
    required this.unitId,
    required this.name,
    required this.shortName,
    required this.subQty,
    required this.conversionFactor,
    required this.sellingPrice,
    required this.barcode,
    required this.isBase,
    required this.label,
    required this.isDecimal,
    this.cartQty = 0,
  });

  const Units.empty() : unitId = 0, name = '', shortName = '', subQty = 0, conversionFactor = 0, sellingPrice = 0, barcode = '', isBase = false, label = '', isDecimal = false, cartQty = 0;

  factory Units.fromJson(Map<String, dynamic> json) {
    return Units(
      unitId: int.tryParse(json['unit_id']?.toString() ?? '') ?? (int.tryParse(json['id']?.toString() ?? '') ?? 0),
      name: json['name']?.toString() ?? '',
      shortName: json['short_name']?.toString() ?? '',
      conversionFactor: int.tryParse(json['conversion_factor']?.toString() ?? '0') ?? 0,
      sellingPrice: double.tryParse(json['selling_price']?.toString() ?? '0') ?? 0.0,
      barcode: json['barcode']?.toString() ?? '',
      // isBase: json['is_base'] == true || json['is_base']?.toString() == '1',
      isBase: json['is_base'] as bool,

      label: json['label']?.toString() ?? '',
      subQty: num.tryParse(json['sub_qty']?.toString() ?? '0') ?? 0,
      isDecimal: json['is_decimal_allowed'] as bool,
    );
  }

  final int unitId;
  final String name;
  final String shortName;
  final num subQty;
  final int conversionFactor;
  final double sellingPrice;
  final dynamic barcode;
  final bool isBase;
  final String label;
  final num cartQty;
  final bool isDecimal;

  Units copyWith({
    int? unitId,
    String? name,
    String? shortName,
    num? subQty,
    int? conversionFactor,
    double? sellingPrice,
    dynamic barcode,
    bool? isBase,
    String? label,
    num? cartQty,
    bool? isDecimal,
  }) {
    return Units(
      unitId: unitId ?? this.unitId,
      name: name ?? this.name,
      shortName: shortName ?? this.shortName,
      subQty: subQty ?? this.subQty,
      conversionFactor: conversionFactor ?? this.conversionFactor,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      barcode: barcode ?? this.barcode,
      isBase: isBase ?? this.isBase,
      label: label ?? this.label,
      cartQty: cartQty ?? this.cartQty,
      isDecimal: isDecimal ?? this.isDecimal,
    );
  }

  Map<String, dynamic> toJson() => {
    'unit_id': unitId,
    'name': name,
    'short_name': shortName,
    'sub_qty': subQty,
    'conversion_factor': conversionFactor,
    'selling_price': sellingPrice,
    'barcode': barcode,
    'is_base': isBase,
    'label': label,
    'cart_qty': cartQty,
    'is_decimal': isDecimal,
  };

  @override
  String toString() {
    return '$unitId, $name, $shortName, $subQty, $conversionFactor, $sellingPrice, $barcode, $isBase, $label, $cartQty, $isDecimal';
  }

  @override
  List<Object?> get props => [unitId, name, shortName, subQty, conversionFactor, sellingPrice, barcode, isBase, label, cartQty, isDecimal];
}
