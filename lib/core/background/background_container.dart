import 'dart:developer' as developer;

import '../../features/quake_feed/data/datasources/quakes_local_data_source.dart';
import '../../features/quake_feed/data/datasources/quakes_remote_data_source.dart';
import '../../features/quake_feed/data/repositories/quake_repository_impl.dart';
import '../../features/quake_feed/domain/repositories/quake_repository.dart';
import '../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../database/app_database.dart';
import '../database/database_factory.dart';
import '../network/dio_client.dart';
import 'notification_service.dart';

/// Минимальный набор зависимостей, собранный внутри фонового изолята.
///
/// Это отдельный контейнер, а не `get_it`, потому что DI главного изолята в
/// фоне пуст: `get_it` не переезжает между изолятами, и дергать его из FCM-хендлера
/// или workmanager-таска нельзя. Каждый фоновый изолят обязан заново открыть
/// своё соединение с SQLite через [openAppDatabase] и создать свой [DioClient]
/// — инстансы БД и Dio между изолятами не передаются (правило проекта).
///
/// Собранный здесь граф — ровно то, что нужно фону: соединение с БД, репозитории
/// ленты и настроек плюс сервис локальных уведомлений. Никаких стримов наружу
/// из изолята — только разовые вызовы, а UI перечитает данные сам при открытии.
class BackgroundContainer {
  BackgroundContainer._({
    required this.database,
    required this.quakes,
    required this.settings,
    required this.notifications,
  });

  static const String _logName = 'quake_tracker.background';

  final AppDatabase database;
  final QuakeRepository quakes;
  final SettingsRepository settings;
  final NotificationService notifications;

  /// Открывает соединение с БД, создаёт Dio-клиент и собирает репозитории.
  ///
  /// Всё делается заново в текущем изоляте: ничего не приходит извне.
  static Future<BackgroundContainer> create() async {
    final database = await openAppDatabase();
    final dio = DioClient();

    final remote = UsgsQuakesRemoteDataSource(dio);
    final local = DriftQuakesLocalDataSource(database);
    final quakes = QuakeRepositoryImpl(remote: remote, local: local);

    final settingsLocal = DriftSettingsLocalDataSource(database);
    final settings = SettingsRepositoryImpl(settingsLocal);

    return BackgroundContainer._(
      database: database,
      quakes: quakes,
      settings: settings,
      notifications: NotificationService(),
    );
  }

  /// Закрывает соединение с БД. Никогда не бросает — очистка не должна
  /// превращать успешный прогон фоновой задачи в ошибку.
  Future<void> dispose() async {
    try {
      await database.close();
    } catch (error, stackTrace) {
      developer.log(
        'не удалось закрыть БД фонового контейнера',
        name: _logName,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }
}
