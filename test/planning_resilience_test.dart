import 'dart:async';

import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/climate_repository.dart';
import 'package:airelibre_ecuador/domain/planning.dart';
import 'package:airelibre_ecuador/presentation/planning_page.dart';
import 'package:airelibre_ecuador/presentation/planning_view_model.dart';
import 'package:airelibre_ecuador/presentation/plans_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'history_page_test.dart' show PageRepository;
import 'history_view_model_test.dart' show historyFor;
import 'planning_flow_test.dart' show TestPlans;

class DeferredClimate implements ClimateRepository {
  final requests = <City, Completer<ClimateHistory>>{};
  @override
  Future<ClimateHistory> load(City city, {bool refresh = false}) =>
      (requests[city] = Completer<ClimateHistory>()).future;
}

class FailingPlans extends TestPlans {
  bool fail = true;
  @override
  Future<int> save(SavedPlan p) async {
    if (fail) throw StateError('database unavailable');
    return super.save(p);
  }
}

class DelayedPlans extends TestPlans {
  final complete = Completer<void>();
  int writes = 0;
  @override
  Future<int> save(SavedPlan p) async {
    writes++;
    await complete.future;
    return super.save(p);
  }
}

SavedPlan samplePlan() {
  final history = historyFor(City.quito);
  return SavedPlan(
    title: 'Plan de prueba',
    city: City.quito,
    activity: Activity.walking,
    month: 1,
    preferences: Activity.walking.defaults,
    datasetId: history.dataset.id,
    downloadedAt: history.dataset.downloadedAt,
    evidence: PlanEvidence.capture(
      history.dataset,
      history.months.first,
      Activity.walking.defaults,
    ),
  );
}

void main() {
  testWidgets('two quick save clicks create only one plan', (tester) async {
    final plans = DelayedPlans();
    await tester.pumpWidget(
      MaterialApp(
        home: PlanEditorPage(repository: plans, plan: samplePlan()),
      ),
    );
    final save = find.text('Guardar cambios');
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.tap(save);
    expect(plans.writes, 1);
    plans.complete.complete();
    await tester.pumpAndSettle();
    expect(plans.rows.length, 1);
  });
  testWidgets(
    'comparison at 320px and 200 percent reaches the last month without overflow',
    (tester) async {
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
          home: PlanningPage(climate: PageRepository(), plans: TestPlans()),
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Comparar con mis preferencias').hitTestable(),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Comparar con mis preferencias'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Diciembre'),
        400,
        maxScrolls: 40,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Diciembre'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.text('Guardar plan'),
        findsNothing,
        reason: 'Diciembre de este contrato falso no contiene mediciones',
      );
    },
  );
  test('a late city response, invalidated request and disposed request are discarded', () async {
    final climate = DeferredClimate();
    final vm = PlanningViewModel(climate, TestPlans());
    final first = vm.compare(
      City.quito,
      Activity.walking,
      Activity.walking.defaults,
    );
    final second = vm.compare(
      City.cuenca,
      Activity.picnic,
      Activity.picnic.defaults,
    );
    climate.requests[City.cuenca]!.complete(historyFor(City.cuenca));
    await second;
    climate.requests[City.quito]!.complete(historyFor(City.quito));
    await first;
    expect(vm.history!.dataset.city, City.cuenca);
    expect(vm.draft(1).city, City.cuenca);
    final changed = vm.compare(
      City.guayaquil,
      Activity.walking,
      Activity.walking.defaults,
    );
    vm.invalidateComparison();
    climate.requests[City.guayaquil]!.complete(historyFor(City.guayaquil));
    await changed;
    expect(vm.history, isNull);
    expect(() => vm.draft(1), throwsStateError);
    final closed = vm.compare(
      City.quito,
      Activity.walking,
      Activity.walking.defaults,
    );
    vm.dispose();
    climate.requests[City.quito]!.complete(historyFor(City.quito));
    await closed;
    expect(vm.history, isNull);
  });

  testWidgets(
    'save StateError keeps user text, clears busy state and permits retry',
    (tester) async {
      final plans = FailingPlans();
      await tester.pumpWidget(
        MaterialApp(
          home: PlanEditorPage(repository: plans, plan: samplePlan()),
        ),
      );
      await tester.enterText(
        find.byType(TextFormField).first,
        'Mi título conservado',
      );
      await tester.enterText(
        find.byType(TextFormField).last,
        'Mis notas conservadas',
      );
      await tester.ensureVisible(find.text('Guardar cambios'));
      await tester.tap(find.text('Guardar cambios'));
      await tester.pumpAndSettle();
      expect(
        find.text('No se pudo guardar. Intenta de nuevo.'),
        findsOneWidget,
      );
      expect(find.text('Mi título conservado'), findsOneWidget);
      expect(find.text('Mis notas conservadas'), findsOneWidget);
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Guardar cambios'),
            )
            .onPressed,
        isNotNull,
      );
      expect(plans.rows, isEmpty);
      plans.fail = false;
      await tester.tap(find.text('Guardar cambios'));
      await tester.pumpAndSettle();
      expect(plans.rows.values.single.title, 'Mi título conservado');
      expect(plans.rows.values.single.evidence, isNotNull);
    },
  );

  testWidgets(
    'editing preferences removes old results and blocks saving until compared again',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PlanningPage(climate: PageRepository(), plans: TestPlans()),
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Comparar con mis preferencias').hitTestable(),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Comparar con mis preferencias'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.widgetWithText(ExpansionTile, 'Enero'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byType(ExpansionTile), findsWidgets);
      final minimum = find.byWidgetPredicate(
        (w) => w is TextFormField && w.controller?.text == '15.0',
      );
      await tester.scrollUntilVisible(
        minimum,
        -300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.enterText(minimum, 'dato inválido');
      await tester.pumpAndSettle();
      expect(find.byType(ExpansionTile), findsNothing);
      expect(find.text('Guardar plan'), findsNothing);
      expect(find.text('dato inválido'), findsOneWidget);
    },
  );

  testWidgets(
    'archived detail is readable at 320px and 200 percent text scale',
    (tester) async {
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
          home: PlanDetailsPage(plan: samplePlan()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.textContaining('Históricos, no pronóstico'),
        400,
        maxScrolls: 40,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('Históricos, no pronóstico'), findsOneWidget);
    },
  );
}
