import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quake_tracker/core/error/failure.dart';
import 'package:quake_tracker/features/quake_feed/domain/entities/quake_earthquake.dart';
import 'package:quake_tracker/features/quake_feed/domain/entities/quake_filter.dart';
import 'package:quake_tracker/features/quake_feed/domain/repositories/quake_repository.dart';
import 'package:quake_tracker/features/quake_feed/presentation/cubit/quake_feed_cubit.dart';
import 'package:quake_tracker/features/quake_feed/presentation/cubit/quake_feed_state.dart';

import '../../fixtures/quake_fixtures.dart';

/// Репозиторий-заглушка: поток кэша и исход синка полностью под контролем
/// теста, сеть и БД не нужны.
class FakeQuakeRepository implements QuakeRepository {
  /// Фильтры, с которыми вызывали [watchQuakes], в порядке вызовов.
  final List<QuakeFilter> watchedFilters = [];

  /// Фильтры, с которыми вызывали [syncFeed], в порядке вызовов.
  final List<QuakeFilter> syncedFilters = [];

  final List<StreamController<List<QuakeEarthquake>>> _controllers = [];

  /// Если задано — [syncFeed] бросает эту ошибку.
  Failure? syncFailure;

  int get watchCalls => watchedFilters.length;

  StreamController<List<QuakeEarthquake>> get lastController =>
      _controllers.last;

  @override
  Stream<List<QuakeEarthquake>> watchQuakes(QuakeFilter filter) {
    watchedFilters.add(filter);
    final controller = StreamController<List<QuakeEarthquake>>();
    _controllers.add(controller);
    return controller.stream;
  }

  @override
  Future<int> syncFeed(QuakeFilter filter) async {
    syncedFilters.add(filter);
    final failure = syncFailure;
    if (failure != null) throw failure;
    return 0;
  }

  @override
  Future<QuakeEarthquake> quakeById(String id) async {
    throw const UnknownFailure('Деталка в ленте не задействована');
  }

  /// Кладёт события в поток кэша, который сейчас слушает кубит.
  void emit(List<QuakeEarthquake> quakes) => lastController.add(quakes);

  /// Закрывает все созданные за тест потоки.
  Future<void> dispose() async {
    for (final controller in _controllers) {
      if (!controller.isClosed) await controller.close();
    }
  }
}

