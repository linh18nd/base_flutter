import 'package:base_flutter/core/error/failure.dart';
import 'package:base_flutter/core/l10n/failure_message.dart';
import 'package:base_flutter/i18n/gen/translations.g.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Explicit extension call: ServerFailure has its own `message` field.
  String serverText(int? status, [String? message]) =>
      FailureMessage(ServerFailure(statusCode: status, message: message))
          .message(t);

  group('ServerFailure message', () {
    test('shows the server message for validation errors', () {
      for (final status in [400, 409, 422]) {
        expect(serverText(status, 'Email đã tồn tại'), 'Email đã tồn tại');
      }
    });

    test('falls back to bad_request when a validation error has no text', () {
      expect(serverText(422), t.bad_request);
    });

    test('uses our own text for other codes, ignoring the server text', () {
      expect(serverText(403, 'Forbidden'), t.forbidden);
      expect(serverText(404, 'Not Found'), t.not_found);
      expect(serverText(429, 'Slow down'), t.too_many_requests);
      expect(serverText(503, 'Service unavailable'), t.server_error);
      expect(serverText(null, 'oops'), t.server_error);
    });
  });
}
