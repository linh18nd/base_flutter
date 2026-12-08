import 'package:base_flutter/core/error/result.dart';
import 'package:base_flutter/features/settings/domain/entities/app_settings.dart';
import 'package:base_flutter/features/settings/domain/usecases/update_language.dart';
import 'package:base_flutter/features/settings/domain/usecases/update_theme_mode.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:logger/logger.dart';

part 'settings_cubit.freezed.dart';
part 'settings_state.dart';

/// App-level cubit; the state drives `MaterialApp.themeMode` and the locale.
///
/// Changes apply immediately and are persisted in the background; a failed
/// write is logged and the in-memory choice is kept for this session.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit({
    required AppSettings initial,
    required this._updateThemeMode,
    required this._updateLanguage,
    required this._logger,
  }) : super(SettingsState(settings: initial));

  final UpdateThemeMode _updateThemeMode;
  final UpdateLanguage _updateLanguage;
  final Logger _logger;

  Future<void> setThemeMode(AppThemeMode mode) async {
    if (mode == state.settings.themeMode) return;
    emit(state.copyWith(settings: state.settings.copyWith(themeMode: mode)));
    _logIfFailed(await _updateThemeMode(mode));
  }

  Future<void> setLanguage(String languageCode) async {
    if (languageCode == state.settings.languageCode) return;
    emit(
      state.copyWith(
        settings: state.settings.copyWith(languageCode: languageCode),
      ),
    );
    _logIfFailed(await _updateLanguage(languageCode));
  }

  void _logIfFailed(Result<void> result) {
    if (result case Err(:final failure)) {
      _logger.w('Could not persist settings: $failure');
    }
  }
}
