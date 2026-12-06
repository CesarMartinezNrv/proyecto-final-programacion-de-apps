import '../domain/climate.dart';
import '../domain/planning.dart';
import 'app_database.dart';

class SqlitePlanRepository implements PlanRepository {
  SqlitePlanRepository(this.database);
  final AppDatabase database;

  @override
  Future<List<SavedPlan>> list() async {
    final db = await database.connection;
    final rows = await db.query('plans', orderBy: 'id DESC');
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
    final db = await database.connection;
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
    if (p.id == null) return db.insert('plans', values);
    final count = await db.update(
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
    final db = await database.connection;
    await db.delete('plans', where: 'id = ?', whereArgs: [id]);
  }
}
