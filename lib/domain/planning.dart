import 'climate.dart';

const rulesVersion = 'affinity-v1';

enum Activity {
  walking('Caminar', Preferences(15, 26, 3, 5)),
  cycling('Ciclismo recreativo', Preferences(16, 28, 2, 4)),
  picnic('Picnic', Preferences(18, 28, 1, 3));

  const Activity(this.label, this.defaults);
  final String label;
  final Preferences defaults;
}

class Preferences {
  const Preferences(
    this.minTemperature,
    this.maxTemperature,
    this.maxRain,
    this.maxWind,
  );
  final double minTemperature;
  final double maxTemperature;
  final double maxRain;
  final double maxWind;

  String? get error {
    if (![
      minTemperature,
      maxTemperature,
      maxRain,
      maxWind,
    ].every((v) => v.isFinite)) {
      return 'Introduce números finitos.';
    }
    if (minTemperature < -60 ||
        maxTemperature > 60 ||
        minTemperature > maxTemperature) {
      return 'La temperatura debe estar entre −60 y 60 °C; mínimo ≤ máximo.';
    }
    if (maxRain < 0 || maxRain > 1000 || maxWind < 0 || maxWind > 150) {
      return 'Lluvia: 0–1000 mm/día. Viento: 0–150 m/s.';
    }
    return null;
  }
}

class MonthAffinity {
  const MonthAffinity(this.summary, this.score, this.reasons);
  final MonthlySummary summary;
  final int? score;
  final List<String> reasons;
}

List<MonthAffinity> compareMonths(List<MonthlySummary> months, Preferences p) {
  if (p.error != null) throw ArgumentError(p.error);
  bool valid(double? v) => v != null && v.isFinite && v != -999;
  final results = months.map((m) {
    if (![m.temperatureC, m.rainMmPerDay, m.windMps].every(valid)) {
      return MonthAffinity(m, null, const [
        'Datos insuficientes: falta una variable requerida.',
      ]);
    }
    final checks = [
      m.temperatureC! >= p.minTemperature &&
          m.temperatureC! <= p.maxTemperature,
      m.rainMmPerDay! <= p.maxRain,
      m.windMps! <= p.maxWind,
    ];
    final descriptions = [
      'Temperatura ${m.temperatureC!.toStringAsFixed(2)} °C; rango ${p.minTemperature}–${p.maxTemperature} °C',
      'Lluvia ${m.rainMmPerDay!.toStringAsFixed(2)} mm/día; máximo ${p.maxRain} mm/día',
      'Viento ${m.windMps!.toStringAsFixed(2)} m/s; máximo ${p.maxWind} m/s',
    ];
    return MonthAffinity(m, checks.where((v) => v).length, [
      for (var i = 0; i < 3; i++)
        '${checks[i] ? 'Cumple' : 'No cumple'}: ${descriptions[i]}',
    ]);
  }).toList();
  results.sort((a, b) {
    final score = (b.score ?? -1).compareTo(a.score ?? -1);
    return score == 0 ? a.summary.month.compareTo(b.summary.month) : score;
  });
  return results;
}

class SavedPlan {
  const SavedPlan({
    this.id,
    required this.title,
    required this.city,
    required this.activity,
    required this.month,
    required this.preferences,
    required this.datasetId,
    required this.downloadedAt,
    this.rules = rulesVersion,
    this.notes = '',
  });
  final int? id;
  final String title;
  final City city;
  final Activity activity;
  final int month;
  final Preferences preferences;
  final String datasetId;
  final DateTime downloadedAt;
  final String rules;
  final String notes;

  String? get error {
    if (title.trim().isEmpty || title.trim().length > 100) {
      return 'El título debe tener 1–100 caracteres.';
    }
    if (notes.length > 2000) return 'Las notas admiten hasta 2000 caracteres.';
    if (month < 1 || month > 12) return 'Selecciona un mes válido.';
    if (datasetId.isEmpty || rules.isEmpty) {
      return 'Falta la procedencia del plan.';
    }
    return preferences.error;
  }
}

abstract interface class PlanRepository {
  Future<List<SavedPlan>> list();
  Future<int> save(SavedPlan plan);
  Future<void> delete(int id);
}
