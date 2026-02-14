import 'package:quake_tracker/features/quake_feed/domain/entities/quake_earthquake.dart';

/// Фиксированный момент события: все тесты фичи живут на нём, чтобы не
/// зависеть от текущего времени.
final DateTime sampleTime = DateTime.utc(2025, 12, 14, 19, 42);

/// Собирает доменное событие с реалистичными значениями USGS.
///
/// Любое поле можно переопределить. Необязательные поля принимают `null`
/// явно — так тесты проверяют карточки без данных.
QuakeEarthquake makeQuake({
  String id = 'nc75310267',
  String place = '12 km NE of Ridgecrest, CA',
  DateTime? time,
  DateTime? updated,
  double latitude = 35.774,
  double longitude = -117.6053,
  double depthKm = 8.2,
  String url = 'https://earthquake.usgs.gov/earthquakes/eventpage/nc75310267',
  String detailUrl = 'https://earthquake.usgs.gov/fdsnws/event/1/query?eventid=nc75310267&format=geojson',
  double? magnitude = 4.5,
  String? magType = 'ml',
  int? felt = 120,
  double? cdi = 4.2,
  double? mmi = 4.1,
  String? alert = 'yellow',
  bool? tsunami = false,
  int? significance = 257,
  String? status = 'reviewed',
}) {
  final occurredAt = time ?? sampleTime;

  return QuakeEarthquake(
    id: id,
    place: place,
    time: occurredAt,
    updated: updated ?? occurredAt.add(const Duration(minutes: 3)),
    latitude: latitude,
    longitude: longitude,
    depthKm: depthKm,
    url: url,
    detailUrl: detailUrl,
    magnitude: magnitude,
    magType: magType,
    felt: felt,
    cdi: cdi,
    mmi: mmi,
    alert: alert,
    tsunami: tsunami,
    significance: significance,
    status: status,
  );
}
