import 'package:dio/dio.dart';
import 'package:offline_notes/core/constants/api_constants.dart';
import 'package:offline_notes/core/utils/logger.dart';

class DioClient {
  late final Dio _dio;

  DioClient() {
    _dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl, connectTimeout: ApiConstants.connectionTimeout, receiveTimeout: ApiConstants.receiveTimeout, headers: {ApiConstants.contentType: ApiConstants.applicationJson}));

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.addAll([LogInterceptor(request: true, requestHeader: true, requestBody: true, responseHeader: true, responseBody: true, error: true, logPrint: (object) => Logger.debug(object.toString())), _retryInterceptor()]);
  }

  Interceptor _retryInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) async {
        if (_shouldRetry(error)) {
          try {
            final response = await _retryRequest(error.requestOptions);
            return handler.resolve(response);
          } catch (e) {
            return handler.next(error);
          }
        }
        return handler.next(error);
      },
    );
  }

  bool _shouldRetry(DioException error) {
    final retryCount = error.requestOptions.extra['retry'] ?? 0;

    if (retryCount >= 3) return false;

    return error.type == DioExceptionType.connectionTimeout || error.type == DioExceptionType.receiveTimeout || error.type == DioExceptionType.connectionError;
  }

  Future<Response> _retryRequest(RequestOptions requestOptions) async {
    final options = Options(method: requestOptions.method, headers: requestOptions.headers, extra: {...requestOptions.extra, 'retry': (requestOptions.extra['retry'] ?? 0) + 1});

    return _dio.request<dynamic>(requestOptions.path, data: requestOptions.data, queryParameters: requestOptions.queryParameters, options: options);
  }

  Future<Response> get(String endpoint, {Map<String, dynamic>? queryParameters, Options? options}) async {
    try {
      final response = await _dio.get(endpoint, queryParameters: queryParameters, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> post(String endpoint, {dynamic data, Map<String, dynamic>? queryParameters, Options? options}) async {
    try {
      final response = await _dio.post(endpoint, data: data, queryParameters: queryParameters, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> put(String endpoint, {dynamic data, Map<String, dynamic>? queryParameters, Options? options}) async {
    try {
      final response = await _dio.put(endpoint, data: data, queryParameters: queryParameters, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> delete(String endpoint, {Map<String, dynamic>? queryParameters, Options? options}) async {
    try {
      final response = await _dio.delete(endpoint, queryParameters: queryParameters, options: options);
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
