enum City {
  quito('Quito', -0.1807, -78.4678),
  guayaquil('Guayaquil', -2.1894, -79.8891),
  cuenca('Cuenca', -2.9006, -79.0045);

  const City(this.label, this.latitude, this.longitude);
  final String label;
  final double latitude;
  final double longitude;
}

const firstYear = 2001;
const lastYear = 2024;
const historicalYears = lastYear - firstYear + 1;
const monthNames = [
  'Enero',
  'Febrero',
  'Marzo',
  'Abril',
  'Mayo',
  'Junio',
  'Julio',
  'Agosto',
  'Septiembre',
  'Octubre',
  'Noviembre',
  'Diciembre',
];

class MonthlyObservation {
  const MonthlyObservation({
    required this.year,
    required this.month,
    this.temperatureC,
    this.rainMmPerDay,
    this.windMps,
  });
  final int year;
  final int month;
  final double? temperatureC;
  final double? rainMmPerDay;
  final double? windMps;
}

class ClimateDataset {
  ClimateDataset({
    required this.city,
    required this.sourceUri,
    required this.downloadedAt,
    required this.apiVersion,
    required this.gridLatitude,
    required this.gridLongitude,
    required List<MonthlyObservation> observations,
  }) : observations = List.unmodifiable(observations);

  String get id => '${city.name}-power-$firstYear-$lastYear';
  final City city;
  final Uri sourceUri;
  final DateTime downloadedAt;
  final String apiVersion;
  final double gridLatitude;
  final double gridLongitude;
  final List<MonthlyObservation> observations;
}

class MonthlySummary {
  const MonthlySummary({
    required this.month,
    this.temperatureC,
    this.rainMmPerDay,
    this.windMps,
    required this.temperatureYears,
    required this.rainYears,
    required this.windYears,
    this.expectedYears = historicalYears,
  });
  final int month;
  final double? temperatureC;
  final double? rainMmPerDay;
  final double? windMps;
  final int temperatureYears;
  final int rainYears;
  final int windYears;
  final int expectedYears;
  bool get hasRequiredData =>
      temperatureC != null && rainMmPerDay != null && windMps != null;
  bool get hasAnyData =>
      temperatureC != null || rainMmPerDay != null || windMps != null;
}

enum ClimateOrigin { bundled, network, session }

class ClimateHistory {
  ClimateHistory({required this.dataset, required this.origin, this.notice})
    : months = List.unmodifiable(summarizeMonths(dataset.observations));
  final ClimateDataset dataset;
  final ClimateOrigin origin;
  final String? notice;
  final List<MonthlySummary> months;
}

List<MonthlySummary> summarizeMonths(List<MonthlyObservation> observations) {
  return List.generate(12, (index) {
    final rows = observations.where((row) => row.month == index + 1);
    final temperatures = rows.map((r) => r.temperatureC).nonNulls.toList();
    final rain = rows.map((r) => r.rainMmPerDay).nonNulls.toList();
    final wind = rows.map((r) => r.windMps).nonNulls.toList();
    double? mean(List<double> values) =>
        values.isEmpty ? null : values.reduce((a, b) => a + b) / values.length;
    return MonthlySummary(
      month: index + 1,
      temperatureC: mean(temperatures),
      rainMmPerDay: mean(rain),
      windMps: mean(wind),
      temperatureYears: temperatures.length,
      rainYears: rain.length,
      windYears: wind.length,
    );
  });
}
