// ───────────── Product ─────────────
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

class QuotationCartProduct {
  const QuotationCartProduct({
    required this.productId,
    required this.qty,
    required this.sellPrice,
    required this.discount,
    this.taxPercentage = const TaxChargeModel(id: 0, name: '', rate: 0),
  });

  factory QuotationCartProduct.fromJson(Map<String, dynamic> json) {
    final rawTax = json['taxPercentage'];
    return QuotationCartProduct(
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

  QuotationCartProduct copyWith({int? productId, num? qty, num? sellPrice, num? discount, TaxChargeModel? taxPercentage}) {
    return QuotationCartProduct(
      productId: productId ?? this.productId,
      qty: qty ?? this.qty,
      sellPrice: sellPrice ?? this.sellPrice,
      discount: discount ?? this.discount,
      taxPercentage: taxPercentage ?? this.taxPercentage,
    );
  }
}

// ───────────── Customer ─────────────
class QuotationCartCustomer {
  const QuotationCartCustomer({
    required this.customerId,
    this.products = const [],
  });

  factory QuotationCartCustomer.fromJson(Map<String, dynamic> json) {
    return QuotationCartCustomer(
      customerId: (json['customerId'] as num?)?.toInt() ?? 0,
      products: (json['products'] as List? ?? []).map((e) => QuotationCartProduct.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
    );
  }

  final int customerId;
  final List<QuotationCartProduct> products;

  Map<String, dynamic> toJson() => {
    'customerId': customerId,
    'products': products.map((e) => e.toJson()).toList(),
  };

  QuotationCartCustomer copyWith({int? customerId, List<QuotationCartProduct>? products}) {
    return QuotationCartCustomer(
      customerId: customerId ?? this.customerId,
      products: products ?? this.products,
    );
  }
}

// ───────────── Root ─────────────
class QuotationCart {
  const QuotationCart({this.customers = const []});

  factory QuotationCart.fromJson(Map<String, dynamic> json) {
    return QuotationCart(
      customers: (json['customers'] as List? ?? []).map((e) => QuotationCartCustomer.fromJson(Map<String, dynamic>.from(e as Map))).toList(),
    );
  }

  final List<QuotationCartCustomer> customers;

  Map<String, dynamic> toJson() => {
    'customers': customers.map((e) => e.toJson()).toList(),
  };

  QuotationCart copyWith({List<QuotationCartCustomer>? customers}) {
    return QuotationCart(customers: customers ?? this.customers);
  }
}
