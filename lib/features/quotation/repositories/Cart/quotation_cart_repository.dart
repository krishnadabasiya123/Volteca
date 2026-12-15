import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/features/quotation/models/cart/quotation_cart.dart';

class QuotationCartRepository {
  Future<QuotationCartCustomer> getQuotationCartByCustomer({required int customerId}) async {
    try {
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
      return item;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> clearQuotationCartByCustomer({required int customerId}) async {
    try {
      // In-memory only: no Hive persistence.
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> removeQuotationCartItem({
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
