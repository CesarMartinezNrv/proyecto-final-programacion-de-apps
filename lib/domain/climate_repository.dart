import 'climate.dart';

abstract interface class ClimateRepository {
  Future<ClimateHistory> load(City city, {bool refresh = false});
}

abstract interface class ClimateDatasetStore {
  Future<ClimateDataset?> read(City city);
  Future<void> replace(ClimateDataset dataset);
}

class ClimateFailure implements Exception {
  const ClimateFailure(this.message);
  final String message;
  @override
  String toString() => message;
}
