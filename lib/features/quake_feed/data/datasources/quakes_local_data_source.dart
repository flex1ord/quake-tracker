import 'dart:async';

import '../../../../core/database/app_database.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/quake_earthquake.dart';
import '../../domain/entities/quake_filter.dart';
import '../models/quake_model.dart';

/// Локальный кэш событий (drift) — то, из чего живёт лента.
abstract interface class QuakesLocalDataSource {
  /// Реактивный поток из кэша: drift сам перезапускает запрос после записи.
  Stream<List<QuakeEarthquake>> watch(QuakeFilter filter);

  /// Пачка событий из сети — одним batch, с общим `cachedAt`.
  Future<void> cacheAll(List<QuakeEarthquake> quakes);

  /// Одно событие из кэша; null — промах.
  Future<QuakeEarthquake?> byId(String id);

  /// Удалить всё старше [cutoff]. Возвращает, сколько строк ушло.
  Future<int> prune(DateTime cutoff);
}

/// Реализация поверх [AppDatabase] и `QuakeDao`.
///
/// SQL и drift-строки не выходят за пределы этого класса: наружу отдаём
/// только сущности, а любую ошибку drift заворачиваем в [CacheException].
class DriftQuakesLocalDataSource implements QuakesLocalDataSource {
  DriftQuakesLocalDataSource(this._db);

  final AppDatabase _db;

  @override
  Stream<List<QuakeEarthquake>> watch(QuakeFilter filter) {
    final since = DateTime.now().toUtc().subtract(filter.period.window);

    return _db.quakeDao
        .watch(
          since: since,
          minMagnitude: filter.band.minMagnitude,
          strongestFirst: filter.sort == QuakeSort.strongest,
          limit: QuakeFilter.feedLimit,
        )
        .transform(
          StreamTransformer.fromHandlers(
            handleData: (rows, sink) =>
                sink.add(rows.map(QuakeModel.fromRow).toList(growable: false)),
            // DB может закрыться или заблокироваться под читателем — ошибка
            // drift не должна утекать в presentation как есть.
            handleError: (error, stackTrace, sink) => sink.addError(
              CacheException('Не удалось прочитать ленту из кэша: $error'),
              stackTrace,
            ),
          ),
        );
  }

  @override
  Future<void> cacheAll(List<QuakeEarthquake> quakes) async {
    if (quakes.isEmpty) return;

    try {
      final cachedAt = DateTime.now().toUtc();
      final rows = quakes
          .map((quake) => QuakeModel.toCompanion(quake, cachedAt: cachedAt))
          .toList(growable: false);
      await _db.quakeDao.upsertAll(rows);
    } catch (error) {
      throw CacheException('Не удалось записать события в кэш: $error');
    }
  }

  @override
  Future<QuakeEarthquake?> byId(String id) async {
    try {
      final row = await _db.quakeDao.byId(id);
      return row == null ? null : QuakeModel.fromRow(row);
    } catch (error) {
      throw CacheException('Не удалось прочитать событие из кэша: $error');
    }
  }

  @override
  Future<int> prune(DateTime cutoff) async {
    try {
      return await _db.quakeDao.deleteOlderThan(cutoff);
    } catch (error) {
      throw CacheException('Не удалось почистить старый кэш: $error');
    }
  }
}
