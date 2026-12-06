import 'dart:io';

import 'package:airelibre_ecuador/data/app_database.dart';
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
    var db = await AppDatabase.open(databaseFactoryFfi, path);
    try {
      expect(await db.list(), isEmpty);
      final id = await db.save(plan());
      final other = await db.save(plan(title: 'Otro plan'));
      await db.close();
      db = await AppDatabase.open(databaseFactoryFfi, path);
      final saved = (await db.list()).last;
      expect(saved.id, id);
      expect(saved.notes, "O'Brien; DROP TABLE plans;");
      expect(saved.downloadedAt, DateTime.utc(2026, 11, 28));
      await db.save(plan(id: id, title: 'Editado', month: 8));
      final rows = await db.list();
      expect(rows.first.id, other);
      expect(rows.first.title, 'Otro plan');
      expect(rows.last.title, 'Editado');
      expect(rows.last.month, 8);
      await expectLater(db.save(plan(title: ' ')), throwsArgumentError);
      await db.delete(id);
      expect((await db.list()).single.id, other);
    } finally {
      await db.close();
      await temp.delete(recursive: true);
    }
  });
  test(
    'NASA import is idempotent, persisted and atomic on invalid JSON values',
    () async {
      final db = await AppDatabase.open(
        databaseFactoryFfi,
        inMemoryDatabasePath,
      );
      try {
        final source = BundledClimateSource(
          (path) => File(path).readAsString(),
        );
        final data = await source.load(City.quito);
        await db.replace(data);
        await db.replace(data);
        expect((await db.database.query('climate')).length, 1);
        final restored = (await db.read(City.quito))!;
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
        await expectLater(db.replace(invalid), throwsA(isA<Object>()));
        expect((await db.read(City.quito))!.gridLatitude, data.gridLatitude);
      } finally {
        await db.close();
      }
    },
  );
}
