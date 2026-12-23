import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/order/models/enums/order_status.dart';
import 'package:voltaca/features/order/models/order.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

class OrderRepository {
  Future<Map<String, dynamic>> getOrders({
    required int limit,
    required String companyId,
    int? offset = 0,
    String search = '',
    List<String> orderStatuses = const [],
  }) async {
    try {
      final body = <String, dynamic>{
        'limit': apiCallLimit,
        'offset': offset,
        if (search.isNotEmpty) 'search': search,
        if (orderStatuses.isNotEmpty) 'order_status': orderStatuses,
        'company_id': companyId,
      };

      final response = await Api.instance.post(
        url: Apis.getOrders,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] == true) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {
        'order': (response['data'] as List).map((e) => OrderModel.fromJson(e as Map<String, dynamic>)).toList(),
        'total': response['total'] as int,
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  // Future<List<Product>> getOrderProductsByIds({
  //   required int orderId,
  //   required List<int> productIds,
  // }) async {
  //   try {
  //     final body = <String, dynamic>{
  //       'product_ids': productIds,
  //       if (orderId > 0) 'order_id': orderId,
  //     };
  //     final response = await Api.instance.post(
  //       url: Apis.getOrderProductsById,
  //       useAuthToken: true,
  //       parameter: body,
  //     );
  //     if (response['error'] as bool) {
  //       throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
  //     }
  //     final data = response['data'] as Map<String, dynamic>;
  //     final items = data['items'] as List;

  //     return items.map((e) {
  //       final item = e as Map<String, dynamic>;
  //       final productJson = (item['product'] as Map<String, dynamic>?) ?? item;
  //       final product = Product.fromJson(productJson);

  //       return product.copyWith(
  //         isSyncWithServer: true,
  //         orderCartQty: (item['qty'] as num?)?.toInt() ?? product.quantity,
  //         sellPrice: (item['selling_price'] as num?)?.toDouble() ?? product.sellPrice,
  //         discount: (item['discount_percentage'] as num?)?.toDouble() ?? product.discount,
  //       );
  //     }).toList();
  //   } on ApiException catch (_) {
  //     rethrow;
  //   } catch (e, st) {
  //     debugPrint(st.toString());
  //     throw ApiException(errorMessageKey: e.toString());
  //   }
  // }

  Future<List<Product>> getOrderProductsByIds({
    required List<int> productIds,
    required int orderId,
  }) async {
    try {
      final body = <String, dynamic>{
        'product_ids': productIds,
        if (orderId > 0) 'order_id': orderId,
      };
      final response = await Api.instance.post(
        url: Apis.getOrderProductsById,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }

      final list = response['data'] as List;
      return list.map((e) {
        final item = e as Map<String, dynamic>;
        final productJson = (item['product'] as Map<String, dynamic>?) ?? item;
        final product = Product.fromJson(productJson);

        return product.copyWith(
          isSyncWithServer: true,
          orderCartQty: (item['qty'] as num?)?.toInt() ?? product.quantity,
          sellPrice: (item['selling_price'] as num?)?.toDouble() ?? product.sellPrice,
          discount: (item['discount_percentage'] as num?)?.toDouble() ?? product.discount,
          tax: TaxChargeModel.fromJson(item['tax'] as Map<String, dynamic>? ?? {}),
        );
      }).toList();
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> createOrder({
    required int customerId,
    required String deliveryNote,
    required List<Map<String, dynamic>> items,
    List<Map<String, dynamic>> extraCharges = const [],
    List<Map<String, dynamic>> taxes = const [],
    int refernceId = -1,
    int adressId = -1,
    int tax = -1,
    String status = '',
    int quotationId = 0,
  }) async {
    try {
      final params = <String, dynamic>{
        'customer_id': customerId,
        'delivery_note': deliveryNote,
        'items': items,
        if (extraCharges.isNotEmpty) 'extra_charges': extraCharges,
        if (taxes.isNotEmpty) 'taxes': taxes,
        if (refernceId != -1) 'reference_id': refernceId,
        if (adressId != -1) 'address_id': adressId,
        if (tax != -1) 'tax': tax,
        if (status.isNotEmpty) 'status': status,
        if (quotationId > 0) 'quotation_id': quotationId,
      };

      final response = await Api.instance.post(
        url: Apis.createOrder,
        useAuthToken: true,
        parameter: params,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {
        'message': response['message'] as String,
        'order': OrderModel.fromJson(response['data'] as Map<String, dynamic>),
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      debugPrint(st.toString());
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> updateOrderStatus({required int orderId, required OrderStatus status}) async {
    final body = <String, dynamic>{'id': orderId, 'order_status': status.key};
    try {
      final response = await Api.instance.post(
        url: Apis.changeOrderStatus,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {
        'message': response['message'] as String,
        'order': OrderModel.fromJson(response['data'] as Map<String, dynamic>),
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<String> deleteOrder({required int orderId}) async {
    try {
      final params = <String, dynamic>{'id': orderId};
      final response = await Api.instance.post(
        url: Apis.deleteOrder,
        useAuthToken: true,
        parameter: params,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return response['message'] as String;
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> updateOrderItem({
    required int orderId,
    required int productId,
    required num qty,
    required num discount,
    required num sellingPrice,
    required TaxChargeModel taxes,
  }) async {
    final body = <String, dynamic>{
      'id': orderId,
      'product_id': productId,
      'qty': qty,
      'discount_percentage': discount,
      'selling_price': sellingPrice,
      if (taxes.id > 0)
        'tax_percentage': <String, dynamic>{
          'tax_id': taxes.id,
          'rate': taxes.rate,
        },
    };
    try {
      final response = await Api.instance.post(
        url: Apis.updateOrderItem,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {'message': response['message'] as String, 'order': OrderModel.fromJson(response['data'] as Map<String, dynamic>)};
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> addOrderItem({
    required int orderId,
    required String deliveryNote,
    required List<Map<String, dynamic>> items,
    required List<Map<String, dynamic>> extraCharges,
    List<Map<String, dynamic>>? taxes,
  }) async {
    try {
      final body = <String, dynamic>{
        'order_id': orderId,
        'delivery_note': deliveryNote,
        if (items.isNotEmpty) 'items': items,
        'extra_charges': extraCharges,
        'taxes': ?taxes,
      };
      final response = await Api.instance.post(
        url: Apis.addOrderItem,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      // final products = (response['data'] as List).map((e) {
      //   final product = Product.fromJson(e as Map<String, dynamic>);
      //   return product.copyWith(
      //     isSyncWithServer: true,
      //     quotationCartQty: product.quantity,
      //     discount: product.discount,
      //     sellPrice: product.sellPrice,
      //   );
      // }).toList();

      return {
        'order': OrderModel.fromJson(response['data'] as Map<String, dynamic>),
        'message': response['message']?.toString() ?? '',
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> deleteOrderItem({
    required int orderId,
    required int productId,
  }) async {
    try {
      final body = <String, dynamic>{'order_id': orderId, 'product_id': productId};
      final response = await Api.instance.post(
        url: Apis.deleteOrderItem,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {'message': response['message'] as String, 'order': OrderModel.fromJson(response['data'] as Map<String, dynamic>)};
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> updateOrderDeliverQty({required int orderId, required List<Map<String, dynamic>> items}) async {
    try {
      final body = <String, dynamic>{'order_id': orderId, 'items': items};
      final response = await Api.instance.post(
        url: Apis.updateDeliveredQty,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {'message': response['message'] as String, 'order': OrderModel.fromJson(response['data'] as Map<String, dynamic>)};
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
