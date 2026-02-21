import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quake_tracker/core/error/exceptions.dart';
import 'package:quake_tracker/core/error/failure.dart';
import 'package:quake_tracker/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:quake_tracker/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:quake_tracker/features/settings/domain/entities/app_settings.dart';

class MockSettingsLocalDataSource extends Mock
    implements SettingsLocalDataSource {}

void main() {
  late MockSettingsLocalDataSource local;
  late SettingsRepositoryImpl repository;

  const settings = AppSettings(
    alertsEnabled: false,
    alertMinMagnitude: 6.0,
    pollInterval: Duration(minutes: 60),
    theme: AppThemePreference.dark,
  );

  setUpAll(() {
    registerFallbackValue(AppSettings.defaults);
  });

  setUp(() {
    local = MockSettingsLocalDataSource();
    repository = SettingsRepositoryImpl(local);
  });

  group('loadSettings', () {
    test('делегирует чтение в datasource', () async {
      when(() => local.load()).thenAnswer((_) async => settings);

      expect(await repository.loadSettings(), settings);
      verify(() => local.load()).called(1);
    });

    test('CacheException маппится в CacheFailure', () async {
      when(() => local.load()).thenThrow(const CacheException('не читается'));

      await expectLater(
        repository.loadSettings(),
        throwsA(
          isA<CacheFailure>().having(
            (f) => f.message,
            'message',
            'не читается',
          ),
        ),
      );
    });

    test('неизвестная ошибка маппится в UnknownFailure', () async {
      when(() => local.load()).thenThrow(StateError('совсем странно'));

      await expectLater(
        repository.loadSettings(),
        throwsA(
          isA<UnknownFailure>().having(
            (f) => f.message,
            'message',
            contains('совсем странно'),
          ),
        ),
      );
    });
  });

  group('saveSettings', () {
    test('делегирует запись в datasource', () async {
      when(() => local.save(any())).thenAnswer((_) async {});

      await repository.saveSettings(settings);

      verify(() => local.save(settings)).called(1);
    });

    test('CacheException маппится в CacheFailure', () async {
      when(() => local.save(any()))
          .thenThrow(const CacheException('диск переполнен'));

      await expectLater(
        repository.saveSettings(settings),
        throwsA(
          isA<CacheFailure>().having(
            (f) => f.message,
            'message',
            'диск переполнен',
          ),
        ),
      );
      verify(() => local.save(settings)).called(1);
    });
  });

  group('watchSettings', () {
    test('делегирует поток из datasource', () async {
      when(() => local.watch())
          .thenAnswer((_) => Stream<AppSettings>.value(settings));

      await expectLater(repository.watchSettings(), emits(settings));
      verify(() => local.watch()).called(1);
    });

    test('пропускает все значения потока', () async {
      final values = [
        AppSettings.defaults,
        settings,
        settings.copyWith(theme: AppThemePreference.light),
      ];
      when(() => local.watch())
          .thenAnswer((_) => Stream<AppSettings>.fromIterable(values));

      await expectLater(repository.watchSettings(), emitsInOrder(values));
    });

    test('ошибка стрима маппится в Failure', () async {
      when(() => local.watch()).thenAnswer(
        (_) => Stream<AppSettings>.error(const CacheException('стрим упал')),
      );

      await expectLater(
        repository.watchSettings(),
        emitsError(
          isA<CacheFailure>().having((f) => f.message, 'message', 'стрим упал'),
        ),
      );
    });
  });
}
