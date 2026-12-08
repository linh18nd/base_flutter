import 'package:base_flutter/core/storage/token_storage.dart';
import 'package:dio/dio.dart';

/// Adds `Authorization` and `Accept-Language` headers, and reports a 401
/// through `onUnauthorized` (wired to `AuthSession.expire`, which clears the
/// token and signs the user out).
final class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this._tokenStorage,
    required this._languageCode,
    required this._onUnauthorized,
  });

  final TokenStorage _tokenStorage;
  final String Function() _languageCode;
  final Future<void> Function() _onUnauthorized;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.read();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    options.headers['Accept-Language'] = _languageCode();
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401) {
      // TODO(team): refresh the token here and retry the request once
      // before giving up, when the backend supports refresh tokens.
      await _onUnauthorized();
    }
    handler.next(err);
  }
}
