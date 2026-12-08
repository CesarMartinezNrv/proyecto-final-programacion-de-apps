import 'climate.dart';
import 'display_number.dart';

const rulesVersion = 'affinity-v1';

enum Activity {
  walking('Caminar', Preferences(15, 26, 3, 5)),
  cycling('Ciclismo recreativo', Preferences(16, 28, 2, 4)),
  picnic('Picnic', Preferences(18, 28, 1, 3)),
  // Shared editable starting point, not sport-specific climate guidance.
  running('Correr', Preferences(15, 26, 3, 5)),
  hiking('Senderismo', Preferences(15, 26, 3, 5)),
  football('Fútbol', Preferences(15, 26, 3, 5)),
  basketball('Baloncesto', Preferences(15, 26, 3, 5)),
  tennis('Tenis', Preferences(15, 26, 3, 5)),
  volleyball('Voleibol', Preferences(15, 26, 3, 5));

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
    if (![m.temperatureC, m.rainMmPerDay, m.windMps].every(valid) ||
        m.rainMmPerDay! < 0 ||
        m.windMps! < 0) {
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
      'Temperatura ${displayNumber(m.temperatureC)} °C; rango ${displayNumber(p.minTemperature)}–${displayNumber(p.maxTemperature)} °C',
      'Lluvia ${displayNumber(m.rainMmPerDay)} mm/día; máximo ${displayNumber(p.maxRain)} mm/día',
      'Viento ${displayNumber(m.windMps)} m/s; máximo ${displayNumber(p.maxWind)} m/s',
    ];
    double rounded(double value) => double.parse(displayNumber(value));
    final roundedChecks = [
      rounded(m.temperatureC!) >= rounded(p.minTemperature) &&
          rounded(m.temperatureC!) <= rounded(p.maxTemperature),
      rounded(m.rainMmPerDay!) <= rounded(p.maxRain),
      rounded(m.windMps!) <= rounded(p.maxWind),
    ];
    return MonthAffinity(m, checks.where((v) => v).length, [
      for (var i = 0; i < 3; i++)
        '${checks[i] ? 'Cumple' : 'No cumple'}: ${descriptions[i]}'
            '${checks[i] != roundedChecks[i] ? ' (comparación con valores sin redondear)' : ''}',
    ]);
  }).toList();
  results.sort((a, b) {
    final score = (b.score ?? -1).compareTo(a.score ?? -1);
    return score == 0 ? a.summary.month.compareTo(b.summary.month) : score;
  });
  return results;
}

/// Frozen values used by a comparison. This is not a link to mutable NASA rows.
class PlanEvidence {
  const PlanEvidence({
    required this.summary,
    required this.score,
    required this.periodStart,
    required this.periodEnd,
    required this.sourceUri,
    required this.apiVersion,
    required this.gridLatitude,
    required this.gridLongitude,
  });

  factory PlanEvidence.capture(
    ClimateDataset dataset,
    MonthlySummary summary,
    Preferences preferences,
  ) {
    final result = compareMonths([summary], preferences).single;
    if (result.score == null) {
      throw ArgumentError('No se puede guardar un mes sin datos suficientes.');
    }
    return PlanEvidence(
      summary: summary,
      score: result.score!,
      periodStart: firstYear,
      periodEnd: lastYear,
      sourceUri: dataset.sourceUri,
      apiVersion: dataset.apiVersion,
      gridLatitude: dataset.gridLatitude,
      gridLongitude: dataset.gridLongitude,
    );
  }

  final MonthlySummary summary;
  final int score;
  final int periodStart;
  final int periodEnd;
  final Uri sourceUri;
  final String apiVersion;
  final double gridLatitude;
  final double gridLongitude;

  String? get error {
    bool valid(double? value) =>
        value != null && value.isFinite && value != -999;
    final m = summary;
    if (m.month < 1 ||
        m.month > 12 ||
        ![m.temperatureC, m.rainMmPerDay, m.windMps].every(valid) ||
        m.rainMmPerDay! < 0 ||
        m.windMps! < 0 ||
        score < 0 ||
        score > 3 ||
        periodStart < 1 ||
        periodEnd < periodStart ||
        m.expectedYears != periodEnd - periodStart + 1 ||
        ![
          m.temperatureYears,
          m.rainYears,
          m.windYears,
        ].every((count) => count > 0 && count <= m.expectedYears) ||
        sourceUri.scheme != 'https' ||
        sourceUri.host != 'power.larc.nasa.gov' ||
        apiVersion.trim().isEmpty ||
        !gridLatitude.isFinite ||
        !gridLongitude.isFinite) {
      return 'La copia de la comparación está incompleta o es inválida.';
    }
    return null;
  }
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
    this.evidence,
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

  /// null only for legacy plans created before snapshots were introduced.
  final PlanEvidence? evidence;

  String? get error {
    if (preferences.error != null) return preferences.error;
    if (id != null && id! <= 0) return 'El identificador del plan es inválido.';
    if (title.trim().isEmpty || title.trim().length > 100) {
      return 'El título debe tener 1–100 caracteres.';
    }
    if (notes.length > 2000) return 'Las notas admiten hasta 2000 caracteres.';
    if (month < 1 || month > 12) return 'Selecciona un mes válido.';
    if (datasetId.isEmpty || rules.isEmpty) {
      return 'Falta la procedencia del plan.';
    }
    if (id == null && evidence == null) {
      return 'Falta la copia de la comparación.';
    }
    if (evidence case final copy?) {
      if (copy.error != null) return copy.error;
      if (copy.summary.month != month) {
        return 'El mes no coincide con la comparación guardada.';
      }
      if (datasetId !=
          '${city.name}-power-${copy.periodStart}-${copy.periodEnd}') {
        return 'El conjunto no coincide con la ciudad y el período guardados.';
      }
      if (rules == rulesVersion &&
          compareMonths([copy.summary], preferences).single.score !=
              copy.score) {
        return 'La puntuación no coincide con las preferencias guardadas.';
      }
    }
    return preferences.error;
  }
}

abstract interface class PlanRepository {
  Future<List<SavedPlan>> list();
  Future<int> save(SavedPlan plan);
  Future<void> delete(int id);
}
