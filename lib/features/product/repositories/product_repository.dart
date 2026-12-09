import 'dart:developer';

import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/product/repositories/update_quotation_cart_repository.dart';

class ProductRepository {
  Future<Map<String, dynamic>> getProducts({required int limit, int? customerId, int? offset = 0, List<int> categoryId = const [], List<int> brandId = const [], String search = ''}) async {
    try {
      final body = <String, dynamic>{
        'limit': apiCallLimit,
        'offset': offset,
        if (search.isNotEmpty) 'search': search,
        if (categoryId.isNotEmpty) 'category_ids': categoryId.join(','),
        if (brandId.isNotEmpty) 'brand_ids': brandId.join(','),
      };

      final response = await Api.instance.post(
        url: Apis.getProducts,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }

      final currentCart = customerId != null ? HiveUtils.instance.getQuotationCart(customerId: customerId) : null;
      log('currentCart ${currentCart?.toJson()}');
      final products = (response['data'] as List).map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();

      final updatedProducts = await updateQuotationCartDetailsInProduct(
        cart: currentCart,
        products: products,
      );

      return {
        'products': updatedProducts,
        'total': response['total'] as int,
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
