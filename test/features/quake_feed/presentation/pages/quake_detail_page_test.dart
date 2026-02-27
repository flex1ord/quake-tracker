import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quake_tracker/core/error/failure.dart';
import 'package:quake_tracker/features/quake_feed/presentation/cubit/quake_detail_state.dart';
import 'package:quake_tracker/features/quake_feed/presentation/pages/quake_detail_page.dart';

import '../../fixtures/quake_fixtures.dart';

/// Оборачивает чистое тело экрана в минимальное приложение с темой.
Widget _app(QuakeDetailBody body) {
  return MaterialApp(
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB23A1F)),
    ),
    home: Scaffold(body: body),
  );
}

/// Та же подпись времени, что рисует экран, но посчитанная независимо от lib.
String _shortStamp(DateTime time) {
  const months = [
    'янв',
    'фев',
    'мар',
    'апр',
    'мая',
    'июн',
    'июл',
    'авг',
    'сен',
    'окт',
    'ноя',
    'дек',
  ];
  final local = time.toLocal();
  final hours = local.hour.toString().padLeft(2, '0');
  final minutes = local.minute.toString().padLeft(2, '0');

  return '${local.day} ${months[local.month - 1]} ${local.year}, '
      '$hours:$minutes';
}

QuakeDetailBody _body({
  required QuakeDetailState state,
  VoidCallback? onRetry,
}) {
  return QuakeDetailBody(
    state: state,
    onRetry: onRetry ?? () {},
    showBaseMap: false,
  );
}

void main() {
  testWidgets('loaded показывает координаты, глубину, время и все поля', (
    tester,
  ) async {
    final quake = makeQuake(
      place: '12 km NE of Ridgecrest, CA',
      latitude: 35.774,
      longitude: -117.6053,
      depthKm: 8.2,
      magnitude: 4.5,
      magType: 'ml',
      felt: 120,
      cdi: 4.2,
      mmi: 4.1,
      alert: 'yellow',
      tsunami: true,
      significance: 257,
      status: 'reviewed',
    );

    await tester.pumpWidget(
      _app(
        _body(
          state: QuakeDetailState(
            status: QuakeDetailStatus.loaded,
            quake: quake,
          ),
        ),
      ),
    );

    expect(find.text('12 km NE of Ridgecrest, CA'), findsOneWidget);
    expect(find.text('Координаты'), findsOneWidget);
    expect(find.text('35.7740, -117.6053'), findsOneWidget);
    expect(find.text('Глубина'), findsOneWidget);
    expect(find.text('8.2 км'), findsOneWidget);
    expect(find.text(_shortStamp(quake.time)), findsOneWidget);
    expect(find.text('Тип магнитуды: ml'), findsOneWidget);

    expect(find.text('Ощутили'), findsOneWidget);
    expect(find.text('120 чел.'), findsOneWidget);
    expect(find.text('CDI'), findsOneWidget);
    expect(find.text('4.2'), findsOneWidget);
    expect(find.text('MMI'), findsOneWidget);
    expect(find.text('4.1'), findsOneWidget);
    expect(find.text('PAGER'), findsOneWidget);
    expect(find.text('жёлтый'), findsOneWidget);
    expect(find.text('Цунами'), findsOneWidget);
    expect(find.text('да'), findsOneWidget);
    expect(find.text('Значимость'), findsOneWidget);
    expect(find.text('257'), findsOneWidget);
    expect(find.text('Статус'), findsOneWidget);
    expect(find.text('reviewed'), findsOneWidget);
  });

  testWidgets('loaded не показывает пустые felt/cdi/alert и прочие поля', (
    tester,
  ) async {
    final quake = makeQuake(
      felt: null,
      cdi: null,
      mmi: null,
      alert: null,
      tsunami: null,
      significance: null,
      status: null,
    );

    await tester.pumpWidget(
      _app(
        _body(
          state: QuakeDetailState(
            status: QuakeDetailStatus.loaded,
            quake: quake,
          ),
        ),
      ),
    );

    expect(find.text('Координаты'), findsOneWidget);
    expect(find.text('Глубина'), findsOneWidget);
    expect(find.text('Ощутили'), findsNothing);
    expect(find.text('CDI'), findsNothing);
    expect(find.text('MMI'), findsNothing);
    expect(find.text('PAGER'), findsNothing);
    expect(find.text('Цунами'), findsNothing);
    expect(find.text('Значимость'), findsNothing);
    expect(find.text('Статус'), findsNothing);
  });

  testWidgets('failure показывает сообщение и кнопка «Обновить» зовёт retry', (
    tester,
  ) async {
    var retries = 0;

    await tester.pumpWidget(
      _app(
        _body(
          state: const QuakeDetailState(
            status: QuakeDetailStatus.failure,
            failure: NetworkFailure('Нет соединения с интернетом'),
          ),
          onRetry: () => retries++,
        ),
      ),
    );

    expect(find.text('Нет соединения с интернетом'), findsOneWidget);
    expect(find.text('Обновить'), findsOneWidget);

    await tester.tap(find.text('Обновить'));
    await tester.pump();

    expect(retries, 1);
  });
}
