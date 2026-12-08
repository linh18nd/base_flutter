import 'package:base_flutter/core/widgets/status_views.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

/// Landscape with the keyboard open leaves ~130px for the page body.
Widget _short(Widget child) =>
    Scaffold(body: SizedBox(height: 130, child: child));

void main() {
  testWidgets('FailureView scrolls instead of overflowing when short', (
    tester,
  ) async {
    await tester.pumpApp(
      _short(FailureView(message: 'Connection error', onRetry: () {})),
    );

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.byKey(FailureView.retryButtonKey), 50);
    expect(find.byKey(FailureView.retryButtonKey), findsOneWidget);
  });

  testWidgets('MessageView with an action scrolls when short', (tester) async {
    await tester.pumpApp(
      _short(
        MessageView(
          icon: Icons.search_off,
          message: 'No results',
          action: TextButton(onPressed: () {}, child: const Text('Go')),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(find.text('Go'), 50);
    expect(find.text('Go'), findsOneWidget);
  });
}
