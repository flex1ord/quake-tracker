// drift экспортирует свои isNotNull/isNull, они конфликтуют с matcher-ами.
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:quake_tracker/core/database/app_database.dart';
import 'package:quake_tracker/features/quake_feed/data/models/quake_model.dart';

import '../../fixtures/quake_fixtures.dart';

/// Строка drift с реалистичными значениями.
Quake _row({DateTime? occurredAt}) {
  final moment = occurredAt ?? DateTime(2025, 12, 14, 19, 42);

  return Quake(
    id: 'nc75310267',
    place: '12 km NE of Ridgecrest, CA',
    occurredAt: moment,
    updatedAt: moment.add(const Duration(minutes: 3)),
    magnitude: 4.5,
    magType: 'ml',
    latitude: 35.774,
    longitude: -117.6053,
    depthKm: 8.2,
    felt: 120,
    cdi: 4.2,
    mmi: 4.1,
    alert: 'yellow',
    tsunami: 1,
    significance: 257,
    status: 'reviewed',
    url: 'https://earthquake.usgs.gov/earthquakes/eventpage/nc75310267',
    detailUrl: 'https://earthquake.usgs.gov/fdsnws/event/1/query?eventid=nc75310267&format=geojson',
    cachedAt: DateTime.utc(2025, 12, 14, 20),
  );
}

