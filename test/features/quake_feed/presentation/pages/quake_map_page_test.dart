import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quake_tracker/core/error/failure.dart';
import 'package:quake_tracker/features/quake_feed/domain/entities/quake_earthquake.dart';
import 'package:quake_tracker/features/quake_feed/domain/entities/quake_filter.dart';
import 'package:quake_tracker/features/quake_feed/presentation/cubit/quake_feed_state.dart';
import 'package:quake_tracker/features/quake_feed/presentation/pages/quake_map_page.dart';
import 'package:quake_tracker/features/quake_feed/presentation/widgets/quake_map_view.dart';

import '../../fixtures/quake_fixtures.dart';

/// Оборачивает чистое тело экрана в минимальное приложение с темой.
Widget _app(QuakeMapBody body) {
  return MaterialApp(
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB23A1F)),
    ),
    home: Scaffold(body: body),
  );
}

/// Карта обрезает маркеры за пределами вьюпорта, а дефолтные 800×600 слишком
/// узкие для обзорного масштаба мира: калифорнийский эпицентр оказывается за
/// кадром. Даём тесту площадь обычного десктопного окна.
void _useDesktopSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(1280, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

/// Тело карты без get_it: состояние задаёт тест, колбэки — счётчики.
///
/// Карта всегда собирается без сетевых тайлов: `showBaseMap: false`.
QuakeMapBody _body({
  required QuakeFeedState state,
  ValueChanged<QuakeEarthquake>? onQuakeTap,
  VoidCallback? onRetry,
}) {
  return QuakeMapBody(
    state: state,
    onRefresh: () async {},
    onQuakeTap: onQuakeTap ?? (_) {},
    onPeriodSelected: (_) {},
    onBandSelected: (_) {},
    onSortSelected: (_) {},
    onRetry: onRetry ?? () {},
    showBaseMap: false,
  );
}

/// Готовое состояние ленты с заданным набором событий.
QuakeFeedState _loaded(List<QuakeEarthquake> quakes) {
  return QuakeFeedState(
    status: QuakeFeedStatus.loaded,
    filter: const QuakeFilter(),
    quakes: quakes,
  );
}

void main() {
  final ridgecrest = makeQuake(
    id: 'nc75310267',
    place: '12 km NE of Ridgecrest, CA',
    latitude: 35.774,
    longitude: -117.6053,
    depthKm: 8.2,
    magnitude: 4.5,
  );
  final yakutat = makeQuake(
    id: 'us6000abcd',
    place: '70 km N of Yakutat, Alaska',
    latitude: 61.5,
    longitude: -141.0,
    depthKm: 12.0,
    magnitude: 2.8,
  );

  testWidgets('loaded показывает карту, чипы фильтра и легенду', (
    tester,
  ) async {
    _useDesktopSurface(tester);
    await tester.pumpWidget(_app(_body(state: _loaded([ridgecrest, yakutat]))));
    await tester.pump();

    expect(find.byType(QuakeMapView), findsOneWidget);
    expect(find.text('Зона — оценка по магнитуде'), findsOneWidget);

    // Панель фильтров остаётся на экране и над картой.
    expect(find.text('Последний час'), findsOneWidget);
    expect(find.text('Сутки'), findsOneWidget);
    expect(find.text('Неделя'), findsOneWidget);
    expect(find.text('Месяц'), findsOneWidget);
    expect(find.text('M4+'), findsOneWidget);
    expect(find.byType(ChoiceChip), findsNWidgets(9));
  });

  testWidgets('тап по маркеру отдаёт событие в onQuakeTap', (tester) async {
    final tapped = <QuakeEarthquake>[];
    _useDesktopSurface(tester);

    await tester.pumpWidget(
      _app(
        _body(state: _loaded([ridgecrest, yakutat]), onQuakeTap: tapped.add),
      ),
    );
    await tester.pump();

    await tester.tap(find.byKey(const Key('quake-marker-nc75310267')));
    await tester.pump();

    expect(tapped, [ridgecrest]);
  });

  testWidgets('empty показывает пустое состояние и оставляет чипы', (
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

    expect(find.text('Пока нечего показывать на карте'), findsOneWidget);
    expect(
      find.text('Обновите ленту или выберите другой период'),
      findsOneWidget,
    );
    expect(find.byType(QuakeMapView), findsNothing);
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
    expect(find.byType(QuakeMapView), findsNothing);
  });
}
