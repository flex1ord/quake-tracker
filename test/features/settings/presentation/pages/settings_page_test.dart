import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quake_tracker/core/error/failure.dart';
import 'package:quake_tracker/features/settings/domain/entities/app_settings.dart';
import 'package:quake_tracker/features/settings/presentation/cubit/settings_state.dart';
import 'package:quake_tracker/features/settings/presentation/pages/settings_page.dart';

/// Тело экрана — чистый виджет без get_it и кубита, поэтому его можно
/// проверить на любом состоянии, не поднимая DI.
void main() {
  late List<bool> alertsCalls;
  late List<double> magnitudeCalls;
  late List<Duration> intervalCalls;
  late List<AppThemePreference> themeCalls;
  late int retryCalls;

  setUp(() {
    alertsCalls = <bool>[];
    magnitudeCalls = <double>[];
    intervalCalls = <Duration>[];
    themeCalls = <AppThemePreference>[];
    retryCalls = 0;
  });

  Widget host(SettingsState state) {
    return MaterialApp(
      home: Scaffold(
        body: SettingsBody(
          state: state,
          onAlertsEnabledChanged: alertsCalls.add,
          onAlertMagnitudeChanged: magnitudeCalls.add,
          onPollIntervalChanged: intervalCalls.add,
          onThemeChanged: themeCalls.add,
          onRetry: () => retryCalls++,
        ),
      ),
    );
  }

  testWidgets('loading показывает индикатор', (tester) async {
    await tester.pumpWidget(
      host(
        const SettingsState(
          status: SettingsStatus.loading,
          settings: AppSettings.defaults,
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Загружаем настройки'), findsOneWidget);
  });

  testWidgets('initial тоже показываем как загрузку', (tester) async {
    await tester.pumpWidget(host(const SettingsState.initial()));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('loaded: видны переключатель, порог, интервал и сегменты темы', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SettingsState(
          status: SettingsStatus.loaded,
          settings: AppSettings.defaults,
        ),
      ),
    );

    expect(find.byType(SwitchListTile), findsOneWidget);
    expect(find.text('Оповещать о сильных событиях'), findsOneWidget);
    expect(find.text('Пуш о землетрясениях выше порога'), findsOneWidget);

    expect(find.byType(Slider), findsOneWidget);
    expect(find.text('Порог M4.5'), findsOneWidget);
    expect(
      tester.widget<Slider>(find.byType(Slider)).value,
      AppSettings.defaultAlertMagnitude,
    );

    expect(find.byType(DropdownButton<Duration>), findsOneWidget);
    expect(find.text('Интервал обновления'), findsOneWidget);
    expect(find.text('30 мин'), findsOneWidget);

    expect(find.byType(SegmentedButton<AppThemePreference>), findsOneWidget);
    for (final preference in AppThemePreference.values) {
      expect(find.text(preference.label), findsOneWidget);
    }
  });

  testWidgets('тап по переключателю отдаёт новое значение наверх', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SettingsState(
          status: SettingsStatus.loaded,
          settings: AppSettings.defaults,
        ),
      ),
    );

    await tester.tap(find.byType(SwitchListTile));
    await tester.pump();

    expect(alertsCalls, [false]);
  });

  testWidgets('выключенные уведомления делают слайдер неактивным', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SettingsState(
          status: SettingsStatus.loaded,
          settings: AppSettings.defaults.copyWith(alertsEnabled: false),
        ),
      ),
    );

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.onChanged, isNull);

    // Даже если по нему тащат — наверх ничего не уходит.
    await tester.drag(find.byType(Slider), const Offset(120, 0));
    await tester.pumpAndSettle();

    expect(magnitudeCalls, isEmpty);
  });

  testWidgets('активный слайдер отдаёт значение при перетаскивании', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SettingsState(
          status: SettingsStatus.loaded,
          settings: AppSettings.defaults,
        ),
      ),
    );

    await tester.drag(find.byType(Slider), const Offset(120, 0));
    await tester.pumpAndSettle();

    expect(magnitudeCalls, isNotEmpty);
    expect(magnitudeCalls.last, greaterThan(AppSettings.defaultAlertMagnitude));
  });

  testWidgets('нестандартный интервал из базы не ломает выпадающий список', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        SettingsState(
          status: SettingsStatus.loaded,
          settings: AppSettings.defaults.copyWith(
            pollInterval: const Duration(minutes: 45),
          ),
        ),
      ),
    );

    expect(find.byType(DropdownButton<Duration>), findsOneWidget);
    expect(find.text('45 мин'), findsOneWidget);
  });

  testWidgets('тап по сегменту темы зовёт onThemeChanged с нужным значением', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SettingsState(
          status: SettingsStatus.loaded,
          settings: AppSettings.defaults,
        ),
      ),
    );

    await tester.tap(find.text(AppThemePreference.dark.label));
    await tester.pump();

    expect(themeCalls, [AppThemePreference.dark]);
  });

  testWidgets('failure: сообщение и кнопка повтора вызывает onRetry', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        const SettingsState(
          status: SettingsStatus.failure,
          settings: AppSettings.defaults,
          failure: CacheFailure('Локальная база недоступна'),
        ),
      ),
    );

    expect(find.text('Локальная база недоступна'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.tap(find.text('Обновить'));
    await tester.pump();

    expect(retryCalls, 1);
  });
}
