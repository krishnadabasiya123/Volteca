import 'package:equatable/equatable.dart';
import 'package:voltaca/features/product/models/brand.dart';

class Category extends Equatable {
  const Category({
    required this.id,
    required this.name,
    required this.brands,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(id: json['id'] as int? ?? 0, name: json['name']?.toString() ?? '', brands: (json['brands'] as List<dynamic>? ?? []).map((x) => Brand.fromJson(x as Map<String, dynamic>)).toList());
  }

  final int id;
  final String name;
  final List<Brand> brands;

  Category copyWith({
    int? id,
    String? name,
    List<Brand>? brands,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      brands: brands ?? this.brands,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'brands': brands.map((x) => x.toJson()).toList(),
  };

  @override
  String toString() {
    return '$id, $name, $brands ';
  }

  @override
  List<Object?> get props => [
    id,
    name,
    brands,
  ];
}
