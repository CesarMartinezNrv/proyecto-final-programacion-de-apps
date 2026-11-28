import 'package:flutter/material.dart';

import 'domain/climate_repository.dart';
import 'presentation/history_page.dart';

class AireLibreApp extends StatelessWidget {
  const AireLibreApp({super.key, required this.repository});
  final ClimateRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AireLibre Ecuador',
      theme: ThemeData(
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: _HomePage(repository: repository),
    );
  }
}

class _HomePage extends StatelessWidget {
  const _HomePage({required this.repository});
  final ClimateRepository repository;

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
              Text(
                'Planifica tu próxima actividad',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 16),
              const Text(
                'Compararemos meses según lluvia, temperatura y viento '
                'históricos de NASA POWER. Ya puedes explorar los históricos '
                'de tres ciudades; comparación de afinidad y planes siguen en desarrollo.',
              ),
              const SizedBox(height: 16),
              const Text(
                'Los patrones históricos no son un pronóstico diario ni '
                'garantizan condiciones seguras para una actividad.',
              ),
              const SizedBox(height: 24),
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
            'Flujo previsto: elegir ciudad y actividad, comparar meses, '
            'consultar la explicación y guardar un plan.',
          ),
        ],
      ),
    );
  }
}
