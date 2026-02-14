import 'package:flutter_test/flutter_test.dart';
import 'package:quake_tracker/core/error/exceptions.dart';
import 'package:quake_tracker/features/quake_feed/data/models/quake_geo_json_parser.dart';

/// Реалистичный ответ USGS за сутки: одна строка GeoJSON, три события.
const String _feed = r'''
{
  "type": "FeatureCollection",
  "metadata": {
    "generated": 1765749600000,
    "url": "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/2.5_day.geojson",
    "title": "USGS Magnitude 2.5+ Earthquakes, Past Day",
    "status": 200,
    "api": "1.14.1",
    "count": 3
  },
  "features": [
    {
      "type": "Feature",
      "properties": {
        "mag": 4.5,
        "place": "12 km NE of Ridgecrest, CA",
        "time": 1765749000000,
        "updated": 1765749300000,
        "tz": null,
        "url": "https://earthquake.usgs.gov/earthquakes/eventpage/nc75310267",
        "detail": "https://earthquake.usgs.gov/fdsnws/event/1/query?eventid=nc75310267&format=geojson",
        "felt": 120,
        "cdi": 4.2,
        "mmi": 4.1,
        "alert": "yellow",
        "status": "reviewed",
        "tsunami": 0,
        "significance": 257,
        "magType": "ml",
        "type": "earthquake"
      },
      "geometry": { "type": "Point", "coordinates": [-117.6053, 35.774, 8.2] },
      "id": "nc75310267"
    },
    {
      "type": "Feature",
      "properties": {
        "mag": null,
        "place": "",
        "time": 1765747200000,
        "updated": 1765747200000,
        "url": "https://earthquake.usgs.gov/earthquakes/eventpage/us6000abcd",
        "detail": "https://earthquake.usgs.gov/fdsnws/event/1/query?eventid=us6000abcd&format=geojson",
        "alert": null,
        "tsunami": 1,
        "magType": "md",
        "status": "automatic"
      },
      "geometry": { "type": "Point", "coordinates": [-155.2, 19.4, 32.1] },
      "id": "us6000abcd"
    },
    {
      "type": "Feature",
      "properties": {
        "mag": 2.8,
        "place": "70 km N of Yakutat, Alaska",
        "time": 1765745400000,
        "updated": 1765745700000,
        "url": "https://earthquake.usgs.gov/earthquakes/eventpage/ak0245xyz",
        "detail": "https://earthquake.usgs.gov/fdsnws/event/1/query?eventid=ak0245xyz&format=geojson",
        "tsunami": 0,
        "magType": "ml",
        "status": "reviewed",
        "significance": 120
      },
      "geometry": { "type": "Point", "coordinates": [-139.7, 60.1, 12.0] },
      "id": "ak0245xyz"
    }
  ]
}
''';

/// Фид с грязью: непригодные фичи должны скипаться, а грязные поля —
/// нормализоваться, не теряя само событие.
const String _dirtyFeed = r'''
{
  "type": "FeatureCollection",
  "features": [
    {
      "type": "Feature",
      "id": "no-geometry",
      "properties": { "time": 1765749000000 },
      "geometry": null
    },
    {
      "type": "Feature",
      "id": "short-coords",
      "properties": { "time": 1765749000000 },
      "geometry": { "type": "Point", "coordinates": [-117.6, 35.7] }
    },
    {
      "type": "Feature",
      "id": "no-time",
      "properties": { "place": "где-то" },
      "geometry": { "type": "Point", "coordinates": [-117.6, 35.7, 8.0] }
    },
    {
      "type": "Feature",
      "id": "",
      "properties": {},
      "geometry": { "type": "Point", "coordinates": [-117.6, 35.7, 8.0] }
    },
    {
      "type": "Feature",
      "properties": { "code": "", "time": 1765749000000 },
      "geometry": { "type": "Point", "coordinates": [-117.6, 35.7, 8.0] }
    },
    {
      "type": "Feature",
      "id": "dirty-values",
      "properties": {
        "mag": null,
        "place": null,
        "felt": "dirty",
        "alert": "",
        "time": 1765749000000
      },
      "geometry": { "type": "Point", "coordinates": [-117.6, 35.7, 8.0] }
    },
    {
      "type": "Feature",
      "id": "int-mag",
      "properties": {
        "mag": 4,
        "place": "   ",
        "felt": "7",
        "cdi": null,
        "alert": "",
        "time": 1765749000000
      },
      "geometry": { "type": "Point", "coordinates": [-117.6, 35.7, 8.0] }
    },
    "это не фича",
    42
  ]
}
''';

/// Событие выше уровня моря: глубина приходит отрицательной.
const String _negativeDepthFeed = r'''
{
  "type": "FeatureCollection",
  "features": [
    {
      "type": "Feature",
      "id": "above-sea-level",
      "properties": {
        "mag": 1.2,
        "place": "выше уровня моря",
        "time": 1765749000000
      },
      "geometry": { "type": "Point", "coordinates": [-117.6, 35.7, -1.5] }
    }
  ]
}
''';

/// Три события с разными значениями флага цунами.
const String _tsunamiFeed = r'''
{
  "type": "FeatureCollection",
  "features": [
    {
      "type": "Feature",
      "id": "with-tsunami",
      "properties": { "time": 1765749000000, "tsunami": 1 },
      "geometry": { "type": "Point", "coordinates": [-117.6, 35.7, 8.0] }
    },
    {
      "type": "Feature",
      "id": "without-tsunami",
      "properties": { "time": 1765749000000, "tsunami": 0 },
      "geometry": { "type": "Point", "coordinates": [-117.6, 35.7, 8.0] }
    },
    {
      "type": "Feature",
      "id": "unknown-tsunami",
      "properties": { "time": 1765749000000 },
      "geometry": { "type": "Point", "coordinates": [-117.6, 35.7, 8.0] }
    }
  ]
}
''';

