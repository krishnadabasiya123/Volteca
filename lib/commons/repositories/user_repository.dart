import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/auth/models/user.dart';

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
}
