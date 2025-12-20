import 'package:dio/dio.dart';
import '../config/api_config.dart';
import '../services/storage_service.dart';
import 'logger.dart';

/// API Client
/// Centralized HTTP client with JWT interceptor
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  late Dio _dio;

  factory ApiClient() {
    return _instance;
  }

  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: Duration(milliseconds: ApiConfig.connectTimeout),
        receiveTimeout: Duration(milliseconds: ApiConfig.receiveTimeout),
        sendTimeout: Duration(milliseconds: ApiConfig.sendTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add JWT token to requests
          final token = await StorageService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
            if (ApiConfig.enableLogging) {
              AppLogger.debug('Token attached to request');
            }
          }

          if (ApiConfig.enableLogging) {
            AppLogger.apiRequest(
              options.method,
              options.uri.toString(),
              options.data,
            );
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          if (ApiConfig.enableLogging) {
            AppLogger.apiResponse(
              response.statusCode ?? 0,
              response.requestOptions.uri.toString(),
              response.data,
            );
          }
          return handler.next(response);
        },
        onError: (error, handler) async {
          if (ApiConfig.enableLogging) {
            AppLogger.apiError(
              error.requestOptions.uri.toString(),
              error,
              error.stackTrace,
            );
          }

          // Handle 401 Unauthorized - token expired or invalid
          if (error.response?.statusCode == 401) {
            AppLogger.warning('401 Unauthorized - Clearing token');
            await StorageService.clearToken();
            await StorageService.clearUser();
            // You can emit a global event here to navigate to login
            // For now, just log the error
          }

          // Handle network errors
          if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              error.type == DioExceptionType.sendTimeout) {
            AppLogger.error('Network timeout error');
          }

          if (error.type == DioExceptionType.unknown) {
            AppLogger.error('Network connection error');
          }

          return handler.next(error);
        },
      ),
    );
  }

  /// Get Dio instance
  Dio get dio => _dio;

  // ============ Convenience Methods ============

  /// GET request
  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.get(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// POST request
  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.post(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// PUT request
  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.put(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// PATCH request
  Future<Response> patch(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.patch(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  /// DELETE request
  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.delete(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
    );
  }

  // ============ Helper Methods ============

  /// Download file
  Future<Response> download(
    String urlPath,
    String savePath, {
    ProgressCallback? onReceiveProgress,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) {
    return _dio.download(
      urlPath,
      savePath,
      queryParameters: queryParameters,
      onReceiveProgress: onReceiveProgress,
      options: options,
    );
  }

  /// Upload file
  Future<Response> upload(
    String path,
    FormData formData, {
    ProgressCallback? onSendProgress,
    Options? options,
  }) {
    return _dio.post(
      path,
      data: formData,
      onSendProgress: onSendProgress,
      options: options,
    );
  }

  /// Cancel request by tag
  void cancelRequests({String? tag}) {
    _dio.close(force: true);
  }
}