void main() {
  group('QuakeModel.tryFromGeoJson', () {
    test('маппит все поля реалистичной фичи', () {
      final feature = <String, dynamic>{
        'type': 'Feature',
        'id': 'nc75310267',
        'properties': <String, dynamic>{
          'mag': 4.5,
          'place': '12 km NE of Ridgecrest, CA',
          'time': sampleTime.millisecondsSinceEpoch,
          'updated': sampleTime
              .add(const Duration(minutes: 3))
              .millisecondsSinceEpoch,
          'url': 'https://earthquake.usgs.gov/earthquakes/eventpage/nc75310267',
          'detail': 'https://earthquake.usgs.gov/fdsnws/event/1/query?eventid=nc75310267&format=geojson',
          'felt': 120,
          'cdi': 4.2,
          'mmi': 4.1,
          'alert': 'yellow',
          'status': 'reviewed',
          'tsunami': 1,
          'significance': 257,
          'magType': 'ml',
        },
        'geometry': <String, dynamic>{
          'type': 'Point',
          'coordinates': <dynamic>[-117.6053, 35.774, 8.2],
        },
      };

      final quake = QuakeModel.tryFromGeoJson(feature);

      expect(quake, makeQuake(tsunami: true));
    });

    test('берёт id из properties.code, когда верхнеуровневого нет', () {
      Map<String, dynamic> feature(Object? id, Object? code) {
        return <String, dynamic>{
          'type': 'Feature',
          'id': id,
          'properties': <String, dynamic>{
            'code': code,
            'time': sampleTime.millisecondsSinceEpoch,
          },
          'geometry': <String, dynamic>{
            'type': 'Point',
            'coordinates': <dynamic>[-117.6, 35.7, 8.0],
          },
        };
      }

      expect(
        QuakeModel.tryFromGeoJson(feature(null, 'ci12345'))?.id,
        'ci12345',
      );
      expect(QuakeModel.tryFromGeoJson(feature('', 'ci12345'))?.id, 'ci12345');
      expect(QuakeModel.tryFromGeoJson(feature(null, ''))?.id, isNull);
      expect(QuakeModel.tryFromGeoJson(feature(null, null))?.id, isNull);
    });

    test('возвращает null без времени или координат', () {
      final withoutTime = <String, dynamic>{
        'type': 'Feature',
        'id': 'no-time',
        'properties': <String, dynamic>{'place': 'где-то'},
        'geometry': <String, dynamic>{
          'type': 'Point',
          'coordinates': <dynamic>[-117.6, 35.7, 8.0],
        },
      };
      final shortCoordinates = <String, dynamic>{
        'type': 'Feature',
        'id': 'short-coords',
        'properties': <String, dynamic>{
          'time': sampleTime.millisecondsSinceEpoch,
        },
        'geometry': <String, dynamic>{
          'type': 'Point',
          'coordinates': <dynamic>[-117.6, 35.7],
        },
      };

      expect(QuakeModel.tryFromGeoJson(withoutTime), isNull);
      expect(QuakeModel.tryFromGeoJson(shortCoordinates), isNull);
      expect(QuakeModel.tryFromGeoJson(<String, dynamic>{}), isNull);
    });

    test('приводит целочисленную магнитуду к double', () {
      final feature = <String, dynamic>{
        'type': 'Feature',
        'id': 'int-mag',
        'properties': <String, dynamic>{
          'mag': 4,
          'time': sampleTime.millisecondsSinceEpoch,
        },
        'geometry': <String, dynamic>{
          'type': 'Point',
          'coordinates': <dynamic>[-117.6, 35.7, 8.0],
        },
      };

      final quake = QuakeModel.tryFromGeoJson(feature);

      expect(quake?.magnitude, 4.0);
      expect(quake?.magnitude, isA<double>());
    });
  });

  group('QuakeModel.fromRow', () {
    test('переводит строку drift в сущность и нормализует время в UTC', () {
      final localTime = DateTime(2025, 12, 14, 19, 42);

      final quake = QuakeModel.fromRow(_row(occurredAt: localTime));

      expect(quake.id, 'nc75310267');
      expect(quake.place, '12 km NE of Ridgecrest, CA');
      expect(quake.time, localTime.toUtc());
      expect(quake.time.isUtc, isTrue);
      expect(quake.updated, localTime.add(const Duration(minutes: 3)).toUtc());
      expect(quake.updated.isUtc, isTrue);
      expect(quake.latitude, 35.774);
      expect(quake.longitude, -117.6053);
      expect(quake.depthKm, 8.2);
      expect(quake.magnitude, 4.5);
      expect(quake.magType, 'ml');
      expect(quake.felt, 120);
      expect(quake.cdi, 4.2);
      expect(quake.mmi, 4.1);
      expect(quake.alert, 'yellow');
      expect(quake.tsunami, isTrue);
      expect(quake.significance, 257);
      expect(quake.status, 'reviewed');
    });

    test('переводит tsunami 0 и null в false и null', () {
      final row = _row();

      expect(
        QuakeModel.fromRow(row.copyWith(tsunami: const Value(0))).tsunami,
        isFalse,
      );
      expect(
        QuakeModel.fromRow(row.copyWith(tsunami: const Value(null))).tsunami,
        isNull,
      );
    });
  });

  group('QuakeModel.toCompanion', () {
    test('кодирует tsunami в int и пробрасывает cachedAt', () {
      final cachedAt = DateTime.utc(2025, 12, 14, 20);
      final quake = makeQuake(tsunami: true);

      final companion = QuakeModel.toCompanion(quake, cachedAt: cachedAt);

      expect(companion.id.value, 'nc75310267');
      expect(companion.place.value, '12 km NE of Ridgecrest, CA');
      expect(companion.occurredAt.value, quake.time);
      expect(companion.updatedAt.value, quake.updated);
      expect(companion.magnitude.value, 4.5);
      expect(companion.magType.value, 'ml');
      expect(companion.latitude.value, 35.774);
      expect(companion.longitude.value, -117.6053);
      expect(companion.depthKm.value, 8.2);
      expect(companion.felt.value, 120);
      expect(companion.cdi.value, 4.2);
      expect(companion.mmi.value, 4.1);
      expect(companion.alert.value, 'yellow');
      expect(companion.tsunami.value, 1);
      expect(companion.significance.value, 257);
      expect(companion.status.value, 'reviewed');
      expect(companion.url.value, quake.url);
      expect(companion.detailUrl.value, quake.detailUrl);
      expect(companion.cachedAt.value, cachedAt);
    });

    test('кодирует tsunami false и null', () {
      final cachedAt = DateTime.utc(2025, 12, 14, 20);

      final withFalse = QuakeModel.toCompanion(
        makeQuake(tsunami: false),
        cachedAt: cachedAt,
      );
      final withNull = QuakeModel.toCompanion(
        makeQuake(tsunami: null),
        cachedAt: cachedAt,
      );

      expect(withFalse.tsunami.value, 0);
      expect(withNull.tsunami.value, isNull);
    });
  });
}
