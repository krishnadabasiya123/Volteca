import 'package:equatable/equatable.dart';
import 'package:voltaca/features/product/models/brand.dart';
import 'package:voltaca/features/product/models/category.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.uuid,
    required this.companyId,
    required this.productCode,
    required this.name,
    required this.description,
    required this.purchasePrice,
    required this.sellPrice,
    required this.status,
    required this.category,
    required this.brand,
    required this.unit,
    required this.image,
    required this.lastSyncedAt,
  });

  factory Product.empty() {
    return const Product(
      id: 0,
      uuid: '',
      companyId: 0,
      productCode: '000',
      name: 'Sample Product Name Here',
      description: '',
      purchasePrice: 1000,
      sellPrice: 1500,
      status: 1,
      category: Category(id: 0, name: 'Category', brands: []),
      brand: Brand(id: 0, name: 'Brand'),
      unit: '',
      image: '', // valid asset rakhna taaki error icon na aaye
      lastSyncedAt: '',
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int? ?? 0,
      uuid: json['uuid']?.toString() ?? '',
      companyId: json['company_id'] as int? ?? 0,
      productCode: json['product_code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      purchasePrice: num.tryParse(json['purchase_price']?.toString() ?? '0') ?? 0,
      sellPrice: num.tryParse(json['sell_price']?.toString() ?? '0') ?? 0,
      status: int.tryParse(json['status']?.toString() ?? '0') ?? 0,
      category: Category.fromJson(json['category'] as Map<String, dynamic>? ?? {}),
      brand: Brand.fromJson(json['brand'] as Map<String, dynamic>? ?? {}),
      unit: json['unit']?.toString() ?? '',
      image: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTYxtvl9RHnEm4HvcYH-LQwNtDf_jSo49CldywbLb1vzA&s=10',
      lastSyncedAt: json['last_synced_at']?.toString() ?? '',
    );
  }

  final int id;
  final String uuid;
  final int companyId;
  final String productCode;
  final String name;
  final String description;
  final num purchasePrice;
  final num sellPrice;
  final int status;
  final Category category;
  final Brand brand;
  final String unit;
  final String image;
  final String lastSyncedAt;

  Product copyWith({
    int? id,
    String? uuid,
    int? companyId,
    String? productCode,
    String? name,
    String? description,
    num? purchasePrice,
    num? sellPrice,
    int? status,
    Category? category,
    Brand? brand,
    String? unit,
    String? image,
    String? lastSyncedAt,
  }) {
    return Product(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      companyId: companyId ?? this.companyId,
      productCode: productCode ?? this.productCode,
      name: name ?? this.name,
      description: description ?? this.description,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellPrice: sellPrice ?? this.sellPrice,
      status: status ?? this.status,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      unit: unit ?? this.unit,
      image: image ?? this.image,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'company_id': companyId,
    'product_code': productCode,
    'name': name,
    'description': description,
    'purchase_price': purchasePrice,
    'sell_price': sellPrice,
    'status': status,
    'category': category.toJson(),
    'brand': brand,
    'unit': unit,
    'image': image,
    'last_synced_at': lastSyncedAt,
  };

  @override
  String toString() {
    return '$id, $uuid, $companyId, $productCode, $name, $description, $purchasePrice, $sellPrice, $status, $category, $brand, $unit, $image, $lastSyncedAt, ';
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    companyId,
    productCode,
    name,
    description,
    purchasePrice,
    sellPrice,
    status,
    category,
    brand,
    unit,
    image,
    lastSyncedAt,
  ];
}