void main() {
  late FakeQuakeRepository repository;

  final quake = makeQuake();

  setUp(() {
    repository = FakeQuakeRepository();
  });

  tearDown(() async {
    await repository.dispose();
  });

  blocTest<QuakeFeedCubit, QuakeFeedState>(
    'start показывает загрузку, затем ленту из кэша',
    build: () => QuakeFeedCubit(repository),
    act: (cubit) async {
      final started = cubit.start();
      repository.emit([quake]);
      await started;
      await pumpEventQueue();
    },
    expect: () => [
      const QuakeFeedState(
        status: QuakeFeedStatus.loading,
        filter: QuakeFilter(),
      ),
      QuakeFeedState(
        status: QuakeFeedStatus.loaded,
        filter: const QuakeFilter(),
        quakes: [quake],
      ),
    ],
    verify: (cubit) {
      expect(cubit.state.quakes, [quake]);
    },
  );

  blocTest<QuakeFeedCubit, QuakeFeedState>(
    'start при пустом кэше показывает empty',
    build: () => QuakeFeedCubit(repository),
    act: (cubit) async {
      final started = cubit.start();
      repository.emit(const []);
      await started;
      await pumpEventQueue();
    },
    expect: () => [
      const QuakeFeedState(
        status: QuakeFeedStatus.loading,
        filter: QuakeFilter(),
      ),
      const QuakeFeedState(
        status: QuakeFeedStatus.empty,
        filter: QuakeFilter(),
      ),
    ],
  );

  blocTest<QuakeFeedCubit, QuakeFeedState>(
    'refresh при ошибке и непустом кэше оставляет loaded и заполняет failure',
    build: () => QuakeFeedCubit(repository),
    act: (cubit) async {
      final started = cubit.start();
      repository.emit([quake]);
      await started;
      await pumpEventQueue();

      repository.syncFailure = const NetworkFailure('Нет сети');
      await cubit.refresh();
      await pumpEventQueue();
    },
    expect: () => [
      const QuakeFeedState(
        status: QuakeFeedStatus.loading,
        filter: QuakeFilter(),
      ),
      QuakeFeedState(
        status: QuakeFeedStatus.loaded,
        filter: const QuakeFilter(),
        quakes: [quake],
      ),
      QuakeFeedState(
        status: QuakeFeedStatus.loaded,
        filter: const QuakeFilter(),
        quakes: [quake],
        failure: const NetworkFailure('Нет сети'),
      ),
    ],
  );

  blocTest<QuakeFeedCubit, QuakeFeedState>(
    'refresh при ошибке и пустом кэше переводит в failure',
    build: () => QuakeFeedCubit(repository),
    act: (cubit) async {
      final started = cubit.start();
      repository.emit(const []);
      await started;
      await pumpEventQueue();

      repository.syncFailure = const NetworkFailure('Нет сети');
      await cubit.refresh();
      await pumpEventQueue();
    },
    expect: () => [
      const QuakeFeedState(
        status: QuakeFeedStatus.loading,
        filter: QuakeFilter(),
      ),
      const QuakeFeedState(
        status: QuakeFeedStatus.empty,
        filter: QuakeFilter(),
      ),
      const QuakeFeedState(
        status: QuakeFeedStatus.failure,
        filter: QuakeFilter(),
        failure: NetworkFailure('Нет сети'),
      ),
    ],
  );

  blocTest<QuakeFeedCubit, QuakeFeedState>(
    'selectPeriod меняет фильтр и переподписывается на новый поток',
    build: () => QuakeFeedCubit(repository),
    act: (cubit) async {
      final started = cubit.start();
      repository.emit(const []);
      await started;
      await pumpEventQueue();

      cubit.selectPeriod(QuakePeriod.week);
      await pumpEventQueue();
    },
    expect: () => [
      const QuakeFeedState(
        status: QuakeFeedStatus.loading,
        filter: QuakeFilter(),
      ),
      const QuakeFeedState(
        status: QuakeFeedStatus.empty,
        filter: QuakeFilter(),
      ),
      const QuakeFeedState(
        status: QuakeFeedStatus.empty,
        filter: QuakeFilter(period: QuakePeriod.week),
      ),
    ],
    verify: (_) {
      expect(repository.watchedFilters, hasLength(2));
      expect(repository.watchedFilters.last.period, QuakePeriod.week);
      expect(repository.syncedFilters.last.period, QuakePeriod.week);
    },
  );

  blocTest<QuakeFeedCubit, QuakeFeedState>(
    'selectBand меняет порог магнитуды и переподписывается',
    build: () => QuakeFeedCubit(repository),
    act: (cubit) async {
      final started = cubit.start();
      repository.emit(const []);
      await started;
      await pumpEventQueue();

      cubit.selectBand(MagnitudeBand.moderate);
      await pumpEventQueue();
    },
    expect: () => [
      const QuakeFeedState(
        status: QuakeFeedStatus.loading,
        filter: QuakeFilter(),
      ),
      const QuakeFeedState(
        status: QuakeFeedStatus.empty,
        filter: QuakeFilter(),
      ),
      const QuakeFeedState(
        status: QuakeFeedStatus.empty,
        filter: QuakeFilter(band: MagnitudeBand.moderate),
      ),
    ],
    verify: (_) {
      expect(repository.watchedFilters.last.band, MagnitudeBand.moderate);
      expect(repository.syncedFilters.last.band, MagnitudeBand.moderate);
    },
  );

  blocTest<QuakeFeedCubit, QuakeFeedState>(
    'selectSort меняет сортировку и переподписывается',
    build: () => QuakeFeedCubit(repository),
    act: (cubit) async {
      final started = cubit.start();
      repository.emit(const []);
      await started;
      await pumpEventQueue();

      cubit.selectSort(QuakeSort.strongest);
      await pumpEventQueue();
    },
    expect: () => [
      const QuakeFeedState(
        status: QuakeFeedStatus.loading,
        filter: QuakeFilter(),
      ),
      const QuakeFeedState(
        status: QuakeFeedStatus.empty,
        filter: QuakeFilter(),
      ),
      const QuakeFeedState(
        status: QuakeFeedStatus.empty,
        filter: QuakeFilter(sort: QuakeSort.strongest),
      ),
    ],
    verify: (_) {
      expect(repository.watchedFilters.last.sort, QuakeSort.strongest);
    },
  );

  blocTest<QuakeFeedCubit, QuakeFeedState>(
    'повторный выбор тех же значений не эмитит и не переподписывается',
    build: () => QuakeFeedCubit(repository),
    act: (cubit) async {
      final started = cubit.start();
      repository.emit(const []);
      await started;
      await pumpEventQueue();

      cubit
        ..selectPeriod(QuakePeriod.day)
        ..selectBand(MagnitudeBand.any)
        ..selectSort(QuakeSort.newest);
      await pumpEventQueue();
    },
    expect: () => [
      const QuakeFeedState(
        status: QuakeFeedStatus.loading,
        filter: QuakeFilter(),
      ),
      const QuakeFeedState(
        status: QuakeFeedStatus.empty,
        filter: QuakeFilter(),
      ),
    ],
    verify: (_) {
      expect(repository.watchCalls, 1);
    },
  );

  blocTest<QuakeFeedCubit, QuakeFeedState>(
    'dismissFailure очищает ошибку, не ломая статус',
    build: () => QuakeFeedCubit(repository),
    act: (cubit) async {
      final started = cubit.start();
      repository.emit([quake]);
      await started;
      await pumpEventQueue();

      repository.syncFailure = const NetworkFailure('Нет сети');
      await cubit.refresh();
      await pumpEventQueue();

      cubit.dismissFailure();
      await pumpEventQueue();
    },
    expect: () => [
      const QuakeFeedState(
        status: QuakeFeedStatus.loading,
        filter: QuakeFilter(),
      ),
      QuakeFeedState(
        status: QuakeFeedStatus.loaded,
        filter: const QuakeFilter(),
        quakes: [quake],
      ),
      QuakeFeedState(
        status: QuakeFeedStatus.loaded,
        filter: const QuakeFilter(),
        quakes: [quake],
        failure: const NetworkFailure('Нет сети'),
      ),
      QuakeFeedState(
        status: QuakeFeedStatus.loaded,
        filter: const QuakeFilter(),
        quakes: [quake],
      ),
    ],
  );

  blocTest<QuakeFeedCubit, QuakeFeedState>(
    'dismissFailure без ошибки ничего не эмитит',
    build: () => QuakeFeedCubit(repository),
    act: (cubit) async {
      final started = cubit.start();
      repository.emit([quake]);
      await started;
      await pumpEventQueue();

      cubit.dismissFailure();
      await pumpEventQueue();
    },
    expect: () => [
      const QuakeFeedState(
        status: QuakeFeedStatus.loading,
        filter: QuakeFilter(),
      ),
      QuakeFeedState(
        status: QuakeFeedStatus.loaded,
        filter: const QuakeFilter(),
        quakes: [quake],
      ),
    ],
  );

  test('close отменяет подписку на поток кэша', () async {
    final cubit = QuakeFeedCubit(repository);
    await cubit.start();

    final controller = repository.lastController;
    expect(controller.hasListener, isTrue);

    await cubit.close();

    expect(controller.hasListener, isFalse);
    // Поток закрывается без ошибок — подписчик уже отписан.
    await controller.close();
    expect(controller.isClosed, isTrue);
  });
}
