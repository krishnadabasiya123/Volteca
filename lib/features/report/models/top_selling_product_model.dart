import 'package:equatable/equatable.dart';
import 'package:voltaca/features/report/models/daily_sale_target_model.dart';

class TopSellingProductReport extends Equatable {
  const TopSellingProductReport({
    required this.products,
    required this.filter,
  });

  const TopSellingProductReport.empty() : products = const [], filter = const SalesDateFilter.empty();

  factory TopSellingProductReport.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic> ? json['data'] as Map<String, dynamic> : json;

    return TopSellingProductReport(
      products:
          (data['products'] as List<dynamic>?)
              ?.map(
                (e) => TopSellingProduct.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      filter: data['filter'] is Map<String, dynamic> ? SalesDateFilter.fromJson(data['filter'] as Map<String, dynamic>) : const SalesDateFilter.empty(),
    );
  }

  final List<TopSellingProduct> products;
  final SalesDateFilter filter;

  num get totalQty => products.fold<num>(0, (sum, p) => sum + p.totalQty);

  num get totalAmount => products.fold<num>(0, (sum, p) => sum + p.totalAmount);

  static const TopSellingProductReport dummy = TopSellingProductReport(
    products: TopSellingProduct.dummyList,
    filter: SalesDateFilter(fromDate: '2026-12-01', toDate: '2026-12-31'),
  );

  @override
  List<Object?> get props => [products, filter];
}

class TopSellingProduct extends Equatable {
  const TopSellingProduct({
    required this.id,
    required this.name,
    required this.totalQty,
    required this.totalAmount,
  });

  factory TopSellingProduct.fromJson(Map<String, dynamic> json) {
    return TopSellingProduct(
      id: _parseInt(json['id']),
      name: json['name']?.toString() ?? '',
      totalQty: _parseNum(json['total_qty']),
      totalAmount: _parseNum(json['total_amount']),
    );
  }

  final int id;
  final String name;
  final num totalQty;
  final num totalAmount;

  static const TopSellingProduct dummy = TopSellingProduct(
    id: 2,
    name: '04 Way TPN IP42 DD DB',
    totalQty: 119.00,
    totalAmount: 208739.09,
  );

  static const List<TopSellingProduct> dummyList = [
    TopSellingProduct(
      id: 2,
      name: '04 Way TPN IP42 DD DB',
      totalQty: 119.00,
      totalAmount: 208739.09,
    ),
    TopSellingProduct(
      id: 5,
      name: '06 Way SPN Double Door DB',
      totalQty: 84.50,
      totalAmount: 142500.00,
    ),
    TopSellingProduct(
      id: 8,
      name: '63A 4P MCB Isolator',
      totalQty: 62.00,
      totalAmount: 96420.50,
    ),
  ];

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static num _parseNum(dynamic value) {
    if (value is num) return value;
    return num.tryParse(value?.toString() ?? '') ?? 0;
  }

  TopSellingProduct copyWith({
    int? id,
    String? name,
    num? totalQty,
    num? totalAmount,
  }) {
    return TopSellingProduct(
      id: id ?? this.id,
      name: name ?? this.name,
      totalQty: totalQty ?? this.totalQty,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'total_qty': totalQty,
    'total_amount': totalAmount,
  };

  @override
  List<Object?> get props => [id, name, totalQty, totalAmount];
}
