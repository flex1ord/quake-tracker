import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quake_tracker/core/error/exceptions.dart';
import 'package:quake_tracker/core/error/failure.dart';
import 'package:quake_tracker/features/settings/domain/entities/app_settings.dart';
import 'package:quake_tracker/features/settings/domain/repositories/settings_repository.dart';
import 'package:quake_tracker/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:quake_tracker/features/settings/presentation/cubit/settings_state.dart';

class MockSettingsRepository extends Mock implements SettingsRepository {}

void main() {
  late MockSettingsRepository repository;

  // Не дефолтные настройки: так видно, что экран рисует именно то, что
  // прочитали из репозитория, а не константу.
  const stored = AppSettings(
    alertsEnabled: false,
    alertMinMagnitude: 5.5,
    pollInterval: Duration(hours: 1),
    theme: AppThemePreference.dark,
  );

  final alertsOn = stored.copyWith(alertsEnabled: true);
  final lightTheme = stored.copyWith(theme: AppThemePreference.light);
  final poll15 = stored.copyWith(pollInterval: const Duration(minutes: 15));
  final magnitude45 = stored.copyWith(alertMinMagnitude: 4.5);
  final magnitudeMin = stored.copyWith(
    alertMinMagnitude: AppSettings.minAlertMagnitude,
  );
  final magnitudeMax = stored.copyWith(
    alertMinMagnitude: AppSettings.maxAlertMagnitude,
  );

  const loading = SettingsState(
    status: SettingsStatus.loading,
    settings: AppSettings.defaults,
  );

  SettingsState loaded([AppSettings settings = stored]) {
    return SettingsState(status: SettingsStatus.loaded, settings: settings);
  }

  setUpAll(() {
    registerFallbackValue(AppSettings.defaults);
    registerFallbackValue(Duration.zero);
  });

  setUp(() {
    repository = MockSettingsRepository();
  });

  group('start', () {
    blocTest<SettingsCubit, SettingsState>(
      'сначала loading, потом loaded с настройками из репозитория',
      build: () {
        when(() => repository.loadSettings()).thenAnswer((_) async => stored);
        return SettingsCubit(repository);
      },
      act: (cubit) => cubit.start(),
      expect: () => [loading, loaded()],
      verify: (_) => verify(() => repository.loadSettings()).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'ошибка чтения переводит экран в failure',
      build: () {
        when(() => repository.loadSettings())
            .thenThrow(const CacheException('база не открылась'));
        return SettingsCubit(repository);
      },
      act: (cubit) => cubit.start(),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.status,
          'status',
          SettingsStatus.loading,
        ),
        isA<SettingsState>()
            .having((s) => s.status, 'status', SettingsStatus.failure)
            .having((s) => s.failure, 'failure', isA<CacheFailure>())
            .having(
              (s) => s.failure?.message,
              'failure.message',
              'база не открылась',
            ),
      ],
    );
  });

  group('оптимистичные сеттеры', () {
    blocTest<SettingsCubit, SettingsState>(
      'setAlertsEnabled: состояние меняется сразу и вызывает save',
      build: () {
        when(() => repository.loadSettings()).thenAnswer((_) async => stored);
        when(() => repository.saveSettings(any())).thenAnswer((_) async {});
        return SettingsCubit(repository);
      },
      act: (cubit) async {
        await cubit.start();
        await cubit.setAlertsEnabled(true);
      },
      expect: () => [loading, loaded(), loaded(alertsOn)],
      verify: (_) => verify(() => repository.saveSettings(alertsOn)).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'setTheme: состояние меняется сразу и вызывает save',
      build: () {
        when(() => repository.loadSettings()).thenAnswer((_) async => stored);
        when(() => repository.saveSettings(any())).thenAnswer((_) async {});
        return SettingsCubit(repository);
      },
      act: (cubit) async {
        await cubit.start();
        await cubit.setTheme(AppThemePreference.light);
      },
      expect: () => [loading, loaded(), loaded(lightTheme)],
      verify: (_) =>
          verify(() => repository.saveSettings(lightTheme)).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'setPollInterval: состояние меняется сразу и вызывает save',
      build: () {
        when(() => repository.loadSettings()).thenAnswer((_) async => stored);
        when(() => repository.saveSettings(any())).thenAnswer((_) async {});
        return SettingsCubit(repository);
      },
      act: (cubit) async {
        await cubit.start();
        await cubit.setPollInterval(const Duration(minutes: 15));
      },
      expect: () => [loading, loaded(), loaded(poll15)],
      verify: (_) => verify(() => repository.saveSettings(poll15)).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'повторная установка того же значения не пишет на диск',
      build: () => SettingsCubit(repository),
      act: (cubit) async {
        // В стартовом состоянии уже true и system — менять нечего.
        await cubit.setAlertsEnabled(true);
        await cubit.setTheme(AppThemePreference.system);
      },
      expect: () => const <SettingsState>[],
      verify: (_) => verifyNever(() => repository.saveSettings(any())),
    );
  });

  group('setAlertMagnitude', () {
    blocTest<SettingsCubit, SettingsState>(
      'округляет 4.47 до 4.5',
      build: () {
        when(() => repository.loadSettings()).thenAnswer((_) async => stored);
        when(() => repository.saveSettings(any())).thenAnswer((_) async {});
        return SettingsCubit(repository);
      },
      act: (cubit) async {
        await cubit.start();
        await cubit.setAlertMagnitude(4.47);
      },
      expect: () => [loading, loaded(), loaded(magnitude45)],
      verify: (_) =>
          verify(() => repository.saveSettings(magnitude45)).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'клампит 0.0 в минимум 1.0',
      build: () {
        when(() => repository.loadSettings()).thenAnswer((_) async => stored);
        when(() => repository.saveSettings(any())).thenAnswer((_) async {});
        return SettingsCubit(repository);
      },
      act: (cubit) async {
        await cubit.start();
        await cubit.setAlertMagnitude(0.0);
      },
      expect: () => [loading, loaded(), loaded(magnitudeMin)],
      verify: (_) =>
          verify(() => repository.saveSettings(magnitudeMin)).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'клампит 42.0 в максимум 9.0',
      build: () {
        when(() => repository.loadSettings()).thenAnswer((_) async => stored);
        when(() => repository.saveSettings(any())).thenAnswer((_) async {});
        return SettingsCubit(repository);
      },
      act: (cubit) async {
        await cubit.start();
        await cubit.setAlertMagnitude(42.0);
      },
      expect: () => [loading, loaded(), loaded(magnitudeMax)],
      verify: (_) =>
          verify(() => repository.saveSettings(magnitudeMax)).called(1),
    );
  });

  group('ошибка сохранения', () {
    const saveFailure = CacheFailure('диск переполнен');

    blocTest<SettingsCubit, SettingsState>(
      'значение откатывается, failure заполнен, статус остаётся loaded',
      build: () {
        when(() => repository.loadSettings()).thenAnswer((_) async => stored);
        when(() => repository.saveSettings(any())).thenThrow(saveFailure);
        return SettingsCubit(repository);
      },
      act: (cubit) async {
        await cubit.start();
        await cubit.setAlertsEnabled(true);
      },
      expect: () => [
        loading,
        loaded(),
        // Оптимистично применили...
        loaded(alertsOn),
        // ...и откатили, потому что диск не принял запись.
        SettingsState(
          status: SettingsStatus.loaded,
          settings: stored,
          failure: saveFailure,
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'откат не сбрасывает остальные настройки',
      build: () {
        when(() => repository.loadSettings()).thenAnswer((_) async => stored);
        when(() => repository.saveSettings(any())).thenThrow(saveFailure);
        return SettingsCubit(repository);
      },
      act: (cubit) async {
        await cubit.start();
        await cubit.setTheme(AppThemePreference.light);
      },
      verify: (_) =>
          verify(() => repository.saveSettings(lightTheme)).called(1),
      expect: () => [
        loading,
        loaded(),
        loaded(lightTheme),
        SettingsState(
          status: SettingsStatus.loaded,
          settings: stored.copyWith(theme: AppThemePreference.dark),
          failure: saveFailure,
        ),
      ],
    );
  });
}
