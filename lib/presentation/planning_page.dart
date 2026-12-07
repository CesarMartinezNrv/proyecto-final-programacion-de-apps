import 'package:flutter/material.dart';

import '../domain/climate.dart';
import '../domain/climate_repository.dart';
import '../domain/planning.dart';
import 'planning_view_model.dart';
import 'plans_page.dart';
import 'activity_visuals.dart';
import 'app_theme.dart';

class PlanningPage extends StatefulWidget {
  const PlanningPage({super.key, required this.climate, required this.plans});
  final ClimateRepository climate;
  final PlanRepository plans;
  @override
  State<PlanningPage> createState() => _PlanningPageState();
}

class _PlanningPageState extends State<PlanningPage> {
  late final model = PlanningViewModel(widget.climate, widget.plans);
  final form = GlobalKey<FormState>();
  City city = City.quito;
  Activity activity = Activity.walking;
  final drafts = <Activity, List<String>>{};
  final fields = List.generate(4, (_) => TextEditingController());

  @override
  void initState() {
    super.initState();
    defaults();
  }

  void defaults() {
    final p = activity.defaults;
    final values =
        drafts[activity] ??
        [
          p.minTemperature,
          p.maxTemperature,
          p.maxRain,
          p.maxWind,
        ].map((v) => v.toString()).toList();
    for (var i = 0; i < fields.length; i++) {
      fields[i].text = values[i];
    }
  }

  @override
  void dispose() {
    model.dispose();
    for (final f in fields) {
      f.dispose();
    }
    super.dispose();
  }

  void compare() {
    if (!form.currentState!.validate()) return;
    final v = fields
        .map((f) => double.parse(f.text.trim().replaceAll(',', '.')))
        .toList();
    model.compare(city, activity, Preferences(v[0], v[1], v[2], v[3]));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Comparar meses')),
    body: ListenableBuilder(
      listenable: model,
      builder: (context, _) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: ListView(
            key: const PageStorageKey('comparison-scroll'),
            padding: const EdgeInsets.all(20),
            children: [
              const PageIntro(
                'Encuentra tu mes',
                eyebrow: 'PLANIFICA A TU RITMO',
                icon: Icons.explore_outlined,
                description: 'Elige dónde y qué quieres hacer. Después ajusta tus preferencias.',
              ),
              Card(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: form,
                    child: Column(
                      children: [
                        DropdownButtonFormField<City>(
                          initialValue: city,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Ciudad',
                          ),
                          items: [
                            for (final c in City.values)
                              DropdownMenuItem(
                                value: c,
                                child: Text(
                                  c.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: model.loading
                              ? null
                              : (v) => setState(() {
                                  city = v!;
                                  model.invalidateComparison();
                                }),
                        ),
                        const SizedBox(height: 24),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: SectionHeading('Tu actividad'),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              for (final a in Activity.values)
                                ChoiceChip(
                                  key: ValueKey('activity-${a.name}'),
                                  avatar: ExcludeSemantics(
                                    child: Icon(a.icon, size: 20),
                                  ),
                                  label: Text(a.label),
                                  selected: activity == a,
                                  onSelected: model.loading
                                      ? null
                                      : (_) => setState(() {
                                          drafts[activity] = fields
                                              .map((f) => f.text)
                                              .toList();
                                          activity = a;
                                          defaults();
                                          model.invalidateComparison();
                                        }),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: SectionHeading(
                            'Tus preferencias',
                            description:
                                'Los valores iniciales son ejemplos editables del programa, no recomendaciones de NASA. '
                                'Las nuevas actividades comparten un perfil inicial; ajústalo a tus preferencias.',
                          ),
                        ),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final twoColumns =
                                constraints.maxWidth >= 600 &&
                                MediaQuery.textScalerOf(context).scale(16) <=
                                    24;
                            final width = twoColumns
                                ? (constraints.maxWidth - 16) / 2
                                : constraints.maxWidth;
                            return Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              children: [
                                for (var i = 0; i < fields.length; i++)
                                  SizedBox(
                                    width: width,
                                    child: TextFormField(
                                      controller: fields[i],
                                      onChanged: (_) =>
                                          model.invalidateComparison(),
                                      enabled: !model.loading,
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                            signed: true,
                                          ),
                                      decoration: InputDecoration(
                                        labelText: [
                                          'Temperatura mínima (°C)',
                                          'Temperatura máxima (°C)',
                                          'Lluvia máxima (mm/día)',
                                          'Viento máximo (m/s)',
                                        ][i],
                                        errorMaxLines: 4,
                                      ),
                                      validator: (text) {
                                        final n = double.tryParse(
                                          (text ?? '').trim().replaceAll(
                                            ',',
                                            '.',
                                          ),
                                        );
                                        return n == null || !n.isFinite
                                            ? 'Introduce un número finito.'
                                            : null;
                                      },
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        FilledButton(
                          onPressed: model.loading ? null : compare,
                          child: const Text('Comparar con mis preferencias'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              if (model.loading)
                const LinearProgressIndicator(
                  semanticsLabel: 'Comparando meses',
                ),
              if (model.error != null)
                Semantics(liveRegion: true, child: Text(model.error!)),
              if (model.history case final history?) ...[
                Semantics(
                  container: true,
                  header: true,
                  child: Text(
                    'Resultados: ${model.city.label} · ${model.activity.label}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                ReadingText(
                  'NASA POWER · $firstYear–$lastYear · descarga ${history.dataset.downloadedAt.toUtc().toIso8601String()}',
                ),
                if (history.notice != null) ReadingText(history.notice!),
                SelectableText(history.dataset.sourceUri.toString()),
                if (history.months.every((m) => !m.hasAnyData))
                  const ReadingText(
                    'Sin datos válidos para este período. No se clasifican los meses.',
                  )
                else if (model.results.every((m) => m.score == null))
                  const ReadingText(
                    'Datos insuficientes: ningún mes tiene las tres variables requeridas.',
                  ),
                const ReadingText(
                  'Afinidad: preferencias cumplidas (0–3), no probabilidad. Empates por orden del mes. Los históricos no son pronóstico ni garantía de seguridad. Expande cada mes para ver las reglas.',
                ),
                for (final result in model.results)
                  Card(
                    child: ExpansionTile(
                      leading: ExcludeSemantics(
                        child: CircleAvatar(
                          backgroundColor: result.score == 3
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                          child: Text(result.score?.toString() ?? '–'),
                        ),
                      ),
                      key: PageStorageKey((
                        model.city,
                        model.activity,
                        result.summary.month,
                      )),
                      title: Text(monthNames[result.summary.month - 1]),
                      subtitle: Text(
                        result.score == null
                            ? 'Datos insuficientes'
                            : '${result.score}/3 preferencias cumplidas',
                      ),
                      childrenPadding: const EdgeInsets.all(16),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final reason in result.reasons)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: ReadingText(reason),
                          ),
                        ReadingText(
                          'Cobertura temperatura: ${result.summary.temperatureYears}/${result.summary.expectedYears}; lluvia: ${result.summary.rainYears}/${result.summary.expectedYears}; viento: ${result.summary.windYears}/${result.summary.expectedYears} años.',
                        ),
                        if (result.score != null)
                          FilledButton.icon(
                            icon: const Icon(Icons.bookmark_add_outlined),
                            label: const Text('Guardar plan'),
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => PlanEditorPage(
                                  repository: widget.plans,
                                  plan: model.draft(result.summary.month),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
