import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/customer/models/enums/city_model.dart';
import 'package:voltaca/features/customer/models/enums/country_model.dart';
import 'package:voltaca/features/customer/models/enums/state_model.dart';

class CustomerRepository {
  Future<Map<String, dynamic>> getCustomers({required int limit, required String companyId, int? offset = 0, String search = ''}) async {
    try {
      final body = <String, dynamic>{'limit': apiCallLimit, 'offset': offset, if (search.isNotEmpty) 'search': search, 'company_id': companyId};

      final response = await Api.instance.post(
        url: Apis.getCustomers,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] == true) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {
        'customers': (response['data'] as List).map((e) => CustomerModel.fromJson(e as Map<String, dynamic>)).toList(),
        'total': response['total'] as int,
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<List<CountryModel>> getCountry() async {
    try {
      final response = await Api.instance.post(url: Apis.getCountry, useAuthToken: true, parameter: {});

      if (response['error'] == true) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }

      return (response['data'] as List).map((e) => CountryModel.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<List<StateModel>> fetchState({required int countryId}) async {
    try {
      final queryParams = <String, dynamic>{
        'country_id': countryId.toString(),
      };

      final response = await Api.instance.post(
        url: Apis.getState,
        useAuthToken: true,
        parameter: queryParams,
      );
      if (response['error'] == true) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return (response['data'] as List).map((e) => StateModel.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<List<CityModel>> fetchCities({required int stateId}) async {
    try {
      final queryParams = <String, dynamic>{
        'state_id': stateId.toString(),
      };
      final response = await Api.instance.post(
        url: Apis.getCities,
        useAuthToken: true,
        parameter: queryParams,
      );

      if (response['error'] == true) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return (response['data'] as List).map((e) => CityModel.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> addCustomer({
    required String customerName,
    required String countryCode,
    required String phoneNumner,
    required String email,
    required String address,
    required int countryId,
    required int stateId,
    required int cityId,
    required String pincode,
  }) async {
    try {
      final body = <String, dynamic>{
        'name': customerName,
        if (countryCode.isNotEmpty) 'country_code': countryCode,
        'phone': phoneNumner,
        if (email.isNotEmpty) 'email': email,
        if (address.isNotEmpty) 'address': address,
        if (countryId != -1) 'country_id': countryId,
        if (stateId != -1) 'state_id': stateId,
        if (cityId != -1) 'city_id': cityId,
        if (pincode.isNotEmpty) 'pincode': pincode,
      };
      final response = await Api.instance.post(
        url: Apis.addCustomer,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] == true) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {
        'message': response['message'] as String,
        'customer': CustomerModel.fromJson(response['data'] as Map<String, dynamic>),
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> updateCustomer({
    required int customerId,
    required String customerName,
    required String countryCode,
    required String phoneNumner,
    required String email,
    required String address,
    required int countryId,
    required int stateId,
    required int cityId,
    required String pincode,
  }) async {
    try {
      final body = <String, dynamic>{
        'id': customerId,
        'name': customerName,
        if (countryCode.isNotEmpty) 'country_code': countryCode,
        'phone': phoneNumner,
        if (email.isNotEmpty) 'email': email,
        if (address.isNotEmpty) 'address': address,
        if (countryId != -1) 'country_id': countryId,
        if (stateId != -1) 'state_id': stateId,
        if (cityId != -1) 'city_id': cityId,
        if (pincode.isNotEmpty) 'pincode': pincode,
      };
      final response = await Api.instance.post(
        url: Apis.updateCustomer,
        useAuthToken: true,
        parameter: body,
      );
      if (response['error'] == true) {
        throw ApiException(errorMessageKey: response['message']?.toString() ?? 'Error');
      }
      return {
        'message': response['message'] as String,
        'customer': CustomerModel.fromJson(response['data'] as Map<String, dynamic>),
      };
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
