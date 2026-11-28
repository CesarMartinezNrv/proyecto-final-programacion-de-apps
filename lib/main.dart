import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'app.dart';
import 'data/climate_repository_impl.dart';
import 'data/nasa_api.dart';
import 'domain/climate_repository.dart';

void main() {
  runApp(const _CompositionRoot());
}

class _CompositionRoot extends StatefulWidget {
  const _CompositionRoot();
  @override
  State<_CompositionRoot> createState() => _CompositionRootState();
}

class _CompositionRootState extends State<_CompositionRoot> {
  final client = http.Client();
  late final ClimateRepository repository = ClimateRepositoryImpl(
    bundled: BundledClimateSource(rootBundle.loadString),
    fetch: NasaApi(client).fetch,
    store: MemoryClimateDatasetStore(),
  );

  @override
  void dispose() {
    client.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AireLibreApp(repository: repository);
}
