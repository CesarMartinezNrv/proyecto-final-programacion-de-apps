import 'package:flutter/foundation.dart';

import '../domain/climate.dart';
import '../domain/climate_repository.dart';
import '../domain/planning.dart';

class PlanningViewModel extends ChangeNotifier {
  PlanningViewModel(this.climate, this.plans);
  final ClimateRepository climate;
  final PlanRepository plans;
  City city = City.quito;
  Activity activity = Activity.walking;
  Preferences preferences = Activity.walking.defaults;
  ClimateHistory? history;
  List<MonthAffinity> results = [];
  bool loading = false;
  String? error;
  int _request = 0;
  bool _disposed = false;

  Future<void> compare(
    City selectedCity,
    Activity selectedActivity,
    Preferences p,
  ) async {
    if (_disposed) return;
    final request = ++_request;
    city = selectedCity;
    activity = selectedActivity;
    history = null;
    results = [];
    error = p.error;
    loading = error == null;
    notifyListeners();
    if (error != null) return;
    try {
      final data = await climate.load(city);
      if (_disposed || request != _request) return;
      history = data;
      preferences = p;
      results = compareMonths(data.months, p);
    } on Object {
      if (_disposed || request != _request) return;
      error = 'No se pudo cargar la comparación. Intenta de nuevo.';
    }
    loading = false;
    notifyListeners();
  }

  SavedPlan draft(int month) {
    if (history == null || loading) {
      throw StateError('Primero confirma una comparación.');
    }
    final matches = results.where(
      (r) => r.summary.month == month && r.score != null,
    );
    if (matches.length != 1) {
      throw ArgumentError('El mes no tiene una comparación válida.');
    }
    final d = history!.dataset;
    return SavedPlan(
      title: '${activity.label} en ${city.label}',
      city: city,
      activity: activity,
      month: month,
      preferences: preferences,
      datasetId: d.id,
      downloadedAt: d.downloadedAt,
      evidence: PlanEvidence.capture(d, matches.single.summary, preferences),
    );
  }

  void invalidateComparison() {
    if (_disposed) return;
    _request++;
    history = null;
    results = [];
    loading = false;
    error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _request++;
    super.dispose();
  }
}
