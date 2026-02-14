import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:quake_tracker/core/error/exceptions.dart';
import 'package:quake_tracker/core/error/failure.dart';
import 'package:quake_tracker/features/quake_feed/data/datasources/quakes_local_data_source.dart';
import 'package:quake_tracker/features/quake_feed/data/datasources/quakes_remote_data_source.dart';
import 'package:quake_tracker/features/quake_feed/data/repositories/quake_repository_impl.dart';
import 'package:quake_tracker/features/quake_feed/domain/entities/quake_earthquake.dart';
import 'package:quake_tracker/features/quake_feed/domain/entities/quake_filter.dart';

import '../../fixtures/quake_fixtures.dart';

class MockQuakesRemoteDataSource extends Mock
    implements QuakesRemoteDataSource {}

class MockQuakesLocalDataSource extends Mock implements QuakesLocalDataSource {}

void main() {
  late MockQuakesRemoteDataSource remote;
  late MockQuakesLocalDataSource local;
  late QuakeRepositoryImpl repository;

  final quake = makeQuake();
  final anotherQuake = makeQuake(
    id: 'us6000abcd',
    place: '70 km N of Yakutat, Alaska',
    magnitude: 2.8,
  );

  setUp(() {
    remote = MockQuakesRemoteDataSource();
    local = MockQuakesLocalDataSource();
    repository = QuakeRepositoryImpl(remote: remote, local: local);
  });

  tearDown(() {
    reset(remote);
    reset(local);
  });

  group('syncFeed', () {
    test('возвращает число событий и пишет их в кэш', () async {
      when(() => remote.fetchFeed(QuakePeriod.day))
          .thenAnswer((_) async => [quake, anotherQuake]);
      when(() => local.cacheAll(any())).thenAnswer((_) async {});
      when(() => local.prune(any())).thenAnswer((_) async => 0);

      final count = await repository.syncFeed(const QuakeFilter());

      expect(count, 2);
      final cached =
          verify(() => local.cacheAll(captureAny())).captured.single
              as List<QuakeEarthquake>;
      expect(cached, [quake, anotherQuake]);
      verify(() => local.prune(any())).called(1);
    });

    test('маппит NetworkException в NetworkFailure', () async {
      when(() => remote.fetchFeed(QuakePeriod.day))
          .thenThrow(const NetworkException('нет сети'));

      await expectLater(
        repository.syncFeed(const QuakeFilter()),
        throwsA(
          isA<NetworkFailure>().having(
            (failure) => failure.message,
            'message',
            'нет сети',
          ),
        ),
      );
    });

    test('маппит ServerException в ServerFailure', () async {
      when(
        () => remote.fetchFeed(QuakePeriod.day),
      ).thenThrow(const ServerException('USGS ответил 503', statusCode: 503));

      await expectLater(
        repository.syncFeed(const QuakeFilter()),
        throwsA(
          isA<ServerFailure>().having(
            (failure) => failure.message,
            'message',
            'USGS ответил 503',
          ),
        ),
      );
    });

    test('маппит CacheException из локального кэша в CacheFailure', () async {
      when(() => remote.fetchFeed(QuakePeriod.day))
          .thenAnswer((_) async => [quake]);
      when(() => local.cacheAll(any()))
          .thenThrow(const CacheException('диск недоступен'));

      await expectLater(
        repository.syncFeed(const QuakeFilter()),
        throwsA(
          isA<CacheFailure>().having(
            (failure) => failure.message,
            'message',
            'диск недоступен',
          ),
        ),
      );
    });

    test('маппит неизвестное исключение в UnknownFailure', () async {
      when(() => remote.fetchFeed(QuakePeriod.day))
          .thenThrow(StateError('что-то сломалось'));

      await expectLater(
        repository.syncFeed(const QuakeFilter()),
        throwsA(isA<UnknownFailure>()),
      );
    });
  });

  group('quakeById', () {
    test('при попадании в кэш не ходит в сеть', () async {
      when(() => local.byId('nc75310267')).thenAnswer((_) async => quake);

      final result = await repository.quakeById('nc75310267');

      expect(result, quake);
      verifyNever(() => remote.fetchById(any()));
    });

    test('при промахе берёт событие из сети и кладёт его в кэш', () async {
      when(() => local.byId('nc75310267')).thenAnswer((_) async => null);
      when(() => remote.fetchById('nc75310267')).thenAnswer((_) async => quake);
      when(() => local.cacheAll(any())).thenAnswer((_) async {});

      final result = await repository.quakeById('nc75310267');

      expect(result, quake);
      final cached =
          verify(() => local.cacheAll(captureAny())).captured.single
              as List<QuakeEarthquake>;
      expect(cached, [quake]);
    });
  });

  group('watchQuakes', () {
    test('отдаёт события из кэша как есть', () async {
      final controller = StreamController<List<QuakeEarthquake>>();
      when(() => local.watch(const QuakeFilter()))
          .thenAnswer((_) => controller.stream);

      final expectation = expectLater(
        repository.watchQuakes(const QuakeFilter()),
        emits([quake]),
      );
      controller.add([quake]);
      await expectation;
      await controller.close();
    });

    test('маппит ошибку потока кэша в CacheFailure', () async {
      final controller = StreamController<List<QuakeEarthquake>>();
      when(() => local.watch(const QuakeFilter()))
          .thenAnswer((_) => controller.stream);

      final expectation = expectLater(
        repository.watchQuakes(const QuakeFilter()),
        emitsError(isA<CacheFailure>()),
      );
      controller.addError(const CacheException('БД закрылась'));
      await expectation;
      await controller.close();
    });
  });
}
