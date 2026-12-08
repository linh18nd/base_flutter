import 'package:base_flutter/core/error/failure.dart';
import 'package:base_flutter/core/error/result.dart';
import 'package:base_flutter/core/logger/app_logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// Wraps a **remote** call (Dio/retrofit) and converts expected errors into
/// a typed [Failure].
///
/// Repository implementations wrap every remote data source call with this,
/// so no expected error ever leaves the data layer. For local storage use
/// [guardStorage].
///
/// Expected errors are network/HTTP errors ([DioException]) and bad data
/// ([FormatException], and the [TypeError] that generated JSON parsing
/// throws when a field has the wrong type). Any other [Error] (e.g.
/// [StateError], [AssertionError]) is a bug in our code: it is rethrown in
/// debug builds so it shows up, and reported as [UnknownFailure] in release
/// builds so the app keeps running.
Future<Result<T>> guard<T>(
  Future<T> Function() action, {
  Logger? logger,
}) async {
  final log = logger ?? appLogger;
  try {
    return Ok(await action());
  } on DioException catch (e, stackTrace) {
    final failure = mapDioException(e);
    if (failure is! CancelledFailure) {
      log.w('Request failed: $failure', error: e, stackTrace: stackTrace);
    }
    return Err(failure);
  } on Object catch (e, stackTrace) {
    // json_serializable/retrofit throw TypeError when the response shape is
    // wrong (build.yaml does not enable `checked`).
    if (e is FormatException || e is TypeError) {
      log.e('Unexpected data', error: e, stackTrace: stackTrace);
      return Err(ParsingFailure(cause: e));
    }
    if (e is Error) {
      log.e('Bug in a remote call', error: e, stackTrace: stackTrace);
      if (kDebugMode) rethrow;
      return Err(UnknownFailure(cause: e));
    }
    // Exceptions other than the ones above (e.g. from a plugin).
    log.e('Unexpected error', error: e, stackTrace: stackTrace);
    return Err(UnknownFailure(cause: e));
  }
}

/// Wraps a **local** read/write (shared preferences, secure storage,
/// database, in-memory store). Any exception becomes a [StorageFailure].
///
/// An [Error] is a bug in our code, handled as in [guard]: rethrown in debug
/// builds, reported as [UnknownFailure] in release builds.
Future<Result<T>> guardStorage<T>(
  Future<T> Function() action, {
  Logger? logger,
}) async {
  final log = logger ?? appLogger;
  try {
    return Ok(await action());
  } on Object catch (e, stackTrace) {
    if (e is Error) {
      log.e('Bug in a storage call', error: e, stackTrace: stackTrace);
      if (kDebugMode) rethrow;
      return Err(UnknownFailure(cause: e));
    }
    log.e('Local storage failed', error: e, stackTrace: stackTrace);
    return Err(StorageFailure(cause: e));
  }
}

Failure mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
      return TimeoutFailure(cause: e);
    case DioExceptionType.cancel:
      return CancelledFailure(cause: e);
    case DioExceptionType.connectionError:
      return NetworkFailure(cause: e);
    case DioExceptionType.badResponse:
      final statusCode = e.response?.statusCode;
      if (statusCode == 401) {
        return UnauthorizedFailure(cause: e);
      }
      return ServerFailure(
        statusCode: statusCode,
        message: _serverMessage(e.response),
        cause: e,
      );
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return e.error is TypeError || e.error is FormatException
          ? ParsingFailure(cause: e)
          : NetworkFailure(cause: e);
  }
}

String? _serverMessage(Response<dynamic>? response) {
  final dynamic data = response?.data;
  if (data is Map<String, dynamic>) {
    final dynamic message = data['message'];
    if (message is String && message.isNotEmpty) {
      return message;
    }
  }
  return null;
}
