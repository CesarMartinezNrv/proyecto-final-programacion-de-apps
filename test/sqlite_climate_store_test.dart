@TestOn('vm')
library;

import 'dart:io';

import 'package:airelibre_ecuador/data/app_database.dart';
import 'package:airelibre_ecuador/data/climate_repository_impl.dart';
import 'package:airelibre_ecuador/data/sqlite_climate_dataset_store.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory directory;
  late String path;
  late AppDatabase database;
  late SqliteClimateDatasetStore store;

  setUpAll(sqfliteFfiInit);
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('airelibre-sqlite-');
    path = '${directory.path}/climate.db';
    database = AppDatabase(databaseFactoryFfi, path: path);
    store = SqliteClimateDatasetStore(database);
  });
  tearDown(() async {
    await database.close();
    await directory.delete(recursive: true);
  });

  Future<ClimateDataset> bundled(City city) =>
      BundledClimateSource((path) => File(path).readAsString()).load(city);

  ClimateDataset copy(
    ClimateDataset data, {
    List<MonthlyObservation>? rows,
    String? apiVersion,
  }) => ClimateDataset(
    city: data.city,
    sourceUri: data.sourceUri,
    downloadedAt: data.downloadedAt,
    apiVersion: apiVersion ?? data.apiVersion,
    gridLatitude: data.gridLatitude,
    gridLongitude: data.gridLongitude,
    observations: rows ?? data.observations,
  );

  void sameDataset(ClimateDataset actual, ClimateDataset expected) {
    expect(actual.id, expected.id);
    expect(actual.city, expected.city);
    expect(actual.sourceUri, expected.sourceUri);
    expect(actual.downloadedAt, expected.downloadedAt.toUtc());
    expect(actual.downloadedAt.isUtc, isTrue);
    expect(actual.apiVersion, expected.apiVersion);
    expect(actual.gridLatitude, expected.gridLatitude);
    expect(actual.gridLongitude, expected.gridLongitude);
    expect(actual.observations, hasLength(expected.observations.length));
    for (var i = 0; i < expected.observations.length; i++) {
      final a = actual.observations[i];
      final b = expected.observations[i];
      expect(
        [a.year, a.month, a.temperatureC, a.rainMmPerDay, a.windMps],
        [b.year, b.month, b.temperatureC, b.rainMmPerDay, b.windMps],
      );
    }
  }

  test(
    'base nueva, migración y reapertura conservan valores y procedencia',
    () async {
      expect(await store.read(City.quito), isNull);
      final original = await bundled(City.quito);
      final nullable = copy(
        original,
        rows: [
          const MonthlyObservation(year: 2001, month: 1),
          ...original.observations.skip(1),
        ],
      );
      await store.replace(nullable);
      expect(await (await database.connection).getVersion(), 3);
      await database.close();
      expect(await File(path).exists(), isTrue);
      database = AppDatabase(databaseFactoryFfi, path: path);
      store = SqliteClimateDatasetStore(database);
      sameDataset((await store.read(City.quito))!, nullable);
      expect(await (await database.connection).getVersion(), 3);
    },
  );

  test(
    'reimportar no duplica y las tres ciudades conservan 864 meses',
    () async {
      for (final city in City.values) {
        final data = await bundled(city);
        await store.replace(data);
        await store.replace(data);
      }
      final db = await database.connection;
      expect(
        (await db.rawQuery('SELECT COUNT(*) AS n FROM climate_datasets'))
            .single['n'],
        3,
      );
      expect(
        (await db.rawQuery('SELECT COUNT(*) AS n FROM climate_observations'))
            .single['n'],
        864,
      );
      for (final city in City.values) {
        sameDataset((await store.read(city))!, await bundled(city));
      }
      final row = (await db.query('climate_observations', limit: 1)).single;
      await expectLater(
        db.insert('climate_observations', row),
        throwsA(isA<DatabaseException>()),
      );
    },
  );

  test(
    'fallo SQL a mitad del reemplazo revierte metadatos y observaciones',
    () async {
      final original = await bundled(City.quito);
      await store.replace(original);
      final db = await database.connection;
      await db.execute('''
      CREATE TRIGGER interrupt_import BEFORE INSERT ON climate_observations
      WHEN NEW.year = 2001 AND NEW.month = 6
      BEGIN SELECT RAISE(ABORT, 'fallo controlado'); END
    ''');
      await expectLater(
        store.replace(copy(original, apiVersion: 'no debe persistir')),
        throwsA(isA<DatabaseException>()),
      );
      sameDataset((await store.read(City.quito))!, original);
      await database.close();
      database = AppDatabase(databaseFactoryFfi, path: path);
      store = SqliteClimateDatasetStore(database);
      sameDataset((await store.read(City.quito))!, original);
    },
  );

  test('rechaza duplicados, período inválido y valores no finitos antes de escribir', () async {
    final original = await bundled(City.quito);
    await store.replace(original);
    final invalidRows = <MonthlyObservation>[
      original.observations[1],
      const MonthlyObservation(year: 2025, month: 1),
      const MonthlyObservation(year: 2001, month: 0),
      const MonthlyObservation(year: 2001, month: 1, temperatureC: double.nan),
      const MonthlyObservation(year: 2001, month: 1, rainMmPerDay: -1),
      const MonthlyObservation(year: 2001, month: 1, windMps: double.infinity),
      const MonthlyObservation(year: 2001, month: 1, temperatureC: -999),
    ];
    for (final bad in invalidRows) {
      await expectLater(
        store.replace(
          copy(original, rows: [bad, ...original.observations.skip(1)]),
        ),
        throwsFormatException,
      );
      sameDataset((await store.read(City.quito))!, original);
    }
  });

  test('procedencia inválida no modifica la versión anterior', () async {
    final original = await bundled(City.quito);
    await store.replace(original);
    final invalid = ClimateDataset(
      city: original.city,
      sourceUri: Uri.parse('http://example.invalid/not-nasa'),
      downloadedAt: original.downloadedAt,
      apiVersion: original.apiVersion,
      gridLatitude: original.gridLatitude,
      gridLongitude: original.gridLongitude,
      observations: original.observations,
    );
    await expectLater(store.replace(invalid), throwsFormatException);
    sameDataset((await store.read(City.quito))!, original);
  });

  test('base más reciente se rechaza sin borrar datos', () async {
    await store.replace(await bundled(City.quito));
    await (await database.connection).setVersion(4);
    await database.close();
    database = AppDatabase(databaseFactoryFfi, path: path);
    store = SqliteClimateDatasetStore(database);
    await expectLater(store.read(City.quito), throwsStateError);
    final newer = await databaseFactoryFfi.openDatabase(path);
    try {
      expect(await newer.getVersion(), 4);
      expect(
        (await newer.rawQuery('SELECT COUNT(*) AS n FROM climate_observations'))
            .single['n'],
        288,
      );
    } finally {
      await newer.close();
    }
  });

  test(
    'SQL parametrizado conserva texto sin interpretarlo como código',
    () async {
      final original = copy(
        await bundled(City.quito),
        apiVersion: "v'; DROP TABLE climate_datasets;--",
      );
      await store.replace(original);
      sameDataset((await store.read(City.quito))!, original);
    },
  );
}
