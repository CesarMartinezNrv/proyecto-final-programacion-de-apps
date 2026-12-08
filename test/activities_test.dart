import 'dart:io';
import 'dart:ui' as ui;

import 'package:airelibre_ecuador/app.dart';
import 'package:airelibre_ecuador/data/app_database.dart';
import 'package:airelibre_ecuador/data/climate_repository_impl.dart';
import 'package:airelibre_ecuador/data/sqlite_plan_repository.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/planning.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'planning_flow_test.dart' show TestPlans;

Future<void> capture(WidgetTester tester, String name) async {
  if (!const bool.fromEnvironment('AIRELIBRE_CAPTURE')) return;
  final context = tester.element(find.byType(MaterialApp));
  await tester.runAsync(
    () => precacheImage(
      const AssetImage('assets/images/andino-hero.png'),
      context,
    ),
  );
  await tester.pumpAndSettle();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('preview')),
  );
  await tester.runAsync(() async {
    final image = await boundary.toImage();
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await Directory('build/interfaz').create(recursive: true);
      await File('build/interfaz/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (!const bool.fromEnvironment('AIRELIBRE_CAPTURE')) return;
    final text = FontLoader('Roboto');
    for (final name in ['regular', 'medium', 'bold']) {
      text.addFont(rootBundle.load('assets/fonts/roboto-$name.ttf'));
    }
    await text.load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });
  test('amplía actividades sin renombrar identificadores persistidos', () {
    expect(
      Activity.values.map((a) => a.name),
      containsAll([
        'walking',
        'cycling',
        'picnic',
        'running',
        'hiking',
        'football',
        'basketball',
        'tennis',
        'volleyball',
      ]),
    );
    expect(Activity.values.map((a) => a.label).toSet().length, 9);
    for (final a in Activity.values) {
      expect(a.defaults.error, isNull);
    }
  });

  test(
    'todos los deportes y planes anteriores conservan identidad al reabrir',
    () async {
      sqfliteFfiInit();
      final directory = await Directory.systemTemp.createTemp(
        'airelibre-sports-',
      );
      final path = '${directory.path}/sports.db';
      var db = AppDatabase(databaseFactoryFfi, path: path);
      try {
        final source = BundledClimateSource(
          (path) => File(path).readAsString(),
        );
        final dataset = await source.load(City.quito);
        final summary = summarizeMonths(dataset.observations).first;
        for (final activity in Activity.values) {
          final preferences = activity.defaults;
          await SqlitePlanRepository(db).save(
            SavedPlan(
              title: 'Prueba ${activity.label}',
              city: City.quito,
              activity: activity,
              month: summary.month,
              preferences: preferences,
              datasetId: dataset.id,
              downloadedAt: dataset.downloadedAt,
              evidence: PlanEvidence.capture(dataset, summary, preferences),
            ),
          );
        }
        await db.close();
        db = AppDatabase(databaseFactoryFfi, path: path);
        final plans = await SqlitePlanRepository(db).list();
        expect(plans.length, 9);
        expect(plans.map((p) => p.activity).toSet(), Activity.values.toSet());
        for (final p in plans) {
          expect(p.error, isNull);
          expect(
            p.evidence!.score,
            compareMonths([summary], p.preferences).single.score,
          );
        }
      } finally {
        await db.close();
        await directory.delete(recursive: true);
      }
    },
  );

  testWidgets('seleccionar fútbol y comparar a 320 px con texto al 200 %', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final climate = ClimateRepositoryImpl(
      bundled: BundledClimateSource(
        (path) async => File(path).readAsStringSync(),
      ),
      fetch: (_) async => throw const HttpException('offline'),
      store: MemoryClimateDatasetStore(),
    );
    await tester.pumpWidget(
      AireLibreApp(repository: climate, plans: TestPlans()),
    );
    final appContext = tester.element(find.byType(Scaffold).first);
    // Apply scaling above the routes as the operating system would.
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    await tester.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('preview'),
        child: MaterialApp(
          debugShowCheckedModeBanner: app.debugShowCheckedModeBanner,
          theme: Theme.of(appContext),
          locale: app.locale,
          supportedLocales: app.supportedLocales,
          localizationsDelegates: app.localizationsDelegates,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: app.home,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await capture(tester, 'inicio-movil-texto200');
    await tester.scrollUntilVisible(
      find.text('Comparar meses').hitTestable(),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Comparar meses'));
    await tester.pumpAndSettle();
    final choice = find.byKey(const ValueKey('activity-football'));
    await tester.scrollUntilVisible(
      choice.hitTestable(),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(choice);
    await tester.pumpAndSettle();
    await capture(tester, 'actividades-movil-texto200');
    final compare = find.text('Comparar con mis preferencias');
    await tester.scrollUntilVisible(
      compare.hitTestable(),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(compare);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Resultados: Quito · Fútbol'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Resultados: Quito · Fútbol'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'inicio y selector de actividades en escritorio sin desbordamientos',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final climate = ClimateRepositoryImpl(
        bundled: BundledClimateSource(
          (path) async => File(path).readAsStringSync(),
        ),
        fetch: (_) async => throw const HttpException('offline'),
        store: MemoryClimateDatasetStore(),
      );
      await tester.pumpWidget(
        RepaintBoundary(
          key: const ValueKey('preview'),
          child: AireLibreApp(repository: climate, plans: TestPlans()),
        ),
      );
      await tester.pumpAndSettle();
      await capture(tester, 'inicio-escritorio');
      await tester.tap(find.text('Comparar meses'));
      await tester.pumpAndSettle();
      await capture(tester, 'actividades-escritorio');
      expect(find.byType(ChoiceChip), findsNWidgets(9));
      expect(tester.takeException(), isNull);
    },
  );
}
