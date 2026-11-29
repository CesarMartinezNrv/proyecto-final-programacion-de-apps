import '../domain/climate.dart';
import '../domain/climate_repository.dart';
import 'app_database.dart';

class SqliteClimateDatasetStore implements ClimateDatasetStore {
  SqliteClimateDatasetStore(this.database);
  final AppDatabase database;

  @override
  Future<ClimateDataset?> read(City city) async {
    final db = await database.connection;
    // Read metadata and measurements from the same snapshot.
    return db.transaction((txn) async {
      final datasets = await txn.query(
        'climate_datasets',
        where: 'city = ? AND first_year = ? AND last_year = ?',
        whereArgs: [city.name, firstYear, lastYear],
      );
      if (datasets.isEmpty) return null;
      final row = datasets.single;
      final observations = await txn.query(
        'climate_observations',
        where: 'dataset_id = ?',
        whereArgs: [row['id']],
        orderBy: 'year, month',
      );
      final dataset = ClimateDataset(
        city: city,
        sourceUri: Uri.parse(row['source_uri'] as String),
        downloadedAt: DateTime.parse(row['downloaded_at'] as String).toUtc(),
        apiVersion: row['api_version'] as String,
        gridLatitude: (row['grid_latitude'] as num).toDouble(),
        gridLongitude: (row['grid_longitude'] as num).toDouble(),
        observations: observations
            .map(
              (o) => MonthlyObservation(
                year: o['year'] as int,
                month: o['month'] as int,
                temperatureC: (o['temperature_c'] as num?)?.toDouble(),
                rainMmPerDay: (o['rain_mm_per_day'] as num?)?.toDouble(),
                windMps: (o['wind_mps'] as num?)?.toDouble(),
              ),
            )
            .toList(),
      );
      if (row['id'] != dataset.id) {
        throw const FormatException('Identificador del conjunto inválido');
      }
      _validate(dataset);
      return dataset;
    });
  }

  @override
  Future<void> replace(ClimateDataset dataset) async {
    _validate(dataset);
    final db = await database.connection;
    await db.transaction((txn) async {
      // Cascades delete the old observations. Any subsequent failure restores
      // both the old parent and its measurements through SQLite rollback.
      await txn.delete(
        'climate_datasets',
        where: 'city = ? AND first_year = ? AND last_year = ?',
        whereArgs: [dataset.city.name, firstYear, lastYear],
      );
      await txn.insert('climate_datasets', {
        'id': dataset.id,
        'city': dataset.city.name,
        'first_year': firstYear,
        'last_year': lastYear,
        'source_uri': dataset.sourceUri.toString(),
        'downloaded_at': dataset.downloadedAt.toUtc().toIso8601String(),
        'api_version': dataset.apiVersion,
        'grid_latitude': dataset.gridLatitude,
        'grid_longitude': dataset.gridLongitude,
      });
      final batch = txn.batch();
      for (final row in dataset.observations) {
        batch.insert('climate_observations', {
          'dataset_id': dataset.id,
          'year': row.year,
          'month': row.month,
          'temperature_c': row.temperatureC,
          'rain_mm_per_day': row.rainMmPerDay,
          'wind_mps': row.windMps,
        });
      }
      await batch.commit(noResult: true);
    });
  }

  void _validate(ClimateDataset dataset) {
    if (dataset.sourceUri.scheme != 'https' ||
        dataset.sourceUri.host != 'power.larc.nasa.gov' ||
        dataset.apiVersion.trim().isEmpty ||
        !dataset.gridLatitude.isFinite ||
        !dataset.gridLongitude.isFinite ||
        (dataset.gridLatitude - dataset.city.latitude).abs() > 0.01 ||
        (dataset.gridLongitude - dataset.city.longitude).abs() > 0.01) {
      throw const FormatException('Procedencia del conjunto inválida');
    }
    final keys = <int>{};
    bool invalid(double? value) =>
        value != null && (!value.isFinite || value == -999);
    for (final row in dataset.observations) {
      if (row.year < firstYear ||
          row.year > lastYear ||
          row.month < 1 ||
          row.month > 12 ||
          !keys.add(row.year * 100 + row.month) ||
          invalid(row.temperatureC) ||
          invalid(row.rainMmPerDay) ||
          invalid(row.windMps) ||
          (row.rainMmPerDay != null && row.rainMmPerDay! < 0) ||
          (row.windMps != null && row.windMps! < 0)) {
        throw const FormatException('Observaciones inválidas o duplicadas');
      }
    }
  }
}
