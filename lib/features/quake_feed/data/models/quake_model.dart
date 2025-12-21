import 'package:drift/drift.dart' show Value;

import '../../../../core/database/app_database.dart';
import '../../domain/entities/quake_earthquake.dart';

/// Перевод между сырым GeoJSON USGS, строкой drift и доменной сущностью.
///
/// Здесь же собрана вся защита от грязного API: `null` вместо чисел, `int`
/// вместо `double`, события без `geometry`. Всё непригодное отсекается уже
/// в [tryFromGeoJson], чтобы выше по стеку не пришлось проверять поля.
abstract final class QuakeModel {
  /// Плейсхолдер вместо пустого `place` — тот же дефолт, что у колонки.
  static const String emptyPlace = '';

  /// Feature из GeoJSON USGS -> сущность. null, если событие непригодно.
  static QuakeEarthquake? tryFromGeoJson(Map<String, dynamic> feature) {
    final properties = _asJsonMap(feature['properties']);

    // Верхнеуровневый id основной, `code` — запасной: так USGS отдаёт
    // события без собственного идентификатора.
    final id =
        _nonEmptyString(feature['id']) ?? _nonEmptyString(properties?['code']);
    if (id == null) return null;

    // Без времени событие бессмысленно: лента по нему сортируется и чистится.
    final timeMs = _asNum(properties?['time']);
    if (timeMs == null) return null;

    // [longitude, latitude, depthKm] — USGS держит именно такой порядок.
    final coordinates = _coordinates(feature['geometry']);
    if (coordinates == null) return null;
    final (longitude, latitude, depthKm) = coordinates;

    return QuakeEarthquake(
      id: id,
      place: _nonEmptyString(properties?['place']) ?? emptyPlace,
      time: _utcFromMillis(timeMs),
      updated: _utcFromMillis(_asNum(properties?['updated']) ?? timeMs),
      latitude: latitude,
      longitude: longitude,
      // Глубина бывает отрицательной (событие выше уровня моря) — не клэмпим.
      depthKm: depthKm,
      url: _nonEmptyString(properties?['url']) ?? '',
      detailUrl: _nonEmptyString(properties?['detail']) ?? '',
      magnitude: _asNum(properties?['mag'])?.toDouble(),
      magType: _nonEmptyString(properties?['magType']),
      felt: _asNum(properties?['felt'])?.toInt(),
      cdi: _asNum(properties?['cdi'])?.toDouble(),
      mmi: _asNum(properties?['mmi'])?.toDouble(),
      alert: _nonEmptyString(properties?['alert']),
      tsunami: _flagToBool(properties?['tsunami']),
      significance: _asNum(properties?['significance'])?.toInt(),
      status: _nonEmptyString(properties?['status']),
    );
  }

  /// Строка drift -> сущность.
  ///
  /// Время нормализуем в UTC: drift отдаёт `DateTime` в локальной зоне, а
  /// домен живёт в UTC (см. документацию [QuakeEarthquake.time]).
  static QuakeEarthquake fromRow(Quake row) {
    return QuakeEarthquake(
      id: row.id,
      place: row.place,
      time: row.occurredAt.toUtc(),
      updated: row.updatedAt.toUtc(),
      latitude: row.latitude,
      longitude: row.longitude,
      depthKm: row.depthKm,
      url: row.url,
      detailUrl: row.detailUrl,
      magnitude: row.magnitude,
      magType: row.magType,
      felt: row.felt,
      cdi: row.cdi,
      mmi: row.mmi,
      alert: row.alert,
      tsunami: _intToBool(row.tsunami),
      significance: row.significance,
      status: row.status,
    );
  }

  /// Сущность -> companion для вставки. [cachedAt] пишем один на всю пачку.
  static QuakesCompanion toCompanion(
    QuakeEarthquake quake, {
    required DateTime cachedAt,
  }) {
    return QuakesCompanion(
      id: Value(quake.id),
      place: Value(quake.place),
      occurredAt: Value(quake.time),
      updatedAt: Value(quake.updated),
      magnitude: Value(quake.magnitude),
      magType: Value(quake.magType),
      latitude: Value(quake.latitude),
      longitude: Value(quake.longitude),
      depthKm: Value(quake.depthKm),
      felt: Value(quake.felt),
      cdi: Value(quake.cdi),
      mmi: Value(quake.mmi),
      alert: Value(quake.alert),
      tsunami: Value(_boolToInt(quake.tsunami)),
      significance: Value(quake.significance),
      status: Value(quake.status),
      url: Value(quake.url),
      detailUrl: Value(quake.detailUrl),
      cachedAt: Value(cachedAt),
    );
  }

  /// API отдаёт то `int`, то `double`, а то и `null` — приводим к `num?`.
  static num? _asNum(Object? value) => value is num ? value : null;

  /// Пустые и пробельные строки из API считаем отсутствием значения.
  static String? _nonEmptyString(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  /// Миллисекунды UTC из `properties.time` / `properties.updated`.
  static DateTime _utcFromMillis(num milliseconds) =>
      DateTime.fromMillisecondsSinceEpoch(milliseconds.toInt(), isUtc: true);

  /// `tsunami` в API — int 0/1, в домене — bool?.
  ///
  /// Строку `"1"` намеренно не разбираем: такого USGS не присылает, а
  /// молчаливое приведение строк скрыло бы смену формата.
  static bool? _flagToBool(Object? value) => _intToBool(_asNum(value)?.toInt());

  static bool? _intToBool(int? value) {
    if (value == null) return null;
    return value == 1;
  }

  static int? _boolToInt(bool? value) {
    if (value == null) return null;
    return value ? 1 : 0;
  }

  /// `Map<String, dynamic>` без падений на типе ключей: JSON приходит таким,
  /// но фича может быть собрана и руками.
  static Map<String, dynamic>? _asJsonMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map((key, entry) => MapEntry(key.toString(), entry));
    }
    return null;
  }

  /// `geometry.coordinates` -> (longitude, latitude, depthKm) или null.
  static (double, double, double)? _coordinates(Object? geometry) {
    final coordinates = _asJsonMap(geometry)?['coordinates'];
    if (coordinates is! List || coordinates.length < 3) return null;

    final longitude = _asNum(coordinates[0]);
    final latitude = _asNum(coordinates[1]);
    final depth = _asNum(coordinates[2]);
    if (longitude == null || latitude == null || depth == null) return null;

    // NaN/Infinity в SQLite превратятся в мусор — такие фичи отбрасываем.
    if (!longitude.isFinite || !latitude.isFinite || !depth.isFinite) {
      return null;
    }

    return (longitude.toDouble(), latitude.toDouble(), depth.toDouble());
  }
}
