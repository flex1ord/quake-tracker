import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quake_tracker/core/error/failure.dart';
import 'package:quake_tracker/features/quake_feed/domain/entities/quake_earthquake.dart';
import 'package:quake_tracker/features/quake_feed/domain/entities/quake_filter.dart';
import 'package:quake_tracker/features/quake_feed/presentation/cubit/quake_feed_state.dart';
import 'package:quake_tracker/features/quake_feed/presentation/pages/quake_feed_page.dart';
import 'package:quake_tracker/features/quake_feed/presentation/widgets/quake_tile.dart';

import '../../fixtures/quake_fixtures.dart';

/// Оборачивает чистое тело экрана в минимальное приложение с темой.
Widget _app(QuakeFeedBody body) {
  return MaterialApp(
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB23A1F)),
    ),
    home: Scaffold(body: body),
  );
}

/// Тело ленты без get_it: состояние задаёт тест, колбэки — счётчики.
QuakeFeedBody _body({
  required QuakeFeedState state,
  ValueChanged<QuakeEarthquake>? onQuakeTap,
  ValueChanged<QuakePeriod>? onPeriodSelected,
  ValueChanged<MagnitudeBand>? onBandSelected,
  ValueChanged<QuakeSort>? onSortSelected,
  VoidCallback? onRetry,
}) {
  return QuakeFeedBody(
    state: state,
    onRefresh: () async {},
    onQuakeTap: onQuakeTap ?? (_) {},
    onPeriodSelected: onPeriodSelected ?? (_) {},
    onBandSelected: onBandSelected ?? (_) {},
    onSortSelected: onSortSelected ?? (_) {},
    onRetry: onRetry ?? () {},
  );
}

void main() {
  final quake = makeQuake(
    id: 'nc75310267',
    place: '12 km NE of Ridgecrest, CA',
    magnitude: 4.5,
  );
  final anotherQuake = makeQuake(
    id: 'us6000abcd',
    place: '70 km N of Yakutat, Alaska',
    magnitude: 2.8,
  );

  testWidgets('loaded показывает места событий, фильтр-чипы и тайлы', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _body(
          state: QuakeFeedState(
            status: QuakeFeedStatus.loaded,
            filter: const QuakeFilter(),
            quakes: [quake, anotherQuake],
          ),
        ),
      ),
    );

    expect(find.text('12 km NE of Ridgecrest, CA'), findsOneWidget);
    expect(find.text('70 km N of Yakutat, Alaska'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('2.8'), findsOneWidget);
    expect(find.byType(QuakeTile), findsNWidgets(2));

    // Чипы периода и порога магнитуды.
    expect(find.text('Последний час'), findsOneWidget);
    expect(find.text('Сутки'), findsOneWidget);
    expect(find.text('Неделя'), findsOneWidget);
    expect(find.text('Месяц'), findsOneWidget);
    expect(find.text('Все'), findsOneWidget);
    expect(find.text('M2+'), findsOneWidget);
    expect(find.text('M4+'), findsOneWidget);
    expect(find.text('M4.5+'), findsOneWidget);
    expect(find.text('M6+'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(9));
  });

  testWidgets('empty показывает текст пустого состояния и подсказку', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        _body(
          state: const QuakeFeedState(
            status: QuakeFeedStatus.empty,
            filter: QuakeFilter(),
          ),
        ),
      ),
    );

    expect(find.text('Событий не нашлось'), findsOneWidget);
    expect(
      find.text('Попробуйте другой период или снизьте порог магнитуды'),
      findsOneWidget,
    );
    // Панель фильтров остаётся на экране, чтобы можно было сузить выборку.
    expect(find.text('Сутки'), findsOneWidget);
  });

  testWidgets(
    'failure показывает сообщение и кнопка «Обновить» зовёт onRetry',
    (tester) async {
      var retries = 0;

      await tester.pumpWidget(
        _app(
          _body(
            state: const QuakeFeedState(
              status: QuakeFeedStatus.failure,
              filter: QuakeFilter(),
              failure: CacheFailure('Локальная база недоступна'),
            ),
            onRetry: () => retries++,
          ),
        ),
      );

      expect(find.text('Локальная база недоступна'), findsOneWidget);
      expect(find.text('Обновить'), findsOneWidget);

      await tester.tap(find.text('Обновить'));
      await tester.pump();

      expect(retries, 1);
    },
  );

  testWidgets('loading показывает индикатор загрузки', (tester) async {
    await tester.pumpWidget(
      _app(
        _body(
          state: const QuakeFeedState(
            status: QuakeFeedStatus.loading,
            filter: QuakeFilter(),
          ),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Загружаем события'), findsOneWidget);
  });

  testWidgets('тап по тайлу отдаёт событие в onQuakeTap', (tester) async {
    final tapped = <QuakeEarthquake>[];

    await tester.pumpWidget(
      _app(
        _body(
          state: QuakeFeedState(
            status: QuakeFeedStatus.loaded,
            filter: const QuakeFilter(),
            quakes: [quake],
          ),
          onQuakeTap: tapped.add,
        ),
      ),
    );

    await tester.tap(find.text('12 km NE of Ridgecrest, CA'));
    await tester.pump();

    expect(tapped, [quake]);
  });

  testWidgets('тап по чипам отдаёт выбранный период и порог магнитуды', (
    tester,
  ) async {
    final periods = <QuakePeriod>[];
    final bands = <MagnitudeBand>[];

    await tester.pumpWidget(
      _app(
        _body(
          state: const QuakeFeedState(
            status: QuakeFeedStatus.empty,
            filter: QuakeFilter(),
          ),
          onPeriodSelected: periods.add,
          onBandSelected: bands.add,
        ),
      ),
    );

    await tester.tap(find.text('Неделя'));
    await tester.pump();
    await tester.tap(find.text('M4+'));
    await tester.pump();

    expect(periods, [QuakePeriod.week]);
    expect(bands, [MagnitudeBand.light]);
  });
}
