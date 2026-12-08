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
      evidence: PlanEvidence(
        summary: MonthlySummary(
          month: month,
          temperatureC: 20,
          rainMmPerDay: 2,
          windMps: 4,
          temperatureYears: 24,
          rainYears: 24,
          windYears: 24,
        ),
        score: 3,
        periodStart: 2001,
        periodEnd: 2024,
        sourceUri: Uri.parse(
          'https://power.larc.nasa.gov/api/temporal/monthly/point',
        ),
        apiVersion: 'test-fixture',
        gridLatitude: -0.25,
        gridLongitude: -78.5,
      ),
    );

void main() {
  sqfliteFfiInit();
  test(
    'migration v2 to v3 preserves legacy plans without inventing evidence',
    () async {
      final temp = await Directory.systemTemp.createTemp('airelibre-v2-');
      final path = '${temp.path}/legacy.db';
      var db = AppDatabase(databaseFactoryFfi, path: path);
      try {
        final source = BundledClimateSource(
          (path) => File(path).readAsString(),
        );
        final nasa = await source.load(City.quito);
        await SqliteClimateDatasetStore(db).replace(nasa);
        final id = await SqlitePlanRepository(db).save(plan());
        // Remove the only v3 column to reproduce the original v2 schema.
        final connection = await db.connection;
        await connection.execute('ALTER TABLE plans DROP COLUMN evidence_json');
        await connection.setVersion(2);
        await db.close();
        db = AppDatabase(databaseFactoryFfi, path: path);
        final repo = SqlitePlanRepository(db);
        final legacy = (await repo.list()).single;
        expect(await (await db.connection).getVersion(), 3);
        expect(legacy.id, id);
        expect(legacy.evidence, isNull);
        expect(legacy.notes, plan().notes);
        expect(
          (await SqliteClimateDatasetStore(db).read(City.quito))!
              .observations
              .length,
          288,
        );
        await repo.save(
          SavedPlan(
            id: legacy.id,
            title: 'Título nuevo',
            city: legacy.city,
            activity: legacy.activity,
            month: legacy.month,
            preferences: legacy.preferences,
            datasetId: legacy.datasetId,
            downloadedAt: legacy.downloadedAt,
            notes: legacy.notes,
          ),
        );
        expect((await repo.list()).single.evidence, isNull);
        await repo.save(plan(title: 'Plan nuevo con copia'));
        expect((await repo.list()).first.evidence, isNotNull);
      } finally {
        await db.close();
        await temp.delete(recursive: true);
      }
    },
  );

  test(
    'failed SQL edit leaves the archived plan intact and can be retried',
    () async {
      final db = AppDatabase(databaseFactoryFfi, path: inMemoryDatabasePath);
      try {
        final repo = SqlitePlanRepository(db);
        final id = await repo.save(plan());
        final connection = await db.connection;
        await connection.execute(
          '''CREATE TRIGGER reject_plan_edit BEFORE UPDATE ON plans
        BEGIN SELECT RAISE(ABORT, 'test write failure'); END''',
        );
        await expectLater(
          repo.save(plan(id: id, title: 'Intento')),
          throwsA(isA<DatabaseException>()),
        );
        expect((await repo.list()).single.title, 'Mi caminata');
        expect((await repo.list()).single.evidence!.score, 3);
        await connection.execute('DROP TRIGGER reject_plan_edit');
        await repo.save(plan(id: id, title: 'Reintento'));
        expect((await repo.list()).single.title, 'Reintento');
        await expectLater(repo.save(plan(id: id + 100)), throwsStateError);
      } finally {
        await db.close();
      }
    },
  );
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
      await SqlitePlanRepository(db).save(plan(id: id, title: 'Editado'));
      final rows = await SqlitePlanRepository(db).list();
      expect(rows.first.id, other);
      expect(rows.first.title, 'Otro plan');
      expect(rows.last.title, 'Editado');
      expect(rows.last.month, 1);
      await expectLater(
        SqlitePlanRepository(db).save(plan(id: id, month: 8)),
        throwsArgumentError,
      );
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
          throwsA(isA<FormatException>()),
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
    'migration v1 to v3 preserves existing NASA data and adds plans',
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
        expect(await (await db.connection).getVersion(), 3);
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
