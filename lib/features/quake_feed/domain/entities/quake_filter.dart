import 'package:equatable/equatable.dart';

/// Период, за который смотрим сводку USGS.
///
/// Значения соответствуют готовым фидам USGS, поэтому в верхней панели
/// ленты это ровно четыре чипа.
enum QuakePeriod {
  hour('Последний час'),
  day('Сутки'),
  week('Неделя'),
  month('Месяц');

  const QuakePeriod(this.label);

  final String label;

  /// Дальше по времени — больше событий, для кэша это важно.
  Duration get window => switch (this) {
    QuakePeriod.hour => const Duration(hours: 1),
    QuakePeriod.day => const Duration(days: 1),
    QuakePeriod.week => const Duration(days: 7),
    QuakePeriod.month => const Duration(days: 30),
  };
}

/// Фильтр по магнитуде. `any` — не фильтруем вовсе.
enum MagnitudeBand {
  any('Все', null),
  minor('M2+', 2.0),
  light('M4+', 4.0),
  moderate('M4.5+', 4.5),
  strong('M6+', 6.0);

  const MagnitudeBand(this.label, this.minMagnitude);

  final String label;
  final double? minMagnitude;

  bool matches(double? magnitude) {
    final threshold = minMagnitude;
    if (threshold == null) return true;
    return (magnitude ?? 0) >= threshold;
  }
}

/// Сортировка ленты — то, что пользователь щёлкает в меню.
enum QuakeSort {
  newest('Сначала свежие'),
  strongest('Сначала сильные');

  const QuakeSort(this.label);

  final String label;
}

/// Иммутабельный набор условий, по которому запрашиваем ленту.
class QuakeFilter extends Equatable {
  const QuakeFilter({
    this.period = QuakePeriod.day,
    this.band = MagnitudeBand.any,
    this.sort = QuakeSort.newest,
  });

  final QuakePeriod period;
  final MagnitudeBand band;
  final QuakeSort sort;

  /// Сколько записей держим на экране.
  static const int feedLimit = 200;

  QuakeFilter copyWith({
    QuakePeriod? period,
    MagnitudeBand? band,
    QuakeSort? sort,
  }) {
    return QuakeFilter(
      period: period ?? this.period,
      band: band ?? this.band,
      sort: sort ?? this.sort,
    );
  }

  @override
  List<Object?> get props => [period, band, sort];
}
