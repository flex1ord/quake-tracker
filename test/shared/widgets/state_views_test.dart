import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quake_tracker/shared/widgets/state_views.dart';

/// Оборачиваем заглушку в минимальное дерево: MaterialApp нужен для темы
/// и Directionality, Scaffold — чтобы ограничения были как на экране.
Widget host(Widget child) {
  return MaterialApp(home: Scaffold(body: child));
}

void main() {
  group('AppErrorView', () {
    testWidgets('показывает сообщение об ошибке', (tester) async {
      await tester.pumpWidget(
        host(const AppErrorView(message: 'Нет соединения с интернетом')),
      );

      expect(find.text('Нет соединения с интернетом'), findsOneWidget);
      expect(find.byIcon(Icons.cloud_off_rounded), findsOneWidget);
    });

    testWidgets('с onRetry показывает кнопку и вызывает колбэк по тапу', (
      tester,
    ) async {
      var retries = 0;

      await tester.pumpWidget(
        host(
          AppErrorView(message: 'Сервис не ответил', onRetry: () => retries++),
        ),
      );

      expect(find.widgetWithText(FilledButton, 'Обновить'), findsOneWidget);

      await tester.tap(find.text('Обновить'));
      await tester.pump();

      expect(retries, 1);
    });

    testWidgets('без onRetry кнопки нет', (tester) async {
      await tester.pumpWidget(host(const AppErrorView(message: 'Всё плохо')));

      expect(find.byType(FilledButton), findsNothing);
      expect(find.byType(TextButton), findsNothing);
    });
  });

  group('AppEmptyView', () {
    testWidgets('показывает сообщение, подсказку и иконку по умолчанию', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const AppEmptyView(
            message: 'Событий пока нет',
            hint: 'Потяните вниз, чтобы обновить',
          ),
        ),
      );

      expect(find.text('Событий пока нет'), findsOneWidget);
      expect(find.text('Потяните вниз, чтобы обновить'), findsOneWidget);
      expect(find.byIcon(Icons.travel_explore_rounded), findsOneWidget);
    });

    testWidgets('без hint второй строки нет', (tester) async {
      await tester.pumpWidget(host(const AppEmptyView(message: 'Пусто')));

      expect(find.text('Пусто'), findsOneWidget);
      expect(find.byType(Text), findsOneWidget);
    });
  });

  group('AppLoadingView', () {
    testWidgets('всегда показывает индикатор', (tester) async {
      await tester.pumpWidget(host(const AppLoadingView()));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(Text), findsNothing);
    });

    testWidgets('сообщение опционально', (tester) async {
      await tester.pumpWidget(
        host(const AppLoadingView(message: 'Загружаем настройки')),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Загружаем настройки'), findsOneWidget);
    });
  });
}
