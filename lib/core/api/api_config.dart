import 'dart:convert';
import 'dart:developer' as dev;
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart' as getx;
import 'package:voltaca/core/app/all_import_files.dart';

enum CustomErrorType {
  noInternet(AppImage.noInternet, 'noInternetTitleLbl', 'noInternetMsgLbl'),
  noDataFound(AppImage.noDataFound, 'noDataFoundTitleLbl', 'noDataFoundMsgLbl'),
  generalError(
    AppImage.generalError,
    'somethingWentWrongLbl',
    'pleaseTryAgainLater',
  ),
  noImageError(null, 'errorTitle', 'errorMsg');

  final String? imagePath;
  final String titleKey;
  final String subtitleKey;

  const CustomErrorType(this.imagePath, this.titleKey, this.subtitleKey);
}

class CurlLoggerInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    try {
      final curl = _toCurl(options);
      dev.log(
        '\n┌─── cURL Request ──────────────────\n$curl\n└───────────────────────────────────',
      );
    } on Exception catch (e) {
      dev.log('Error generating cURL: $e');
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    dev.log(
      '\n┌─── Response (${response.statusCode}) ─────────────\nURL: ${response.requestOptions.uri}\nData: ${response.data}\n└───────────────────────────────────',
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    dev.log(
      '\n┌─── API Error (${err.response?.statusCode ?? "No Code"}) ──────────\nURL: ${err.requestOptions.uri}\nMessage: ${err.message}\nResponse: ${err.response?.data}\n└───────────────────────────────────',
    );
    super.onError(err, handler);
  }

  String _toCurl(RequestOptions options) {
    final components = <String>['curl -i', '-X ${options.method}']
    // Method
    ;

    // Headers
    options.headers.forEach((k, v) {
      if (k != 'content-length') {
        components.add('-H "$k: $v"');
      }
    });

    // Request Data
    final dynamic data = options.data;
    if (data != null) {
      if (data is FormData) {
        for (final field in data.fields) {
          components.add('--form "${field.key}=${field.value}"');
        }
        for (final file in data.files) {
          components.add(
            '--form "${file.key}=@${file.value.filename ?? "file"}"',
          );
        }
      } else if (data is Map) {
        try {
          final hasContentType = options.headers.keys.any(
            (k) => k.toLowerCase() == 'content-type',
          );
          if (!hasContentType) {
            components.add('-H "Content-Type: application/json"');
          }
          components.add("-d '${jsonEncode(data)}'");
        } on Exception catch (_) {
          components.add("-d '$data'");
        }
      } else {
        components.add("-d '$data'");
      }
    }

    // URL
    // Decode the URL so that %20, %2C, %5B, etc. are printed as readable characters
    components.add('"${Uri.decodeFull(options.uri.toString())}"');

    return components.join(' \\\n  ');
  }
}

class ApiException extends Equatable implements Exception {
  const ApiException({required this.errorMessageKey, this.type = CustomErrorType.generalError, this.errorCode = -1, this.data});
  final String errorMessageKey;
  final int? errorCode;
  final CustomErrorType type;
  final dynamic data;

  @override
  String toString() => errorMessageKey;

  @override
  List<Object?> get props => [errorMessageKey, errorCode, type];

  ApiException copyWith({String? errorMessageKey, int? errorCode, CustomErrorType? type, bool? status, dynamic data}) {
    return ApiException(
      errorMessageKey: errorMessageKey ?? this.errorMessageKey,
      errorCode: errorCode ?? this.errorCode,
      type: type ?? this.type,
      data: data ?? this.data,
    );
  }
}

class Api {
  Api._();
  static final Api instance = Api._();

  bool _isSessionTimeoutDialogShowing = false;

  void _handleSessionTimeout([String? url, String? message]) {
    if (url != null && url.contains(Apis.login)) return;
    if (_isSessionTimeoutDialogShowing) return;
    _isSessionTimeoutDialogShowing = true;

    Future.delayed(Duration.zero, () async {
      getx.Get.snackbar(
        'Session Timeout',
        (message != null && message.isNotEmpty) ? message : 'Your session has expired. Please log in again.',
        snackPosition: getx.SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      );

      getx.Get.offAllNamed<void>(Routes.loginScreen);

      Future.delayed(const Duration(seconds: 4), () {
        _isSessionTimeoutDialogShowing = false;
      });
    });
  }

