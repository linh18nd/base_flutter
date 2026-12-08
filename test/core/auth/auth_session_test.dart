import 'package:base_flutter/core/auth/auth_session.dart';
import 'package:base_flutter/core/error/result.dart';
import 'package:base_flutter/core/storage/token_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockTokenStorage extends Mock implements TokenStorage;

void main() {
  late _MockTokenStorage storage;
  late AuthSession session;
  late int notifications;

  setUp(() {
    storage = _MockTokenStorage();
    when(() => storage.write(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    session = AuthSession(storage);
    notifications = 0;
    session.addListener(() => notifications++);
  });

  tearDown(() => session.dispose());

  test('starts signed out', () {
    expect(session.status, AuthStatus.unauthenticated);
  });

  test('restore signs in when a token is saved', () async {
    when(() => storage.read()).thenAnswer((_) async => 'abc');

    await session.restore();

    expect(session.isAuthenticated, isTrue);
    expect(notifications, 1);
  });

  test('restore stays signed out without a token', () async {
    when(() => storage.read()).thenAnswer((_) async => null);

    await session.restore();

    expect(session.isAuthenticated, isFalse);
    expect(notifications, 0);
  });

  test('restore treats an unreadable keystore as signed out', () async {
    when(() => storage.read()).thenThrow(Exception('keystore locked'));

    await session.restore();

    expect(session.isAuthenticated, isFalse);
  });

  test('signIn saves the token and signs in', () async {
    final result = await session.signIn('abc');

    expect(result, isA<Ok<void>>());
    expect(session.isAuthenticated, isTrue);
    verify(() => storage.write('abc')).called(1);
  });

  test('signIn stays signed out when the token cannot be saved', () async {
    when(() => storage.write(any())).thenThrow(Exception('disk full'));

    final result = await session.signIn('abc');

    expect(result, isA<Err<void>>());
    expect(session.isAuthenticated, isFalse);
  });

  test('expire clears the token and notifies listeners', () async {
    await session.signIn('abc');
    notifications = 0;

    await session.expire();

    expect(session.isAuthenticated, isFalse);
    expect(notifications, 1);
    verify(() => storage.clear()).called(1);
  });

  test('signOut still signs out when the token cannot be deleted', () async {
    await session.signIn('abc');
    when(() => storage.clear()).thenThrow(Exception('keystore locked'));

    await session.signOut();

    expect(session.isAuthenticated, isFalse);
  });
}
