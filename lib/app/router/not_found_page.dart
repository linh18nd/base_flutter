import 'package:base_flutter/app/router/routes.dart';
import 'package:base_flutter/core/widgets/status_views.dart';
import 'package:base_flutter/i18n/gen/translations.g.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Shown for an unknown location, e.g. a broken deep link.
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(),
      body: MessageView(
        icon: Icons.explore_off_outlined,
        message: t.page_not_found,
        action: FilledButton.tonal(
          onPressed: () => context.go(Routes.home),
          child: Text(t.go_home),
        ),
      ),
    );
  }
}
