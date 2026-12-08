import 'package:base_flutter/core/error/guard.dart';
import 'package:base_flutter/core/error/result.dart';
import 'package:base_flutter/core/storage/token_storage.dart';
import 'package:flutter/foundation.dart';

enum AuthStatus { authenticated, unauthenticated }

/// Whether the user is signed in: the single source of truth for that.
///
/// The router listens to it (`refreshListenable`) and re-runs its
/// `redirect` on every change; `AuthInterceptor` calls [expire] when the
/// server answers 401. A sign-in feature calls [signIn] / [signOut] and
/// never touches [TokenStorage] itself.
final class AuthSession extends ChangeNotifier {
  AuthSession(this._tokenStorage);

  final TokenStorage _tokenStorage;
  AuthStatus _status = AuthStatus.unauthenticated;

  AuthStatus get status => _status;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  /// Reads the saved token. Called once during startup, before the first
  /// frame, so the router knows the status right away. An unreadable
  /// keystore counts as signed out.
  Future<void> restore() async {
    final token = switch (await guardStorage(_tokenStorage.read)) {
      Ok(:final value) => value,
      Err() => null,
    };
    _setStatus(
      token != null && token.isNotEmpty
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated,
    );
  }

  /// Saves [token]; stays signed out if it could not be saved.
  Future<Result<void>> signIn(String token) async {
    final result = await guardStorage(() => _tokenStorage.write(token));
    if (result is Ok) _setStatus(AuthStatus.authenticated);
    return result;
  }

  /// Always signs out, even if the token could not be deleted (the failure
  /// is logged by [guardStorage]).
  Future<void> signOut() async {
    await guardStorage(_tokenStorage.clear);
    _setStatus(AuthStatus.unauthenticated);
  }

  /// The server rejected the token (401): forget it and sign out.
  // TODO(team): try a refresh token in AuthInterceptor before calling this,
  // when the backend supports it.
  Future<void> expire() => signOut();

  void _setStatus(AuthStatus status) {
    if (status == _status) return;
    _status = status;
    notifyListeners();
  }
}
