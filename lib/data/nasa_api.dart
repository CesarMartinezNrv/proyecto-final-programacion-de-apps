import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/climate.dart';
import '../domain/climate_repository.dart';
import 'nasa_parser.dart';

class NasaApi {
  NasaApi(
    this.client, {
    this.timeout = const Duration(seconds: 20),
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;
  final http.Client client;
  final Duration timeout;
  final DateTime Function() now;

  static Uri uriFor(City city) =>
      Uri.https('power.larc.nasa.gov', '/api/temporal/monthly/point', {
        'parameters': 'T2M,PRECTOTCORR,WS2M',
        'community': 'AG',
        'longitude': '${city.longitude}',
        'latitude': '${city.latitude}',
        'start': '$firstYear',
        'end': '$lastYear',
        'format': 'JSON',
      });

  Future<ClimateDataset> fetch(City city) async {
    final uri = uriFor(city);
    final response = await client.get(uri).timeout(timeout);
    if (response.statusCode != 200) {
      throw const ClimateFailure('NASA no pudo atender la consulta.');
    }
    if (response.bodyBytes.length > 2000000) {
      throw const ClimateFailure(
        'La respuesta NASA supera el tamaño esperado.',
      );
    }
    final json = jsonDecode(utf8.decode(response.bodyBytes));
    if (json is! Map<String, dynamic>) {
      throw const FormatException('La respuesta NASA no es un objeto');
    }
    return NasaParser().parse(
      json,
      city: city,
      sourceUri: uri,
      downloadedAt: now(),
    );
  }
}
