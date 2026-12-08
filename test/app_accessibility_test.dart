import 'package:airelibre_ecuador/app.dart';
import 'package:airelibre_ecuador/presentation/app_semantics.dart';
import 'package:airelibre_ecuador/presentation/history_page.dart';
import 'package:airelibre_ecuador/presentation/plans_page.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/planning.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';

import 'dart:ui' as ui;

import 'app_test.dart' show UnusedRepository;
import 'planning_flow_test.dart' show TestPlans;
import 'history_page_test.dart' show PageRepository;

void main() {
  testWidgets('procedencia y mediciones son texto separado en históricos', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        MaterialApp(home: HistoryPage(repository: PageRepository())),
      );
      await tester.pumpAndSettle();
      for (final finder in [
        find.text('Quito · 2001–2024'),
        find.textContaining('Descargada:'),
        find.textContaining('Fuente: NASA POWER / MERRA-2.'),
      ]) {
        await tester.scrollUntilVisible(finder, 200);
        final node = tester.getSemantics(finder);
        expect(node.childrenCount, 0);
        expect(node.getSemanticsData().label, tester.widget<Text>(finder).data);
      }
      await tester.scrollUntilVisible(find.text('Enero'), 200);
      expect(
        tester.getSemantics(find.text('Enero')).getSemanticsData().label,
        'Enero',
      );
      final temperature = find.textContaining('Temperatura:').first;
      await tester.scrollUntilVisible(temperature, 100);
      final node = tester.getSemantics(temperature);
      expect(node.childrenCount, 0);
      expect(
        node.getSemanticsData().label,
        tester.widget<Text>(temperature).data,
      );
      expect(node.flagsCollection.isHeader, isFalse);
    } finally {
      await tester.pumpWidget(const SizedBox());
      handle.dispose();
    }
  });

  testWidgets(
    'los datos del plan no se pierden como etiqueta junto a botones',
    (tester) async {
      final plans = TestPlans();
      await plans.save(
        SavedPlan(
          title: 'Plan para lector',
          city: City.quito,
          activity: Activity.walking,
          month: 1,
          preferences: Activity.walking.defaults,
          datasetId: 'quito-power-2001-2024',
          downloadedAt: DateTime.utc(2026, 12, 7),
          notes: 'Nota accesible de prueba',
        ),
      );
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(home: PlansPage(repository: plans)),
        );
        await tester.pumpAndSettle();
        for (final finder in [
          find.text('Plan para lector'),
          find.text('Quito · Caminar · Enero'),
          find.textContaining('Temperatura 15'),
          find.text('Nota accesible de prueba'),
        ]) {
          await tester.scrollUntilVisible(finder, 200);
          final node = tester.getSemantics(finder);
          expect(node.childrenCount, 0);
          expect(
            node.getSemanticsData().label,
            tester.widget<Text>(finder).data,
          );
          expect(
            node.getSemanticsData().hasAction(ui.SemanticsAction.tap),
            isFalse,
          );
        }
      } finally {
        await tester.pumpWidget(const SizedBox());
        handle.dispose();
      }
    },
  );

  testWidgets('los párrafos de portada son texto separado del encabezado', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        AireLibreApp(repository: UnusedRepository(), plans: TestPlans()),
      );
      await tester.pumpAndSettle();
      final paragraphs = [
        'NATURALEZA A TU RITMO',
        'Tu próxima salida, con menos imprevistos. Descubre cuándo '
            'disfrutar de tus actividades favoritas y prepara tu próxima '
            'aventura al aire libre.',
        'Paisaje ilustrado · Históricos de NASA POWER',
        'Explora los históricos, compara tus preferencias y conserva tu plan.',
        'Los patrones históricos no son un pronóstico diario ni '
            'garantizan condiciones seguras para una actividad.',
      ];
      final ids = <int>{};
      for (final text in paragraphs) {
        await tester.ensureVisible(find.text(text));
        await tester.pumpAndSettle();
        final node = tester.getSemantics(find.text(text));
        final data = node.getSemanticsData();
        expect(data.label, text, reason: 'El párrafo debe conservar su texto');
        expect(
          node.childrenCount,
          0,
          reason: 'No debe ser etiqueta de un grupo',
        );
        expect(data.flagsCollection.isHeader, isFalse);
        expect(data.flagsCollection.isButton, isFalse);
        expect(data.hasAction(ui.SemanticsAction.tap), isFalse);
        expect(
          ids.add(node.id),
          isTrue,
          reason: 'Cada bloque tiene un nodo propio',
        );
      }
      await tester.ensureVisible(
        find.text('Una salida empieza con una buena idea'),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Una salida empieza con una buena idea')),
        matchesSemantics(
          label: 'Una salida empieza con una buena idea',
          isHeader: true,
        ),
      );
    } finally {
      await tester.pumpWidget(const SizedBox());
      handle.dispose();
    }
  });

  testWidgets(
    'la introducción de comparación conserva párrafos independientes',
    (tester) async {
      final handle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          AireLibreApp(repository: UnusedRepository(), plans: TestPlans()),
        );
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          find.text('Comparar meses').hitTestable(),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text('Comparar meses'));
        await tester.pumpAndSettle();
        for (final text in [
          'PLANIFICA A TU RITMO',
          'Elige dónde y qué quieres hacer. Después ajusta tus preferencias.',
        ]) {
          final node = tester.getSemantics(find.text(text));
          expect(node.getSemanticsData().label, text);
          expect(node.childrenCount, 0);
          expect(node.flagsCollection.isHeader, isFalse);
        }
        expect(
          tester.getSemantics(find.text('Encuentra tu mes')),
          matchesSemantics(label: 'Encuentra tu mes', isHeader: true),
        );
      } finally {
        await tester.pumpWidget(const SizedBox());
        handle.dispose();
      }
    },
  );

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
        '3 ciudades',
        '9 actividades',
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
