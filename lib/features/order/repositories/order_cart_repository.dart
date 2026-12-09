import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/features/order/models/Cart/order_cart.dart';
import 'package:voltaca/utils/extensions/hive_locals.dart';

class OrderCartRepository {
  Future<OrderCartCustomer> getOrderCartByCustomer({required int customerId}) async {
    try {
      final currentCart = HiveUtils.instance.getOrderCart(customerId: customerId);
      if (currentCart != null) return currentCart;
      return OrderCartCustomer(customerId: customerId);
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<OrderCartProduct> addOrderCartItem(
    OrderCartProduct item, {
    required int customerId,
  }) async {
    try {
      final currentCart = HiveUtils.instance.getOrderCart(customerId: customerId);
      final products = List<OrderCartProduct>.from(currentCart?.products ?? []);
      final index = products.indexWhere((i) => i.productId == item.productId);

      if (item.qty <= 0) {
        if (index >= 0) products.removeAt(index);
      } else if (index >= 0) {
        products[index] = item;
      } else {
        products.add(item);
      }

      await HiveUtils.instance.setOrderCart(
        customerId: customerId,
        products: products,
      );
      return item;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> clearOrderCartByCustomer({required int customerId}) async {
    try {
      await HiveUtils.instance.clearOrderCart(customerId: customerId);
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> removeOrderCartItem({
    required int customerId,
    required int productId,
  }) async {
    try {
      await HiveUtils.instance.removeProductFromOrderCart(
        customerId: customerId,
        productId: productId,
      );
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
