import 'package:equatable/equatable.dart';

/// Одно землетрясение в том виде, в котором им пользуется UI.
///
/// Чистый Dart: ни Drift, ни Dio, ни Flutter сюда не проникают.
class QuakeEarthquake extends Equatable {
  const QuakeEarthquake({
    required this.id,
    required this.place,
    required this.time,
    required this.updated,
    required this.latitude,
    required this.longitude,
    required this.depthKm,
    required this.url,
    required this.detailUrl,
    this.magnitude,
    this.magType,
    this.felt,
    this.cdi,
    this.mmi,
    this.alert,
    this.tsunami,
    this.significance,
    this.status,
  });

  final String id;

  /// Человеческое описание места: «12 km NE of Ridgecrest, CA».
  final String place;

  /// Момент события в UTC.
  final DateTime time;

  /// Когда USGS последний раз пересчитал запись.
  final DateTime updated;

  final double latitude;
  final double longitude;

  /// Глубина в километрах. Отрицательная — событие выше уровня моря,
  /// такие у USGS тоже бывают, поэтому значение не выпрямляем.
  final double depthKm;

  final String url;
  final String detailUrl;

  /// Магнитуда бывает null — для очень слабых или ещё не обработанных событий.
  final double? magnitude;
  final String? magType;

  final int? felt;
  final double? cdi;
  final double? mmi;

  /// PAGER-уровень: green / yellow / orange / red.
  final String? alert;

  /// 0 или 1 из API, в домене — нормальный bool.
  final bool? tsunami;

  final int? significance;
  final String? status;

  /// Магнитуда неизвестна — считаем её нулевой только для сортировок.
  double get magnitudeOrZero => magnitude ?? 0;

  @override
  List<Object?> get props => [
    id,
    place,
    time,
    updated,
    latitude,
    longitude,
    depthKm,
    url,
    detailUrl,
    magnitude,
    magType,
    felt,
    cdi,
    mmi,
    alert,
    tsunami,
    significance,
    status,
  ];
}
