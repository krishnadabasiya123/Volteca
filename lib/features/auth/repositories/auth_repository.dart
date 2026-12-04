import 'dart:developer';
import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:voltaca/core/api/api_config.dart';
import 'package:voltaca/core/app/all_import_files.dart';
import 'package:voltaca/features/auth/models/user.dart';

class AuthRepository {
  Future<String> _getFcmToken() async {
    try {
      if (Platform.isIOS) {
        final apnsToken = await FirebaseMessaging.instance.getAPNSToken();
        log('APNs token: $apnsToken', name: 'AuthRepository');
        if (apnsToken == null) {
          log('APNs token is not ready yet. Skipping FCM token fetch on iOS.', name: 'AuthRepository');
          return '';
        }
      }

      final token = await FirebaseMessaging.instance.getToken() ?? '';
      log('FCM token: $token', name: 'AuthRepository');
      return token;
    } on Exception catch (e) {
      log('Error getting FCM token: $e', name: 'AuthRepository');
      return '';
    }
  }

  Future<({String token, UserDetails userDetails, String message})> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await Api.instance.post(
        url: Apis.login,
        parameter: {
          'username': username,
          'password': password,
          // 'device_token': await _getFcmToken(),
          // 'device_type': Platform.isAndroid ? 'android' : 'ios',
        },
        useAuthToken: false,
      );

      if (response['error'] as bool? ?? false) {
        throw ApiException(
          errorMessageKey: response['message']?.toString() ?? 'Login failed',
        );
      }

      return (
        token: response['access_token'] as String,
        userDetails: UserDetails.fromJson(
          response['user'] as Map<String, dynamic>,
        ),
        message: response['message'] as String,
      );
    } on Exception catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Map<String, dynamic> getLocalAuthDetails() {
    return {
      'isLogin': HiveUtils.instance.isUserAuthenticated(),
      'jwtToken': HiveUtils.instance.getJWT() ?? '',
    };
  }

  Future<void> logout() async {
    try {
      await Api.instance.post(
        url: Apis.logout,
        parameter: {},
        useAuthToken: true,
      );
    } on Exception catch (e) {
      // Even if the API call fails, the caller still clears local state.
      log('AuthRepository.logout: API error — $e');
      throw ApiException(errorMessageKey: e.toString());
    }
  }

  Future<void> setLocalAuthDetails({
    required String jwtToken,
    required bool? authStatus,
  }) async {
    await HiveUtils.instance.setAuthStatus(
      isAuthenticated: authStatus ?? false,
    );
    await HiveUtils.instance.setJWT(jwtToken);
    final userDetails = HiveUtils.instance.getUserDetails();
    await HiveUtils.instance.setUserDetails(userDetails);
  }

  Future<void> signOut() async {
    await HiveUtils.instance.clearAuth();
  }
}
