import '../entities/app_settings.dart';

/// Контракт хранения настроек. Реализация живёт в data-слое и ходит в Drift.
abstract interface class SettingsRepository {
  /// Реактивные настройки: как только что-то поменяли, стрим отдаёт новое.
  Stream<AppSettings> watchSettings();

  /// Разовое чтение — нужно фоновым изолятам, где стримы не нужны.
  Future<AppSettings> loadSettings();

  Future<void> saveSettings(AppSettings settings);
}
