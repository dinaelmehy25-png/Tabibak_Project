import 'package:dio/dio.dart';

import '../storage/hive_service.dart';

/// Adds the bearer token (kept in Hive) and reports 401s so the app can sign out.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({this.onUnauthorized});

  final void Function()? onUnauthorized;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = HiveService.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // TODO: try ApiEndpoints.refresh with a refresh token before signing out.
    if (err.response?.statusCode == 401) onUnauthorized?.call();
    handler.next(err);
  }
}
