import 'package:drift/drift.dart';

/// Настройки приложения. Таблица всегда держит одну строку с `id = 1`,
/// поэтому обновление — это обычный upsert, без хитрой логики.
class AppSettingsRows extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  BoolColumn get alertsEnabled => boolean().withDefault(const Constant(true))();

  /// Порог магнитуды, начиная с которого шлём уведомление.
  RealColumn get alertMinMagnitude => real().withDefault(const Constant(4.5))();

  /// Как часто фоновый воркер поллит USGS, в минутах.
  IntColumn get pollIntervalMinutes =>
      integer().withDefault(const Constant(30))();

  /// 0 — системная тема, 1 — светлая, 2 — тёмная.
  IntColumn get themeMode => integer().withDefault(const Constant(0))();

  /// Когда фоновый поллинг последний раз показывал уведомление.
  ///
  /// Это состояние инфраструктуры, а не пользовательская настройка: по нему
  /// фон понимает, о каких событиях уже сказал, и не повторяет алерты про
  /// одно и то же землетрясение каждые полчаса. В доменную `AppSettings`
  /// поэтому не входит.
  DateTimeColumn get lastNotifiedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
