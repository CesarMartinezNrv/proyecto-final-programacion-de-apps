import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'app.dart';
import 'data/app_database.dart';
import 'data/climate_repository_impl.dart';
import 'data/nasa_api.dart';
import 'data/sqlite_climate_dataset_store.dart';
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
  late final database = kIsWeb ? AppDatabase(databaseFactoryFfiWeb) : null;
  late final ClimateRepository repository = ClimateRepositoryImpl(
    bundled: BundledClimateSource(rootBundle.loadString),
    fetch: NasaApi(client).fetch,
    store: database == null
        ? MemoryClimateDatasetStore()
        : SqliteClimateDatasetStore(database!),
  );

  @override
  void dispose() {
    client.close();
    if (database != null) unawaited(database!.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AireLibreApp(repository: repository);
}
