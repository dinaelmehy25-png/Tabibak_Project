import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_endpoints.dart';
import '../error/failures.dart';
import '../storage/secure_storage.dart';
import 'api_result.dart';
import 'auth_interceptor.dart';

class DioClient {
  DioClient({
    required TokenStorage tokens,
    required void Function() onUnauthorized,
  }) : _dio = Dio(BaseOptions(
          baseUrl: ApiEndpoints.baseUrl,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          headers: {'Accept': 'application/json'},
        )) {
    _dio.interceptors.add(
        AuthInterceptor(tokens: tokens, onUnauthorized: onUnauthorized));
    if (kDebugMode) {
      _dio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
    }
  }

  final Dio _dio;

  Future<ApiResult<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    required T Function(dynamic data) parse,
  }) =>
      _send(() => _dio.get(path, queryParameters: query), parse);

  Future<ApiResult<T>> post<T>(
    String path, {
    Object? body,
    required T Function(dynamic data) parse,
  }) =>
      _send(() => _dio.post(path, data: body), parse);

  Future<ApiResult<T>> put<T>(
    String path, {
    Object? body,
    required T Function(dynamic data) parse,
  }) =>
      _send(() => _dio.put(path, data: body), parse);

  Future<ApiResult<T>> delete<T>(
    String path, {
    required T Function(dynamic data) parse,
  }) =>
      _send(() => _dio.delete(path), parse);

  Future<ApiResult<T>> _send<T>(
    Future<Response<dynamic>> Function() call,
    T Function(dynamic data) parse,
  ) async {
    try {
      final res = await call();
      return ApiSuccess(parse(res.data));
    } on DioException catch (e) {
      return ApiFailure(_map(e));
    } catch (_) {
      return const ApiFailure(UnknownFailure());
    }
  }

  Failure _map(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const NetworkFailure();
      default:
        break;
    }
    final code = e.response?.statusCode;
    if (code == 401) return const UnauthorizedFailure();
    final data = e.response?.data;
    final msg = data is Map && data['message'] is String
        ? data['message'] as String
        : 'تعذر إتمام الطلب';
    return ServerFailure(msg, statusCode: code);
  }
}
