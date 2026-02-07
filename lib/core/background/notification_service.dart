import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../features/quake_feed/domain/entities/quake_earthquake.dart';
import '../../shared/extensions/date_time_x.dart';

/// Обёртка над `flutter_local_notifications` для показа алертов о сильных
/// землетрясениях.
///
/// Сервис живёт и в UI-изоляте (регистрируется в `get_it`), и в фоновых
/// изолятах (FCM / workmanager), где его создаёт [BackgroundContainer].
/// Плагин уведомлений инициализируется отдельно в каждом изоляте, поэтому
/// `init()` идемпотентен и сам защищён от повторного вызова.
class NotificationService {
  NotificationService();

  /// Флаг защищает от повторной инициализации плагина: в фоне и на UI
  /// `init()` могут дёрнуть несколько раз подряд.
  bool _initialized = false;

  static const String _channelId = 'quake_alerts';
  static const String _channelName = 'Сильные землетрясения';
  static const String _channelDescription =
      'Алерты о землетрясениях выше заданного порога магнитуды';
  static const String _logName = 'quake_tracker.notifications';

  /// Инициализирует плагин и запрашивает разрешения на уведомления.
  ///
  /// Идемпотентно и никогда не бросает: любую ошибку логируем и продолжаем
  /// жить без уведомлений. На платформах без поддержки (десктоп, веб) — no-op.
  Future<void> init() async {
    if (_initialized) return;
    // Флаг ставим сразу, чтобы повторный вызов не проинициализировал плагин
    // дважды даже после провала первого раза.
    _initialized = true;

    try {
      if (Platform.isAndroid) {
        await _initAndroid();
      } else if (Platform.isIOS) {
        await _initIos();
      } else {
        developer.log(
          'уведомления на этой платформе не поддерживаются, пропускаем',
          name: _logName,
        );
      }
    } catch (error, stackTrace) {
      developer.log(
        'не удалось инициализировать уведомления',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _initAndroid() async {
    final plugin = FlutterLocalNotificationsPlugin();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    );
    await plugin.initialize(settings: settings);
    await plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> _initIos() async {
    final plugin = FlutterLocalNotificationsPlugin();
    const settings = InitializationSettings(
      iOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      ),
    );
    await plugin.initialize(settings: settings);
    await plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// Показывает локальное уведомление об одном землетрясении.
  ///
  /// Не бросает: любую ошибку ловим и логируем. Лениво инициализирует плагин,
  /// если `init()` ещё не вызывался (актуально для фоновых изолятов).
  Future<void> showQuakeAlert(QuakeEarthquake quake) async {
    try {
      await init();

      final title =
          'M${quake.magnitude?.toStringAsFixed(1) ?? '?'}'
          ' — ${quake.place}';
      final body =
          '${quake.time.shortStamp()} · глубина '
          '${quake.depthKm.toStringAsFixed(1)} км';

      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      );

      await FlutterLocalNotificationsPlugin().show(
        id: quake.id.hashCode,
        title: title,
        body: body,
        notificationDetails: details,
        payload: quake.id,
      );
    } catch (error, stackTrace) {
      developer.log(
        'не удалось показать уведомление о ${quake.id}',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
