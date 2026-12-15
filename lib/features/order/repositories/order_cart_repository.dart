import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/features/order/models/Cart/order_cart.dart';

class OrderCartRepository {
  Future<OrderCartCustomer> getOrderCartByCustomer({required int customerId}) async {
    try {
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
      return item;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> clearOrderCartByCustomer({required int customerId}) async {
    try {
      // In-memory only: no Hive persistence.
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> removeOrderCartItem({
    required int customerId,
    required int productId,
  }) async {
    try {
      // In-memory only: no Hive persistence.
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
