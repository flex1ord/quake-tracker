import 'package:equatable/equatable.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/app_settings.dart';

/// Этап загрузки экрана настроек.
///
/// [SettingsStatus.initial] — состояние до первого `start()`, показываем его
/// так же, как загрузку: данных ещё нет, но и ошибки тоже.
enum SettingsStatus { initial, loading, loaded, failure }

/// Заглушка-маркер для [SettingsState.copyWith]: позволяет отличить
/// «аргумент не передали» от «передали null» и честно сбросить ошибку.
const Object _failureNotProvided = Object();

/// Состояние экрана настроек: статус, актуальные настройки и последняя ошибка.
class SettingsState extends Equatable {
  const SettingsState({
    required this.status,
    required this.settings,
    this.failure,
  });

  /// Стартовое состояние: настроек ещё не читали, показываем дефолты.
  const SettingsState.initial()
    : status = SettingsStatus.initial,
      settings = AppSettings.defaults,
      failure = null;

  final SettingsStatus status;
  final AppSettings settings;
  final Failure? failure;

  /// [failure] по умолчанию остаётся прежним, но `copyWith(failure: null)`
  /// явно его сбрасывает — после успешного сохранения снэкбар больше не нужен.
  SettingsState copyWith({
    SettingsStatus? status,
    AppSettings? settings,
    Object? failure = _failureNotProvided,
  }) {
    return SettingsState(
      status: status ?? this.status,
      settings: settings ?? this.settings,
      failure: identical(failure, _failureNotProvided)
          ? this.failure
          : failure as Failure?,
    );
  }

  @override
  List<Object?> get props => [status, settings, failure];
}
