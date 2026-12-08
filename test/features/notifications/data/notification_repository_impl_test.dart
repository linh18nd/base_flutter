import 'package:base_flutter/core/error/result.dart';
import 'package:base_flutter/features/notifications/data/datasources/notification_local_data_source.dart';
import 'package:base_flutter/features/notifications/data/models/notification_model.dart';
import 'package:base_flutter/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:base_flutter/features/notifications/domain/entities/app_notification.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late NotificationLocalDataSource source;
  late NotificationRepositoryImpl repository;

  NotificationModel item(String id) => NotificationModel(
    id: id,
    title: 'Title $id',
    message: 'Message $id',
    type: NotificationType.warning,
    createdAt: DateTime(2026),
  );

  setUp(() {
    source = NotificationLocalDataSource(seed: [item('a'), item('b')]);
    repository = NotificationRepositoryImpl(source);
  });

  tearDown(() => source.dispose());

  test('watchAll emits the current entities first', () async {
    final first = await repository.watchAll().first;

    expect(first, [item('a').toEntity(), item('b').toEntity()]);
  });

  test('markAsRead, remove and clearAll are emitted in order', () async {
    final emitted = <List<String>>[];
    final subscription = repository.watchAll().listen(
      (items) =>
          emitted.add([for (final n in items) '${n.id}${n.isRead ? '*' : ''}']),
    );
    await pumpEventQueue();

    expect(await repository.markAsRead('a'), isA<Ok<void>>());
    expect(await repository.remove('b'), isA<Ok<void>>());
    expect(await repository.clearAll(), isA<Ok<void>>());
    await pumpEventQueue();
    await subscription.cancel();

    expect(emitted, [
      ['a', 'b'],
      ['a*', 'b'],
      ['a*'],
      <String>[],
    ]);
  });

  group('NotificationModel JSON', () {
    test('writes the type with fixed wire values', () {
      expect(item('a').toJson()['type'], 'warning');
    });

    test('reads an unknown type as info', () {
      final json = item('a').toJson()..['type'] = 'promo';

      expect(NotificationModel.fromJson(json).type, NotificationType.info);
    });
  });
}
