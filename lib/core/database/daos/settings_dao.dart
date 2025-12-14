import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/app_settings_rows_table.dart';

part 'settings_dao.g.dart';

/// Настройки — это одна строка, поэтому DAO совсем короткий.
///
/// `id` у неё всегда 1: целочисленный первичный ключ в SQLite ведёт себя как
/// rowid, и если не задать его явно, при вставке прилетит NULL и SQLite выдаст
/// новую строку. Поэтому пишем id руками, а читаем с фильтром.
@DriftAccessor(tables: [AppSettingsRows])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  static const int _singleRowId = 1;

  Stream<AppSettingsRow?> watch() {
    return (select(
      appSettingsRows,
    )..where((t) => t.id.equals(_singleRowId))).watchSingleOrNull();
  }

  Future<AppSettingsRow?> load() {
    return (select(
      appSettingsRows,
    )..where((t) => t.id.equals(_singleRowId))).getSingleOrNull();
  }

  Future<void> save(AppSettingsRowsCompanion row) async {
    await into(appSettingsRows)
        .insertOnConflictUpdate(row.copyWith(id: const Value(_singleRowId)));
  }

  /// Водяной знак уведомлений: до какого момента фон уже отчитался.
  ///
  /// Отдельный метод, а не поле [AppSettingsRow] наружу: это инфраструктурное
  /// состояние фонового изолята, домену оно не нужно.
  Future<DateTime?> readLastNotifiedAt() async {
    final row = await load();
    return row?.lastNotifiedAt;
  }

  Future<void> writeLastNotifiedAt(DateTime moment) {
    return save(AppSettingsRowsCompanion(lastNotifiedAt: Value(moment)));
  }
}
