import 'package:base_flutter/core/error/failure.dart';
import 'package:base_flutter/core/error/result.dart';
import 'package:base_flutter/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:base_flutter/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:base_flutter/features/settings/domain/entities/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPrefs extends Mock implements SharedPreferencesAsync;

void main() {
  late _MockPrefs prefs;
  late SettingsRepositoryImpl repository;

  setUp(() {
    prefs = _MockPrefs();
    when(() => prefs.setString(any(), any())).thenAnswer((_) async {});
    repository = SettingsRepositoryImpl(SettingsLocalDataSource(prefs));
  });

  void stored({String? theme, String? language}) {
    when(() => prefs.getString('settings.theme_mode'))
        .thenAnswer((_) async => theme);
    when(() => prefs.getString('settings.language'))
        .thenAnswer((_) async => language);
  }

  test('load returns the saved settings', () async {
    stored(theme: 'dark', language: 'en');

    final result = await repository.load();

    expect(
      result,
      isA<Ok<AppSettings>>().having(
        (r) => r.value,
        'value',
        const AppSettings(themeMode: AppThemeMode.dark, languageCode: 'en'),
      ),
    );
  });

  test('load falls back to defaults when nothing or junk is saved', () async {
    stored(theme: 'purple');

    final result = await repository.load();

    expect(
      result,
      isA<Ok<AppSettings>>().having(
        (r) => r.value,
        'value',
        const AppSettings(),
      ),
    );
  });

  test('load maps a storage error to StorageFailure', () async {
    when(() => prefs.getString(any())).thenThrow(Exception('io'));

    final result = await repository.load();

    expect(
      result,
      isA<Err<AppSettings>>().having(
        (r) => r.failure,
        'failure',
        isA<StorageFailure>(),
      ),
    );
  });

  test('saveThemeMode and saveLanguage write their keys', () async {
    expect(await repository.saveThemeMode(AppThemeMode.light), isA<Ok<void>>());
    expect(await repository.saveLanguage('vi'), isA<Ok<void>>());

    verify(() => prefs.setString('settings.theme_mode', 'light')).called(1);
    verify(() => prefs.setString('settings.language', 'vi')).called(1);
  });
}
