import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/product/models/product.dart';
import 'package:voltaca/features/quotation/models/cart/quotation.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_pdf_type.dart';
import 'package:voltaca/features/quotation/models/enums/quotation_status.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

class QuotationRepository {
  Future<Map<String, dynamic>> getQuotations({
    required int limit,
    required String companyId,
    int? offset = 0,
    String search = '',
    List<String> quotationStatuses = const [],
    String? startDate,
    String? endDate,
  }) async {
    try {
      final body = <String, dynamic>{
        'limit': limit,
        'offset': offset,
        if (search.isNotEmpty) 'search': search,
        if (quotationStatuses.isNotEmpty) 'quotation_status': quotationStatuses,
        if (startDate != null && startDate.isNotEmpty) 'start_date': startDate,
        if (endDate != null && endDate.isNotEmpty) 'end_date': endDate,
        'company_id': companyId,
      };

      final response = await Api.instance.post(
        url: Apis.getQuotation,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] == true) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {
        'quotations': (response['data'] as List).map((e) => Quotation.fromJson(e as Map<String, dynamic>)).toList(),
        'total': response['total'] as int,
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> createQuotation({
    required String quotationName,
    required int customerId,
    required List<Map<String, dynamic>> items,
    required String companyId,
    List<Map<String, dynamic>> extraCharges = const [],
    List<Map<String, dynamic>> taxes = const [],
  }) async {
    try {
      final body = <String, dynamic>{
        'name': quotationName,
        'customer_id': customerId,
        'company_id': companyId,
        'items': items,
        if (extraCharges.isNotEmpty) 'extra_charges': extraCharges,
        if (taxes.isNotEmpty) 'taxes': taxes,
      };
      final response = await Api.instance.post(
        url: Apis.addQuotation,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {'quotation': Quotation.fromJson(response['data'] as Map<String, dynamic>), 'message': response['message'] as String};
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> deleteQuotationItem({
    required int quotationId,
    required int productId,
  }) async {
    try {
      final body = <String, dynamic>{'quotation_id': quotationId, 'product_id': productId};
      final response = await Api.instance.post(
        url: Apis.deleteQuotationItem,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {'message': response['message'] as String, 'quotation': Quotation.fromJson(response['data'] as Map<String, dynamic>)};
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<List<Product>> getProductsByIds({
    required List<int> productIds,
    required int quotaionId,
  }) async {
    try {
      final body = <String, dynamic>{
        'product_ids': productIds,
        if (quotaionId > 0) 'quotation_id': quotaionId,
      };
      final response = await Api.instance.post(
        url: Apis.getQuotationProducts,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return (response['data'] as List).map((e) {
        final product = Product.fromJson(e as Map<String, dynamic>);
        return product.copyWith(
          isSyncWithServer: true,
          quotationCartQty: product.quantity,
          sellPrice: product.sellPrice,
          discount: product.discount,
          tax: product.tax,
        );
      }).toList();
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> updateQuotation({
    required int quotationId,
    required int productId,
    required num qty,
    required num discount,
    required num sellingPrice,
    required TaxChargeModel taxPercentage,
  }) async {
    final body = <String, dynamic>{
      'quotation_id': quotationId,
      'product_id': productId,
      'quantity': qty,
      'discount_percentage': discount,
      'selling_price': sellingPrice,
      if (taxPercentage.id > 0)
        'tax_percentage': <String, dynamic>{
          'tax_id': taxPercentage.id,
          'rate': taxPercentage.rate,
        },
    };
    try {
      final response = await Api.instance.post(
        url: Apis.updateQuotation,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {'message': response['message'] as String, 'quotation': Quotation.fromJson(response['data'] as Map<String, dynamic>)};
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> updateAddProductQuotation({
    required int quotationId,
    required int customerId,
    required List<Map<String, dynamic>> items,
    List<Map<String, dynamic>>? extraCharges,
    List<Map<String, dynamic>>? taxes,
  }) async {
    try {
      final body = <String, dynamic>{
        'quotation_id': quotationId,
        'customer_id': customerId,
        if (items.isNotEmpty) 'items': items,
        if (extraCharges != null && extraCharges.isNotEmpty) 'extra_charges': extraCharges,
        if (taxes != null && taxes.isNotEmpty) 'taxes': taxes,
      };
      final response = await Api.instance.post(
        url: Apis.updateAddProductQuotation,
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
        'quotation': Quotation.fromJson(response['data'] as Map<String, dynamic>),
        'message': response['message']?.toString() ?? '',
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> updateQuotationStatus({required int quotationId, required QuotationStatus status}) async {
    final body = <String, dynamic>{'id': quotationId, 'quotation_status': status.key};
    try {
      final response = await Api.instance.post(
        url: Apis.changeQuotationStatus,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {
        'message': response['message'] as String,
        'quotation': Quotation.fromJson(response['data'] as Map<String, dynamic>),
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<String> downloadQuotationPdf({
    required int quotationId,
    required QuotationPdfType type,
    required CancelToken cancelToken,
    required void Function(double percentage) onProgress,
  }) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final savePath = '${tempDir.path}/quotation_${quotationId}_${type.key}.pdf';

      final withDiscount = type == QuotationPdfType.withDiscount ? 1 : 0;

      final payload = {
        'quotation_id': quotationId,
        'with_discount': withDiscount,
      };

      await Api.instance.download(
        url: Apis.downloadQuotationPdf,
        method: 'POST',
        parameter: FormData.fromMap(payload),
        cancelToken: cancelToken,
        savePath: savePath,
        useAuthToken: true,
        updateDownloadedPercentage: onProgress,
      );

      return savePath;
    } on ApiException catch (_) {
      rethrow;
    } catch (e, st) {
      log(e.toString(), stackTrace: st);
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<String> deleteQuotation({required int quotationId}) async {
    try {
      final params = <String, dynamic>{'id': quotationId};
      final response = await Api.instance.post(
        url: Apis.deleteQuotation,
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
}
