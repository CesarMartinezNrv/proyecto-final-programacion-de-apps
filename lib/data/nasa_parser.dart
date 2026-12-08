import '../domain/climate.dart';

class NasaParser {
  ClimateDataset parse(
    Map<String, dynamic> json, {
    required City city,
    required Uri sourceUri,
    required DateTime downloadedAt,
  }) {
    try {
      final header = json['header'] as Map<String, dynamic>;
      if (header['start'] != '20010101' || header['end'] != '20241231') {
        throw const FormatException('Período NASA distinto de 2001–2024');
      }
      final fill = header['fill_value'];
      if (fill is! num || !fill.isFinite) {
        throw const FormatException('Falta la definición de datos faltantes');
      }
      final units = json['parameters'] as Map<String, dynamic>;
      for (final entry in {
        'T2M': 'C',
        'PRECTOTCORR': 'mm/day',
        'WS2M': 'm/s',
      }.entries) {
        if ((units[entry.key] as Map?)?['units'] != entry.value) {
          throw FormatException('Unidad inesperada de ${entry.key}');
        }
      }
      final geometry = json['geometry'] as Map<String, dynamic>;
      final point = geometry['coordinates'] as List;
      final longitude = (point[0] as num).toDouble();
      final latitude = (point[1] as num).toDouble();
      if (geometry['type'] != 'Point' ||
          !longitude.isFinite ||
          !latitude.isFinite ||
          (longitude - city.longitude).abs() > 0.01 ||
          (latitude - city.latitude).abs() > 0.01) {
        throw const FormatException('La respuesta no corresponde a la ciudad');
      }
      final parameters = (json['properties'] as Map)['parameter'] as Map;
      final series = <String, Map>{};
      for (final key in ['T2M', 'PRECTOTCORR', 'WS2M']) {
        final values = parameters[key];
        if (values != null && values is! Map) {
          throw FormatException('Serie inválida: $key');
        }
        series[key] = values as Map? ?? {};
        for (final date in series[key]!.keys) {
          if (date is! String || !RegExp(r'^\d{6}$').hasMatch(date)) {
            throw const FormatException('Fecha mensual inválida');
          }
          final year = int.parse(date.substring(0, 4));
          final month = int.parse(date.substring(4));
          if (year < firstYear || year > lastYear || month < 1 || month > 13) {
            throw const FormatException('Fecha fuera del contrato');
          }
        }
      }
      double? value(String parameter, String date) {
        final raw = series[parameter]![date];
        if (raw is! num || !raw.isFinite || raw == fill || raw == -999) {
          return null;
        }
        final result = raw.toDouble();
        if (parameter != 'T2M' && result < 0) return null;
        return result;
      }

      return ClimateDataset(
        city: city,
        sourceUri: sourceUri,
        downloadedAt: downloadedAt.toUtc(),
        apiVersion: (header['api'] as Map)['version'] as String,
        gridLatitude: latitude,
        gridLongitude: longitude,
        observations: [
          for (var year = firstYear; year <= lastYear; year++)
            for (var month = 1; month <= 12; month++)
              MonthlyObservation(
                year: year,
                month: month,
                temperatureC: value(
                  'T2M',
                  '$year${month.toString().padLeft(2, '0')}',
                ),
                rainMmPerDay: value(
                  'PRECTOTCORR',
                  '$year${month.toString().padLeft(2, '0')}',
                ),
                windMps: value(
                  'WS2M',
                  '$year${month.toString().padLeft(2, '0')}',
                ),
              ),
        ],
      );
    } on FormatException {
      rethrow;
    } on Object {
      throw const FormatException('Respuesta NASA incompleta o inválida');
    }
  }
}
