import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quake_tracker/features/quake_feed/domain/entities/quake_earthquake.dart';
import 'package:quake_tracker/features/quake_feed/presentation/widgets/quake_magnitude_badge.dart';

import '../../fixtures/quake_fixtures.dart';

Widget _app(QuakeEarthquake quake) {
  return MaterialApp(
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB23A1F)),
    ),
    home: Scaffold(
      body: Center(child: QuakeMagnitudeBadge(quake: quake)),
    ),
  );
}

/// Метка доступности, которую видит скринридер.
String _semanticsLabel(WidgetTester tester) {
  return tester
      .getSemantics(find.byType(QuakeMagnitudeBadge))
      .getSemanticsData()
      .label;
}

void main() {
  testWidgets('без магнитуды показывает прочерк', (tester) async {
    await tester.pumpWidget(_app(makeQuake(magnitude: null)));

    expect(find.text('—'), findsOneWidget);

    final label = _semanticsLabel(tester);
    expect(label, 'магнитуда неизвестна');
    expect(label, isNot(contains('4.5')));
  });

  testWidgets('показывает магнитуду с одним знаком после запятой', (
    tester,
  ) async {
    await tester.pumpWidget(_app(makeQuake(magnitude: 4.5)));

    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
  });

  testWidgets('Semantics-метка содержит магнитуду', (tester) async {
    await tester.pumpWidget(_app(makeQuake(magnitude: 4.5)));

    expect(_semanticsLabel(tester), 'магнитуда 4.5');
  });
}
