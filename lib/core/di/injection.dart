import 'package:get_it/get_it.dart';

import '../../app/theme/theme_cubit.dart';
import '../../features/quake_feed/data/datasources/quakes_local_data_source.dart';
import '../../features/quake_feed/data/datasources/quakes_remote_data_source.dart';
import '../../features/quake_feed/data/repositories/quake_repository_impl.dart';
import '../../features/quake_feed/domain/repositories/quake_repository.dart';
import '../../features/quake_feed/presentation/cubit/quake_detail_cubit.dart';
import '../../features/quake_feed/presentation/cubit/quake_feed_cubit.dart';
import '../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../features/settings/data/repositories/settings_repository_impl.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../background/notification_service.dart';
import '../background/workmanager_dispatcher.dart';
import '../database/app_database.dart';
import '../database/database_factory.dart';
import '../network/dio_client.dart';

/// Один контейнер на изолят. В фоновых изолятах он пуст — там зависимости
/// собираются вручную, потому что get_it между изолятами не переезжает.
final GetIt getIt = GetIt.instance;

/// Регистрирует всё, что нужно UI-изоляту.
Future<void> configureDependencies() async {
  // Повторный вызов бывает в тестах — второй раз БД не открываем.
  if (getIt.isRegistered<AppDatabase>()) return;

  final database = await openAppDatabase();

  getIt
    ..registerSingleton<AppDatabase>(database)
    ..registerLazySingleton<DioClient>(DioClient.new)
    ..registerLazySingleton<NotificationService>(NotificationService.new)
    // data-слой фичи ленты
    ..registerLazySingleton<QuakesRemoteDataSource>(
      () => UsgsQuakesRemoteDataSource(getIt<DioClient>()),
    )
    ..registerLazySingleton<QuakesLocalDataSource>(
      () => DriftQuakesLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<QuakeRepository>(
      () => QuakeRepositoryImpl(
        remote: getIt<QuakesRemoteDataSource>(),
        local: getIt<QuakesLocalDataSource>(),
      ),
    )
    // data-слой настроек
    ..registerLazySingleton<SettingsLocalDataSource>(
      () => DriftSettingsLocalDataSource(getIt<AppDatabase>()),
    )
    ..registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(getIt<SettingsLocalDataSource>()),
    )
    // кубиты — фабрики, чтобы каждый экран получал свой инстанс
    ..registerFactory<ThemeCubit>(() => ThemeCubit(getIt<SettingsRepository>()))
    ..registerFactory<QuakeFeedCubit>(
      () => QuakeFeedCubit(getIt<QuakeRepository>()),
    )
    ..registerFactoryParam<QuakeDetailCubit, String, void>(
      (quakeId, _) =>
          QuakeDetailCubit(getIt<QuakeRepository>(), quakeId: quakeId),
    )
    ..registerFactory<SettingsCubit>(
      () => SettingsCubit(
        getIt<SettingsRepository>(),
        // Новый интервал поллинга должен начать действовать сразу —
        // перерегистрируем периодическую задачу, а не ждём перезапуска.
        onSaved: (_) => registerBackgroundSync(getIt<SettingsRepository>()),
      ),
    );
}

/// Аккуратно снести контейнер — пригодится в тестах и в `flutter run` с
/// горячим рестартом, где статики переживают перезапуск.
Future<void> resetDependencies() async {
  if (getIt.isRegistered<AppDatabase>()) {
    await getIt<AppDatabase>().close();
  }
  await getIt.reset();
}
