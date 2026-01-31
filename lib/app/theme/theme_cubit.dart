import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/settings/domain/entities/app_settings.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';

/// Тема живёт вне экранов: её слушает корень MaterialApp.
///
/// Своих запросов не делает — просто переизлучает то, что пришло из
/// репозитория настроек, поэтому смена темы в настройках сразу видна везде.
class ThemeCubit extends Cubit<AppThemePreference> {
  ThemeCubit(this._repository) : super(AppSettings.defaults.theme) {
    _subscription = _repository.watchSettings().listen(
      (settings) => emit(settings.theme),
      // БД может отвалиться — это не повод ронять всё приложение:
      // остаёмся на текущей теме, а факт пишем в лог.
      onError: (Object error, StackTrace stackTrace) {
        developer.log(
          'не удалось прочитать тему из настроек',
          name: 'quake_tracker.theme',
          error: error,
          stackTrace: stackTrace,
        );
      },
    );
  }

  final SettingsRepository _repository;
  late final StreamSubscription<AppSettings> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
