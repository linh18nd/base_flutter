import 'package:base_flutter/core/error/failure.dart';
import 'package:base_flutter/i18n/gen/translations.g.dart';

/// Turns a [Failure] into localized, user-facing text.
extension FailureMessage on Failure {
  String message(Translations t) => switch (this) {
    NetworkFailure() => t.connection_error,
    TimeoutFailure() => t.connection_timeout,
    ServerFailure(:final statusCode, :final message) => _serverMessage(
      t,
      statusCode,
      message,
    ),
    UnauthorizedFailure() => t.unauthorized,
    CancelledFailure() => t.request_cancelled,
    ParsingFailure() => t.error_parsing_response,
    StorageFailure() => t.storage_error,
    UnknownFailure() => t.an_error_occurred,
  };
}

/// Picks the text for an HTTP error by status code.
///
/// Only 400/409/422 show the server's own message: these are validation or
/// business errors meant for the user, and the API receives
/// `Accept-Language` so it can localize them. Other codes use our own text,
/// because their server message is usually technical ("Internal Server
/// Error", stack traces) and not translated.
String _serverMessage(Translations t, int? statusCode, String? message) =>
    switch (statusCode) {
      400 || 409 || 422 => message ?? t.bad_request,
      403 => t.forbidden,
      404 => t.not_found,
      429 => t.too_many_requests,
      _ => t.server_error,
    };
