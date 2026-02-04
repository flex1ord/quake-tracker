import 'dart:developer' as developer;
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/background/fcm_background_handler.dart';
import 'core/background/notification_service.dart';
import 'core/background/workmanager_dispatcher.dart';
import 'core/di/injection.dart';
import 'features/settings/domain/repositories/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await configureDependencies();
  await _initBackground();

  runApp(const QuakeTrackerApp());
}

/// FCM и периодический поллинг — только для мобилок.
///
/// Инициализации разделены намеренно: `google-services.json` в репозитории
/// нет и не будет, поэтому реальный старт Firebase на чистой машине падает.
/// Без этого разделения фоновая синхронизация не регистрировалась бы вообще,
/// хотя от пушей она не зависит.
Future<void> _initBackground() async {
  if (!(Platform.isAndroid || Platform.isIOS)) return;

  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await getIt<NotificationService>().init();
  } catch (error, stackTrace) {
    developer.log(
      'FCM не поднялся, живём без пушей',
      name: 'quake_tracker',
      error: error,
      stackTrace: stackTrace,
    );
  }

  try {
    await registerBackgroundSync(getIt<SettingsRepository>());
  } catch (error, stackTrace) {
    developer.log(
      'фоновый поллинг не зарегистрировался',
      name: 'quake_tracker',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
