import 'dart:io';

import 'package:airelibre_ecuador/data/app_database.dart';
import 'package:airelibre_ecuador/data/climate_repository_impl.dart';
import 'package:airelibre_ecuador/data/sqlite_climate_dataset_store.dart';
import 'package:airelibre_ecuador/data/sqlite_plan_repository.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/planning.dart';
import 'package:airelibre_ecuador/presentation/planning_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);
  test(
    'el plan conserva las mediciones originales tras actualizar NASA y reabrir',
    () async {
      final folder = await Directory.systemTemp.createTemp(
        'airelibre-evidence-',
      );
      final path = '${folder.path}/test.db';
      var db = AppDatabase(databaseFactoryFfi, path: path);
      try {
        final source = BundledClimateSource(
          (path) => File(path).readAsString(),
        );
        final original = await source.load(City.quito);
        final january = summarizeMonths(original.observations).first;
        final copy = PlanEvidence.capture(
          original,
          january,
          Activity.walking.defaults,
        );
        await SqliteClimateDatasetStore(db).replace(original);
        final id = await SqlitePlanRepository(db).save(
          SavedPlan(
            title: 'Ejemplo de comparación',
            city: original.city,
            activity: Activity.walking,
            month: 1,
            preferences: Activity.walking.defaults,
            datasetId: original.id,
            downloadedAt: original.downloadedAt,
            evidence: copy,
          ),
        );
        final replacement = ClimateDataset(
          city: original.city,
          sourceUri: original.sourceUri,
          downloadedAt: original.downloadedAt.add(const Duration(days: 1)),
          apiVersion: original.apiVersion,
          gridLatitude: original.gridLatitude,
          gridLongitude: original.gridLongitude,
          observations: original.observations
              .map(
                (r) => MonthlyObservation(
                  year: r.year,
                  month: r.month,
                  temperatureC: r.temperatureC! + 1,
                  rainMmPerDay: r.rainMmPerDay,
                  windMps: r.windMps,
                ),
              )
              .toList(),
        );
        await SqliteClimateDatasetStore(db).replace(replacement);
        await db.close();
        db = AppDatabase(databaseFactoryFfi, path: path);
        final plan = (await SqlitePlanRepository(db).list()).single;
        expect(plan.id, id);
        expect(
          plan.evidence,
          isNotNull,
          reason:
              'La guía exige copia o referencia inmutable de valores usados',
        );
        expect(plan.evidence!.summary.temperatureC, january.temperatureC);
        expect(plan.evidence!.summary.rainMmPerDay, january.rainMmPerDay);
        expect(plan.evidence!.summary.windMps, january.windMps);
        expect(plan.evidence!.summary.rainYears, january.rainYears);
        expect(plan.evidence!.sourceUri, original.sourceUri);
        expect(plan.evidence!.score, copy.score);
        expect(plan.downloadedAt, original.downloadedAt);
        final current = (await SqliteClimateDatasetStore(db).read(City.quito))!;
        expect(
          summarizeMonths(current.observations).first.temperatureC,
          closeTo(january.temperatureC! + 1, 1e-10),
        );
      } finally {
        await db.close();
        await folder.delete(recursive: true);
      }
    },
  );

  test('el redondeo explica el límite sin alterar la puntuación', () {
    const m = MonthlySummary(
      month: 1,
      temperatureC: 20,
      rainMmPerDay: 2,
      windMps: 4.0001,
      temperatureYears: 24,
      rainYears: 24,
      windYears: 24,
    );
    final result = compareMonths([m], const Preferences(20, 20, 2, 4)).single;
    expect(result.score, 2);
    expect(result.reasons.last, contains('Viento 4 m/s; máximo 4 m/s'));
    expect(result.reasons.last, contains('valores sin redondear'));
    final negative = MonthlySummary(
      month: 1,
      temperatureC: 20,
      rainMmPerDay: -1,
      windMps: 2,
      temperatureYears: 24,
      rainYears: 24,
      windYears: 24,
    );
    expect(
      compareMonths([negative], const Preferences(15, 25, 2, 4)).single.score,
      isNull,
    );
  });

  test(
    'preferencias inválidas no reemplazan la comparación válida anterior',
    () async {
      final source = BundledClimateSource((path) => File(path).readAsString());
      final climate = ClimateRepositoryImpl(
        bundled: source,
        fetch: source.load,
        store: MemoryClimateDatasetStore(),
      );
      final database = AppDatabase(
        databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      final vm = PlanningViewModel(climate, SqlitePlanRepository(database));
      try {
        await vm.compare(
          City.quito,
          Activity.walking,
          const Preferences(15, 26, 3, 5),
        );
        final valid = vm.preferences;
        await vm.compare(
          City.quito,
          Activity.walking,
          const Preferences(30, 20, 3, 5),
        );
        expect(vm.preferences, same(valid));
        expect(vm.results, isEmpty);
        expect(vm.history, isNull);
      } finally {
        vm.dispose();
        await database.close();
      }
    },
  );
}
