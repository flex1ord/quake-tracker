// drift экспортирует свои isNotNull/isNull, они конфликтуют с matcher-ами.
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:quake_tracker/core/database/app_database.dart';
import 'package:quake_tracker/core/database/database_factory.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = openInMemoryDatabase();
  });

  tearDown(() async {
    await db.close();
  });

  QuakesCompanion row({
    required String id,
    required DateTime occurredAt,
    double? magnitude,
  }) {
    return QuakesCompanion.insert(
      id: id,
      occurredAt: occurredAt,
      updatedAt: occurredAt,
      latitude: 35.0,
      longitude: -118.0,
      magnitude: Value(magnitude),
      cachedAt: DateTime.utc(2026, 1, 1),
      place: const Value('12 km NE of Ridgecrest, CA'),
    );
  }

  test('запись и чтение события по id', () async {
    await db.quakeDao.upsertAll([
      row(id: 'nc1', occurredAt: DateTime.utc(2025, 12, 20), magnitude: 3.2),
    ]);

    final quake = await db.quakeDao.byId('nc1');

    expect(quake, isNotNull);
    expect(quake!.magnitude, 3.2);
    expect(quake.place, contains('Ridgecrest'));
  });

  test('upsert не плодит дубликаты при повторной синхронизации', () async {
    final occurredAt = DateTime.utc(2025, 12, 20);

    await db.quakeDao.upsertAll([
      row(id: 'nc1', occurredAt: occurredAt, magnitude: 3.2),
    ]);
    await db.quakeDao.upsertAll([
      row(id: 'nc1', occurredAt: occurredAt, magnitude: 4.1),
    ]);

    expect(await db.quakeDao.count(), 1);
    final quake = await db.quakeDao.byId('nc1');
    expect(quake!.magnitude, 4.1);
  });

  test('фильтр по магнитуде отсекает слабые события', () async {
    final now = DateTime.utc(2025, 12, 20, 12);

    await db.quakeDao.upsertAll([
      row(id: 'weak', occurredAt: now, magnitude: 1.5),
      row(id: 'strong', occurredAt: now, magnitude: 5.5),
      row(id: 'unknown', occurredAt: now),
    ]);

    final result = await db.quakeDao.latest(
      since: now.subtract(const Duration(days: 1)),
      minMagnitude: 4.0,
    );

    expect(result.map((q) => q.id), ['strong']);
  });

  test('deleteOlderThan чистит хвост кэша', () async {
    final now = DateTime.utc(2025, 12, 20, 12);

    await db.quakeDao.upsertAll([
      row(id: 'old', occurredAt: now.subtract(const Duration(days: 40))),
      row(id: 'fresh', occurredAt: now),
    ]);

    final removed = await db.quakeDao.deleteOlderThan(
      now.subtract(const Duration(days: 30)),
    );

    expect(removed, 1);
    expect(await db.quakeDao.count(), 1);
  });

  test(
    'настройки создаются при инициализации и обновляются upsert-ом',
    () async {
      final initial = await db.settingsDao.load();

      expect(initial, isNotNull);
      expect(initial!.alertsEnabled, isTrue);
      expect(initial.alertMinMagnitude, 4.5);

      await db.settingsDao.save(
        const AppSettingsRowsCompanion(alertMinMagnitude: Value(5.5)),
      );

      final updated = await db.settingsDao.load();
      expect(updated!.alertMinMagnitude, 5.5);
    },
  );

  // Водяной знак фонового поллинга (schemaVersion 2): по нему фон понимает,
  // о каких событиях уже уведомил, и не повторяет алерты каждый прогон.
  test(
    'водяной знак уведомлений: сначала null, потом записанный момент',
    () async {
      expect(await db.settingsDao.readLastNotifiedAt(), isNull);

      final moment = DateTime.utc(2026, 1, 2, 3, 4, 5);
      await db.settingsDao.writeLastNotifiedAt(moment);

      final restored = await db.settingsDao.readLastNotifiedAt();
      expect(restored, isNotNull);
      expect(restored!.isAtSameMomentAs(moment), isTrue);

      final later = moment.add(const Duration(hours: 6));
      await db.settingsDao.writeLastNotifiedAt(later);

      final overwritten = await db.settingsDao.readLastNotifiedAt();
      expect(overwritten, isNotNull);
      expect(overwritten!.isAtSameMomentAs(later), isTrue);
    },
  );

  test('запись водяного знака не теряет настройки', () async {
    await db.settingsDao.save(
      const AppSettingsRowsCompanion(
        alertsEnabled: Value(false),
        alertMinMagnitude: Value(6.5),
        pollIntervalMinutes: Value(180),
        themeMode: Value(2),
      ),
    );

    final moment = DateTime.utc(2026, 1, 2, 3, 4, 5);
    await db.settingsDao.writeLastNotifiedAt(moment);

    final row = await db.settingsDao.load();
    expect(row, isNotNull);
    expect(row!.alertsEnabled, isFalse);
    expect(row.alertMinMagnitude, 6.5);
    expect(row.pollIntervalMinutes, 180);
    expect(row.themeMode, 2);
    expect(row.lastNotifiedAt, isNotNull);
    expect(row.lastNotifiedAt!.isAtSameMomentAs(moment), isTrue);
  });
}
