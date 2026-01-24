import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure_mapper.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';
import 'settings_state.dart';

/// Кубит экрана настроек.
///
/// Сеттеры работают оптимистично: значение применяется в состоянии сразу,
/// чтобы интерфейс не ждал диск, а при ошибке сохранения откатывается назад
/// и кладёт ошибку в состояние — экран покажет снэкбар.
class SettingsCubit extends Cubit<SettingsState> {
  /// [onSaved] зовётся после успешного сохранения — DI подсовывает сюда
  /// перерегистрацию фоновой задачи, чтобы новый интервал поллинга начал
  /// действовать сразу, а не после перезапуска приложения.
  SettingsCubit(this._repository, {this.onSaved})
    : super(const SettingsState.initial());

  final SettingsRepository _repository;

  /// Хук на успешное сохранение. Публичный, чтобы его можно было передать
  /// initializing-формалом; менять его снаружи всё равно незачем.
  final Future<void> Function(AppSettings settings)? onSaved;

  /// Читает настройки из репозитория: `loading -> loaded` либо `failure`.
  Future<void> start() async {
    emit(state.copyWith(status: SettingsStatus.loading, failure: null));

    try {
      final settings = await _repository.loadSettings();
      if (isClosed) return;
      emit(SettingsState(status: SettingsStatus.loaded, settings: settings));
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          failure: mapExceptionToFailure(error),
        ),
      );
    }
  }

  /// Включает или выключает локальные уведомления о событиях.
  Future<void> setAlertsEnabled(bool value) {
    return _apply(state.settings.copyWith(alertsEnabled: value));
  }

  /// Меняет порог магнитуды, округляя до десятых, как на слайдере.
  Future<void> setAlertMagnitude(double value) {
    final rounded = (value * 10).roundToDouble() / 10;
    final clamped = rounded
        .clamp(AppSettings.minAlertMagnitude, AppSettings.maxAlertMagnitude)
        .toDouble();

    return _apply(state.settings.copyWith(alertMinMagnitude: clamped));
  }

  /// Меняет интервал фоновой синхронизации из списка допустимых.
  Future<void> setPollInterval(Duration value) {
    return _apply(state.settings.copyWith(pollInterval: value));
  }

  /// Меняет предпочтение по теме; подхватит его `ThemeCubit` через стрим.
  Future<void> setTheme(AppThemePreference value) {
    return _apply(state.settings.copyWith(theme: value));
  }

  /// Общий путь для сеттеров: применить -> сохранить -> откатить при ошибке.
  Future<void> _apply(AppSettings next) async {
    final previous = state.settings;
    if (next == previous) return;

    emit(state.copyWith(settings: next, failure: null));

    try {
      await _repository.saveSettings(next);
      if (isClosed) return;

      // Частоту поллинга надо перерегистрировать, иначе задача продолжит
      // работать по старому расписанию до следующего запуска приложения.
      final onSaved = this.onSaved;
      if (onSaved != null && next.pollInterval != previous.pollInterval) {
        unawaited(onSaved(next));
      }
    } catch (error) {
      if (isClosed) return;
      final failure = mapExceptionToFailure(error);

      // Пока сохраняли, пользователь мог двинуть слайдер ещё раз: тогда
      // откат к [previous] показал бы ему устаревшее значение. В этом случае
      // только сообщаем об ошибке, значение оставляем последнее.
      if (state.settings != next) {
        emit(state.copyWith(failure: failure));
        return;
      }

      emit(state.copyWith(settings: previous, failure: failure));
    }
  }
}
