import 'dart:math' as math;

/// Оценка зоны, в которой землетрясение могли почувствовать.
///
/// Это не инженерная модель и не GMPE: для такой нужны грунты, механизм
/// очага и куча коэффициентов. Здесь простая зависимость от магнитуды,
/// которая даёт правдоподобный порядок величины, — именно «примерная зона»,
/// как и обещано в интерфейсе.
///
/// Ориентир: каждая единица магнитуды расширяет зону ощутимости примерно
/// в три раза, что и даёт формула `10^(0.5·M − 1)`:
///
/// | M   | радиус |
/// | --- | ------ |
/// | 3   | ~3 км  |
/// | 4   | ~10 км |
/// | 5   | ~32 км |
/// | 6   | ~100 км|
/// | 7   | ~316 км|
///
/// Глубину учитываем лёгкой поправкой: очаг глубже — энергия доходит до
/// поверхности на большей площади, но слабее. Множитель намеренно маленький,
/// чтобы не превращать оценку в фантазию.
abstract final class FeltZone {
  /// Минимальный радиус: совсем слабые события всё же кто-то чувствует.
  static const double minRadiusKm = 3;

  /// Дальше этого оценка всё равно перестаёт быть осмысленной.
  static const double maxRadiusKm = 1500;

  /// Ниже этой магнитуды событие практически не ощущается.
  static const double _feltMagnitudeFloor = 1.0;

  /// `10^(0.5·M − 1)` — см. таблицу в доке класса.
  static const double _slope = 0.5;
  static const double _offset = 1.0;

  /// Радиус зоны ощутимости в километрах.
  ///
  /// [magnitude] бывает null (USGS не всегда её посчитал) — такие события
  /// считаем неощутимыми и отдаём 0, чтобы на карте не рисовать пустоту.
  static double radiusKm({required double? magnitude, double depthKm = 10}) {
    final m = magnitude;
    if (m == null || m < _feltMagnitudeFloor) return 0;

    final clampedMagnitude = m.clamp(0.0, 9.5);
    final base = math.pow(10, _slope * clampedMagnitude - _offset).toDouble();
    final depthFactor = 1 + 0.15 * _log10(1 + math.max(depthKm, 0) / 10);
    final radius = base * depthFactor;

    return radius.clamp(minRadiusKm, maxRadiusKm).toDouble();
  }

  /// Сколько примерно баллов (MMI) досталось поверхности прямо над очагом.
  ///
  /// `1.5·M − 1.5` — тоже грубая прикидка, но она хорошо ложится на данные
  /// USGS: для M4.8 выходит ~5.7 (USGS даёт 5.5), для M6 — 7.5, для M3 — 3.
  /// Шкала: 3 — слабо заметно, 7 — повреждения построек.
  static double epicentralMmi({required double? magnitude}) {
    final m = magnitude;
    if (m == null) return 0;
    return (m * 1.5 - 1.5).clamp(1.0, 12.0).toDouble();
  }

  static double _log10(double value) => math.log(value) / math.ln10;
}
