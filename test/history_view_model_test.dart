import 'dart:async';

import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/climate_repository.dart';
import 'package:airelibre_ecuador/presentation/history_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

ClimateHistory historyFor(City city, {bool empty = false}) => ClimateHistory(
  origin: ClimateOrigin.bundled,
  dataset: ClimateDataset(
    city: city,
    sourceUri: Uri.parse('https://power.larc.nasa.gov/'),
    downloadedAt: DateTime.utc(2026, 11, 28),
    apiVersion: 'test',
    gridLatitude: city.latitude,
    gridLongitude: city.longitude,
    observations: [
      MonthlyObservation(
        year: 2001,
        month: 1,
        temperatureC: empty ? null : 18,
        rainMmPerDay: empty ? null : 3,
        windMps: empty ? null : 2,
      ),
    ],
  ),
);

class ControlledRepository implements ClimateRepository {
  final calls = <Completer<ClimateHistory>>[];
  final cities = <City>[];
  @override
  Future<ClimateHistory> load(City city, {bool refresh = false}) {
    cities.add(city);
    final completer = Completer<ClimateHistory>();
    calls.add(completer);
    return completer.future;
  }
}

void main() {
  test('carga, error, vacío y recuperación tienen estados separados', () async {
    final repository = ControlledRepository();
    final model = HistoryViewModel(repository);
    addTearDown(model.dispose);
    final loading = model.load();
    expect(model.status, HistoryStatus.loading);
    repository.calls.last.completeError(const ClimateFailure('sin datos'));
    await loading;
    expect(model.status, HistoryStatus.error);
    expect(model.history, isNull);
    final empty = model.load();
    repository.calls.last.complete(historyFor(City.quito, empty: true));
    await empty;
    expect(model.status, HistoryStatus.empty);
    final ready = model.load();
    repository.calls.last.complete(historyFor(City.quito));
    await ready;
    expect(model.status, HistoryStatus.ready);
    expect(model.error, isNull);
  });

  test('respuesta anterior no reemplaza la nueva ciudad', () async {
    final repository = ControlledRepository();
    final model = HistoryViewModel(repository);
    addTearDown(model.dispose);
    final quito = model.load();
    final cuenca = model.load(selected: City.cuenca);
    repository.calls[1].complete(historyFor(City.cuenca));
    await cuenca;
    repository.calls[0].complete(historyFor(City.quito));
    await quito;
    expect(model.city, City.cuenca);
    expect(model.history!.dataset.city, City.cuenca);
  });

  test('cerrar durante carga no emite notificaciones posteriores', () async {
    final repository = ControlledRepository();
    final model = HistoryViewModel(repository);
    var notifications = 0;
    model.addListener(() => notifications++);
    final loading = model.load();
    model.dispose();
    repository.calls.last.complete(historyFor(City.quito));
    await loading;
    expect(notifications, 1);
  });
}
