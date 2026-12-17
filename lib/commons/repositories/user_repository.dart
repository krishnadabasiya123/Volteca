import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/auth/models/user.dart';
import 'package:voltaca/features/sales/models/tax_charge_model.dart';

class UserRepository {
  Future<UserDetails> getUserProfile() async {
    try {
      final response = await Api.instance.post(url: Apis.getProfile, useAuthToken: true, parameter: {});
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
      return UserDetails.fromJson(response['data'] as Map<String, dynamic>);
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<Map<String, dynamic>> updateUserProfile({
    required String name,
    required String email,
    required String countryCode,
    required String mobileNumber,
    required String designation,
    required String address,
    required int countryId,
    required int stateId,
    required int cityId,
    required String pincode,
  }) async {
    try {
      final body = <String, dynamic>{
        'name': name,
        'email': email,
        'country_code': countryCode,
        'mobile_number': mobileNumber,
        'designation': designation,
        'address': address,
        'country_id': countryId,
        'state_id': stateId,
        'city_id': cityId,
        'pincode': pincode,
      };

      final response = await Api.instance.post(
        url: Apis.updateProfile,
        useAuthToken: true,
        parameter: body,
      );

      if (response['error'] == true) {
        throw ApiException(
          errorMessageKey: response['message']?.toString() ?? 'Error',
        );
      }

      final data = response['data'];
      final user = data is Map<String, dynamic>
          ? UserDetails.fromJson(data)
          : UserDetails(
              id: 0,
              uuid: '',
              name: name,
              username: name,
              email: email,
              type: 0,
              countryCode: countryCode,
              mobileNumber: mobileNumber,
              designation: designation,
              address: address,
              countryId: countryId,
              stateId: stateId,
              cityId: cityId,
              pincode: pincode,
            );

      return {
        'user': user,
        'message': response['message']?.toString() ?? '',
      };
    } on ApiException {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<String> changePassword({required String currentPassword, required String confirmPassword, required String newPassword}) async {
    try {
      final body = {
        'current_password': currentPassword,
        'password_confirmation': confirmPassword,
        'password': newPassword,
      };
      final response = await Api.instance.post(url: Apis.changePassword, parameter: body, useAuthToken: true);
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
      return response['message'] as String;
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<List<TaxChargeModel>> getTaxes() async {
    try {
      final response = await Api.instance.get(url: Apis.getTaxes, useAuthToken: true);
      if (response['error'] as bool) {
        throw ApiException(errorMessageKey: response['message'] as String);
      }
      final data = response['data'] as List;
      return data.map((e) => TaxChargeModel.fromJson(e as Map<String, dynamic>)).toList();
    } on ApiException catch (_) {
      rethrow;
    } catch (e) {
      throw ApiException(errorMessageKey: e.toString());
    }
  }
}
