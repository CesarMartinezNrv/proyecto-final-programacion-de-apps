import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import 'app.dart';
import 'data/climate_repository_impl.dart';
import 'data/nasa_api.dart';
import 'data/app_database.dart';
import 'data/database_factory.dart';
import 'data/sqlite_climate_dataset_store.dart';
import 'data/sqlite_plan_repository.dart';
import 'domain/climate_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const _CompositionRoot());
}

class _CompositionRoot extends StatefulWidget {
  const _CompositionRoot();
  @override
  State<_CompositionRoot> createState() => _CompositionRootState();
}

class _CompositionRootState extends State<_CompositionRoot> {
  final client = http.Client();
  late Future<AppDatabase> pending = openAppDatabase();
  ClimateRepository? repository;
  AppDatabase? database;

  @override
  void dispose() {
    client.close();
    database?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<AppDatabase>(
    future: pending,
    builder: (context, snapshot) {
      if (snapshot.hasData) {
        database = snapshot.data!;
        repository ??= ClimateRepositoryImpl(
          bundled: BundledClimateSource(rootBundle.loadString),
          fetch: NasaApi(client).fetch,
          store: SqliteClimateDatasetStore(database!),
        );
        return AireLibreApp(
          repository: repository!,
          plans: SqlitePlanRepository(database!),
        );
      }
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: snapshot.hasError
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No se pudo abrir el almacenamiento local. Comprueba que el navegador permite guardar datos.',
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          pending = openAppDatabase();
                        }),
                        child: const Text('Reintentar'),
                      ),
                    ],
                  )
                : const CircularProgressIndicator(
                    semanticsLabel: 'Abriendo base de datos',
                  ),
          ),
        ),
      );
    },
  );
}
