import 'dart:async';

import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/app_settings.dart';

/// Локальный источник настроек: одна строка в Drift и никакой сети.
abstract interface class SettingsLocalDataSource {
  /// Реактивные настройки: изменение строки сразу прилетает подписчику.
  Stream<AppSettings> watch();

  /// Разовое чтение — пригодится фоновым изолятам и старту экрана.
  Future<AppSettings> load();

  /// Полная перезапись единственной строки настроек.
  Future<void> save(AppSettings settings);
}

/// Реализация поверх [AppDatabase].
///
/// Строку с `id = 1` держит `SettingsDao`, поэтому здесь только маппинг
/// «строка <-> сущность» и упаковка ошибок SQLite в [CacheException].
class DriftSettingsLocalDataSource implements SettingsLocalDataSource {
  DriftSettingsLocalDataSource(this._db);

  final AppDatabase _db;

  @override
  Stream<AppSettings> watch() {
    return _db.settingsDao
        .watch()
        .map(_toEntity)
        .transform(
          StreamTransformer<AppSettings, AppSettings>.fromHandlers(
            handleError: (error, stackTrace, sink) => sink.addError(
              CacheException('Не удалось прочитать настройки: $error'),
              stackTrace,
            ),
          ),
        );
  }

  @override
  Future<AppSettings> load() async {
    try {
      return _toEntity(await _db.settingsDao.load());
    } catch (error) {
      throw CacheException('Не удалось прочитать настройки: $error');
    }
  }

  @override
  Future<void> save(AppSettings settings) async {
    try {
      await _db.settingsDao.save(_toCompanion(settings));
    } catch (error) {
      throw CacheException('Не удалось сохранить настройки: $error');
    }
  }

  /// Строки ещё нет (чистая установка, гонка при старте) — отдаём дефолты,
  /// а не null и не исключение: экран настроек обязан открыться.
  AppSettings _toEntity(AppSettingsRow? row) {
    if (row == null) return AppSettings.defaults;

    return AppSettings(
      alertsEnabled: row.alertsEnabled,
      alertMinMagnitude: row.alertMinMagnitude
          .clamp(AppSettings.minAlertMagnitude, AppSettings.maxAlertMagnitude)
          .toDouble(),
      pollInterval: Duration(minutes: row.pollIntervalMinutes),
      theme: _themeFromMode(row.themeMode),
    );
  }

  /// `id` не задаём — его подставляет dao, остальные поля пишем явно.
  ///
  /// Магнитуду клампим и на записи: читатель, который возьмёт строку из DAO
  /// напрямую (фоновый изолят), не должен увидеть 0.0 или 42.0.
  AppSettingsRowsCompanion _toCompanion(AppSettings settings) {
    return AppSettingsRowsCompanion(
      alertsEnabled: Value(settings.alertsEnabled),
      alertMinMagnitude: Value(
        settings.alertMinMagnitude
            .clamp(AppSettings.minAlertMagnitude, AppSettings.maxAlertMagnitude)
            .toDouble(),
      ),
      pollIntervalMinutes: Value(settings.pollInterval.inMinutes),
      themeMode: Value(_themeMode(settings.theme)),
    );
  }

  /// Неизвестное значение в базе (старая схема, ручная правка файла) — не
  /// повод падать, просто показываем системную тему.
  AppThemePreference _themeFromMode(int mode) {
    return switch (mode) {
      1 => AppThemePreference.light,
      2 => AppThemePreference.dark,
      _ => AppThemePreference.system,
    };
  }

  int _themeMode(AppThemePreference theme) {
    return switch (theme) {
      AppThemePreference.system => 0,
      AppThemePreference.light => 1,
      AppThemePreference.dark => 2,
    };
  }
}
