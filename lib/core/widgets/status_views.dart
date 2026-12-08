import 'package:base_flutter/i18n/gen/translations.g.dart';
import 'package:material_ui/material_ui.dart';

/// Centered spinner.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

/// Centers [children] in a column. When the space is too short (e.g.
/// landscape with the keyboard open) they scroll instead of overflowing.
class _StatusLayout extends StatelessWidget {
  const _StatusLayout({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

/// Icon + message, used for empty and initial states, with an optional
/// [action] below (e.g. a button).
class MessageView extends StatelessWidget {
  const MessageView({
    required this.icon,
    required this.message,
    this.action,
    super.key,
  });

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _StatusLayout(
      children: [
        Icon(icon, size: 64, color: theme.colorScheme.outline),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (action case final action?) ...[const SizedBox(height: 16), action],
      ],
    );
  }
}

/// Error message with an optional retry button.
class FailureView extends StatelessWidget {
  const FailureView({required this.message, this.onRetry, super.key});

  /// Used by E2E tests to tap "Retry".
  static const retryButtonKey = Key('failureView.retryButton');

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _StatusLayout(
      children: [
        Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          FilledButton.tonal(
            key: retryButtonKey,
            onPressed: onRetry,
            child: Text(context.t.retry),
          ),
        ],
      ],
    );
  }
}
