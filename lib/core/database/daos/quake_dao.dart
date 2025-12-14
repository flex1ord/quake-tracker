import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/quakes_table.dart';

part 'quake_dao.g.dart';

/// Все запросы к таблице событий собраны здесь, чтобы репозиторий фичи
/// не знал SQL и не размазывал его по себе.
@DriftAccessor(tables: [Quakes])
class QuakeDao extends DatabaseAccessor<AppDatabase> with _$QuakeDaoMixin {
  QuakeDao(super.db);

  /// Реактивная лента: drift сам перезапустит запрос после любой записи.
  Stream<List<Quake>> watch({
    required DateTime since,
    double? minMagnitude,
    required bool strongestFirst,
    required int limit,
  }) {
    final query = select(quakes)
      ..where((t) => t.occurredAt.isBiggerOrEqualValue(since));

    if (minMagnitude != null) {
      query.where((t) => t.magnitude.isBiggerOrEqualValue(minMagnitude));
    }

    query
      ..orderBy([
        (t) => strongestFirst
            ? OrderingTerm.desc(t.magnitude)
            : OrderingTerm.desc(t.occurredAt),
        (t) => OrderingTerm.desc(t.occurredAt),
      ])
      ..limit(limit);

    return query.watch();
  }

  /// Разовая выборка — нужна фоновому воркеру, ему стримы не нужны.
  Future<List<Quake>> latest({
    required DateTime since,
    double? minMagnitude,
    int limit = 200,
  }) {
    final query = select(quakes)
      ..where((t) => t.occurredAt.isBiggerOrEqualValue(since));

    if (minMagnitude != null) {
      query.where((t) => t.magnitude.isBiggerOrEqualValue(minMagnitude));
    }

    query
      ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)])
      ..limit(limit);

    return query.get();
  }

  Future<Quake?> byId(String id) {
    return (select(quakes)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Один batch вместо N инсертов: фид на месяц — это под тысячу строк.
  Future<void> upsertAll(List<QuakesCompanion> rows) async {
    if (rows.isEmpty) return;
    await batch((b) => b.insertAllOnConflictUpdate(quakes, rows));
  }

  /// Чистим всё, что старше окна выбранного периода плюс запас.
  Future<int> deleteOlderThan(DateTime cutoff) {
    return (delete(
      quakes,
    )..where((t) => t.occurredAt.isSmallerThanValue(cutoff))).go();
  }

  Future<int> count() async {
    final query = selectOnly(quakes)..addColumns([quakes.id.count()]);
    final row = await query.getSingle();
    return row.read(quakes.id.count()) ?? 0;
  }
}
