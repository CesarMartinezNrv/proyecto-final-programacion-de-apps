import 'package:flutter/material.dart';

import '../domain/climate.dart';
import '../domain/display_number.dart';
import '../domain/planning.dart';
import 'activity_visuals.dart';
import 'app_theme.dart';

class PlansPage extends StatefulWidget {
  const PlansPage({super.key, required this.repository});
  final PlanRepository repository;
  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  late Future<List<SavedPlan>> pending = widget.repository.list();
  bool removing = false;
  void reload() => setState(() {
    pending = widget.repository.list();
  });

  Future<void> remove(SavedPlan plan) async {
    if (removing) return;
    setState(() => removing = true);
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('¿Eliminar plan?'),
          content: Text(plan.title),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Eliminar'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      try {
        await widget.repository.delete(plan.id!);
        if (mounted) reload();
      } on Object {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se pudo eliminar. Intenta de nuevo.'),
            ),
          );
        }
      }
    } finally {
      if (mounted) setState(() => removing = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mis planes')),
    body: FutureBuilder<List<SavedPlan>>(
      future: pending,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('No se pudieron leer los planes.'),
                TextButton(onPressed: reload, child: const Text('Reintentar')),
              ],
            ),
          );
        }
        final plans = snapshot.data!;
        if (plans.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFFF0E2C8),
                      borderRadius: BorderRadius.all(Radius.circular(28)),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(28),
                      child: Icon(
                        Icons.bookmarks_outlined,
                        size: 54,
                        color: Color(0xFF355943),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                  ReadingText(
                    'Tu siguiente salida empieza aquí',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF193F30),
                    ),
                  ),
                  SizedBox(height: 12),
                  ReadingText(
                    'Todavía no hay planes. Compara meses y guarda uno.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                PageIntro(
                  'Tu próxima aventura',
                  eyebrow: 'TUS IDEAS, A MANO',
                  icon: Icons.bookmarks_outlined,
                  description:
                      '${plans.length} planes guardados. Cada uno conserva su comparación original.',
                ),
                const InfoNote(
                  'Los planes se guardan en este dispositivo. En web usa siempre la misma dirección y puerto. Borrar los datos del navegador también borra los planes.',
                ),
                for (final p in plans)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ExcludeSemantics(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1E6CF),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                p.activity.icon,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ReadingText(
                            p.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          ReadingText(
                            '${p.city.label} · ${p.activity.label} · ${monthNames[p.month - 1]}',
                          ),
                          ReadingText(
                            'Temperatura ${displayNumber(p.preferences.minTemperature)}–${displayNumber(p.preferences.maxTemperature)} °C; lluvia ≤ ${displayNumber(p.preferences.maxRain)} mm/día; viento ≤ ${displayNumber(p.preferences.maxWind)} m/s.',
                          ),
                          const SizedBox(height: 10),
                          if (p.notes.isNotEmpty)
                            ReadingText(
                              p.notes,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          const Divider(height: 28),
                          Wrap(
                            spacing: 12,
                            children: [
                              TextButton.icon(
                                icon: const Icon(Icons.description_outlined),
                                label: const Text('Ver detalle'),
                                onPressed: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => PlanDetailsPage(plan: p),
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                icon: const Icon(Icons.edit_outlined),
                                label: const Text('Editar'),
                                onPressed: () async {
                                  await Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => PlanEditorPage(
                                        repository: widget.repository,
                                        plan: p,
                                      ),
                                    ),
                                  );
                                  if (mounted) reload();
                                },
                              ),
                              TextButton.icon(
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Eliminar'),
                                onPressed: removing ? null : () => remove(p),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

class PlanDetailsPage extends StatelessWidget {
  const PlanDetailsPage({super.key, required this.plan});
  final SavedPlan plan;

  @override
  Widget build(BuildContext context) {
    final e = plan.evidence;
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle del plan')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  container: true,
                  header: true,
                  child: Text(
                    plan.title,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: 12),
                ReadingText(
                  '${plan.city.label} · ${plan.activity.label} · ${monthNames[plan.month - 1]}',
                ),
                const SizedBox(height: 12),
                ReadingText(
                  'Preferencias: ${displayNumber(plan.preferences.minTemperature)}–${displayNumber(plan.preferences.maxTemperature)} °C; '
                  'lluvia ≤ ${displayNumber(plan.preferences.maxRain)} mm/día; viento ≤ ${displayNumber(plan.preferences.maxWind)} m/s.',
                ),
                const SizedBox(height: 12),
                if (e == null)
                  const ReadingText(
                    'Plan anterior sin copia de las mediciones. No se rellenan con datos actuales. '
                    'Crea otro desde una comparación para conservar sus valores.',
                  )
                else ...[
                  ReadingText(
                    'Copia de la comparación · ${e.periodStart}–${e.periodEnd}',
                  ),
                  ReadingText('${e.score}/3 preferencias cumplidas'),
                  const SizedBox(height: 12),
                  ReadingText(
                    'Temperatura: ${displayNumber(e.summary.temperatureC)} °C · '
                    '${e.summary.temperatureYears}/${e.summary.expectedYears} años',
                  ),
                  ReadingText(
                    'Lluvia: ${displayNumber(e.summary.rainMmPerDay)} mm/día · '
                    '${e.summary.rainYears}/${e.summary.expectedYears} años',
                  ),
                  ReadingText(
                    'Viento: ${displayNumber(e.summary.windMps)} m/s · '
                    '${e.summary.windYears}/${e.summary.expectedYears} años',
                  ),
                  const SizedBox(height: 12),
                  const ReadingText(
                    'Estos valores se conservaron al guardar el plan. Actualizar NASA no los recalcula.',
                  ),
                  SelectableText(e.sourceUri.toString()),
                  ReadingText(
                    'API ${e.apiVersion} · Coordenadas: ${e.gridLatitude}, ${e.gridLongitude}',
                  ),
                ],
                const SizedBox(height: 12),
                ReadingText('Conjunto: ${plan.datasetId}'),
                ReadingText(
                  'Descarga: ${plan.downloadedAt.toUtc().toIso8601String()} (UTC)',
                ),
                ReadingText('Reglas: ${plan.rules}'),
                if (plan.notes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ReadingText('Notas: ${plan.notes}'),
                ],
                const SizedBox(height: 16),
                const ReadingText(
                  'Históricos, no pronóstico diario ni garantía de seguridad.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PlanEditorPage extends StatefulWidget {
  const PlanEditorPage({
    super.key,
    required this.repository,
    required this.plan,
  });
  final PlanRepository repository;
  final SavedPlan plan;
  @override
  State<PlanEditorPage> createState() => _PlanEditorPageState();
}

class _PlanEditorPageState extends State<PlanEditorPage> {
  final form = GlobalKey<FormState>();
  late final title = TextEditingController(text: widget.plan.title);
  late final notes = TextEditingController(text: widget.plan.notes);
  late int month = widget.plan.month;
  bool saving = false;
  String? error;

  @override
  void dispose() {
    title.dispose();
    notes.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving || !form.currentState!.validate()) return;
    setState(() {
      saving = true;
      error = null;
    });
    final p = widget.plan;
    try {
      await widget.repository.save(
        SavedPlan(
          id: p.id,
          title: title.text,
          city: p.city,
          activity: p.activity,
          month: month,
          preferences: p.preferences,
          datasetId: p.datasetId,
          downloadedAt: p.downloadedAt,
          rules: p.rules,
          notes: notes.text,
          evidence: p.evidence,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plan guardado en el dispositivo.')),
        );
        Navigator.pop(context);
      }
    } on Object {
      if (mounted) {
        setState(() {
          saving = false;
          error = 'No se pudo guardar. Intenta de nuevo.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.plan.id == null ? 'Guardar plan' : 'Editar plan'),
    ),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Form(
          key: form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              ReadingText(
                '${widget.plan.city.label} · ${widget.plan.activity.label}',
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: title,
                enabled: !saving,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Título del plan'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Escribe un título.' : null,
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: ReadingText(
                  'Mes de la comparación: ${monthNames[month - 1]}',
                ),
              ),
              TextFormField(
                controller: notes,
                enabled: !saving,
                maxLength: 2000,
                minLines: 2,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Notas opcionales',
                ),
              ),
              const ReadingText(
                'Se conservan el mes, las preferencias y los datos de la comparación original. Para otro mes, ciudad o actividad, crea un plan desde una nueva comparación.',
              ),
              if (error != null)
                Semantics(liveRegion: true, child: Text(error!)),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: saving ? null : save,
                child: Text(saving ? 'Guardando…' : 'Guardar cambios'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
