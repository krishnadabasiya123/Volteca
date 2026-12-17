import 'package:equatable/equatable.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/order/models/extra_charge_model.dart';
import 'package:voltaca/features/product/models/category.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

class Quotation extends Equatable {
  const Quotation({
    required this.id,
    required this.uuid,
    required this.companyId,
    required this.customerId,
    required this.customer,
    required this.referenceId,
    required this.quotationName,
    required this.customerModel,
    required this.quotationStatus,
    required this.totalQuantity,
    required this.grandTotal,
    required this.items,
    this.totalCharges = 0,
    this.charges = const [],
    this.totalTax = 0,
    this.taxes = const [],
    this.createdAt,
  });

  factory Quotation.empty() {
    return Quotation(
      id: 0,
      uuid: '',
      companyId: 0,
      customerId: 0,
      customer: 'Sample Customer Name',
      referenceId: 0,
      quotationName: 'QT-0000',
      quotationStatus: QuotationStatus.inprogress,
      totalQuantity: 0,
      grandTotal: 1500,
      items: const [],
      customerModel: CustomerModel.empty(),
      createdAt: DateTime(2026, 12, 10),
    );
  }

  factory Quotation.fromJson(Map<String, dynamic> json) {
    return Quotation(
      id: json['id'] as int? ?? 0,
      uuid: json['uuid']?.toString() ?? '',
      companyId: json['company_id'] as int? ?? 0,
      customerId: num.tryParse(json['customer_id']?.toString() ?? '')?.toInt() ?? 0,
      customer: json['customer']?.toString() ?? '',
      customerModel: CustomerModel.fromJson(json['customer'] as Map<String, dynamic>? ?? {}),
      referenceId: json['reference_id'] as int? ?? 0,
      quotationName: json['name']?.toString() ?? '',
      quotationStatus: QuotationStatus.fromKey(json['quotation_status']?.toString() ?? ''),
      totalQuantity: json['total_quantity'] as num? ?? 0,
      grandTotal: json['grand_total'] as num? ?? 0,
      totalCharges: json['total_charges'] as num? ?? 0,
      charges: (json['charges'] as List<dynamic>?)?.map((e) => ExtraChargeModel.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
      totalTax: json['total_tax'] as num? ?? json['tax'] as num? ?? 0,
      taxes: (json['taxes'] as List<dynamic>?)?.map((e) => TaxChargeModel.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
      items: (json['items'] as List<dynamic>? ?? []).map((x) => Product.fromJson(x as Map<String, dynamic>)).toList(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
    );
  }

  final int id;
  final String uuid;
  final int companyId;
  final int customerId;
  final String customer;
  final CustomerModel customerModel;
  final int referenceId;
  final String quotationName;
  final QuotationStatus quotationStatus;
  final num totalQuantity;
  final num grandTotal;
  final num totalCharges;
  final List<ExtraChargeModel> charges;
  final num totalTax;
  final List<TaxChargeModel> taxes;
  final List<Product> items;
  final DateTime? createdAt;

  Quotation copyWith({
    int? id,
    String? uuid,
    int? companyId,
    int? customerId,
    String? customer,
    int? referenceId,
    String? quotationName,
    QuotationStatus? quotationStatus,
    num? totalQuantity,
    num? grandTotal,
    num? totalCharges,
    List<ExtraChargeModel>? charges,
    num? totalTax,
    List<TaxChargeModel>? taxes,
    List<Product>? items,
    CustomerModel? customerModel,
    DateTime? createdAt,
  }) {
    return Quotation(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      companyId: companyId ?? this.companyId,
      customerId: customerId ?? this.customerId,
      customer: customer ?? this.customer,
      referenceId: referenceId ?? this.referenceId,
      quotationName: quotationName ?? this.quotationName,
      quotationStatus: quotationStatus ?? this.quotationStatus,
      totalQuantity: totalQuantity ?? this.totalQuantity,
      grandTotal: grandTotal ?? this.grandTotal,
      totalCharges: totalCharges ?? this.totalCharges,
      charges: charges ?? this.charges,
      totalTax: totalTax ?? this.totalTax,
      taxes: taxes ?? this.taxes,
      items: items ?? this.items,
      customerModel: customerModel ?? this.customerModel,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'company_id': companyId,
    'customer_id': customerId,
    'customer': customer,
    'reference_id': referenceId,
    'quotationName': quotationName,
    'quotation_status': quotationStatus,
    'total_quantity': totalQuantity,
    'grand_total': grandTotal,
    'total_charges': totalCharges,
    'charges': charges.map((e) => e.toJson()).toList(),
    'total_tax': totalTax,
    'taxes': taxes.map((e) => e.toJson()).toList(),
    'items': items.map((x) => x.toJson()).toList(),
    'customer_model': customerModel.toJson(),
    'created_at': createdAt?.toIso8601String(),
  };

  @override
  String toString() {
    return '$id, $uuid, $companyId, $customerId, $customer, $referenceId, $quotationName, $quotationStatus, $totalQuantity, $grandTotal, $totalCharges, $charges, $totalTax, $taxes, $items, $customerModel, $createdAt';
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    companyId,
    customerId,
    customer,
    referenceId,
    quotationName,
    quotationStatus,
    totalQuantity,
    grandTotal,
    totalCharges,
    charges,
    totalTax,
    taxes,
    items,
    customerModel,
    createdAt,
  ];

  bool get isDeleteQuotation => quotationStatus == QuotationStatus.inprogress || quotationStatus == QuotationStatus.hold;

  bool get isEditQuotation => quotationStatus == QuotationStatus.inprogress || quotationStatus == QuotationStatus.hold;
}

class QuotationItem extends Equatable {
  const QuotationItem({
    required this.id,
    required this.uuid,
    required this.quotationId,
    required this.productId,
    required this.productName,
    required this.categoryId,
    required this.category,
    required this.brandId,
    required this.brand,
    required this.unitId,
    required this.unit,
    required this.quantity,
    required this.totalAmount,
  });

  factory QuotationItem.fromJson(Map<String, dynamic> json) {
    return QuotationItem(
      id: json['id'] as int? ?? 0,
      uuid: json['uuid']?.toString() ?? '',
      quotationId: json['quotation_id'] as int? ?? 0,
      productId: json['product_id'] as int? ?? 0,
      productName: json['product_name']?.toString() ?? '',
      categoryId: json['category_id'] as int? ?? 0,
      category: Category.fromJson(json['category'] as Map<String, dynamic>? ?? {}),
      brandId: json['brand_id'] as int? ?? 0,
      brand: json['brand']?.toString() ?? '',
      unitId: json['unit_id'] as int? ?? 0,
      unit: json['unit']?.toString() ?? '',
      quantity: json['quantity'] as int? ?? 0,
      totalAmount: json['total_amount'] as int? ?? 0,
    );
  }

  final int id;
  final String uuid;
  final int quotationId;
  final int productId;
  final String productName;
  final int categoryId;
  final Category? category;
  final dynamic brandId;
  final dynamic brand;
  final int unitId;
  final dynamic unit;
  final int quantity;
  final int totalAmount;

  QuotationItem copyWith({
    int? id,
    String? uuid,
    int? quotationId,
    int? productId,
    String? productName,
    int? categoryId,
    Category? category,
    dynamic brandId,
    dynamic brand,
    int? unitId,
    dynamic unit,
    int? quantity,
    int? totalAmount,
  }) {
    return QuotationItem(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      quotationId: quotationId ?? this.quotationId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      categoryId: categoryId ?? this.categoryId,
      category: category ?? this.category,
      brandId: brandId ?? this.brandId,
      brand: brand ?? this.brand,
      unitId: unitId ?? this.unitId,
      unit: unit ?? this.unit,
      quantity: quantity ?? this.quantity,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'quotation_id': quotationId,
    'product_id': productId,
    'product_name': productName,
    'category_id': categoryId,
    'category': category?.toJson(),
    'brand_id': brandId,
    'brand': brand,
    'unit_id': unitId,
    'unit': unit,
    'quantity': quantity,
    'total_amount': totalAmount,
  };

  @override
  String toString() {
    return '$id, $uuid, $quotationId, $productId, $productName, $categoryId, $category, $brandId, $brand, $unitId, $unit, $quantity, $totalAmount, ';
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    quotationId,
    productId,
    productName,
    categoryId,
    category,
    brandId,
    brand,
    unitId,
    unit,
    quantity,
    totalAmount,
  ];
}
