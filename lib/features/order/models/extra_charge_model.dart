import 'package:voltaca/core/app/all_import_files.dart';

class ExtraChargeModel extends Equatable {
  const ExtraChargeModel({
    required this.id,
    required this.title,
    required this.amount,
  });

  factory ExtraChargeModel.empty() {
    return const ExtraChargeModel(
      id: 0,
      title: '',
      amount: 0,
    );
  }

  factory ExtraChargeModel.fromJson(Map<String, dynamic> json) {
    return ExtraChargeModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title']?.toString() ?? '',
      amount: (json['amount'] as num?) ?? num.tryParse(json['amount']?.toString() ?? '0') ?? 0,
    );
  }

  final int id;
  final String title;
  final num amount;

  ExtraChargeModel copyWith({
    int? id,
    String? title,
    num? amount,
  }) {
    return ExtraChargeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
  };

  @override
  List<Object?> get props => [id, title, amount];
}
