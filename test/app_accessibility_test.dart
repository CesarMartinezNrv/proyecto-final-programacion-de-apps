import 'package:airelibre_ecuador/app.dart';
import 'package:airelibre_ecuador/presentation/app_semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';

import 'dart:ui' as ui;

import 'app_test.dart' show UnusedRepository;
import 'planning_flow_test.dart' show TestPlans;

void main() {
  testWidgets('las tarjetas conservan foco semántico al usar Tab y Enter', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        AireLibreApp(repository: UnusedRepository(), plans: TestPlans()),
      );
      await tester.pumpAndSettle();
      final names = [
        'Comparar meses',
        'Consultar históricos',
        'Mis planes',
        'Conocer el alcance',
      ];
      for (final name in names) {
        await tester.scrollUntilVisible(
          find.text(name).hitTestable(),
          250,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        final data = tester.getSemantics(find.text(name)).getSemanticsData();
        expect(data.label, name);
        expect(data.hasAction(ui.SemanticsAction.tap), isTrue);
        expect(
          data.flagsCollection.isFocused,
          isNot(ui.Tristate.none),
          reason: '$name debe comunicar que puede recibir foco al lector',
        );
      }
      await tester.scrollUntilVisible(
        find.text('Planifica tu próxima actividad').hitTestable(),
        -250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      for (final name in names) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(
          tester.getSemantics(find.text(name)).flagsCollection.isFocused,
          ui.Tristate.isTrue,
          reason: 'Tab debe enfocar $name también en Semantics',
        );
      }
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Mis planes')).flagsCollection.isFocused,
        ui.Tristate.isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(
        find.text('Todavía no hay planes. Compara meses y guarda uno.'),
        findsOneWidget,
      );
    } finally {
      await tester.pumpWidget(const SizedBox());
      handle.dispose();
    }
  });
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
