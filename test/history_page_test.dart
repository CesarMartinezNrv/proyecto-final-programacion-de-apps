import 'dart:async';
import 'dart:io';

import 'package:airelibre_ecuador/app.dart';
import 'package:airelibre_ecuador/data/climate_repository_impl.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/climate_repository.dart';
import 'package:airelibre_ecuador/presentation/history_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'history_view_model_test.dart' show historyFor;

class PageRepository implements ClimateRepository {
  Future<ClimateHistory> Function(City, bool) resolve = (city, _) async =>
      historyFor(city);
  @override
  Future<ClimateHistory> load(City city, {bool refresh = false}) =>
      resolve(city, refresh);
}

Future<void> openPage(WidgetTester tester, ClimateRepository repository) async {
  await tester.pumpWidget(
    MaterialApp(home: HistoryPage(repository: repository)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('flujo inicio a copia real, cambio de ciudad y fallo de red', (
    tester,
  ) async {
    // Lectura real de assets fuera del reloj simulado; se inyectan textos exactos.
    final assets = <String, String>{};
    await tester.runAsync(() async {
      for (final name in ['manifest', 'quito', 'guayaquil', 'cuenca']) {
        final path = 'assets/nasa/$name.json';
        assets[path] = await File(path).readAsString();
      }
    });
    final repo = ClimateRepositoryImpl(
      bundled: BundledClimateSource((path) async => assets[path]!),
      fetch: (_) async => throw const ClimateFailure('Sin red'),
      store: MemoryClimateDatasetStore(),
    );
    await tester.pumpWidget(AireLibreApp(repository: repo));
    await tester.scrollUntilVisible(
      find.text('Consultar históricos').hitTestable(),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Consultar históricos'));
    await tester.pumpAndSettle();
    expect(find.text('Quito · 2001–2024'), findsOneWidget);
    expect(find.textContaining('Copia real incluida'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<City>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cuenca').last);
    await tester.pumpAndSettle();
    expect(find.text('Cuenca · 2001–2024'), findsOneWidget);
    await tester.ensureVisible(find.text('Actualizar desde NASA'));
    await tester.tap(find.text('Actualizar desde NASA'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No se pudo actualizar'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.textContaining('mm/día').evaluate().isNotEmpty, isTrue);
    await tester.scrollUntilVisible(
      find.text('Diciembre'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Diciembre'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'muestra carga, error y reintento; sin datos conserva procedencia',
    (tester) async {
      final repo = PageRepository();
      final pending = Completer<ClimateHistory>();
      repo.resolve = (_, _) => pending.future;
      await tester.pumpWidget(MaterialApp(home: HistoryPage(repository: repo)));
      await tester.pump();
      expect(find.text('Cargando históricos…'), findsOneWidget);
      pending.completeError(const ClimateFailure('sin copia'));
      await tester.pumpAndSettle();
      expect(find.textContaining('No pudimos consultar'), findsOneWidget);
      repo.resolve = (city, _) async => historyFor(city, empty: true);
      await tester.tap(find.text('Actualizar desde NASA'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('Sin datos válidos'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Sin datos válidos'), findsOneWidget);
      expect(find.text('Quito · 2001–2024'), findsOneWidget);
    },
  );

  testWidgets('etiquetas, contraste y objetivos accesibles en controles', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await openPage(tester, PageRepository());
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await tester.scrollUntilVisible(
        find.text('Diciembre'),
        500,
        scrollable: find.byType(Scrollable).first,
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    } finally {
      handle.dispose();
    }
  });

  testWidgets('cambiar variable mantiene valores, unidades y meses en texto', (
    tester,
  ) async {
    await openPage(tester, PageRepository());
    await tester.scrollUntilVisible(
      find.byType(DropdownButtonFormField<ClimateMetric>),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byType(DropdownButtonFormField<ClimateMetric>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Temperatura (°C)').last);
    await tester.pumpAndSettle();
    expect(find.text('Temperatura a lo largo del año'), findsOneWidget);
    expect(find.textContaining('18.00 °C'), findsOneWidget);
    await tester.tap(find.byType(DropdownButtonFormField<ClimateMetric>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Viento (m/s)').last);
    await tester.pumpAndSettle();
    expect(find.text('Viento a lo largo del año'), findsOneWidget);
    expect(find.textContaining('2.00 m/s'), findsOneWidget);
  });

  testWidgets('320px y texto al 200% permiten llegar al último mes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: HistoryPage(repository: PageRepository()),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Diciembre'),
      500,
      maxScrolls: 40,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Diciembre'), findsOneWidget);
  });
}
