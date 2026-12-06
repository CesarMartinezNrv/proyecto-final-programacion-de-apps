import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';

import '../domain/climate.dart';
import '../domain/climate_repository.dart';
import '../domain/planning.dart';

/// One schema version shared by climate imports and personal plans.
class AppDatabase implements ClimateDatasetStore, PlanRepository {
  AppDatabase(this.database);
  final Database database;

  static Future<AppDatabase> open(DatabaseFactory factory, String path) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute(
            'CREATE TABLE climate (city TEXT PRIMARY KEY, payload TEXT NOT NULL)',
          );
          await db.execute(
            '''CREATE TABLE plans (
          id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL,
          city TEXT NOT NULL, activity TEXT NOT NULL, month INTEGER NOT NULL CHECK(month BETWEEN 1 AND 12),
          min_temp REAL NOT NULL, max_temp REAL NOT NULL, rain REAL NOT NULL, wind REAL NOT NULL,
          dataset TEXT NOT NULL, downloaded TEXT NOT NULL, rules TEXT NOT NULL, notes TEXT NOT NULL)''',
          );
        },
      ),
    );
    return AppDatabase(db);
  }

  @override
  Future<ClimateDataset?> read(City city) async {
    final rows = await database.query(
      'climate',
      where: 'city = ?',
      whereArgs: [city.name],
    );
    if (rows.isEmpty) return null;
    final p =
        jsonDecode(rows.single['payload'] as String) as Map<String, dynamic>;
    return ClimateDataset(
      city: city,
      sourceUri: Uri.parse(p['uri'] as String),
      downloadedAt: DateTime.parse(p['downloaded'] as String),
      apiVersion: p['version'] as String,
      gridLatitude: (p['lat'] as num).toDouble(),
      gridLongitude: (p['lon'] as num).toDouble(),
      observations: (p['rows'] as List).map((value) {
        final r = value as List;
        return MonthlyObservation(
          year: r[0] as int,
          month: r[1] as int,
          temperatureC: (r[2] as num?)?.toDouble(),
          rainMmPerDay: (r[3] as num?)?.toDouble(),
          windMps: (r[4] as num?)?.toDouble(),
        );
      }).toList(),
    );
  }

  @override
  Future<void> replace(ClimateDataset d) async {
    final payload = jsonEncode({
      'uri': d.sourceUri.toString(),
      'downloaded': d.downloadedAt.toIso8601String(),
      'version': d.apiVersion,
      'lat': d.gridLatitude,
      'lon': d.gridLongitude,
      'rows': [
        for (final r in d.observations)
          [r.year, r.month, r.temperatureC, r.rainMmPerDay, r.windMps],
      ],
    });
    await database.transaction((txn) async {
      await txn.insert('climate', {
        'city': d.city.name,
        'payload': payload,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  @override
  Future<List<SavedPlan>> list() async {
    final rows = await database.query('plans', orderBy: 'id DESC');
    return rows
        .map(
          (r) => SavedPlan(
            id: r['id'] as int,
            title: r['title'] as String,
            city: City.values.byName(r['city'] as String),
            activity: Activity.values.byName(r['activity'] as String),
            month: r['month'] as int,
            preferences: Preferences(
              (r['min_temp'] as num).toDouble(),
              (r['max_temp'] as num).toDouble(),
              (r['rain'] as num).toDouble(),
              (r['wind'] as num).toDouble(),
            ),
            datasetId: r['dataset'] as String,
            downloadedAt: DateTime.parse(r['downloaded'] as String),
            rules: r['rules'] as String,
            notes: r['notes'] as String,
          ),
        )
        .toList();
  }

  @override
  Future<int> save(SavedPlan p) async {
    if (p.error != null) throw ArgumentError(p.error);
    final values = <String, Object?>{
      'title': p.title.trim(),
      'city': p.city.name,
      'activity': p.activity.name,
      'month': p.month,
      'min_temp': p.preferences.minTemperature,
      'max_temp': p.preferences.maxTemperature,
      'rain': p.preferences.maxRain,
      'wind': p.preferences.maxWind,
      'dataset': p.datasetId,
      'downloaded': p.downloadedAt.toIso8601String(),
      'rules': p.rules,
      'notes': p.notes,
    };
    if (p.id == null) return database.insert('plans', values);
    final count = await database.update(
      'plans',
      values,
      where: 'id = ?',
      whereArgs: [p.id],
    );
    if (count != 1) throw StateError('El plan ya no existe.');
    return p.id!;
  }

  @override
  Future<void> delete(int id) async {
    await database.delete('plans', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() => database.close();
}
