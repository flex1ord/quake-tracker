import 'dart:developer' as developer;
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../../features/quake_feed/domain/entities/quake_filter.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import 'background_container.dart';

const String _logName = 'quake_tracker.background';

/// Уникальное имя периодической задачи workmanager.
///
/// По нему iOS сверяет идентификатор из `BGTaskSchedulerPermittedIdentifiers`
/// в Info.plist, а Android отличает нашу задачу от прочих.
const String _uniqueName = 'quake_feed_sync';

/// Имя задачи, которое приходит в [callbackDispatcher] при запуске.
const String _taskName = 'quake_sync';

/// Точка входа фонового изолята workmanager.
///
/// Обязательно top-level с `@pragma('vm:entry-point')`, иначе release-сборка
/// вырежет функцию. Внутри — `Workmanager().executeTask`, который запускает
/// синхронизацию фида USGS и показывает до трёх уведомлений о свежих сильных
/// событиях. Возвращаем `true` при успехе и `false` при ошибке — работу
/// ретраить решает сам workmanager, наружу ничего не бросаем.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    BackgroundContainer? container;
    try {
      WidgetsFlutterBinding.ensureInitialized();
      DartPluginRegistrant.ensureInitialized();

      container = await BackgroundContainer.create();
      final settings = await container.settings.loadSettings();

      // Синхронизируем суточный фид целиком, без фильтра по магнитуде:
      // кэш нужен UI целиком, а отбор «сильных» делаем ниже уже в памяти.
      await container.quakes.syncFeed(
        const QuakeFilter(period: QuakePeriod.day),
      );

      // Водяной знак уведомлений: до какого момента мы уже отчитались.
      // Он двигается каждый прогон, поэтому одно и то же землетрясение не
      // звенит в уведомлениях по кругу каждые полчаса.
      final now = DateTime.now().toUtc();
      final notifiedAt = await container.database.settingsDao
          .readLastNotifiedAt();
      // На самом первом прогоне историю за сутки пользователю не вываливаем.
      final since = notifiedAt ?? now.subtract(const Duration(hours: 1));
      await container.database.settingsDao.writeLastNotifiedAt(now);

      // Уведомления выключены — синхронизацию всё равно сделали, просто
      // без алертов.
      if (!settings.alertsEnabled) {
        return true;
      }

      // Лента уже отсортирована «сначала свежие», поэтому после отбора по
      // времени и по порогу магнитуды первые три события и будут самыми
      // свежими сильными.
      const filter = QuakeFilter(period: QuakePeriod.day);
      final quakes = await container.quakes.watchQuakes(filter).first;

      final fresh = quakes
          .where((quake) => !quake.time.isBefore(since))
          .where(
            (quake) => (quake.magnitude ?? 0) >= settings.alertMinMagnitude,
          )
          .take(_maxNotificationsPerRun);

      for (final quake in fresh) {
        await container.notifications.showQuakeAlert(quake);
      }

      return true;
    } catch (error, stackTrace) {
      developer.log(
        'фоновый таск $_taskName упал',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    } finally {
      await container?.dispose();
    }
  });
}

/// Сколько уведомлений максимум показываем за один прогон поллинга.
const int _maxNotificationsPerRun = 3;

/// Регистрирует периодическую задачу синхронизации под текущие настройки.
///
/// Вызывается из `main.dart`. Оборачиваем в try/catch: на десктопе или без
/// корректной конфигурации Firebase/платформы регистрация может упасть, но
/// приложение не должно из-за этого страдать.
Future<void> registerBackgroundSync(SettingsRepository settings) async {
  try {
    final appSettings = await settings.loadSettings();

    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().registerPeriodicTask(
      _uniqueName,
      _taskName,
      frequency: appSettings.pollInterval,
      initialDelay: const Duration(minutes: 15),
      constraints: Constraints(networkType: NetworkType.connected),
      // `update` меняет конфигурацию существующей задачи, не сбрасывая её
      // расписание и не отменяя запущенный воркер (в отличие от `replace`).
      existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
    );

    developer.log(
      'зарегистрирован периодический поллинг, частота '
      '${appSettings.pollInterval.inMinutes} мин',
      name: _logName,
    );
  } catch (error, stackTrace) {
    developer.log(
      'не удалось зарегистрировать фоновую синхронизацию',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
