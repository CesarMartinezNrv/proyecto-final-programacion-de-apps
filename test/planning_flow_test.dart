import 'dart:io';

import 'package:airelibre_ecuador/app.dart';
import 'package:airelibre_ecuador/data/climate_repository_impl.dart';
import 'package:airelibre_ecuador/domain/planning.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class TestPlans implements PlanRepository {
  final rows = <int, SavedPlan>{};
  int next = 0;
  int deleteCalls = 0;
  @override
  Future<List<SavedPlan>> list() async => rows.values.toList();
  @override
  Future<int> save(SavedPlan p) async {
    final id = p.id ?? ++next;
    rows[id] = SavedPlan(
      id: id,
      title: p.title,
      city: p.city,
      activity: p.activity,
      month: p.month,
      preferences: p.preferences,
      datasetId: p.datasetId,
      downloadedAt: p.downloadedAt,
      notes: p.notes,
      rules: p.rules,
      evidence: p.evidence,
    );
    return id;
  }

  @override
  Future<void> delete(int id) async {
    deleteCalls++;
    rows.remove(id);
  }
}

void main() {
  testWidgets(
    'real NASA assets → compare → create → read → edit → cancel delete → delete',
    (tester) async {
      final files = <String, String>{};
      for (final path in ['manifest', 'quito']) {
        files['assets/nasa/$path.json'] = File('assets/nasa/$path.json')
            .readAsStringSync();
      }
      final climate = ClimateRepositoryImpl(
        bundled: BundledClimateSource((path) async => files[path]!),
        fetch: (_) async => throw const HttpException('offline'),
        store: MemoryClimateDatasetStore(),
      );
      final plans = TestPlans();
      await tester.pumpWidget(AireLibreApp(repository: climate, plans: plans));
      await tester.scrollUntilVisible(
        find.text('Comparar meses').hitTestable(),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Comparar meses'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Comparar con mis preferencias').hitTestable(),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Comparar con mis preferencias'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Resultados: Quito · Caminar'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Resultados: Quito · Caminar'), findsOneWidget);
      expect(find.textContaining(' · descarga '), findsNothing);
      expect(find.byType(SelectableText), findsNothing);
      expect(find.textContaining('Afinidad: preferencias'), findsNothing);
      final tile = find.widgetWithText(ExpansionTile, 'Junio');
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(tile);
      await tester.pumpAndSettle();
      final save = find.widgetWithText(FilledButton, 'Guardar plan');
      await tester.scrollUntilVisible(
        save,
        200,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(TextFormField).first).dy -
            tester.getBottomLeft(find.text('Quito · Caminar')).dy,
        greaterThanOrEqualTo(24),
      );
      await tester.enterText(
        find.byType(TextFormField).first,
        'Salida de prueba',
      );
      await tester.ensureVisible(find.text('Guardar cambios'));
      await tester.tap(find.text('Guardar cambios'));
      await tester.pumpAndSettle();
      expect(plans.rows.values.single.title, 'Salida de prueba');
      // Let the visible save confirmation finish before interacting below it.
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Mis planes').hitTestable(),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Mis planes'));
      await tester.pumpAndSettle();
      expect(find.text('Salida de prueba'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Editar').hitTestable(),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Editar'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Salida editada',
      );
      await tester.ensureVisible(find.text('Guardar cambios'));
      await tester.tap(find.text('Guardar cambios'));
      await tester.pumpAndSettle();
      expect(find.text('Salida editada'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Eliminar').hitTestable(),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(plans.rows.length, 1);
      expect(plans.deleteCalls, 0);
      await tester.tap(find.text('Eliminar'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
      await tester.pumpAndSettle();
      expect(plans.rows, isEmpty);
      expect(plans.deleteCalls, 1);
      expect(find.textContaining('Todavía no hay planes'), findsOneWidget);
    },
  );
}
