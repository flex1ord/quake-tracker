import 'package:flutter_test/flutter_test.dart';
import 'package:quake_tracker/shared/extensions/date_time_x.dart';

void main() {
  // Фиксированное «сейчас», чтобы тесты не зависели от реального времени.
  // Оба момента строим как локальные: relativeTo сам приводит к toLocal.
  final now = DateTime(2025, 12, 28, 19, 42);

  group('relativeTo', () {
    test('меньше минуты назад — «только что»', () {
      expect(
        now.subtract(const Duration(seconds: 30)).relativeTo(now),
        'только что',
      );
    });

    test('ровно ноль — «только что»', () {
      expect(now.relativeTo(now), 'только что');
    });

    test('будущее время — «только что», а не отрицательные минуты', () {
      expect(now.add(const Duration(hours: 2)).relativeTo(now), 'только что');
    });

    test('5 минут назад', () {
      expect(
        now.subtract(const Duration(minutes: 5)).relativeTo(now),
        '5 мин назад',
      );
    });

    test('3 часа назад', () {
      expect(
        now.subtract(const Duration(hours: 3)).relativeTo(now),
        '3 ч назад',
      );
    });

    test('вчера', () {
      expect(now.subtract(const Duration(days: 1)).relativeTo(now), 'вчера');
    });

    test('3 дня назад', () {
      expect(
        now.subtract(const Duration(days: 3)).relativeTo(now),
        '3 дн назад',
      );
    });

    test('14 дней назад показываем дату', () {
      expect(DateTime(2025, 12, 14, 8).relativeTo(now), '14 дек');
    });
  });

  group('границы relativeTo', () {
    test('59 минут — ещё минуты', () {
      expect(
        now.subtract(const Duration(minutes: 59)).relativeTo(now),
        '59 мин назад',
      );
    });

    test('60 минут — уже час', () {
      expect(
        now.subtract(const Duration(minutes: 60)).relativeTo(now),
        '1 ч назад',
      );
    });

    test('23 часа — ещё часы', () {
      expect(
        now.subtract(const Duration(hours: 23)).relativeTo(now),
        '23 ч назад',
      );
    });

    test('24 часа — «вчера»', () {
      expect(now.subtract(const Duration(hours: 24)).relativeTo(now), 'вчера');
    });

    test('6 дней — ещё «дн назад»', () {
      expect(
        now.subtract(const Duration(days: 6)).relativeTo(now),
        '6 дн назад',
      );
    });

    test('7 дней — уже дата', () {
      expect(now.subtract(const Duration(days: 7)).relativeTo(now), '21 дек');
    });
  });

  group('shortStamp', () {
    test('дата и время с ведущими нулями в минутах', () {
      expect(DateTime(2025, 12, 14, 19, 42).shortStamp(), '14 дек 2025, 19:42');
    });

    test('ведущие нули и в часах, и в минутах', () {
      expect(DateTime(2025, 1, 5, 9, 7).shortStamp(), '5 янв 2025, 09:07');
    });

    test('полночь', () {
      expect(DateTime(2025, 5, 1, 0, 0).shortStamp(), '1 мая 2025, 00:00');
    });
  });
}
