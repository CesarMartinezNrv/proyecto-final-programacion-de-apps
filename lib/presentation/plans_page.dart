import 'package:flutter/material.dart';

import '../domain/climate.dart';
import '../domain/planning.dart';

class PlansPage extends StatefulWidget {
  const PlansPage({super.key, required this.repository});
  final PlanRepository repository;
  @override
  State<PlansPage> createState() => _PlansPageState();
}

class _PlansPageState extends State<PlansPage> {
  late Future<List<SavedPlan>> pending = widget.repository.list();
  void reload() => setState(() {
    pending = widget.repository.list();
  });

  Future<void> remove(SavedPlan plan) async {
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
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo eliminar. Intenta de nuevo.'),
          ),
        );
      }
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
              child: Text('Todavía no hay planes. Compara meses y guarda uno.'),
            ),
          );
        }
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Los planes se guardan en este dispositivo. En web usa siempre la misma dirección y puerto. Borrar los datos del navegador también borra los planes.',
                ),
                for (final p in plans)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          Text(
                            '${p.city.label} · ${p.activity.label} · ${monthNames[p.month - 1]}',
                          ),
                          Text(
                            'Temperatura ${p.preferences.minTemperature}–${p.preferences.maxTemperature} °C; lluvia ≤ ${p.preferences.maxRain} mm/día; viento ≤ ${p.preferences.maxWind} m/s.',
                          ),
                          Text(
                            'Datos: ${p.datasetId}\nDescarga: ${p.downloadedAt.toUtc().toIso8601String()}\nReglas: ${p.rules}',
                          ),
                          if (p.notes.isNotEmpty) Text(p.notes),
                          Wrap(
                            spacing: 12,
                            children: [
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
                                onPressed: () => remove(p),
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
    if (!form.currentState!.validate()) return;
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
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plan guardado en el dispositivo.')),
        );
        Navigator.pop(context);
      }
    } on Exception {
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
              Text('${widget.plan.city.label} · ${widget.plan.activity.label}'),
              TextFormField(
                controller: title,
                enabled: !saving,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Título del plan'),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Escribe un título.' : null,
              ),
              DropdownButtonFormField<int>(
                initialValue: month,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Mes del plan'),
                items: [
                  for (var i = 1; i <= 12; i++)
                    DropdownMenuItem(value: i, child: Text(monthNames[i - 1])),
                ],
                onChanged: saving ? null : (v) => setState(() => month = v!),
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
              const Text(
                'Se conserva el conjunto y las preferencias de la comparación original. Cambiar el mes no recalcula afinidad; para otras preferencias crea un plan desde una nueva comparación.',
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
