import 'package:base_flutter/features/notifications/data/datasources/demo_notifications.dart';
import 'package:base_flutter/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:base_flutter/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:base_flutter/features/notifications/domain/repositories/notification_repository.dart';
import 'package:base_flutter/features/notifications/domain/usecases/clear_notifications.dart';
import 'package:base_flutter/features/notifications/domain/usecases/mark_notification_as_read.dart';
import 'package:base_flutter/features/notifications/domain/usecases/remove_notification.dart';
import 'package:base_flutter/features/notifications/domain/usecases/watch_notifications.dart';
import 'package:base_flutter/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:get_it/get_it.dart';

void registerNotificationsFeature(GetIt getIt) {
  getIt
    // Data. Lazy: the demo seed builds translated text, so it must run after
    // bootstrap has set the locale (the app-level cubit creates it on the
    // first frame).
    ..registerLazySingleton(
      () => NotificationLocalDataSource(seed: demoNotifications()),
      dispose: (source) => source.dispose(),
    )
    ..registerLazySingleton<NotificationRepository>(
      () => NotificationRepositoryImpl(getIt()),
    )
    // Domain
    ..registerFactory(() => WatchNotifications(getIt()))
    ..registerFactory(() => MarkNotificationAsRead(getIt()))
    ..registerFactory(() => RemoveNotification(getIt()))
    ..registerFactory(() => ClearNotifications(getIt()))
    // Presentation
    ..registerFactory(
      () => NotificationsCubit(
        watchNotifications: getIt(),
        markNotificationAsRead: getIt(),
        removeNotification: getIt(),
        clearNotifications: getIt(),
        logger: getIt(),
      ),
    );
}
