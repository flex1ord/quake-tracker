import 'dart:convert';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/quake_earthquake.dart';
import 'quake_model.dart';

/// Точка входа для `Isolate.run`: сырой JSON фида USGS -> сущности.
///
/// Функция обязана быть top-level: замыкание или метод класса `Isolate.run`
/// в отдельный изолят не утащит. Вход и выход sendable — `String` и `List`
/// доменных сущностей, ни Flutter, ни drift, ни Dio в сигнатуре нет.
///
/// Отдельные битые фичи не роняют весь фид: они просто скипаются через
/// [QuakeModel.tryFromGeoJson]. Пустой или отсутствующий `features` — это
/// пустой список, а не ошибка.
List<QuakeEarthquake> parseQuakeFeatureCollection(String rawJson) {
  final collection = _decodeObject(rawJson);

  final features = collection['features'];
  if (features is! List) return const <QuakeEarthquake>[];

  final quakes = <QuakeEarthquake>[];
  for (final feature in features) {
    // jsonDecode всегда даёт Map<String, dynamic>, но фича может быть и не
    // объектом — такое просто пропускаем.
    if (feature is! Map<String, dynamic>) continue;

    final quake = QuakeModel.tryFromGeoJson(feature);
    if (quake != null) quakes.add(quake);
  }

  return quakes;
}

/// Одиночный Feature из detail-эндпоинта USGS (он отдаёт его без обёртки).
///
/// Тоже top-level — чтобы деталку можно было разбирать в изоляте. null
/// означает, что событие непригодно, решение об ошибке принимает datasource.
QuakeEarthquake? parseQuakeFeature(String rawJson) {
  return QuakeModel.tryFromGeoJson(_decodeObject(rawJson));
}

/// Разбор верхнего уровня: битый JSON и не-объект — это [ParseException].
Map<String, dynamic> _decodeObject(String rawJson) {
  final Object? decoded;
  try {
    decoded = jsonDecode(rawJson);
  } on FormatException catch (error) {
    throw ParseException('USGS вернул битый JSON: ${error.message}');
  }

  if (decoded is Map<String, dynamic>) return decoded;

  throw ParseException(
    'Ожидался GeoJSON-объект, а пришло ${decoded.runtimeType}',
  );
}
