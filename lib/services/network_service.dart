import 'dart:async';
import 'dart:developer';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../navigator/navigator_service.dart';
import '../navigator/routes.dart';
import 'api_error.dart';
import 'session_manager.dart';
import 'url_config.dart';

void printWrapped(String text) {
  final pattern = RegExp('.{1,800}');
  pattern.allMatches(text).forEach((match) => print(match.group(0)));
}

void printDioLogs(Object object) {
  if (kDebugMode) {
    printWrapped(object.toString());
  }
}

class NetworkService {
  static NetworkService? _instance;
  static const CONNECT_TIME_OUT = Duration(seconds: 10);
  static const RECEIVE_TIME_OUT = Duration(seconds: 30);

  Dio? dio;
  String? baseUrl, authToken;

  static NetworkService get instance {
    _instance ??= NetworkService._internal();
    return _instance!;
  }

  NetworkService._internal() {
    _initialiseDio(enableLogger: kDebugMode);
  }

  NetworkService({
    String? baseUrl,
    String? authToken,
    bool? enableLogger = false,
  }) {
    this.baseUrl = baseUrl ?? 'https://notjustdating.com';
    this.authToken = authToken;
    _initialiseDio(enableLogger: enableLogger);
  }

  void _initialiseDio({bool? enableLogger = false}) {
    dio = Dio(
      BaseOptions(
        connectTimeout: CONNECT_TIME_OUT,
        receiveTimeout: RECEIVE_TIME_OUT,
        baseUrl: baseUrl ?? 'https://notjustdating.com',
        persistentConnection: true,
        followRedirects: true,
        maxRedirects: 3,
        headers: {
          'Connection': 'keep-alive',
          'Keep-Alive': 'timeout=5, max=1000',
        },
      ),
    );

    authToken ??= SessionManager.instance.authToken;

    // Add detailed request/response logging interceptor
    dio?.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add start time for duration calculation
          options.extra['start_time'] = DateTime.now().millisecondsSinceEpoch;

          // Get current token
          final token = SessionManager.instance.authToken;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // 🚀 DETAILED REQUEST LOGGING
          if (kDebugMode) {
            print('==== 🚀 HTTP REQUEST STARTED ====');
            print('📍 URL: ${options.baseUrl}${options.path}');
            print('🔧 Method: ${options.method}');
            print('📝 Headers: ${options.headers}');
            print('📝 Token: $token');
            print('📊 Query Parameters: ${options.queryParameters}');
            print('📦 Request Data: ${options.data}');
            print('⏰ Connect Timeout: ${options.connectTimeout}');
            print('⏳ Receive Timeout: ${options.receiveTimeout}');
            print('🔄 Follow Redirects: ${options.followRedirects}');
            print('📄 Response Type: ${options.responseType}');
            print('================================\n');
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          // 🎉 DETAILED RESPONSE LOGGING
          if (kDebugMode) {
            print('==== 🎉 HTTP RESPONSE RECEIVED ====');
            print(
              '📍 URL: ${response.requestOptions.baseUrl}${response.requestOptions.path}',
            );
            print('🔧 Method: ${response.requestOptions.method}');
            print('✅ Status Code: ${response.statusCode}');
            print('📝 Status Message: ${response.statusMessage}');
            print('📋 Response Headers: ${response.headers}');
            printDioLogs('📦 Response dData: ${response.data}');
            final startTime =
                response.requestOptions.extra['start_time'] ??
                DateTime.now().millisecondsSinceEpoch;
            print(
              '⏱️ Request Duration: ${DateTime.now().millisecondsSinceEpoch - startTime}ms',
            );
            print('🔗 Redirects: ${response.redirects}');
            print('===================================\n');
          }

          return handler.next(response);
        },
        onError: (DioException error, handler) async {
          // 🚨 DETAILED ERROR LOGGING
          if (kDebugMode) {
            print('==== 🚨 HTTP ERROR OCCURRED ====');
            print(
              '📍 URL: ${error.requestOptions.baseUrl}${error.requestOptions.path}',
            );
            print('🔧 Method: ${error.requestOptions.method}');
            print('❌ Error Type: ${error.type}');
            print('💥 Error Message: ${error.message}');

            if (error.response != null) {
              print('📊 Response Status Code: ${error.response!.statusCode}');
              print(
                '📝 Response Status Message: ${error.response!.statusMessage}',
              );
              print('📋 Response Headers: ${error.response!.headers}');
              debugPrint('📦 Response Data: ${error.response!.data}');
            } else {
              print('🚫 No Response Received');
            }

            print('🔍 Stack Trace: ${error.stackTrace}');
            print('===============================\n');
          }

          // Handle token expiration - you may need to adapt this to your auth flow
          if (error.response?.statusCode == 401) {
            print('Token expired. Clearing auth data.');
            //await SessionManager.instance.logout();
            NavigationService.navigateAndClearAll(Routes.login);
            // Handle token expiration based on your auth implementation
            // await TokenStorage().clearAuthData();
            // Navigate to login screen
          }

          return handler.next(error);
        },
      ),
    );

    // Keep existing logger for additional debugging if needed
    if (kDebugMode && enableLogger == true) {
      dio?.interceptors.add(
        PrettyDioLogger(
          requestHeader: false,
          requestBody: true,
          responseBody: false,
          responseHeader: false,
          error: true,
          compact: true,
          maxWidth: 200,
        ),
      );
    }

    // Pre-warm connection
    _preWarmConnection();
  }

  // Pre-warm the connection to reduce first request latency
  void _preWarmConnection() {
    Timer(Duration(milliseconds: 100), () async {
      try {
        await dio?.head(
          '/health',
          options: Options(
            sendTimeout: Duration(seconds: 5),
            receiveTimeout: Duration(seconds: 5),
          ),
        );
        if (kDebugMode) print('Connection pre-warmed successfully');
      } catch (e) {
        if (kDebugMode)
          print('Connection pre-warming failed (this is normal): $e');
      }
    });
  }

  NetworkService.test(this.dio);

  /// Make API call with optional authentication
  Future<Response> call(
    String path,
    RequestMethod method, {
    Map<String, dynamic>? queryParams,
    data,
    FormData? formData,
    Map<String, dynamic>? extras,
    ResponseType responseType = ResponseType.json,
    bool requireAuth = true,
    bool isMultipart = false,
    classTag = '',
  }) async {
    Response response;
    var params = queryParams ?? {};

    if (params.keys.contains("searchTerm")) {
      params["searchTerm"] = Uri.encodeQueryComponent(params["searchTerm"]);
    }
    if (params.keys.contains("page")) {
      params["page"] = Uri.encodeQueryComponent(params["page"]);
    }

    try {
      switch (method) {
        case RequestMethod.post:
          response = await dio!.post(
            path,
            queryParameters: params,
            data: data,
            options: _getOptions(extras: extras, requireAuth: requireAuth),
          );
          break;

        case RequestMethod.get:
          response = await dio!.get(
            path,
            queryParameters: params,
            options: _getOptions(extras: extras, requireAuth: requireAuth),
          );
          break;

        case RequestMethod.put:
          response = await dio!.put(
            path,
            queryParameters: params,
            data: data,
            options: _getOptions(extras: extras, requireAuth: requireAuth),
          );
          break;

        case RequestMethod.patch:
          if (kDebugMode) {
            print('=== PATCH REQUEST ===');
            print('Path: $path');
            print('Is Multipart: $isMultipart');
          }

          if (isMultipart) {
            final token = SessionManager.instance.authToken;
            response = await dio!.patch(
              path,
              queryParameters: params,
              data: data,
              options: Options(
                headers: {
                  'Authorization': requireAuth && token != null
                      ? 'Bearer $token'
                      : null,
                }..removeWhere((key, value) => value == null),
              ),
            );
          } else {
            response = await dio!.patch(
              path,
              queryParameters: params,
              data: data,
              options: _getOptions(extras: extras, requireAuth: requireAuth),
            );
          }
          break;

        case RequestMethod.delete:
          response = await dio!.delete(
            path,
            queryParameters: params,
            data: data,
            options: _getOptions(extras: extras, requireAuth: requireAuth),
          );
          break;

        case RequestMethod.upload:
          response = await dio!.post(
            path,
            data: formData,
            queryParameters: params,
            options: _getUploadOptions(extras: extras),
            onSendProgress: (sent, total) {},
          );
          break;

        case RequestMethod.uploadPut:
          response = await dio!.put(
            path,
            data: formData,
            queryParameters: params,
            options: _getUploadOptions(extras: extras),
            onSendProgress: (sent, total) {},
          );
          break;

        case RequestMethod.putSecond:
          response = await dio!.put(
            path,
            data: data,
            queryParameters: params,
            options: _getJsonOptions(extras: extras),
            onSendProgress: (sent, total) {},
          );
          break;
      }

      if (response.data is List) {
        return response;
      } else {
        if (response.data['errors'] != null) {
          log(response.data.toString());
          var apiError = ApiError.fromResponse(response);
          return Future.error(apiError);
        } else {
          return response;
        }
      }
    } catch (error, stackTrace) {
      if (error is DioException) {
        if (error.response?.statusCode == 308) {
          if (kDebugMode) print(error.response?.headers);

          response = await dio!.post(
            error.response!.headers["location"]!.join().toString(),
            queryParameters: params,
            data: data,
            options: _getOptions(requireAuth: requireAuth),
          );

          return response;
        }

        var apiError = ApiError.fromDio(error);
        return Future.error(apiError, stackTrace);
      }

      log(error.toString());

      var apiError = ApiError.unknown(error);
      return Future.error(apiError, stackTrace);
    }
  }

  Future<Response> uploadWithMultipart(
    String path, {
    required Map<String, dynamic> fields,
    Map<String, File>? files,
    Map<String, dynamic>? queryParams,
    bool requireAuth = true,
  }) async {
    try {
      var params = queryParams ?? {};

      // Create FormData
      final formData = FormData();

      // Add all text fields
      fields.forEach((key, value) {
        if (value != null) {
          if (value is List) {
            // Handle arrays (like interests, languages)
            for (var i = 0; i < value.length; i++) {
              formData.fields.add(MapEntry('$key[$i]', value[i].toString()));
            }
          } else {
            formData.fields.add(MapEntry(key, value.toString()));
          }
        }
      });

      // Add files if any
      if (files != null && files.isNotEmpty) {
        for (var entry in files.entries) {
          final file = entry.value;
          final fileName = file.path.split('/').last;

          formData.files.add(
            MapEntry(
              entry.key,
              await MultipartFile.fromFile(file.path, filename: fileName),
            ),
          );
        }
      }

      if (kDebugMode) {
        print('==== 📤 MULTIPART UPLOAD REQUEST ====');
        print('📍 URL: ${dio!.options.baseUrl}$path');
        print('📋 Fields: $fields');
        print('📎 Files: ${files?.keys.toList()}');
        print('=====================================\n');
      }

      // Make the request
      final response = await dio!.post(
        path,
        data: formData,
        queryParameters: params,
        options: _getUploadOptions(),
      );

      if (response.data is List) {
        return response;
      } else {
        if (response.data['errors'] != null) {
          log(response.data.toString());
          var apiError = ApiError.fromResponse(response);
          return Future.error(apiError);
        } else {
          return response;
        }
      }
    } catch (error, stackTrace) {
      if (error is DioException) {
        var apiError = ApiError.fromDio(error);
        return Future.error(apiError, stackTrace);
      }

      log(error.toString());
      var apiError = ApiError.unknown(error);
      return Future.error(apiError, stackTrace);
    }
  }

  Future<Response> uploadProfilePicture(
    List<String> imagePaths, {
    Map<String, dynamic>? additionalFields,
  }) async {
    try {
      final formData = FormData();

      // Add images to form data
      for (var i = 0; i < imagePaths.length; i++) {
        final fileName = imagePaths[i].split('/').last;
        formData.files.add(
          MapEntry(
            'picture', // Backend expects 'picture' as the field name
            await MultipartFile.fromFile(imagePaths[i], filename: fileName),
          ),
        );
      }

      // Add any additional fields
      if (additionalFields != null) {
        additionalFields.forEach((key, value) {
          if (value != null) {
            formData.fields.add(MapEntry(key, value.toString()));
          }
        });
      }

      final token = SessionManager.instance.authToken;

      if (kDebugMode) {
        print('==== 📤 PROFILE PICTURE UPLOAD ====');
        print(
          '📍 URL: ${dio!.options.baseUrl}/api/user/profile/picture/upload',
        );
        print('📎 Images: ${imagePaths.length}');
        print('🔑 Headers: data-decode, Use-MWS-Auth, api-access-key');
        print('===================================\n');
      }

      final response = await dio!.post(
        '/api/user/profile/picture/upload',
        data: formData,
        options: Options(
          headers: {
            'data-decode': true,
            'Use-MWS-Auth': true,
            'api-access-key': 'fef67f84-d1a4-432b-b8ae-4917705cc498',
            'Authorization': 'Bearer $token',
            // Explicitly NO Content-Type or Accept headers
            // Dio will set multipart/form-data automatically
          },
        ),
      );

      if (response.data is List) {
        return response;
      } else {
        if (response.data['errors'] != null) {
          log(response.data.toString());
          var apiError = ApiError.fromResponse(response);
          return Future.error(apiError);
        } else {
          return response;
        }
      }
    } catch (error, stackTrace) {
      if (error is DioException) {
        var apiError = ApiError.fromDio(error);
        return Future.error(apiError, stackTrace);
      }

      log(error.toString());
      var apiError = ApiError.unknown(error);
      return Future.error(apiError, stackTrace);
    }
  }

  /// Convenience method for public API calls (no auth required)
  Future<Response> callPublic(
    String path,
    RequestMethod method, {
    Map<String, dynamic>? queryParams,
    data,
    Map<String, dynamic>? extras,
    ResponseType responseType = ResponseType.json,
    String classTag = '',
  }) async {
    return call(
      path,
      method,
      queryParams: queryParams,
      data: data,
      extras: extras,
      responseType: responseType,
      requireAuth: false,
      classTag: classTag,
    );
  }

  /// Convenience method for authenticated API calls
  Future<Response> callAuthenticated(
    String path,
    RequestMethod method, {
    Map<String, dynamic>? queryParams,
    data,
    Map<String, dynamic>? extras,
    ResponseType responseType = ResponseType.json,
    String classTag = '',
  }) async {
    if (!SessionManager.instance.isAuthenticated) {
      if (kDebugMode) print('Authentication required');
    }

    return call(
      path,
      method,
      queryParams: queryParams,
      data: data,
      extras: extras,
      responseType: responseType,
      requireAuth: true,
      classTag: classTag,
    );
  }

  /// Get options with conditional authentication
  Options _getOptions({Map<String, dynamic>? extras, bool requireAuth = true}) {
    final headers = <String, dynamic>{
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      'api-access-key':
          'fef67f84-d1a4-432b-b8ae-4917705cc498', // API Access Key
    };

    if (requireAuth) {
      final token = SessionManager.instance.authToken;
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = "Bearer $token";
      }
    }

    return Options(
      contentType: Headers.jsonContentType,
      headers: headers..addAll(extras ?? {}),
    );
  }

  /// Get options for upload requests (always requires auth)
  Options _getUploadOptions({Map<String, dynamic>? extras}) {
    final token = SessionManager.instance.authToken;
    if (token == null || token.isEmpty) {
      if (kDebugMode) print('token is empty');
    }

    return Options(
      headers: {
        "Authorization": "Bearer $token",
        "Content-Disposition": "form-data",
        "Content-Type": "multipart/form-data",
        'api-access-key':
            'fef67f84-d1a4-432b-b8ae-4917705cc498', // API Access Key
      }..addAll(extras ?? {}),
    );
  }

  /// Get options for JSON requests with auth (always requires auth)
  Options _getJsonOptions({Map<String, dynamic>? extras}) {
    final token = SessionManager.instance.authToken;
    if (token == null || token.isEmpty) {
      if (kDebugMode) print('token is empty');
    }

    return Options(
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
        'api-access-key':
            'fef67f84-d1a4-432b-b8ae-4917705cc498', // API Access Key
      }..addAll(extras ?? {}),
    );
  }
}

enum RequestMethod {
  post,
  get,
  put,
  patch,
  delete,
  upload,
  uploadPut,
  putSecond,
}
