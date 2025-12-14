import 'package:drift/drift.dart';

/// Кэш событий из USGS.
///
/// Храним ровно то, что нужно ленте и деталке, без вложенных структур:
/// GeoJSON разворачиваем в плоскую строку ещё в data-слое.
@TableIndex(name: 'idx_quakes_occurred_at', columns: {#occurredAt})
@TableIndex(name: 'idx_quakes_magnitude', columns: {#magnitude})
class Quakes extends Table {
  /// USGS-идентификатор вида `nc75310267`, он же PK.
  TextColumn get id => text()();

  TextColumn get place => text().withDefault(const Constant(''))();

  /// `properties.time` — момент события (UTC).
  DateTimeColumn get occurredAt => dateTime()();

  /// `properties.updated` — когда запись пересчитали.
  DateTimeColumn get updatedAt => dateTime()();

  RealColumn get magnitude => real().nullable()();
  TextColumn get magType => text().nullable()();

  /// `geometry.coordinates` = [longitude, latitude, depth_km].
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get depthKm => real().withDefault(const Constant(0))();

  IntColumn get felt => integer().nullable()();
  RealColumn get cdi => real().nullable()();
  RealColumn get mmi => real().nullable()();
  TextColumn get alert => text().nullable()();
  IntColumn get tsunami => integer().nullable()();
  IntColumn get significance => integer().nullable()();
  TextColumn get status => text().nullable()();

  TextColumn get url => text().withDefault(const Constant(''))();
  TextColumn get detailUrl => text().withDefault(const Constant(''))();

  /// Когда строка легла в кэш — по ней чистим старое.
  DateTimeColumn get cachedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
