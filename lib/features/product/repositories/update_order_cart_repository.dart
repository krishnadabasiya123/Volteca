import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/features/order/models/Cart/order_cart.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

Future<List<Product>> updateOrderCartDetailsInProduct({
  required OrderCartCustomer? cart,
  required List<Product> products,
}) async {
  try {
    final cartProducts = cart?.products ?? [];
    if (cartProducts.isEmpty) {
      return products.map((p) => p.copyWith(orderCartQty: 0, discount: 0, sellPrice: 0, tax: p.tax)).toList();
    }

    return products.map((product) {
      final cartItem = cartProducts.where((e) => e.productId == product.id).firstOrNull;
      return product.copyWith(
        orderCartQty: cartItem?.qty ?? 0,
        sellPrice: cartItem?.sellPrice ?? 0,
        discount: cartItem?.discount ?? 0,
        tax: cartItem?.taxPercentage ?? TaxChargeModel.empty(),
      );
    }).toList();
  } catch (e) {
    throw ApiException(errorMessageKey: e.toString());
  }
}
