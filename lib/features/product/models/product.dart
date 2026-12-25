import 'package:get/get.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/product/models/brand.dart';
import 'package:voltaca/features/product/models/category.dart';
import 'package:voltaca/features/product/models/enums/tax_type.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

class Product extends Equatable {
  const Product({
    required this.id,
    required this.uuid,
    required this.companyId,
    required this.productCode,
    required this.name,
    required this.description,
    required this.actualProductPrice,
    required this.isActiveDeleted,
    required this.category,
    required this.brand,
    required this.unit,
    required this.image,
    required this.quantity,
    required this.lastSyncedAt,
    required this.availableStock,
    this.quotationCartQty = 0,
    this.sellPrice = 0,
    this.discount = 0,
    this.isSyncWithServer = false,
    this.netAmount = 0,
    this.orderCartQty = 0,
    this.tax = const TaxChargeModel(id: 0, name: '', rate: 0),
    this.taxtype = TaxType.excluded,
  });

  factory Product.empty() {
    return const Product(
      id: 0,
      uuid: '',
      companyId: 0,
      productCode: '000',
      name: 'Sample Product Name Here',
      description: '',
      actualProductPrice: 1500,
      isActiveDeleted: false,
      category: Category(id: 0, name: 'Category', brands: []),
      brand: Brand(id: 0, name: 'Brand'),
      unit: '',
      image: '', // valid asset rakhna taaki error icon na aaye
      lastSyncedAt: '',
      quantity: 0,
      availableStock: 0,
    );
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['product_id'] as int? ?? 0,
      uuid: json['uuid']?.toString() ?? '',
      companyId: json['company_id'] as int? ?? 0,
      productCode: json['product_code']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      actualProductPrice: num.tryParse(json['customer_price']?.toString() ?? '0') ?? 0,
      isActiveDeleted: json['is_active'] == 0,
      category: Category.fromJson(json['category'] as Map<String, dynamic>? ?? {}),
      availableStock: num.tryParse(json['available_stock']?.toString() ?? '0') ?? 0,
      brand: Brand.fromJson(json['brand'] as Map<String, dynamic>? ?? {}),
      unit: json['unit']?.toString() ?? '',
      image: json['main_image']?.toString() ?? '',
      // image: (json['images'] is List && (json['images'] as List).isNotEmpty) ? (json['images'] as List).first?.toString() ?? '' : '',
      // 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTYxtvl9RHnEm4HvcYH-LQwNtDf_jSo49CldywbLb1vzA&s=10',
      lastSyncedAt: json['last_synced_at']?.toString() ?? '',
      quantity: num.tryParse(json['quantity']?.toString() ?? '0') ?? 0,
      sellPrice: num.tryParse(json['selling_price']?.toString() ?? '0') ?? 0,
      discount: num.tryParse(json['discount_percentage']?.toString() ?? '0') ?? 0,
      netAmount: num.tryParse(json['net_amount']?.toString() ?? '0') ?? 0,
      tax: json['tax'] is Map ? TaxChargeModel.fromJson(Map<String, dynamic>.from(json['tax'] as Map)) : TaxChargeModel.empty(),
      taxtype: TaxType.fromKey(json['tax_type']?.toString() ?? ''),
    );
  }

  final int id;
  final String uuid;
  final int companyId;
  final String productCode;
  final String name;
  final String description;
  final num actualProductPrice;
  final num availableStock;
  final num sellPrice;
  final num discount;
  final bool isActiveDeleted;
  final num quantity;
  final Category category;
  final Brand brand;
  final String unit;
  final String image;
  final String lastSyncedAt;
  final num quotationCartQty;
  final bool isSyncWithServer;
  final num netAmount;
  final num orderCartQty;
  final TaxChargeModel tax;
  final TaxType taxtype;

  Product copyWith({
    int? id,
    String? uuid,
    int? companyId,
    String? productCode,
    String? name,
    String? description,
    num? actualProductPrice,
    num? sellPrice,
    num? discount,
    bool? isActiveDeleted,
    num? availableStock,
    Category? category,
    Brand? brand,
    String? unit,
    String? image,
    String? lastSyncedAt,
    num? quotationCartQty,
    bool? isSyncWithServer,
    num? quantity,
    num? netAmount,
    num? orderCartQty,
    TaxChargeModel? tax,
    TaxType? taxtype,
  }) {
    return Product(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      companyId: companyId ?? this.companyId,
      productCode: productCode ?? this.productCode,
      name: name ?? this.name,
      description: description ?? this.description,
      actualProductPrice: actualProductPrice ?? this.actualProductPrice,
      isActiveDeleted: isActiveDeleted ?? this.isActiveDeleted,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      availableStock: availableStock ?? this.availableStock,
      unit: unit ?? this.unit,
      image: image ?? this.image,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      quotationCartQty: quotationCartQty ?? this.quotationCartQty,
      isSyncWithServer: isSyncWithServer ?? this.isSyncWithServer,
      quantity: quantity ?? this.quantity,
      sellPrice: sellPrice ?? this.sellPrice,
      discount: discount ?? this.discount,
      netAmount: netAmount ?? this.netAmount,
      orderCartQty: orderCartQty ?? this.orderCartQty,
      tax: tax ?? this.tax,
      taxtype: taxtype ?? this.taxtype,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'company_id': companyId,
    'product_code': productCode,
    'name': name,
    'description': description,
    'actualProductPrice': actualProductPrice,
    'sellPrice': sellPrice,
    'discount': discount,
    'isActiveDeleted': isActiveDeleted,
    'availableStock': availableStock,
    'category': category.toJson(),
    'brand': brand,
    'unit': unit,
    'image': image,
    'last_synced_at': lastSyncedAt,
    'quotation_cart_qty': quotationCartQty,
    'is_sync_with_server': isSyncWithServer,
    'quantity': quantity,
    'net_amount': netAmount,
    'order_cart_qty': orderCartQty,
    'tax': tax.toJson(),
    'tax_type': taxtype.key,
  };

  @override
  String toString() {
    return '$id, $uuid, $companyId, $productCode, $name, $description,  $actualProductPrice, $isActiveDeleted, $category, $brand, $unit, $availableStock , $image, $lastSyncedAt, $quotationCartQty  $isSyncWithServer $quantity $sellPrice $discount $netAmount $orderCartQty $tax $taxtype';
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    companyId,
    productCode,
    name,
    description,
    actualProductPrice,
    isActiveDeleted,
    availableStock,
    category,
    brand,
    unit,
    image,
    lastSyncedAt,
    quotationCartQty,
    isSyncWithServer,
    quantity,
    sellPrice,
    discount,
    netAmount,
    orderCartQty,
    tax,
    taxtype,
  ];

  num get basePrice => sellPrice > 0 ? sellPrice : actualProductPrice;

  num get calculateSellPrice {
    if (taxtype == TaxType.included && tax.rate > 0) {
      return basePrice / (1 + tax.rate / 100);
    }
    return basePrice;
  }

  num get finalPrice => calculateSellPrice - (calculateSellPrice * discount / 100);

  num get effectivePrice => finalPrice + (finalPrice * tax.rate / 100);

  num get quotationLineTotal => effectivePrice * quotationCartQty;

  String get formattedEffectivePrice => '₹${effectivePrice.formatAmount()}';

  String get formattedQuotationLineTotal => '₹${quotationLineTotal.formatAmount()}';

  num get orderLineTotal => effectivePrice * orderCartQty;

  String get formattedOrderLineTotal => '₹${orderLineTotal.formatAmount()}';

  String getCartButtonText({
    bool isFromQuotation = false,
    bool isFromOrder = false,
  }) {
    final qty = isFromQuotation ? quotationCartQty : (isFromOrder ? orderCartQty : 0);

    if (qty <= 0) return AppLabels.addToCart.tr;
    final label = AppLabels.qty.tr;
    return '${qty.formatAmount()} $label';
  }
}