  Dio _getDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        followRedirects: true,
        maxRedirects: 5,
        validateStatus: (status) => status != null && status < 400,
      ),
    );
    dio.interceptors.add(CurlLoggerInterceptor());
    return dio;
  }

  Map<String, dynamic> headers({bool useAuthToken = true}) {
    final locale = HiveUtils.instance.getCurrentLanguageCode();

    final map = <String, dynamic>{
      // 'Accept-Language': locale,
      // 'locale': locale,
      'app-language-code': locale,
    };

    if (useAuthToken) {
      final jwtToken = HiveUtils.instance.getJWT() ?? '';
      if (kDebugMode) {
        print('token is $jwtToken');
      }
      map['Authorization'] = 'Bearer $jwtToken';
    }

    return map;
  }

  Future<Map<String, dynamic>> post({
    required String url,
    required Map<String, dynamic> parameter,
    required bool useAuthToken,
    bool isJson = false,
  }) async {
    try {
      final dio = _getDio();

      // Using ListFormat.multiCompatible helps with the location[0][latitude] structure for FormData
      final data = isJson ? parameter : FormData.fromMap(parameter, ListFormat.multiCompatible);

      final response = await dio.post<Map<String, dynamic>>(
        url,
        data: data,
        options: Options(headers: headers(useAuthToken: useAuthToken)),
      );

      return Map.from(response.data!);
    } on DioException catch (e, st) {
      final message = (e.response?.data is Map) ? (e.response?.data['message']?.toString() ?? '') : (e.response?.data is String ? e.response?.data as String : '');

      // Log the actual error for debugging
      dev.log('Dio Post Error Type: $message $st');

      // 1. Handle 500 errors
      if (e.response?.statusCode == 500) {
        throw const ApiException(errorMessageKey: 'internalServerErrorLbl');
      }

      // 2. Handle Connection/Internet Errors
      if (e.type == DioExceptionType.connectionError || e.type == DioExceptionType.connectionTimeout || e.error is SocketException) {
        throw const ApiException(
          errorMessageKey: 'noInternetFoundLbl',
          type: CustomErrorType.noInternet,
        );
      }

      // 3. Handle Server Responses (400, 401, 422 etc.)
      if (e.response?.statusCode == 401) {
        _handleSessionTimeout(
          url,
          message,
        );
      }

      final serverResponse = e.response?.data;
      var errorMessage = 'somethingWentWrongLbl';

      // Extract the specific message from the API response if it exists
      if (serverResponse is Map && serverResponse.containsKey('message')) {
        errorMessage = serverResponse['message'].toString();
      }

      throw ApiException(errorMessageKey: errorMessage, errorCode: e.response?.statusCode ?? 0, data: serverResponse);
    } on ApiException {
      // Rethrow custom API exceptions
      rethrow;
    } on Exception catch (_) {
      // Catch any other random exceptions
      throw const ApiException(errorMessageKey: 'somethingWentWrongLbl');
    }
  }

  Future<Map<String, dynamic>> get({
    required String url,
    Map<String, dynamic>? queryParameters,
    bool useAuthToken = false,
  }) async {
    try {
      final dio = _getDio();
      final response = await dio.get<Map<String, dynamic>>(
        url,
        queryParameters: queryParameters,
        options: Options(headers: headers(useAuthToken: useAuthToken)),
      );

      return Map.from(response.data!);
    } on DioException catch (e, st) {
      // Log the actual error type for debugging
      dev.log('Dio Error Type: ${e.type} $st');

      // Handle 500 errors
      if (e.response?.statusCode == 500) {
        throw const ApiException(errorMessageKey: 'internalServerErrorLbl');
      }

      // 1. Handle Connection/Internet Errors
      if (e.type == DioExceptionType.connectionError || e.type == DioExceptionType.connectionTimeout || e.error is SocketException) {
        throw const ApiException(
          errorMessageKey: 'noInternetFoundLbl',
          type: CustomErrorType.noInternet,
        );
      }

      final message = (e.response?.data is Map) ? (e.response?.data['message']?.toString() ?? '') : (e.response?.data is String ? e.response?.data as String : '');
      // 2. Handle Server Responses (400, 401, 404 etc.)
      if (e.response?.statusCode == 401) {
        _handleSessionTimeout(url, message);
      }

      final serverResponse = e.response?.data;
      var errorMessage = 'somethingWentWrongLbl';

      if (serverResponse is Map && serverResponse.containsKey('message')) {
        errorMessage = serverResponse['message'].toString();
      }

      throw ApiException(errorMessageKey: errorMessage, errorCode: e.response?.statusCode ?? 0, data: serverResponse);
    } on Exception catch (_) {
      // Catch any other random exceptions
      throw const ApiException(errorMessageKey: 'somethingWentWrongLbl');
    }
  }

  Future<Map<String, dynamic>> patch({
    required String url,
    required Map<String, dynamic> parameter,
    required bool useAuthToken,
  }) async {
    try {
      final dio = _getDio();

      // Using ListFormat.multiCompatible as used in your post method for consistency
      final formData = FormData.fromMap(parameter, ListFormat.multiCompatible);

      final response = await dio.patch<Map<String, dynamic>>(
        url,
        data: formData,
        options: Options(headers: headers(useAuthToken: useAuthToken)),
      );

      return Map.from(response.data!);
    } on DioException catch (e, st) {
      dev.log('Dio Patch Error Type: ${e.type} $st');

      if (e.response?.statusCode == 500) {
        throw const ApiException(errorMessageKey: 'internalServerErrorLbl');
      }

      if (e.type == DioExceptionType.connectionError || e.type == DioExceptionType.connectionTimeout || e.error is SocketException) {
        throw const ApiException(
          errorMessageKey: 'noInternetFoundLbl',
          type: CustomErrorType.noInternet,
        );
      }

      final message = (e.response?.data is Map) ? (e.response?.data['message']?.toString() ?? '') : (e.response?.data is String ? e.response?.data as String : '');
      // 2. Handle Server Responses (400, 401, 404 etc.)
      if (e.response?.statusCode == 401) {
        _handleSessionTimeout(url, message);
      }

      final serverResponse = e.response?.data;
      var errorMessage = 'somethingWentWrongLbl';

      if (serverResponse is Map && serverResponse.containsKey('message')) {
        errorMessage = serverResponse['message'].toString();
      }

      throw ApiException(
        errorMessageKey: errorMessage,
        errorCode: e.response?.statusCode ?? 0,
      );
    } on ApiException {
      // Rethrow custom API exceptions
      rethrow;
    } on Exception catch (_) {
      // Catch any other random exceptions
      throw const ApiException(errorMessageKey: 'somethingWentWrongLbl');
    }
  }

  Future<Map<String, dynamic>> delete({
    required String url,
    Map<String, dynamic>? data,
    bool useAuthToken = false,
  }) async {
    try {
      final dio = _getDio();

      final response = await dio.delete<Map<String, dynamic>>(
        url,
        data: data != null ? FormData.fromMap(data) : null,
        options: Options(headers: headers(useAuthToken: useAuthToken)),
      );

      return Map.from(response.data ?? {});
    } on DioException catch (e) {
      if (e.response?.statusCode == 500) {
        throw const ApiException(errorMessageKey: 'internalServerErrorLbl');
      }
      final message = (e.response?.data is Map) ? (e.response?.data['message']?.toString() ?? '') : (e.response?.data is String ? e.response?.data as String : '');
      // 2. Handle Server Responses (400, 401, 404 etc.)
      if (e.response?.statusCode == 401) {
        _handleSessionTimeout(url, message);
      }
      throw ApiException(
        errorMessageKey: e.error is SocketException ? 'noInternetFoundLbl' : 'somethingWentWrongLbl',
        type: e.error is SocketException ? CustomErrorType.noInternet : CustomErrorType.generalError,
      );
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.errorMessageKey);
    } on Exception catch (_) {
      throw const ApiException(errorMessageKey: 'somethingWentWrongLbl');
    }
  }

  Future<void> download({
    required String url,
    required CancelToken cancelToken,
    required String savePath,
    required void Function(double) updateDownloadedPercentage,
    bool useAuthToken = false,
    String method = 'GET',
    Object? parameter,
  }) async {
    try {
      final dio = _getDio();

      final requestHeaders = headers(useAuthToken: useAuthToken);
      requestHeaders['Accept'] = 'application/pdf';
      if (parameter == null) {
        requestHeaders['Content-Type'] = 'application/pdf';
      }

      final dynamic requestData = parameter == null
          ? null
          : (parameter is FormData
                ? parameter
                : FormData.fromMap(
                    parameter as Map<String, dynamic>,
                    ListFormat.multiCompatible,
                  ));

      await dio.download(
        url,
        savePath,
        cancelToken: cancelToken,
        data: requestData,
        options: Options(
          method: method,
          headers: requestHeaders,
        ),
        onReceiveProgress: (count, total) {
          if (total != -1) {
            updateDownloadedPercentage((count / total) * 100);
          } else {
            updateDownloadedPercentage(0);
          }
        },
      );
    } on DioException catch (e) {
      final message = (e.response?.data is Map) ? (e.response?.data['message']?.toString() ?? '') : (e.response?.data is String ? e.response?.data as String : '');
      // 2. Handle Server Responses (400, 401, 404 etc.)
      if (e.response?.statusCode == 401) {
        _handleSessionTimeout(url, message);
      }
      final isNoInternet = e.type == DioExceptionType.connectionError || e.type == DioExceptionType.connectionTimeout || e.error is SocketException;
      throw ApiException(
        errorMessageKey: isNoInternet ? 'noInternetFoundLbl' : 'somethingWentWrongLbl',
        type: isNoInternet ? CustomErrorType.noInternet : CustomErrorType.generalError,
      );
    } on ApiException catch (e) {
      throw ApiException(errorMessageKey: e.errorMessageKey);
    } on Exception catch (_) {
      throw const ApiException(errorMessageKey: 'somethingWentWrongLbl');
    }
  }
}
