import 'dart:io';

import 'package:airelibre_ecuador/data/app_database.dart';
import 'package:airelibre_ecuador/data/sqlite_plan_repository.dart';
import 'package:airelibre_ecuador/data/sqlite_climate_dataset_store.dart';
import 'package:airelibre_ecuador/data/climate_repository_impl.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/planning.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

SavedPlan plan({int? id, String title = 'Mi caminata', int month = 1}) =>
    SavedPlan(
      id: id,
      title: title,
      city: City.quito,
      activity: Activity.walking,
      month: month,
      preferences: Activity.walking.defaults,
      datasetId: 'quito-power-2001-2024',
      downloadedAt: DateTime.utc(2026, 11, 28),
      notes: "O'Brien; DROP TABLE plans;",
    );

void main() {
  sqfliteFfiInit();
  test('SQLite file survives close/reopen; CRUD targets correct ID; SQL stays data', () async {
    final temp = await Directory.systemTemp.createTemp('airelibre-test-');
    final path = '${temp.path}/test.db';
    var db = AppDatabase(databaseFactoryFfi, path: path);
    try {
      expect(await SqlitePlanRepository(db).list(), isEmpty);
      final id = await SqlitePlanRepository(db).save(plan());
      final other = await SqlitePlanRepository(db)
          .save(plan(title: 'Otro plan'));
      await db.close();
      db = AppDatabase(databaseFactoryFfi, path: path);
      final saved = (await SqlitePlanRepository(db).list()).last;
      expect(saved.id, id);
      expect(saved.notes, "O'Brien; DROP TABLE plans;");
      expect(saved.downloadedAt, DateTime.utc(2026, 11, 28));
      await SqlitePlanRepository(db)
          .save(plan(id: id, title: 'Editado', month: 8));
      final rows = await SqlitePlanRepository(db).list();
      expect(rows.first.id, other);
      expect(rows.first.title, 'Otro plan');
      expect(rows.last.title, 'Editado');
      expect(rows.last.month, 8);
      await expectLater(
        SqlitePlanRepository(db).save(plan(title: ' ')),
        throwsArgumentError,
      );
      await SqlitePlanRepository(db).delete(id);
      expect((await SqlitePlanRepository(db).list()).single.id, other);
    } finally {
      await db.close();
      await temp.delete(recursive: true);
    }
  });
  test(
    'NASA import is idempotent, persisted and atomic on invalid JSON values',
    () async {
      final db = AppDatabase(databaseFactoryFfi, path: inMemoryDatabasePath);
      try {
        final source = BundledClimateSource(
          (path) => File(path).readAsString(),
        );
        final data = await source.load(City.quito);
        await SqliteClimateDatasetStore(db).replace(data);
        await SqliteClimateDatasetStore(db).replace(data);
        expect(
          (await (await db.connection).query('climate_datasets')).length,
          1,
        );
        final restored = (await SqliteClimateDatasetStore(db)
            .read(City.quito))!;
        expect(restored.observations.length, 288);
        expect(restored.sourceUri, data.sourceUri);
        expect(
          restored.observations.first.temperatureC,
          data.observations.first.temperatureC,
        );
        final invalid = ClimateDataset(
          city: data.city,
          sourceUri: data.sourceUri,
          downloadedAt: data.downloadedAt,
          apiVersion: data.apiVersion,
          gridLatitude: double.nan,
          gridLongitude: data.gridLongitude,
          observations: data.observations,
        );
        await expectLater(
          SqliteClimateDatasetStore(db).replace(invalid),
          throwsA(isA<Object>()),
        );
        expect(
          (await SqliteClimateDatasetStore(db).read(City.quito))!.gridLatitude,
          data.gridLatitude,
        );
      } finally {
        await db.close();
      }
    },
  );
  test(
    'migration v1 to v2 preserves existing NASA data and adds plans',
    () async {
      final temp = await Directory.systemTemp.createTemp(
        'airelibre-migration-',
      );
      final path = '${temp.path}/v1.db';
      var db = AppDatabase(databaseFactoryFfi, path: path);
      try {
        final source = BundledClimateSource(
          (path) => File(path).readAsString(),
        );
        await SqliteClimateDatasetStore(db)
            .replace(await source.load(City.cuenca));
        final connection = await db.connection;
        // Exactly the original v1 schema: two climate tables, no plans.
        await connection.execute('DROP TABLE plans');
        await connection.setVersion(1);
        await db.close();
        db = AppDatabase(databaseFactoryFfi, path: path);
        expect(
          (await SqliteClimateDatasetStore(db).read(City.cuenca))!
              .observations
              .length,
          288,
        );
        expect(await (await db.connection).getVersion(), 2);
        expect(await SqlitePlanRepository(db).list(), isEmpty);
        await SqlitePlanRepository(db).save(plan());
        expect(
          (await SqlitePlanRepository(db).list()).single.title,
          'Mi caminata',
        );
      } finally {
        await db.close();
        await temp.delete(recursive: true);
      }
    },
  );
}
