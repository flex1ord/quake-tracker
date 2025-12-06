import '../entities/quake_earthquake.dart';
import '../entities/quake_filter.dart';

/// Контракт ленты землетрясений. Только доменные типы.
///
/// Реализация (data-слой) сама решает, откуда взять данные: сеть + кэш,
/// но наружу всегда отдаёт сущности и [QuakeFilter].
abstract interface class QuakeRepository {
  /// Локальная лента из кэша: UI открывается мгновенно, даже без сети.
  /// Пересчитывается сама при любой записи в БД.
  Stream<List<QuakeEarthquake>> watchQuakes(QuakeFilter filter);

  /// Сходить в USGS за свежей сводкой и положить её в кэш.
  /// Возвращает, сколько записей пришло (для пустого ответа — 0).
  Future<int> syncFeed(QuakeFilter filter);

  /// Одно событие: сначала из кэша, при промахе — из сети.
  Future<QuakeEarthquake> quakeById(String id);
}
