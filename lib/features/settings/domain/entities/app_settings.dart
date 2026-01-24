import 'package:equatable/equatable.dart';

/// Тема оформления, как её выбирает пользователь.
///
/// Домен не знает про Flutter, поэтому строкой зашит не `ThemeMode`, а наш enum.
enum AppThemePreference {
  system('Как в системе'),
  light('Светлая'),
  dark('Тёмная');

  const AppThemePreference(this.label);

  final String label;
}

/// Настройки приложения одной иммутабельной сущностью.
class AppSettings extends Equatable {
  const AppSettings({
    this.alertsEnabled = true,
    this.alertMinMagnitude = defaultAlertMagnitude,
    this.pollInterval = defaultPollInterval,
    this.theme = AppThemePreference.system,
  });

  /// То, с чем приложение стартует на чистой установке.
  static const AppSettings defaults = AppSettings();

  static const double defaultAlertMagnitude = 4.5;
  static const Duration defaultPollInterval = Duration(minutes: 30);

  /// Допустимые интервалы поллинга — по ним строится выбор в настройках.
  static const List<Duration> pollIntervalOptions = [
    Duration(minutes: 15),
    Duration(minutes: 30),
    Duration(minutes: 60),
    Duration(minutes: 180),
    Duration(minutes: 360),
  ];

  /// Слабые события неинтересны даже в пушах — ниже 1.0 смысла нет.
  static const double minAlertMagnitude = 1.0;
  static const double maxAlertMagnitude = 9.0;

  final bool alertsEnabled;
  final double alertMinMagnitude;
  final Duration pollInterval;
  final AppThemePreference theme;

  AppSettings copyWith({
    bool? alertsEnabled,
    double? alertMinMagnitude,
    Duration? pollInterval,
    AppThemePreference? theme,
  }) {
    return AppSettings(
      alertsEnabled: alertsEnabled ?? this.alertsEnabled,
      alertMinMagnitude: alertMinMagnitude ?? this.alertMinMagnitude,
      pollInterval: pollInterval ?? this.pollInterval,
      theme: theme ?? this.theme,
    );
  }

  @override
  List<Object?> get props => [
    alertsEnabled,
    alertMinMagnitude,
    pollInterval,
    theme,
  ];
}
