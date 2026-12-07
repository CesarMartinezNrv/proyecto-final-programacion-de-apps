import 'package:airelibre_ecuador/app.dart';
import 'package:airelibre_ecuador/presentation/app_semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_test.dart' show UnusedRepository;

void main() {
  testWidgets(
    'expone el encabezado inicial sin activar accesibilidad manualmente',
    (tester) async {
      final initiallyEnabled = tester.binding.semanticsEnabled;
      try {
        await tester.pumpWidget(
          AppSemantics(
            enabled: true,
            child: AireLibreApp(repository: UnusedRepository()),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.binding.semanticsEnabled, isTrue);
        expect(
          tester.getSemantics(find.text('Planifica tu próxima actividad')),
          matchesSemantics(
            label: 'Planifica tu próxima actividad',
            isHeader: true,
          ),
        );
      } finally {
        await tester.pumpWidget(const SizedBox());
      }
      expect(tester.binding.semanticsEnabled, initiallyEnabled);
    },
  );
  testWidgets(
    'la raíz conserva semántica al navegar y libera solo su propio cliente',
    (tester) async {
      final external = tester.ensureSemantics();
      final clients = tester.binding.debugOutstandingSemanticsHandles;
      try {
        await tester.pumpWidget(
          AppSemantics(
            enabled: true,
            child: AireLibreApp(repository: UnusedRepository()),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.binding.debugOutstandingSemanticsHandles, clients + 1);
        expect(
          tester
              .getSemantics(find.text('Planifica tu próxima actividad'))
              .getSemanticsData()
              .label,
          contains('Planifica tu próxima actividad'),
        );
        await tester.scrollUntilVisible(
          find.text('Conocer el alcance').hitTestable(),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Conocer el alcance'));
        await tester.pumpAndSettle();
        expect(tester.binding.semanticsEnabled, isTrue);
        await tester.pumpWidget(const SizedBox());
        expect(tester.binding.debugOutstandingSemanticsHandles, clients);
        expect(tester.binding.semanticsEnabled, isTrue);
      } finally {
        await tester.pumpWidget(const SizedBox());
        external.dispose();
      }
    },
  );
  testWidgets('la navegación anuncia el botón de volver en español', (
    tester,
  ) async {
    await tester.pumpWidget(AireLibreApp(repository: UnusedRepository()));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Conocer el alcance').hitTestable(),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Conocer el alcance'));
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(BackButton));
    expect(MaterialLocalizations.of(context).backButtonTooltip, 'Atrás');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Planifica tu próxima actividad').hitTestable(),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Planifica tu próxima actividad'), findsOneWidget);
  });
}
