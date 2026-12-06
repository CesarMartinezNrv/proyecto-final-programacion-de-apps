import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/planning.dart';
import 'package:flutter_test/flutter_test.dart';

MonthlySummary month(
  int n, {
  double? temperature = 20,
  double? rain = 2,
  double? wind = 4,
}) => MonthlySummary(
  month: n,
  temperatureC: temperature,
  rainMmPerDay: rain,
  windMps: wind,
  temperatureYears: 24,
  rainYears: 24,
  windYears: 24,
);

void main() {
  test('temperature endpoints and both sides of every limit use original precision', () {
    const p = Preferences(15, 25, 2, 4);
    for (final (sample, score) in [
      (month(1, temperature: 14.9999), 2),
      (month(1, temperature: 15), 3),
      (month(1, temperature: 15.0001), 3),
      (month(1, temperature: 24.9999), 3),
      (month(1, temperature: 25), 3),
      (month(1, temperature: 25.0001), 2),
      (month(1, rain: 1.9999), 3),
      (month(1, rain: 2), 3),
      (month(1, rain: 2.0001), 2),
      (month(1, wind: 3.9999), 3),
      (month(1, wind: 4), 3),
      (month(1, wind: 4.0001), 2),
    ]) {
      final result = compareMonths([sample], p).single;
      expect(result.score, score);
      expect(
        result.reasons.where((r) => r.startsWith('Cumple:')).length,
        score,
      );
    }
    expect(compareMonths([month(1, rain: 0, wind: 0)], p).single.score, 3);
    expect(compareMonths([month(1, rain: null)], p).single.score, isNull);
    expect(compareMonths([month(1, wind: -0.01)], p).single.score, isNull);
  });
  test('inclusive limits, deterministic ties, incomplete months last', () {
    const p = Preferences(20, 20, 2, 4);
    final results = compareMonths([
      month(3),
      month(2, temperature: null),
      month(1),
      month(4, wind: 4.01),
      month(5, rain: -999),
      month(6, temperature: double.nan),
    ], p);
    expect(results.map((r) => r.summary.month), [1, 3, 4, 2, 5, 6]);
    expect(results.map((r) => r.score), [3, 3, 2, null, null, null]);
    expect(results[2].reasons.last, startsWith('No cumple: Viento'));
    expect(
      compareMonths([month(1)], p).single.reasons.first,
      contains('20.0 °C'),
    );
  });
  test('reject invalid ranges, non finite and negative limits', () {
    for (final p in [
      const Preferences(30, 20, 2, 4),
      const Preferences(15, 25, -1, 4),
      const Preferences(15, 25, 1, double.infinity),
      const Preferences(-61, 20, 1, 2),
    ]) {
      expect(p.error, isNotNull);
      expect(() => compareMonths([], p), throwsArgumentError);
    }
    for (final a in Activity.values) {
      expect(a.defaults.error, isNull);
    }
  });
}
