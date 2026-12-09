import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/customer/models/customer_model.dart';
import 'package:voltaca/features/customer/models/enums/city_model.dart';
import 'package:voltaca/features/customer/models/enums/country_model.dart';
import 'package:voltaca/features/customer/models/enums/state_model.dart';

class CustomerRepository {
  static const List<Map<String, dynamic>> _dummyCountries = [
    {'id': 1, 'name': 'India'},
    {'id': 2, 'name': 'United States'},
    {'id': 3, 'name': 'Australia'},
  ];

  // ───────────── State (country_id -> country) ─────────────
  // Country 1 -> 2 states, Country 2 -> 3 states, Country 3 -> 5 states
  static const List<Map<String, dynamic>> _dummyStates = [
    // India (1)
    {'id': 1, 'country_id': 1, 'name': 'Gujarat'},
    {'id': 2, 'country_id': 1, 'name': 'Maharashtra'},
    // United States (2)
    {'id': 3, 'country_id': 2, 'name': 'California'},
    {'id': 4, 'country_id': 2, 'name': 'Texas'},
    {'id': 5, 'country_id': 2, 'name': 'New York'},
    // Australia (3)
    {'id': 6, 'country_id': 3, 'name': 'New South Wales'},
    {'id': 7, 'country_id': 3, 'name': 'Victoria'},
    {'id': 8, 'country_id': 3, 'name': 'Queensland'},
    {'id': 9, 'country_id': 3, 'name': 'Western Australia'},
    {'id': 10, 'country_id': 3, 'name': 'South Australia'},
  ];

  // ───────────── City (state_id -> state) ─────────────
  static const List<Map<String, dynamic>> _dummyCities = [
    // Gujarat (1)
    {'id': 1, 'state_id': 1, 'name': 'Ahmedabad'},
    {'id': 2, 'state_id': 1, 'name': 'Surat'},
    {'id': 3, 'state_id': 1, 'name': 'Vadodara'},
    // Maharashtra (2)
    {'id': 4, 'state_id': 2, 'name': 'Mumbai'},
    {'id': 5, 'state_id': 2, 'name': 'Pune'},
    // California (3)
    {'id': 6, 'state_id': 3, 'name': 'Los Angeles'},
    {'id': 7, 'state_id': 3, 'name': 'San Francisco'},
    // Texas (4)
    {'id': 8, 'state_id': 4, 'name': 'Houston'},
    {'id': 9, 'state_id': 4, 'name': 'Austin'},
    {'id': 10, 'state_id': 4, 'name': 'Dallas'},
    // New York (5)
    {'id': 11, 'state_id': 5, 'name': 'New York City'},
    {'id': 12, 'state_id': 5, 'name': 'Buffalo'},
    // New South Wales (6)
    {'id': 13, 'state_id': 6, 'name': 'Sydney'},
    {'id': 14, 'state_id': 6, 'name': 'Newcastle'},
    // Victoria (7)
    {'id': 15, 'state_id': 7, 'name': 'Melbourne'},
    {'id': 16, 'state_id': 7, 'name': 'Geelong'},
    // Queensland (8)
    {'id': 17, 'state_id': 8, 'name': 'Brisbane'},
    {'id': 18, 'state_id': 8, 'name': 'Gold Coast'},
    // Western Australia (9)
    {'id': 19, 'state_id': 9, 'name': 'Perth'},
    {'id': 20, 'state_id': 9, 'name': 'Fremantle'},
    // South Australia (10)
    {'id': 21, 'state_id': 10, 'name': 'Adelaide'},
    {'id': 22, 'state_id': 10, 'name': 'Mount Gambier'},
  ];

  /// Mimics the real API response shape.
  Future<Map<String, dynamic>> _fakeResponse(List<Map<String, dynamic>> data) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return {'error': false, 'message': 'Success', 'data': data};
  }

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
      // final response = await Api.instance.get(
      //   url: Apis.getCountry,
      //   useAuthToken: true,
      // );
      final response = await _fakeResponse(_dummyCountries);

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
      final response = await _fakeResponse(
        _dummyStates.where((s) => s['country_id'] == countryId).toList(),
      );
      // final response = await Api.instance.get(
      //   url: Apis.getState,
      //   useAuthToken: true,
      //   queryParameters: queryParams,
      // );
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
      // final response = await Api.instance.get(
      //   url: Apis.getCities,
      //   useAuthToken: true,
      //   queryParameters: queryParams,
      // );
      final response = await _fakeResponse(
        _dummyCities.where((c) => c['state_id'] == stateId).toList(),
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
