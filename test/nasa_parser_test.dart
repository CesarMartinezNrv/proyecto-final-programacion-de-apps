import 'package:airelibre_ecuador/data/nasa_parser.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> fixture() => {
  'header': {
    'fill_value': -999,
    'start': '20010101',
    'end': '20241231',
    'api': {'version': 'test'},
  },
  'geometry': {
    'type': 'Point',
    'coordinates': [-78.468, -0.181, 1800],
  },
  'parameters': {
    'T2M': {'units': 'C'},
    'PRECTOTCORR': {'units': 'mm/day'},
    'WS2M': {'units': 'm/s'},
  },
  'properties': {
    'parameter': {
      'T2M': {
        '200101': 10,
        '200201': 20,
        '200301': -999,
        '200401': null,
        '200501': '12',
        '200601': double.nan,
        '200113': 200,
      },
      'PRECTOTCORR': {'200101': 2, '200201': 4, '200301': -1},
      'WS2M': {'200101': 1, '200201': 3, '200301': double.infinity},
    },
  },
};

ClimateDataset parse(Map<String, dynamic> json) => NasaParser().parse(
  json,
  city: City.quito,
  sourceUri: Uri.parse(
    'https://power.larc.nasa.gov/api/temporal/monthly/point',
  ),
  downloadedAt: DateTime.utc(2026, 11, 28),
);

void main() {
  test(
    'normaliza faltantes, excluye año13 y promedia solo valores válidos',
    () {
      final dataset = parse(fixture());
      expect(dataset.observations, hasLength(288));
      expect(
        dataset.observations.map((o) => '${o.year}-${o.month}').toSet(),
        hasLength(288),
      );
      final january = summarizeMonths(dataset.observations).first;
      expect(january.temperatureC, 15);
      expect(january.temperatureYears, 2);
      expect(january.rainMmPerDay, 3);
      expect(january.rainYears, 2);
      expect(january.windMps, 2);
      expect(january.windYears, 2);
      expect(january.expectedYears, 24);
      expect(summarizeMonths(dataset.observations)[1].hasRequiredData, isFalse);
      expect(dataset.gridLongitude, -78.468);
    },
  );

  test('rechaza unidades inesperadas sin convertirlas silenciosamente', () {
    final json = fixture();
    json['parameters']['PRECTOTCORR']['units'] = 'mm/month';
    expect(() => parse(json), throwsFormatException);
  });

  test('rechaza punto, período y estructura ajenos al contrato', () {
    final json = fixture();
    json['geometry']['coordinates'][0] = -80;
    expect(() => parse(json), throwsFormatException);
    final other = fixture();
    other['header']['start'] = '20200101';
    expect(() => parse(other), throwsFormatException);
    expect(() => parse({}), throwsFormatException);
  });
}
