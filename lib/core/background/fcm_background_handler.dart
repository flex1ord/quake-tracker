import 'dart:developer' as developer;
import 'dart:ui';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';

import 'background_container.dart';

/// Обработчик фоновых FCM-сообщений (data-пуши).
///
/// Должен быть top-level функцией с `@pragma('vm:entry-point')`, иначе
/// release-сборка вырежет его из дерева вызовов, и `main.dart` получит пустой
/// колбэк. Регистрируется в `main.dart` через
/// `FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler)`.
///
/// Ожидаемый формат `message.data`:
/// - `quake_id` (String, обязателен) — идентификатор события;
/// - `magnitude` / `place` — опциональные подсказки, не используются напрямую.
///
/// Хендлер никогда не бросает наружу: если пуш-обработчик падает, платформа
/// считает сообщение сломанным. Поэтому весь код обёрнут в try/catch/finally,
/// а контейнер гарантированно закрывается.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  BackgroundContainer? container;
  try {
    // Плагины в фоновом изоляте доступны только после этих двух вызовов,
    // причём `DartPluginRegistrant.ensureInitialized()` обязан идти до любого
    // обращения к плагинам (firebase, notifications, path_provider и т.д.).
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    container = await BackgroundContainer.create();
    final settings = await container.settings.loadSettings();

    if (!settings.alertsEnabled) {
      developer.log(
        'уведомления выключены в настройках, пуш проигнорирован',
        name: _logName,
      );
      return;
    }

    final data = message.data;
    final quakeId = data['quake_id'];
    if (quakeId is! String || quakeId.isEmpty) {
      developer.log('в пушe нет quake_id, нечего показывать', name: _logName);
      return;
    }

    // При промахе кэша репозиторий сам сходит в сеть за деталкой события.
    final quake = await container.quakes.quakeById(quakeId);

    if ((quake.magnitude ?? 0) < settings.alertMinMagnitude) {
      developer.log(
        'магнитуда ${quake.magnitude} ниже порога '
        '${settings.alertMinMagnitude}, пуш проигнорирован',
        name: _logName,
      );
      return;
    }

    await container.notifications.showQuakeAlert(quake);
  } catch (error, stackTrace) {
    developer.log(
      'фоновый FCM-хендлер упал',
      name: _logName,
      error: error,
      stackTrace: stackTrace,
    );
  } finally {
    await container?.dispose();
  }
}

const String _logName = 'quake_tracker.background';
