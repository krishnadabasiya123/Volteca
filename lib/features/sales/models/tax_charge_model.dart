import 'package:equatable/equatable.dart';

/// Tax model representing an available tax entry (e.g. GST 18%).
class TaxChargeModel extends Equatable {
  const TaxChargeModel({
    required this.id,
    required this.name,
    required this.rate,
  });

  factory TaxChargeModel.empty() {
    return const TaxChargeModel(
      id: 0,
      name: '',
      rate: 0,
    );
  }

  factory TaxChargeModel.fromJson(Map<String, dynamic> json) {
    return TaxChargeModel(
      id: (json['tax_id'] as num?)?.toInt() ?? 0,
      name: json['title']?.toString() ?? '',
      rate: (json['rate'] as num?) ?? num.tryParse(json['rate']?.toString() ?? '0') ?? 0,
    );
  }

  final int id;
  final String name;
  final num rate;

  TaxChargeModel copyWith({
    int? id,
    String? name,
    num? rate,
  }) {
    return TaxChargeModel(
      id: id ?? this.id,
      name: name ?? this.name,
      rate: rate ?? this.rate,
    );
  }

  Map<String, dynamic> toJson() => {
    'tax_id': id,
    'title': name,
    'rate': rate,
  };

  @override
  List<Object?> get props => [id, name, rate];
}
