import 'package:flutter_test/flutter_test.dart';
import 'package:quake_tracker/features/quake_feed/domain/services/felt_zone.dart';

void main() {
  group('FeltZone.radiusKm', () {
    test('растёт примерно втрое на каждую единицу магнитуды', () {
      final m4 = FeltZone.radiusKm(magnitude: 4, depthKm: 10);
      final m5 = FeltZone.radiusKm(magnitude: 5, depthKm: 10);
      final m6 = FeltZone.radiusKm(magnitude: 6, depthKm: 10);

      expect(m4, closeTo(10.4, 0.5));
      expect(m5, closeTo(33, 1));
      expect(m6, closeTo(104, 3));

      expect(m5 / m4, closeTo(3.2, 0.2));
      expect(m6 / m5, closeTo(3.2, 0.2));
    });

    test('магнитуда null — зоны нет', () {
      expect(FeltZone.radiusKm(magnitude: null), 0);
    });

    test('слабые события ниже порога ощутимости дают 0', () {
      expect(FeltZone.radiusKm(magnitude: 0.4), 0);
      expect(FeltZone.radiusKm(magnitude: -1), 0);
    });

    test('очень слабое, но ощутимое событие получает минимальный радиус', () {
      final radius = FeltZone.radiusKm(magnitude: 1.2);

      expect(radius, FeltZone.minRadiusKm);
    });

    test('огромная магнитуда не улетает за потолок', () {
      final radius = FeltZone.radiusKm(magnitude: 9.5);

      expect(radius, FeltZone.maxRadiusKm);
    });

    test('глубокий очаг даёт чуть более широкую зону', () {
      final shallow = FeltZone.radiusKm(magnitude: 6, depthKm: 5);
      final deep = FeltZone.radiusKm(magnitude: 6, depthKm: 300);

      expect(deep, greaterThan(shallow));
      // Поправка намеренно слабая: это оценка, а не модель затухания.
      expect(deep / shallow, lessThan(1.3));
    });

    test('отрицательная глубина не ломает формулу', () {
      final radius = FeltZone.radiusKm(magnitude: 5, depthKm: -3);

      // Глубину режем нулём, поправка становится единицей: 10^1.5.
      expect(radius, greaterThan(0));
      expect(radius, closeTo(31.6, 0.2));
    });
  });

  group('FeltZone.epicentralMmi', () {
    test('растёт с магнитудой и держится в разумных баллах', () {
      expect(FeltZone.epicentralMmi(magnitude: 3), closeTo(3, 0.1));
      expect(FeltZone.epicentralMmi(magnitude: 6), closeTo(7.5, 0.1));

      expect(FeltZone.epicentralMmi(magnitude: 9), lessThanOrEqualTo(12));
    });

    test('для события M4.8 не расходится с оценкой USGS на балл', () {
      // USGS по такому событию даёт MMI 5.5, у нас выходит ~5.7.
      expect(FeltZone.epicentralMmi(magnitude: 4.8), closeTo(5.7, 0.2));
    });

    test('без магнитуды баллов не обещаем', () {
      expect(FeltZone.epicentralMmi(magnitude: null), 0);
    });
  });
}
