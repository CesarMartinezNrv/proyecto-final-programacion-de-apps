import 'package:airelibre_ecuador/app.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/display_number.dart';
import 'package:airelibre_ecuador/domain/planning.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show UnusedRepository;
import 'planning_flow_test.dart' show TestPlans;

void main() {
  test('mediciones con dos decimales sin residuos ni ceros innecesarios', () {
    expect(displayNumber(27.229999999999993), '27.23');
    expect(displayNumber(0.2804166666666667), '0.28');
    expect(displayNumber(3.3100000000000005), '3.31');
    expect(displayNumber(20), '20');
    expect(displayNumber(2.5), '2.5');
    expect(displayNumber(-0.0001), '0');
    expect(displayNumber(null), 'sin datos');
  });

  for (final compact in [false, true]) {
    testWidgets('catálogos completos y cierre, compacto=$compact', (
      tester,
    ) async {
      tester.view.physicalSize = Size(compact ? 320 : 1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(compact ? 2 : 1)),
          child: AireLibreApp(
            repository: UnusedRepository(),
            plans: TestPlans(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.calendar_month_outlined), findsNothing);
      for (final cities in [true, false]) {
        final label = cities ? '3 ciudades' : '9 actividades';
        await tester.scrollUntilVisible(
          find.text(label).hitTestable(),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsOneWidget);
        final names = cities
            ? City.values.map((c) => c.label)
            : Activity.values.map((a) => a.label);
        for (final name in names) {
          await tester.ensureVisible(find.text(name));
          await tester.pumpAndSettle();
          expect(find.text(name).hitTestable(), findsOneWidget);
        }
        await tester.tap(find.text('Cerrar'));
        await tester.pumpAndSettle();
        expect(find.byType(AlertDialog), findsNothing);
        expect(tester.takeException(), isNull);
      }
    });
  }
}
