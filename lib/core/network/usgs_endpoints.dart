/// Адреса USGS Earthquake API, которые мы дёргаем.
///
/// Все фиды отдают GeoJSON без ключа. Разделение по периодам сделано самим
/// USGS: `all_day`, `all_week`, `4.5_month` и т.п. — это готовые срезы,
/// поэтому отдельный FDSN-запрос с starttime нам не нужен.
abstract final class UsgsEndpoints {
  static const String baseUrl = 'https://earthquake.usgs.gov';

  /// Сводки по периоду. Значения — часть пути, а не query-параметр.
  static const String summaryHour =
      '/earthquakes/feed/v1.0/summary/all_hour.geojson';
  static const String summaryDay =
      '/earthquakes/feed/v1.0/summary/all_day.geojson';
  static const String summaryWeek =
      '/earthquakes/feed/v1.0/summary/all_week.geojson';
  static const String summaryMonth =
      '/earthquakes/feed/v1.0/summary/all_month.geojson';

  /// Деталка конкретного события — там больше полей, чем в ленте.
  static String detail(String id) =>
      '/earthquakes/feed/v1.0/detail/$id.geojson';
}