/// Одиночная фича, как её отдаёт detail-эндпоинт USGS.
const String _singleFeature = r'''
{
  "type": "Feature",
  "id": "nc75310267",
  "properties": {
    "mag": 4.5,
    "place": "12 km NE of Ridgecrest, CA",
    "time": 1765749000000,
    "updated": 1765749300000,
    "magType": "ml",
    "tsunami": 1
  },
  "geometry": { "type": "Point", "coordinates": [-117.6053, 35.774, 8.2] }
}
''';

void main() {
  group('parseQuakeFeatureCollection', () {
    test('разбирает реалистичный фид: количество и поля события', () {
      final quakes = parseQuakeFeatureCollection(_feed);

      expect(quakes, hasLength(3));
      expect(quakes.map((quake) => quake.id), [
        'nc75310267',
        'us6000abcd',
        'ak0245xyz',
      ]);

      final first = quakes.first;
      expect(first.place, '12 km NE of Ridgecrest, CA');
      expect(first.magnitude, 4.5);
      expect(first.magType, 'ml');
      expect(first.latitude, 35.774);
      expect(first.longitude, -117.6053);
      expect(first.depthKm, 8.2);
      expect(
        first.time,
        DateTime.fromMillisecondsSinceEpoch(1765749000000, isUtc: true),
      );
      expect(first.time.isUtc, isTrue);
      expect(
        first.updated,
        DateTime.fromMillisecondsSinceEpoch(1765749300000, isUtc: true),
      );
      expect(first.felt, 120);
      expect(first.cdi, 4.2);
      expect(first.mmi, 4.1);
      expect(first.alert, 'yellow');
      expect(first.tsunami, isFalse);
      expect(first.significance, 257);
      expect(first.status, 'reviewed');
      expect(
        first.url,
        'https://earthquake.usgs.gov/earthquakes/eventpage/nc75310267',
      );
      expect(
        first.detailUrl,
        'https://earthquake.usgs.gov/fdsnws/event/1/query?eventid=nc75310267&format=geojson',
      );

      // Второе событие без магнитуды и с пустым place всё равно пригодно.
      expect(quakes[1].magnitude, isNull);
      expect(quakes[1].place, '');
      expect(quakes[1].tsunami, isTrue);

      expect(quakes[2].magnitude, 2.8);
      expect(quakes[2].place, '70 km N of Yakutat, Alaska');
    });

    test('скипает фичи без geometry, времени или id', () {
      final ids = parseQuakeFeatureCollection(_dirtyFeed)
          .map((quake) => quake.id)
          .toList();

      expect(ids, ['dirty-values', 'int-mag']);
    });

    test('нормализует грязные необязательные поля, не теряя событие', () {
      final quakes = parseQuakeFeatureCollection(_dirtyFeed);

      final dirty = quakes.firstWhere((quake) => quake.id == 'dirty-values');
      expect(dirty.magnitude, isNull);
      expect(dirty.place, '');
      expect(dirty.felt, isNull);
      expect(dirty.cdi, isNull);
      expect(dirty.alert, isNull);
      expect(dirty.tsunami, isNull);
      expect(dirty.status, isNull);
      expect(dirty.url, '');

      final intMag = quakes.firstWhere((quake) => quake.id == 'int-mag');
      expect(intMag.magnitude, 4.0);
      expect(intMag.place, '');
      expect(intMag.felt, isNull);
      expect(intMag.cdi, isNull);
      expect(intMag.alert, isNull);
    });

    test('сохраняет отрицательную глубину', () {
      final quakes = parseQuakeFeatureCollection(_negativeDepthFeed);

      expect(quakes, hasLength(1));
      expect(quakes.single.depthKm, -1.5);
    });

    test('переводит tsunami 1/0/отсутствие в true/false/null', () {
      final quakes = parseQuakeFeatureCollection(_tsunamiFeed);

      expect(quakes, hasLength(3));
      expect(quakes[0].tsunami, isTrue);
      expect(quakes[1].tsunami, isFalse);
      expect(quakes[2].tsunami, isNull);
    });

    test('объект без features даёт пустой список', () {
      expect(parseQuakeFeatureCollection('{}'), isEmpty);
      expect(
        parseQuakeFeatureCollection('{"type": "FeatureCollection"}'),
        isEmpty,
      );
    });

    test('пустой массив features даёт пустой список', () {
      expect(parseQuakeFeatureCollection('{"features": []}'), isEmpty);
    });

    test('битый JSON бросает ParseException', () {
      expect(
        () => parseQuakeFeatureCollection('{"features": ['),
        throwsA(isA<ParseException>()),
      );
    });

    test('JSON-массив вместо объекта бросает ParseException', () {
      expect(
        () => parseQuakeFeatureCollection('[]'),
        throwsA(isA<ParseException>()),
      );
      expect(
        () => parseQuakeFeatureCollection('null'),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('parseQuakeFeature', () {
    test('разбирает одиночную фичу detail-эндпоинта', () {
      final quake = parseQuakeFeature(_singleFeature);

      expect(quake, isNotNull);
      expect(quake!.id, 'nc75310267');
      expect(quake.magnitude, 4.5);
      expect(quake.depthKm, 8.2);
      expect(quake.tsunami, isTrue);
    });

    test('возвращает null для непригодной фичи', () {
      expect(parseQuakeFeature('{"type": "Feature", "id": "no-time"}'), isNull);
    });

    test('битый JSON бросает ParseException', () {
      expect(
        () => parseQuakeFeature('{"type": '),
        throwsA(isA<ParseException>()),
      );
    });
  });
}
