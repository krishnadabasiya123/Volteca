import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/product/models/brand.dart';

class BrandRepository {
  Future<List<Brand>> getBrands() async {
    try {
      final response = await Api.instance.post(url: Apis.getBrands, useAuthToken: true, parameter: {});
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
      return (response['data'] as List).map((e) => Brand.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
