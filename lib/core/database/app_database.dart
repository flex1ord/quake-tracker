import 'package:drift/drift.dart';

import 'daos/quake_dao.dart';
import 'daos/settings_dao.dart';
import 'tables/app_settings_rows_table.dart';
import 'tables/quakes_table.dart';

part 'app_database.g.dart';

/// Одна и та же схема открывается из трёх изолятов: UI, FCM и workmanager.
/// Инстанс между изолятами не передаётся никогда — каждый открывает своё
/// соединение через `database_factory.dart`.
@DriftDatabase(tables: [Quakes, AppSettingsRows], daos: [QuakeDao, SettingsDao])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
        await into(appSettingsRows)
            .insert(const AppSettingsRowsCompanion(id: Value(1)));
      },
      onUpgrade: (m, from, to) async {
        // v2: водяной знак уведомлений. Тогда же выяснилось, что фоновый
        // поллинг повторял алерты об одних и тех же событиях каждый прогон.
        if (from < 2) {
          await m.addColumn(appSettingsRows, appSettingsRows.lastNotifiedAt);
        }
      },
      beforeOpen: (details) async {
        // Внешние ключи пригодятся, когда появятся связи между таблицами.
        await customStatement('PRAGMA foreign_keys = ON;');
        // WAL уже включён в фабрике соединения, но повторная установка
        // безопасна и помогает, если файл пришёл извне.
        await customStatement('PRAGMA journal_mode = WAL;');
      },
    );
  }
}
