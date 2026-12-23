// ───────────── Product ─────────────
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

class OrderCartProduct {
  const OrderCartProduct({
    required this.productId,
    required this.qty,
    required this.sellPrice,
    required this.discount,
    this.taxPercentage = const TaxChargeModel(id: 0, name: '', rate: 0),
  });

  factory OrderCartProduct.fromJson(Map<String, dynamic> json) {
    final rawTax = json['taxPercentage'];
    return OrderCartProduct(
      productId: (json['productId'] as num?)?.toInt() ?? 0,
      qty: json['qty'] as num? ?? 0,
      sellPrice: (json['sellPrice']) as num? ?? 0,
      discount: json['discount'] as num? ?? 0,
      taxPercentage: rawTax is Map ? TaxChargeModel.fromJson(Map<String, dynamic>.from(rawTax)) : TaxChargeModel.empty(),
    );
  }

  final int productId;
  final num qty;
  final num sellPrice;
  final num discount;
  final TaxChargeModel taxPercentage;

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'qty': qty,
    'sellPrice': sellPrice,
    'discount': discount,
    'taxPercentage': taxPercentage.toJson(),
  };

  OrderCartProduct copyWith({int? productId, num? qty, num? sellPrice, num? discount, TaxChargeModel? taxPercentage}) {
    return OrderCartProduct(
      productId: productId ?? this.productId,
      qty: qty ?? this.qty,
      sellPrice: sellPrice ?? this.sellPrice,
      discount: discount ?? this.discount,
      taxPercentage: taxPercentage ?? this.taxPercentage,
    );
  }
}

// ───────────── Customer ─────────────
class OrderCartCustomer {
  const OrderCartCustomer({
    required this.customerId,
    this.products = const [],
  });

  factory OrderCartCustomer.fromJson(Map<String, dynamic> json) {
    return OrderCartCustomer(
      customerId: (json['customerId'] as num?)?.toInt() ?? 0,
      products: (json['products'] as List? ?? []).map((e) => OrderCartProduct.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
    );
  }

  final int customerId;
  final List<OrderCartProduct> products;

  Map<String, dynamic> toJson() => {
    'customerId': customerId,
    'products': products.map((e) => e.toJson()).toList(),
  };

  OrderCartCustomer copyWith({int? customerId, List<OrderCartProduct>? products}) {
    return OrderCartCustomer(
      customerId: customerId ?? this.customerId,
      products: products ?? this.products,
    );
  }
}

// ───────────── Root ─────────────
class OrderCart {
  const OrderCart({this.customers = const []});

  factory OrderCart.fromJson(Map<String, dynamic> json) {
    return OrderCart(
      customers: (json['customers'] as List? ?? []).map((e) => OrderCartCustomer.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
    );
  }

  final List<OrderCartCustomer> customers;

  Map<String, dynamic> toJson() => {
    'customers': customers.map((e) => e.toJson()).toList(),
  };

  OrderCart copyWith({List<OrderCartCustomer>? customers}) {
    return OrderCart(customers: customers ?? this.customers);
  }
}
