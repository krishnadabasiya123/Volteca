import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/order/models/enums/order_status.dart';
import 'package:voltaca/features/order/models/extra_charge_model.dart';
import 'package:voltaca/features/product/models/enums/tax_type.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart' show Quotation;
import 'package:voltaca/features/sales/models/tax_charge_model.dart';
import 'package:voltaca/utils/ui_utils.dart';

class OrderModel extends Equatable {
  const OrderModel({
    required this.id,
    required this.uuid,
    required this.companyId,
    required this.userId,
    required this.customerId,
    required this.customer,
    required this.referenceId,
    required this.addressId,
    required this.amount,
    required this.tax,
    required this.grandTotal,
    required this.deliveryNote,
    required this.status,
    required this.orderStatus,
    required this.source,
    this.userName = '',
    this.createdAt,
    this.totalCharges = 0,
    this.charges = const [],
    this.items = const [],
  });

  factory OrderModel.empty() {
    return OrderModel(
      id: 22,
      uuid: '',
      companyId: 0,
      userId: 0,
      customerId: 0,
      customer: const CustomerModel(
        id: 0,
        uuid: '',
        companyId: 0,
        name: 'Sample Customer',
        countryCode: '+91',
        phone: '9876543210',
        email: '',
        address: '',
        pincode: '',
        countryId: 0,
        stateId: 0,
        cityId: 0,
      ),
      referenceId: 0,
      addressId: 0,
      amount: 1500,
      tax: 0,
      grandTotal: 1500,
      deliveryNote: '',
      status: '',
      orderStatus: OrderStatus.pending,
      source: 'manual',
      createdAt: DateTime(2026, 12, 10),
    );
  }

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      uuid: json['uuid']?.toString() ?? '',
      companyId: (json['company_id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      customerId: (json['customer_id'] as num?)?.toInt() ?? 0,
      customer: json['customer'] != null ? CustomerModel.fromJson(json['customer'] as Map<String, dynamic>) : CustomerModel.empty(),
      referenceId: (json['reference_id'] as num?)?.toInt() ?? 0,
      addressId: (json['address_id'] as num?)?.toInt() ?? 0,
      amount: json['amount'] as num? ?? 0,
      tax: json['tax'] as num? ?? 0,
      grandTotal: json['grand_total'] as num? ?? 0,
      deliveryNote: json['delivery_note']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      orderStatus: OrderStatus.fromKey(json['order_status']?.toString() ?? ''),
      source: json['source']?.toString() ?? '',
      userName: json['user_name']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? ''),
      totalCharges: json['total_charges'] as num? ?? 0,
      charges: (json['charges'] as List<dynamic>?)?.map((e) => ExtraChargeModel.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
      items: (json['items'] as List<dynamic>?)?.map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>)).toList() ?? const [],
    );
  }

  final int id;
  final String uuid;
  final int companyId;
  final int userId;
  final int customerId;
  final CustomerModel customer;
  final int referenceId;
  final int addressId;
  final num amount;
  final num tax;
  final num grandTotal;
  final String deliveryNote;
  final String status;
  final OrderStatus orderStatus;
  final String source;
  final String userName;
  final DateTime? createdAt;
  final num totalCharges;
  final List<ExtraChargeModel> charges;
  final List<OrderItemModel> items;

  num get totalQty => items.fold<num>(0, (sum, item) => sum + item.qty);

  num get deliveredQty => items.fold<num>(0, (sum, item) => sum + item.deliveredQty);

  bool get isEditOrder => orderStatus == OrderStatus.pending;

  bool get isDeleteOrder => orderStatus == OrderStatus.pending;

  bool get isDeliverOrder => orderStatus == OrderStatus.approved;

  String get formattedCreatedDate {
    const months = UiUtils.months;
    final dt = createdAt?.toLocal();
    if (dt == null) return '';
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  String get itemsPreviewText {
    return items.map((e) => e.productName.trim()).where((name) => name.isNotEmpty).join(', ');
  }

  OrderModel copyWith({
    int? id,
    String? uuid,
    int? companyId,
    int? userId,
    int? customerId,
    CustomerModel? customer,
    int? referenceId,
    int? addressId,
    num? amount,
    num? tax,
    num? grandTotal,
    String? deliveryNote,
    String? status,
    OrderStatus? orderStatus,
    String? source,
    String? userName,
    DateTime? createdAt,
    num? totalCharges,
    List<ExtraChargeModel>? charges,
    List<OrderItemModel>? items,
  }) {
    return OrderModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      companyId: companyId ?? this.companyId,
      userId: userId ?? this.userId,
      customerId: customerId ?? this.customerId,
      customer: customer ?? this.customer,
      referenceId: referenceId ?? this.referenceId,
      addressId: addressId ?? this.addressId,
      amount: amount ?? this.amount,
      tax: tax ?? this.tax,
      grandTotal: grandTotal ?? this.grandTotal,
      deliveryNote: deliveryNote ?? this.deliveryNote,
      status: status ?? this.status,
      orderStatus: orderStatus ?? this.orderStatus,
      source: source ?? this.source,
      userName: userName ?? this.userName,
      createdAt: createdAt ?? this.createdAt,
      totalCharges: totalCharges ?? this.totalCharges,
      charges: charges ?? this.charges,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'company_id': companyId,
    'user_id': userId,
    'customer_id': customerId,
    'customer': customer.toJson(),
    'reference_id': referenceId,
    'address_id': addressId,
    'amount': amount,
    'tax': tax,
    'grand_total': grandTotal,
    'delivery_note': deliveryNote,
    'status': status,
    'order_status': orderStatus,
    'source': source,
    if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    'total_charges': totalCharges,
    'charges': charges.map((e) => e.toJson()).toList(),

    'items': items.map((e) => e.toJson()).toList(),
  };

  @override
  String toString() {
    return '$id, $uuid, $companyId, $userId, $customerId, $customer, $referenceId, $addressId, $amount, $tax, $grandTotal, $deliveryNote, $status, $orderStatus, $source, $userName, $createdAt, $totalCharges, $charges, $items';
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    companyId,
    userId,
    customerId,
    customer,
    referenceId,
    addressId,
    amount,
    tax,
    grandTotal,
    deliveryNote,
    status,
    orderStatus,
    source,
    userName,
    createdAt,
    totalCharges,
    charges,
    items,
  ];
}

