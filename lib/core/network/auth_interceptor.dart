import 'package:dio/dio.dart';

import '../storage/secure_storage.dart';

/// Adds the bearer token and reports 401s so the session can sign out.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.tokens, required this.onUnauthorized});

  final TokenStorage tokens;
  final void Function() onUnauthorized;

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await tokens.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // TODO: try ApiEndpoints.refresh with the refresh token before signing out.
    if (err.response?.statusCode == 401) onUnauthorized();
    handler.next(err);
  }
}
