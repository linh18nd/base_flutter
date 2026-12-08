import 'package:base_flutter/features/notifications/data/models/notification_model.dart';
import 'package:base_flutter/features/notifications/domain/entities/app_notification.dart';
import 'package:base_flutter/i18n/gen/translations.g.dart';

// TODO(team): remove once notifications come from a real source.
/// Two sample notifications in the current language.
///
/// Uses the global `t`, so call it only after the locale has been set
/// during bootstrap (the data source registration calls it lazily).
List<NotificationModel> demoNotifications() {
  final now = DateTime.now();
  return [
    NotificationModel(
      id: 'welcome',
      title: t.welcome,
      message: t.welcome_message,
      type: NotificationType.info,
      createdAt: now,
    ),
    NotificationModel(
      id: 'update',
      title: t.update_available,
      message: t.update_available_message,
      type: NotificationType.warning,
      createdAt: now,
    ),
  ];
}
