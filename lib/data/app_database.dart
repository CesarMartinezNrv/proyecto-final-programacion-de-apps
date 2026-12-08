import 'package:sqflite_common/sqlite_api.dart';

/// One connection per database. The factory supplies native or browser SQLite.
class AppDatabase {
  AppDatabase(this.factory, {this.path = 'airelibre.db'});

  final DatabaseFactory factory;
  final String path;
  Future<Database>? _connection;

  Future<Database> get connection => _connection ??= _open();

  static Future<void> _createPlans(Database db) => db.execute('''
    CREATE TABLE plans (
      id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL,
      city TEXT NOT NULL, activity TEXT NOT NULL,
      month INTEGER NOT NULL CHECK(month BETWEEN 1 AND 12),
      min_temp REAL NOT NULL, max_temp REAL NOT NULL,
      rain REAL NOT NULL, wind REAL NOT NULL,
      dataset TEXT NOT NULL, downloaded TEXT NOT NULL,
      rules TEXT NOT NULL, notes TEXT NOT NULL, evidence_json TEXT)
  ''');

  Future<Database> _open() async {
    try {
      return await factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 3,
          onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE climate_datasets (
                id TEXT PRIMARY KEY NOT NULL,
                city TEXT NOT NULL,
                first_year INTEGER NOT NULL,
                last_year INTEGER NOT NULL CHECK (last_year >= first_year),
                source_uri TEXT NOT NULL,
                downloaded_at TEXT NOT NULL,
                api_version TEXT NOT NULL,
                grid_latitude REAL NOT NULL,
                grid_longitude REAL NOT NULL,
                UNIQUE (city, first_year, last_year)
              )
            ''');
            await db.execute('''
              CREATE TABLE climate_observations (
                dataset_id TEXT NOT NULL REFERENCES climate_datasets(id)
                  ON DELETE CASCADE,
                year INTEGER NOT NULL CHECK (year BETWEEN 2001 AND 2024),
                month INTEGER NOT NULL CHECK (month BETWEEN 1 AND 12),
                temperature_c REAL,
                rain_mm_per_day REAL CHECK (rain_mm_per_day >= 0),
                wind_mps REAL CHECK (wind_mps >= 0),
                PRIMARY KEY (dataset_id, year, month)
              )
            ''');
            await _createPlans(db);
          },
          onUpgrade: (db, oldVersion, newVersion) async {
            if (oldVersion < 2) {
              await _createPlans(db);
            } else if (oldVersion < 3) {
              await db.execute(
                'ALTER TABLE plans ADD COLUMN evidence_json TEXT',
              );
            }
          },
          onDowngrade: (db, oldVersion, newVersion) async {
            throw StateError(
              'La base requiere una versión más reciente de la app.',
            );
          },
        ),
      );
    } on Object {
      _connection = null;
      rethrow;
    }
  }

  Future<void> close() async {
    final current = _connection;
    _connection = null;
    if (current != null) await (await current).close();
  }
}
