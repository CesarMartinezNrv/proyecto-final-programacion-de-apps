import 'package:flutter/foundation.dart';

import '../domain/climate.dart';
import '../domain/climate_repository.dart';

enum HistoryStatus { loading, ready, empty, error }

class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel(this.repository);
  final ClimateRepository repository;
  City city = City.quito;
  HistoryStatus status = HistoryStatus.loading;
  ClimateHistory? history;
  String? error;
  int _request = 0;
  bool _disposed = false;

  Future<void> load({City? selected, bool refresh = false}) async {
    if (_disposed) return;
    if (selected != null) city = selected;
    final request = ++_request;
    status = HistoryStatus.loading;
    history = null;
    error = null;
    notifyListeners();
    try {
      final result = await repository.load(city, refresh: refresh);
      if (_disposed || request != _request) return;
      history = result;
      status = result.months.any((m) => m.hasAnyData)
          ? HistoryStatus.ready
          : HistoryStatus.empty;
    } on Exception {
      if (_disposed || request != _request) return;
      status = HistoryStatus.error;
      error =
          'No pudimos consultar los históricos. Intenta actualizar desde NASA.';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _request++;
    super.dispose();
  }
}
