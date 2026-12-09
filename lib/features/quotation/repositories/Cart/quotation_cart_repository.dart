import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/features/quotation/models/cart/quotation_cart.dart';
import 'package:voltaca/utils/extensions/hive_locals.dart';

class QuotationCartRepository {
  Future<QuotationCartCustomer> getQuotationCartByCustomer({required int customerId}) async {
    try {
      final currentCart = HiveUtils.instance.getQuotationCart(customerId: customerId);
      if (currentCart != null) return currentCart;
      return QuotationCartCustomer(customerId: customerId);
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<QuotationCartProduct> addQuotationCartItem(
    QuotationCartProduct item, {
    required int customerId,
  }) async {
    try {
      final currentCart = HiveUtils.instance.getQuotationCart(customerId: customerId);
      final products = List<QuotationCartProduct>.from(currentCart?.products ?? []);
      final index = products.indexWhere((i) => i.productId == item.productId);

      if (item.qty <= 0) {
        if (index >= 0) products.removeAt(index);
      } else if (index >= 0) {
        products[index] = item;
      } else {
        products.add(item);
      }

      await HiveUtils.instance.setQuotationCart(
        customerId: customerId,
        products: products,
      );
      return item;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> clearQuotationCartByCustomer({required int customerId}) async {
    try {
      await HiveUtils.instance.clearQuotationCart(customerId: customerId);
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> removeQuotationCartItem({
    required int customerId,
    required int productId,
  }) async {
    try {
      await HiveUtils.instance.removeProductFromQuotationCart(
        customerId: customerId,
        productId: productId,
      );
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
