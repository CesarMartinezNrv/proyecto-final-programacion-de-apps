import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/climate.dart';
import '../domain/climate_repository.dart';
import 'history_view_model.dart';
import 'app_theme.dart';

enum ClimateMetric {
  rain('Lluvia', 'mm/día'),
  temperature('Temperatura', '°C'),
  wind('Viento', 'm/s');

  const ClimateMetric(this.label, this.unit);
  final String label;
  final String unit;
  double? value(MonthlySummary month) => switch (this) {
    rain => month.rainMmPerDay,
    temperature => month.temperatureC,
    wind => month.windMps,
  };
}

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, required this.repository});
  final ClimateRepository repository;
  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  late final HistoryViewModel model;
  ClimateMetric metric = ClimateMetric.rain;

  @override
  void initState() {
    super.initState();
    model = HistoryViewModel(widget.repository)..load();
  }

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Históricos por ciudad')),
    body: ListenableBuilder(
      listenable: model,
      builder: (context, _) => Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: ListView(
            key: const PageStorageKey('history-scroll'),
            padding: const EdgeInsets.all(20),
            children: [
              const PageIntro(
                'Explora el clima de cada mes',
                eyebrow: 'EL CLIMA EN PERSPECTIVA',
                icon: Icons.bar_chart_rounded,
                description:
                    'Compara patrones de 2001–2024. Son medias históricas; '
                    'no son un pronóstico diario ni garantizan condiciones seguras.',
              ),
              DropdownButtonFormField<City>(
                key: ValueKey(model.city),
                initialValue: model.city,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Ciudad',
                  border: OutlineInputBorder(),
                ),
                items: City.values
                    .map(
                      (city) => DropdownMenuItem(
                        value: city,
                        child: Text(city.label),
                      ),
                    )
                    .toList(),
                onChanged: (city) {
                  if (city != null) model.load(selected: city);
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    onPressed: model.status == HistoryStatus.loading
                        ? null
                        : () => model.load(refresh: true),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Actualizar desde NASA'),
                  ),
                  OutlinedButton.icon(
                    onPressed: model.status == HistoryStatus.loading
                        ? null
                        : () => model.load(),
                    icon: const Icon(Icons.offline_bolt_outlined),
                    label: const Text('Usar copia disponible'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (model.status == HistoryStatus.loading)
                Semantics(
                  liveRegion: true,
                  child: const Column(
                    children: [
                      LinearProgressIndicator(
                        semanticsLabel: 'Consultando históricos',
                      ),
                      SizedBox(height: 12),
                      Text('Cargando históricos…'),
                    ],
                  ),
                ),
              if (model.status == HistoryStatus.error)
                Semantics(liveRegion: true, child: Text(model.error!)),
              if (model.history case final history?) ...[
                _Provenance(history: history),
                if (history.notice != null) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      history.notice!,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                if (model.status == HistoryStatus.empty)
                  Semantics(
                    liveRegion: true,
                    child: const Text(
                      'Sin datos válidos para este período. No se clasifican los meses.',
                    ),
                  ),
                if (model.status == HistoryStatus.ready) ...[
                  DropdownButtonFormField<ClimateMetric>(
                    initialValue: metric,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Variable del gráfico',
                      border: OutlineInputBorder(),
                    ),
                    items: ClimateMetric.values
                        .map(
                          (m) => DropdownMenuItem(
                            value: m,
                            child: Text('${m.label} (${m.unit})'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) {
                      if (value != null) setState(() => metric = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  _MonthChart(months: history.months, metric: metric),
                ],
              ],
              const SizedBox(height: 24),
              const Text(
                'Para ajustar preferencias y guardar un plan, vuelve al inicio '
                'y abre Comparar meses.',
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Provenance extends StatelessWidget {
  const _Provenance({required this.history});
  final ClimateHistory history;
  @override
  Widget build(BuildContext context) {
    final dataset = history.dataset;
    final date = dataset.downloadedAt
        .toUtc()
        .toIso8601String()
        .substring(0, 16)
        .replaceAll('T', ' ');
    final origin = switch (history.origin) {
      ClimateOrigin.bundled => 'Copia real incluida en la app',
      ClimateOrigin.network => 'Consulta actualizada desde NASA',
      ClimateOrigin.session => 'Copia disponible de una importación anterior',
    };
    return Card.filled(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReadingText(
              '${dataset.city.label} · $firstYear–$lastYear',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            ReadingText('$origin. Descargada: $date (UTC).'),
            const SizedBox(height: 8),
            const ReadingText(
              'Fuente: NASA POWER / MERRA-2. Media mensual de cada variable, '
              'con cobertura sobre 24 años. Lluvia en mm/día, no total mensual.',
            ),
            const SizedBox(height: 8),
            ExpansionTile(
              key: PageStorageKey('provenance-${dataset.city.name}'),
              tilePadding: EdgeInsets.zero,
              title: const Text('Ver consulta y procedencia'),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ReadingText(
                  'Cada año válido tiene el mismo peso. La rejilla meteorológica '
                  'no representa una estación ni una ruta.',
                ),
                const SizedBox(height: 8),
                ReadingText(
                  'Punto consultado: ${dataset.city.latitude}, ${dataset.city.longitude}. '
                  'Coordenadas devueltas: ${dataset.gridLatitude}, ${dataset.gridLongitude}. '
                  'API ${dataset.apiVersion}.',
                ),
                const SizedBox(height: 8),
                SelectableText(dataset.sourceUri.toString()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthChart extends StatelessWidget {
  const _MonthChart({required this.months, required this.metric});
  final List<MonthlySummary> months;
  final ClimateMetric metric;

  @override
  Widget build(BuildContext context) {
    final values = months.map(metric.value).nonNulls.toList();
    final minimum = values.fold<double>(0, math.min);
    final maximum = values.fold<double>(0, math.max);
    final span = maximum == minimum ? 1.0 : maximum - minimum;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          header: true,
          child: Text(
            '${metric.label} a lo largo del año',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 8),
        ReadingText(
          'Escala común: ${minimum.toStringAsFixed(1)} a ${maximum.toStringAsFixed(1)} '
          '${metric.unit}. Cada barra incluye valores y cobertura en texto.',
        ),
        const SizedBox(height: 12),
        for (final month in months)
          Card.outlined(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    container: true,
                    header: true,
                    child: Text(
                      monthNames[month.month - 1],
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (metric.value(month) case final value?)
                    ExcludeSemantics(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final zero = -minimum / span;
                          final position = (value - minimum) / span;
                          final left =
                              math.min(zero, position) * constraints.maxWidth;
                          final width =
                              (position - zero).abs() * constraints.maxWidth;
                          return SizedBox(
                            height: 18,
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: ColoredBox(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .surfaceContainerHighest,
                                  ),
                                ),
                                Positioned(
                                  left: left,
                                  width: width,
                                  top: 0,
                                  bottom: 0,
                                  child: ColoredBox(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                ),
                                Positioned(
                                  left: (zero * constraints.maxWidth).clamp(
                                    0,
                                    math.max(0, constraints.maxWidth - 1),
                                  ),
                                  width: 1,
                                  top: 0,
                                  bottom: 0,
                                  child: ColoredBox(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 8),
                  ReadingText(
                    'Temperatura: ${_value(month.temperatureC, '°C')} · '
                    '${month.temperatureYears}/${month.expectedYears} años',
                  ),
                  ReadingText(
                    'Lluvia: ${_value(month.rainMmPerDay, 'mm/día')} · '
                    '${month.rainYears}/${month.expectedYears} años',
                  ),
                  ReadingText(
                    'Viento: ${_value(month.windMps, 'm/s')} · '
                    '${month.windYears}/${month.expectedYears} años',
                  ),
                  if (!month.hasRequiredData)
                    const ReadingText(
                      'Datos insuficientes para comparar afinidad.',
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  String _value(double? value, String unit) =>
      value == null ? 'sin datos' : '${value.toStringAsFixed(2)} $unit';
}
