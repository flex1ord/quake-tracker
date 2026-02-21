import 'dart:async';

import 'package:drift/drift.dart' hide isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:quake_tracker/core/database/app_database.dart';
import 'package:quake_tracker/core/database/database_factory.dart';
import 'package:quake_tracker/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:quake_tracker/features/settings/domain/entities/app_settings.dart';

void main() {
  late AppDatabase db;
  late DriftSettingsLocalDataSource dataSource;

  setUp(() {
    db = openInMemoryDatabase();
    dataSource = DriftSettingsLocalDataSource(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('чистая БД отдаёт дефолты, а не null и не исключение', () async {
    final settings = await dataSource.load();

    expect(settings, AppSettings.defaults);
  });

  test('чистая БД: watch сразу отдаёт дефолты', () async {
    expect(await dataSource.watch().first, AppSettings.defaults);
  });

  test('round-trip всех полей', () async {
    const settings = AppSettings(
      alertsEnabled: false,
      alertMinMagnitude: 6.5,
      pollInterval: Duration(minutes: 180),
      theme: AppThemePreference.dark,
    );

    await dataSource.save(settings);

    expect(await dataSource.load(), settings);
  });

  for (final theme in AppThemePreference.values) {
    test('round-trip темы ${theme.name}', () async {
      await dataSource.save(AppSettings.defaults.copyWith(theme: theme));

      final loaded = await dataSource.load();
      expect(loaded.theme, theme);
    });
  }

  test('round-trip интервалов поллинга из допустимых', () async {
    for (final interval in AppSettings.pollIntervalOptions) {
      await dataSource.save(
        AppSettings.defaults.copyWith(pollInterval: interval),
      );

      final loaded = await dataSource.load();
      expect(loaded.pollInterval, interval, reason: 'интервал $interval');
    }
  });

  test('неизвестный themeMode в базе трактуется как системная тема', () async {
    // 99 в enum нет: так выглядела бы строка после ручной правки файла.
    await db.settingsDao.save(
      const AppSettingsRowsCompanion(themeMode: Value(99)),
    );

    final settings = await dataSource.load();

    expect(settings.theme, AppThemePreference.system);
  });

  test('магнитуда ниже минимума клампится в 1.0', () async {
    await dataSource.save(
      AppSettings.defaults.copyWith(alertMinMagnitude: 0.0),
    );

    final settings = await dataSource.load();
    expect(settings.alertMinMagnitude, AppSettings.minAlertMagnitude);
    expect(settings.alertMinMagnitude, 1.0);
  });

  test('магнитуда выше максимума клампится в 9.0', () async {
    await dataSource.save(
      AppSettings.defaults.copyWith(alertMinMagnitude: 42.0),
    );

    final settings = await dataSource.load();
    expect(settings.alertMinMagnitude, AppSettings.maxAlertMagnitude);
    expect(settings.alertMinMagnitude, 9.0);
  });

  test('watch отдаёт сохранённое значение после save', () async {
    const saved = AppSettings(
      alertsEnabled: false,
      alertMinMagnitude: 7.0,
      pollInterval: Duration(hours: 6),
      theme: AppThemePreference.light,
    );

    final values = <AppSettings>[];
    final firstEmitted = Completer<void>();
    final savedEmitted = Completer<AppSettings>();

    final subscription = dataSource.watch().listen((settings) {
      values.add(settings);
      if (!firstEmitted.isCompleted) firstEmitted.complete();
      if (values.length >= 2 && !savedEmitted.isCompleted) {
        savedEmitted.complete(settings);
      }
    });
    addTearDown(subscription.cancel);

    await firstEmitted.future.timeout(const Duration(seconds: 5));
    expect(values.first, AppSettings.defaults);

    await dataSource.save(saved);

    final emitted = await savedEmitted.future.timeout(
      const Duration(seconds: 5),
    );

    expect(emitted, saved);
    expect(values.last, saved);
  });

  test('пересохранение не создаёт вторую строку', () async {
    await dataSource.save(
      AppSettings.defaults.copyWith(alertMinMagnitude: 5.0),
    );
    await dataSource.save(
      AppSettings.defaults.copyWith(alertMinMagnitude: 7.5),
    );

    final rows = await db.select(db.appSettingsRows).get();

    expect(rows.length, 1);
    expect(rows.single.id, 1);
    expect((await dataSource.load()).alertMinMagnitude, 7.5);
  });
}
