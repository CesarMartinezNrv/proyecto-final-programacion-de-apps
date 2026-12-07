import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'domain/climate_repository.dart';
import 'presentation/history_page.dart';
import 'domain/planning.dart';
import 'presentation/planning_page.dart';
import 'presentation/plans_page.dart';

class AireLibreApp extends StatelessWidget {
  const AireLibreApp({super.key, required this.repository, this.plans});
  final ClimateRepository repository;
  final PlanRepository? plans;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('es'),
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      title: 'AireLibre Ecuador',
      theme: ThemeData(
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: _HomePage(repository: repository, plans: plans),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({required this.repository, required this.plans});
  final ClimateRepository repository;
  final PlanRepository? plans;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AireLibre Ecuador')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Planifica tu próxima actividad',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Compara meses según lluvia, temperatura y viento históricos '
                'de NASA POWER. Explora tres ciudades, ajusta tus preferencias '
                'y guarda tus planes en este dispositivo.',
              ),
              const SizedBox(height: 16),
              const Text(
                'Los patrones históricos no son un pronóstico diario ni '
                'garantizan condiciones seguras para una actividad.',
              ),
              const SizedBox(height: 24),
              if (plans != null) ...[
                FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          PlanningPage(climate: repository, plans: plans!),
                    ),
                  ),
                  icon: const Icon(Icons.compare_arrows),
                  label: const Text('Comparar meses'),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PlansPage(repository: plans!),
                    ),
                  ),
                  icon: const Icon(Icons.bookmarks_outlined),
                  label: const Text('Mis planes'),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => HistoryPage(repository: repository),
                  ),
                ),
                icon: const Icon(Icons.bar_chart),
                label: const Text('Consultar históricos'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const _ScopePage()),
                ),
                child: const Text('Conocer el alcance'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScopePage extends StatelessWidget {
  const _ScopePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Alcance del proyecto')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          Text('Ciudades propuestas: Quito, Guayaquil y Cuenca.'),
          SizedBox(height: 12),
          Text('Actividades: caminar, ciclismo recreativo y picnic.'),
          SizedBox(height: 12),
          Text(
            'Flujo: elegir ciudad y actividad, comparar meses, '
            'consultar la explicación y guardar un plan.',
          ),
        ],
      ),
    );
  }
}
