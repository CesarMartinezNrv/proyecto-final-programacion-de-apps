import 'dart:convert';

import '../domain/climate.dart';
import '../domain/climate_repository.dart';
import 'nasa_parser.dart';

typedef TextLoader = Future<String> Function(String path);
typedef ClimateFetcher = Future<ClimateDataset> Function(City city);

class BundledClimateSource {
  BundledClimateSource(this.loadText);
  final TextLoader loadText;

  Future<ClimateDataset> load(City city) async {
    final manifest =
        jsonDecode(await loadText('assets/nasa/manifest.json')) as Map;
    final entry = manifest[city.name] as Map;
    final uri = Uri.parse(entry['url'] as String);
    if (uri.scheme != 'https' || uri.host != 'power.larc.nasa.gov') {
      throw const FormatException('Fuente de la copia local inválida');
    }
    final json = jsonDecode(
      await loadText('assets/nasa/${city.name}.json'),
    ) as Map<String, dynamic>;
    return NasaParser().parse(
      json,
      city: city,
      sourceUri: uri,
      downloadedAt: DateTime.parse(entry['downloadedAt'] as String),
    );
  }
}

/// Caché de sesión. B puede sustituirla por SQLite mediante el mismo contrato.
class MemoryClimateDatasetStore implements ClimateDatasetStore {
  final Map<City, ClimateDataset> _datasets = {};
  @override
  Future<ClimateDataset?> read(City city) async => _datasets[city];
  @override
  Future<void> replace(ClimateDataset dataset) async {
    _datasets[dataset.city] = dataset;
  }
}

class ClimateRepositoryImpl implements ClimateRepository {
  ClimateRepositoryImpl({
    required this.bundled,
    required this.fetch,
    required this.store,
  });
  final BundledClimateSource bundled;
  final ClimateFetcher fetch;
  final ClimateDatasetStore store;

  @override
  Future<ClimateHistory> load(City city, {bool refresh = false}) async {
    if (refresh) {
      try {
        final dataset = await fetch(city);
        await store.replace(dataset);
        return ClimateHistory(dataset: dataset, origin: ClimateOrigin.network);
      } on Exception {
        return _local(
          city,
          notice:
              'No se pudo actualizar desde NASA. Se conserva la copia disponible; '
              'revisa su fecha de descarga. Puedes volver a intentarlo.',
        );
      }
    }
    return _local(city);
  }

  Future<ClimateHistory> _local(City city, {String? notice}) async {
    try {
      final saved = await store.read(city);
      if (saved != null) {
        return ClimateHistory(
          dataset: saved,
          origin: ClimateOrigin.session,
          notice: notice,
        );
      }
      final dataset = await bundled.load(city);
      await store.replace(dataset);
      return ClimateHistory(
        dataset: dataset,
        origin: ClimateOrigin.bundled,
        notice: notice,
      );
    } on Exception {
      throw const ClimateFailure(
        'No hay una copia válida disponible para esta ciudad. '
        'Comprueba la conexión y vuelve a intentar actualizar desde NASA.',
      );
    }
  }
}