/// Extra charge entry attached to an [OrderModel] or [Quotation].

class OrderItemModel extends Equatable {
  const OrderItemModel({
    required this.id,
    required this.uuid,
    required this.employeeOrderId,
    required this.productId,
    required this.productName,
    required this.product,
    required this.productStockId,
    required this.unitId,
    required this.unit,
    required this.baseUnit,
    required this.conversionRate,
    required this.image,
    required this.qty,
    required this.deliveredQty,
    required this.pendingQty,
    required this.returnedQty,
    required this.mainPrice,
    required this.sellingPrice,
    required this.netAmount,
    required this.status,
    required this.discountPercentage,
    required this.tax,
    required this.taxtype,
  });

  factory OrderItemModel.empty() {
    return OrderItemModel(
      id: 0,
      uuid: '',
      employeeOrderId: 0,
      productId: 0,
      productName: '',
      product: Product.empty(),
      productStockId: 0,
      unitId: 0,
      unit: '',
      baseUnit: '',
      conversionRate: 0,
      qty: 0,
      image: '',
      deliveredQty: 0,
      pendingQty: 0,
      returnedQty: 0,
      mainPrice: 0,
      sellingPrice: 0,
      netAmount: 0,
      status: '',
      discountPercentage: 0,
      tax: const TaxChargeModel(id: 0, name: '', rate: 0),
      taxtype: TaxType.included,
    );
  }

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as int? ?? 0,
      uuid: json['uuid']?.toString() ?? '',
      employeeOrderId: json['employee_order_id'] as int? ?? 0,
      productId: json['product_id'] as int? ?? 0,
      productName: json['product_name']?.toString() ?? '',
      product: json['product'] != null ? Product.fromJson(json['product'] as Map<String, dynamic>) : Product.empty(),
      productStockId: json['product_stock_id'] as int? ?? 0,
      unitId: json['unit_id'] as int? ?? 0,
      unit: json['unit']?.toString() ?? '',
      baseUnit: json['base_unit']?.toString() ?? '',
      image: 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTYxtvl9RHnEm4HvcYH-LQwNtDf_jSo49CldywbLb1vzA&s=10',
      //json['image']?.toString() ?? '',
      conversionRate: json['conversion_rate'] as num? ?? 0,
      qty: json['qty'] as num? ?? 0,
      deliveredQty: json['delivered_qty'] as num? ?? 0,
      pendingQty: json['pending_qty'] as num? ?? 0,
      returnedQty: json['returned_qty'] as num? ?? 0,
      mainPrice: json['actual_price'] as num? ?? 0,
      sellingPrice: json['selling_price'] as num? ?? 0,
      netAmount: json['net_amount'] as num? ?? 0,
      status: json['status']?.toString() ?? '',
      discountPercentage: json['discount_percentage'] as num? ?? 0,
      tax: json['tax'] != null ? TaxChargeModel.fromJson(json['tax'] as Map<String, dynamic>) : TaxChargeModel.empty(),
      taxtype: TaxType.fromKey(json['tax_type'] as String? ?? ''),
    );
  }

  final int id;
  final String uuid;
  final int employeeOrderId;
  final int productId;
  final String productName;
  final Product product;
  final int productStockId;
  final String image;
  final int unitId;
  final String unit;
  final String baseUnit;
  final num conversionRate;
  final num qty;
  final num deliveredQty;
  final num pendingQty;
  final num returnedQty;
  final num mainPrice;
  final num sellingPrice;
  final num discountPercentage;
  final String status;
  final num netAmount;
  final TaxChargeModel tax;
  final TaxType taxtype;

  bool get isFullyDelivered => qty > 0 && pendingQty <= 0;

  OrderItemModel copyWith({
    int? id,
    String? uuid,
    int? employeeOrderId,
    int? productId,
    String? productName,
    Product? product,
    int? productStockId,
    int? unitId,
    String? unit,
    String? baseUnit,
    num? conversionRate,
    num? qty,
    num? deliveredQty,
    String? image,
    num? pendingQty,
    num? returnedQty,
    num? mainPrice,
    num? sellingPrice,
    num? netAmount,
    String? status,
    num? discountPercentage,
    TaxType? taxtype,
    TaxChargeModel? tax,
  }) {
    return OrderItemModel(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      employeeOrderId: employeeOrderId ?? this.employeeOrderId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      product: product ?? this.product,
      productStockId: productStockId ?? this.productStockId,
      unitId: unitId ?? this.unitId,
      unit: unit ?? this.unit,
      baseUnit: baseUnit ?? this.baseUnit,
      conversionRate: conversionRate ?? this.conversionRate,
      qty: qty ?? this.qty,
      deliveredQty: deliveredQty ?? this.deliveredQty,
      pendingQty: pendingQty ?? this.pendingQty,
      returnedQty: returnedQty ?? this.returnedQty,
      image: image ?? this.image,
      mainPrice: mainPrice ?? this.mainPrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      netAmount: netAmount ?? this.netAmount,
      status: status ?? this.status,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      tax: tax ?? this.tax,
      taxtype: taxtype ?? this.taxtype,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'uuid': uuid,
    'employee_order_id': employeeOrderId,
    'product_id': productId,
    'product_name': productName,
    'product': product.toJson(),
    'product_stock_id': productStockId,
    'unit_id': unitId,
    'unit': unit,
    'base_unit': baseUnit,
    'image': image,
    'conversion_rate': conversionRate,
    'qty': qty,
    'delivered_qty': deliveredQty,
    'pending_qty': pendingQty,
    'returned_qty': returnedQty,
    'mainprice': mainPrice,
    'sellingprice': sellingPrice,
    'netAmount': netAmount,
    'status': status,
    'discount_percentage': discountPercentage,
    'tax': tax.toJson(),
    'taxtype': taxtype.name,
  };

  @override
  String toString() {
    return '$id, $uuid, $employeeOrderId, $productId, $productName, $product, $productStockId, $unitId, $unit, $baseUnit, $conversionRate, $qty, $deliveredQty, $pendingQty, $returnedQty, $mainPrice, $sellingPrice, $netAmount, $status , $discountPercentage , $image , $tax , $taxtype ';
  }

  @override
  List<Object?> get props => [
    id,
    uuid,
    employeeOrderId,
    productId,
    productName,
    product,
    productStockId,
    unitId,
    unit,
    baseUnit,
    conversionRate,
    qty,
    deliveredQty,
    pendingQty,
    image,
    returnedQty,
    mainPrice,
    sellingPrice,
    netAmount,
    status,
    discountPercentage,
    tax,
    taxtype,
  ];

  num get basePrice => sellingPrice > 0 ? sellingPrice : mainPrice;

  num get calculateSellPrice {
    if (taxtype == TaxType.included && tax.rate > 0) {
      return basePrice / (1 + tax.rate / 100);
    }
    return basePrice;
  }

  num get finalPrice => calculateSellPrice - (calculateSellPrice * discountPercentage / 100);

  num get effectivePrice => finalPrice + (finalPrice * tax.rate / 100);

  num get orderLineTotal => effectivePrice * qty;

  String get formattedEffectivePrice => '₹${effectivePrice.formatAmount()}';

  String get formattedOrderLineTotal => '₹${orderLineTotal.formatAmount()}';
}
