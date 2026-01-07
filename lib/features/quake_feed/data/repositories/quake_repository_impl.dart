import 'dart:async';

import '../../../../core/error/failure_mapper.dart';
import '../../domain/entities/quake_earthquake.dart';
import '../../domain/entities/quake_filter.dart';
import '../../domain/repositories/quake_repository.dart';
import '../datasources/quakes_local_data_source.dart';
import '../datasources/quakes_remote_data_source.dart';

// ignore_for_file: prefer_initializing_formals
// Контракт конструктора зафиксирован: именованные параметры `remote`/`local`
// (private-параметр с `_` в имени назвать нельзя), а поля остаются приватными.

/// Реализация ленты: локальный кэш — источник правды, сеть — только его
/// обновляет.
///
/// Почему офлайн-первая: пользователь открывает ленту в метро, в самолёте и
/// с мёртвым Wi-Fi, а прошлый удачный синк уже лежит в SQLite. Поэтому
/// `watchQuakes` вообще не ходит в сеть: он подписывается на drift, а когда
/// [syncFeed] допишет свежее, поток сам пересчитается. Сеть здесь — явное
/// действие (pull-to-refresh, фоновый воркер), а не условие показа экрана.
class QuakeRepositoryImpl implements QuakeRepository {
  QuakeRepositoryImpl({
    required QuakesRemoteDataSource remote,
    required QuakesLocalDataSource local,
  }) : _remote = remote,
       _local = local;

  final QuakesRemoteDataSource _remote;
  final QuakesLocalDataSource _local;

  /// Запас по времени при чистке кэша.
  ///
  /// `prune` режет по `occurredAt`, а не по `cachedAt`, поэтому без запаса
  /// можно снести события, которые вот-вот понадобятся другому периоду:
  /// USGS отдаёт фид с небольшим лагом и может прислать событие «из прошлого»
  /// уже после того, как мы почистили окно. Двое суток перекрывают этот лаг
  /// и часовые пояса, а лишние строки дешёвые (пара сотен записей).
  static const Duration _pruneReserve = Duration(days: 2);

  /// Чистим всегда по самому широкому окну, а не по выбранному периоду.
  ///
  /// Кэш общий на все периоды: если после суточной синхронизации выкинуть всё
  /// старше трёх суток, недельная и месячная лента останутся с дырой и будут
  /// пустыми до следующего полного синка. Поэтому нижняя граница кэша — месяц
  /// плюс запас, независимо от того, что сейчас открыто на экране.
  static final Duration _retention = QuakePeriod.month.window;

  @override
  Stream<List<QuakeEarthquake>> watchQuakes(QuakeFilter filter) {
    try {
      return _local
          .watch(filter)
          .transform(
            StreamTransformer.fromHandlers(
              // Ошибка стрима drift маппится в Failure так же, как обычный throw:
              // кубит должен видеть доменный тип на любом пути.
              handleError: (error, stackTrace, sink) =>
                  sink.addError(mapExceptionToFailure(error), stackTrace),
            ),
          );
    } catch (error) {
      throw mapExceptionToFailure(error);
    }
  }

  @override
  Future<int> syncFeed(QuakeFilter filter) async {
    try {
      final quakes = await _remote.fetchFeed(filter.period);
      await _local.cacheAll(quakes);

      // Чистим по самому широкому окну плюс запас: всё, что старше, не нужно
      // уже ни одному периоду.
      final cutoff = DateTime.now().toUtc().subtract(
        _retention + _pruneReserve,
      );
      await _local.prune(cutoff);

      return quakes.length;
    } catch (error) {
      throw mapExceptionToFailure(error);
    }
  }

  @override
  Future<QuakeEarthquake> quakeById(String id) async {
    try {
      // Кэш первый: деталку пользователь часто открывает повторно, и тогда
      // записи из фида достаточно, сеть не нужна.
      final cached = await _local.byId(id);
      if (cached != null) return cached;

      final quake = await _remote.fetchById(id);
      await _local.cacheAll([quake]);
      return quake;
    } catch (error) {
      throw mapExceptionToFailure(error);
    }
  }
}
