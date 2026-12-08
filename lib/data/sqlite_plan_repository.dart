import 'dart:convert';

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
            evidence: _decodeEvidence(r['evidence_json'] as String?),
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
      'downloaded': p.downloadedAt.toUtc().toIso8601String(),
      'rules': p.rules,
      'notes': p.notes,
      'evidence_json': _encodeEvidence(p.evidence),
    };
    if (p.id == null) return db.insert('plans', values);
    return db.transaction((txn) async {
      final rows = await txn.query('plans', where: 'id = ?', whereArgs: [p.id]);
      if (rows.isEmpty) throw StateError('El plan ya no existe.');
      final previous = rows.single;
      for (final key in [
        'city',
        'activity',
        'month',
        'min_temp',
        'max_temp',
        'rain',
        'wind',
        'dataset',
        'rules',
      ]) {
        if (previous[key] != values[key]) {
          throw ArgumentError(
            'El contexto del plan es inmutable; crea uno desde otra comparación.',
          );
        }
      }
      if (!DateTime.parse(previous['downloaded'] as String)
              .isAtSameMomentAs(p.downloadedAt) ||
          _encodeEvidence(
                _decodeEvidence(previous['evidence_json'] as String?),
              ) !=
              values['evidence_json']) {
        throw ArgumentError(
          'No se puede sustituir la evidencia de un plan guardado.',
        );
      }
      await txn.update(
        'plans',
        {'title': values['title'], 'notes': values['notes']},
        where: 'id = ?',
        whereArgs: [p.id],
      );
      return p.id!;
    });
  }

  @override
  Future<void> delete(int id) async {
    final db = await database.connection;
    await db.delete('plans', where: 'id = ?', whereArgs: [id]);
  }
}

String? _encodeEvidence(PlanEvidence? e) => e == null
    ? null
    : jsonEncode({
        'format': 1,
        'month': e.summary.month,
        'temperatureC': e.summary.temperatureC,
        'rainMmPerDay': e.summary.rainMmPerDay,
        'windMps': e.summary.windMps,
        'temperatureYears': e.summary.temperatureYears,
        'rainYears': e.summary.rainYears,
        'windYears': e.summary.windYears,
        'expectedYears': e.summary.expectedYears,
        'score': e.score,
        'periodStart': e.periodStart,
        'periodEnd': e.periodEnd,
        'sourceUri': e.sourceUri.toString(),
        'apiVersion': e.apiVersion,
        'gridLatitude': e.gridLatitude,
        'gridLongitude': e.gridLongitude,
      });

PlanEvidence? _decodeEvidence(String? raw) {
  if (raw == null) return null;
  final e = jsonDecode(raw) as Map<String, dynamic>;
  if (e['format'] != 1) {
    throw const FormatException('Versión de evidencia desconocida.');
  }
  final evidence = PlanEvidence(
    summary: MonthlySummary(
      month: e['month'] as int,
      temperatureC: (e['temperatureC'] as num).toDouble(),
      rainMmPerDay: (e['rainMmPerDay'] as num).toDouble(),
      windMps: (e['windMps'] as num).toDouble(),
      temperatureYears: e['temperatureYears'] as int,
      rainYears: e['rainYears'] as int,
      windYears: e['windYears'] as int,
      expectedYears: e['expectedYears'] as int,
    ),
    score: e['score'] as int,
    periodStart: e['periodStart'] as int,
    periodEnd: e['periodEnd'] as int,
    sourceUri: Uri.parse(e['sourceUri'] as String),
    apiVersion: e['apiVersion'] as String,
    gridLatitude: (e['gridLatitude'] as num).toDouble(),
    gridLongitude: (e['gridLongitude'] as num).toDouble(),
  );
  final error = evidence.error;
  if (error != null) throw FormatException(error);
  return evidence;
}
