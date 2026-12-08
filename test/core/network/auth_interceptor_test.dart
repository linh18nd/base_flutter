import 'dart:convert';
import 'dart:typed_data';

import 'package:base_flutter/core/network/auth_interceptor.dart';
import 'package:base_flutter/core/storage/token_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryTokenStorage implements TokenStorage {
  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

/// Answers every request with [status] and remembers the last request.
class _FakeAdapter implements HttpClientAdapter {
  int status = 200;
  RequestOptions? lastRequest;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastRequest = options;
    return ResponseBody.fromString(
      jsonEncode({'ok': status < 400}),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _MemoryTokenStorage storage;
  late _FakeAdapter adapter;
  late int unauthorizedCalls;
  late Dio dio;

  setUp(() {
    storage = _MemoryTokenStorage();
    adapter = _FakeAdapter();
    unauthorizedCalls = 0;
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        AuthInterceptor(
          tokenStorage: storage,
          languageCode: () => 'vi',
          onUnauthorized: () async => unauthorizedCalls++,
        ),
      );
  });

  test('adds the bearer token and language', () async {
    storage.token = 'abc';
    await dio.get<dynamic>('/me');

    final headers = adapter.lastRequest!.headers;
    expect(headers['Authorization'], 'Bearer abc');
    expect(headers['Accept-Language'], 'vi');
  });

  test('sends no Authorization header without a token', () async {
    await dio.get<dynamic>('/me');

    expect(adapter.lastRequest!.headers.containsKey('Authorization'), isFalse);
  });

  test('reports a 401 and still fails the request', () async {
    storage.token = 'expired';
    adapter.status = 401;

    await expectLater(
      dio.get<dynamic>('/me'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
    expect(unauthorizedCalls, 1);
  });

  test('ignores other error codes', () async {
    adapter.status = 500;

    await expectLater(dio.get<dynamic>('/me'), throwsA(isA<DioException>()));
    expect(unauthorizedCalls, 0);
  });
}
