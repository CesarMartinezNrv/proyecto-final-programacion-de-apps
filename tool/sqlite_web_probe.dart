// Browser-only integration probe. No production UI or remote NASA request.
import 'dart:convert';
import 'dart:js_interop';

import 'package:airelibre_ecuador/data/app_database.dart';
import 'package:airelibre_ecuador/data/climate_repository_impl.dart';
import 'package:airelibre_ecuador/data/sqlite_climate_dataset_store.dart';
import 'package:airelibre_ecuador/data/sqlite_plan_repository.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/planning.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

@JS('document.title')
external set resultText(JSString value);

void require(bool condition, String message) {
  if (!condition) throw StateError(message);
}

Future<void> main() async {
  final phase = Uri.base.queryParameters['phase']!;
  final database = AppDatabase(
    databaseFactoryFfiWeb,
    path: 'persistence-probe.db',
  );
  final store = SqliteClimateDatasetStore(database);
  final source = BundledClimateSource((path) async {
    final response = await http.get(Uri.base.resolve(path));
    require(response.statusCode == 200, 'fixture $path');
    return response.body;
  });
  final report = <String, Object?>{'phase': phase};
  try {
    for (final city in City.values) {
      final fixture = await source.load(city);
      final expected = ClimateDataset(
        city: city,
        sourceUri: fixture.sourceUri,
        downloadedAt: DateTime.utc(2026, 11, 29, 12),
        apiVersion: 'persisted-probe',
        gridLatitude: fixture.gridLatitude,
        gridLongitude: fixture.gridLongitude,
        observations: [
          const MonthlyObservation(year: 2001, month: 1),
          ...fixture.observations.skip(1),
        ],
      );
      if (phase == 'write') {
        await store.replace(expected);
        await store.replace(expected);
      }
      final actual = await store.read(city);
      require(actual != null, '${city.name}: no persisted dataset');
      require(actual!.apiVersion == expected.apiVersion, 'source version');
      require(actual.downloadedAt == expected.downloadedAt, 'UTC date');
      require(actual.sourceUri == expected.sourceUri, 'source URI');
      require(
        actual.gridLatitude == expected.gridLatitude &&
            actual.gridLongitude == expected.gridLongitude,
        'coordinates',
      );
      require(actual.id == expected.id, 'dataset id');
      require(actual.observations.length == 288, '288 observations');
      for (var i = 0; i < 288; i++) {
        final a = actual.observations[i];
        final b = expected.observations[i];
        require(
          a.year == b.year &&
              a.month == b.month &&
              a.temperatureC == b.temperatureC &&
              a.rainMmPerDay == b.rainMmPerDay &&
              a.windMps == b.windMps,
          '${city.name}: observation $i',
        );
      }
    }
    final db = await database.connection;
    final count = (await db.rawQuery(
      'SELECT COUNT(*) AS n FROM climate_observations',
    )).single['n'];
    require(count == 864, '864 total observations');
    if (phase == 'write') {
      final original = (await store.read(City.quito))!;
      await db.execute('''CREATE TRIGGER interrupt_import
        BEFORE INSERT ON climate_observations
        WHEN NEW.year = 2001 AND NEW.month = 6
        BEGIN SELECT RAISE(ABORT, 'browser rollback probe'); END''');
      var rejected = false;
      try {
        await store.replace(await source.load(City.quito));
      } on Exception {
        rejected = true;
      }
      require(rejected, 'transaction must reject the forced SQL error');
      final restored = (await store.read(City.quito))!;
      require(
        restored.apiVersion == original.apiVersion &&
            restored.downloadedAt == original.downloadedAt &&
            restored.observations.length == 288 &&
            restored.observations.first.temperatureC == null,
        'rollback',
      );
      await db.execute('DROP TRIGGER interrupt_import');
    }
    final version = (await db.rawQuery('PRAGMA user_version'))
        .single['user_version'];
    require(version == 2, 'schema version 2');
    final plans = SqlitePlanRepository(database);
    if (phase == 'write') {
      for (final p in await plans.list()) {
        await plans.delete(p.id!);
      }
      await plans.save(
        SavedPlan(
          title: 'Persistencia web',
          city: City.quito,
          activity: Activity.walking,
          month: 8,
          preferences: Activity.walking.defaults,
          datasetId: 'quito-power-2001-2024',
          downloadedAt: DateTime.utc(2026, 12, 6),
        ),
      );
    }
    final saved = await plans.list();
    require(
      saved.length == 1 &&
          saved.single.title == 'Persistencia web' &&
          saved.single.month == 8,
      'plan persists across browsers',
    );
    if (phase == 'read') {
      final p = saved.single;
      await plans.save(
        SavedPlan(
          id: p.id,
          title: 'Editado en navegador',
          city: p.city,
          activity: p.activity,
          month: 9,
          preferences: p.preferences,
          datasetId: p.datasetId,
          downloadedAt: p.downloadedAt,
        ),
      );
      require((await plans.list()).single.month == 9, 'edit plan');
      await plans.delete(p.id!);
      require((await plans.list()).isEmpty, 'delete plan');
    }
    report.addAll({
      'ok': true,
      'observations': count,
      'schema': version,
      'plans': 'PASS',
    });
  } catch (error, stack) {
    report.addAll({'ok': false, 'error': '$error', 'stack': '$stack'});
  } finally {
    await database.close();
  }
  resultText = jsonEncode(report).toJS;
  await http.post(Uri.base.resolve('result'), body: jsonEncode(report));
}
