import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'domain/climate_repository.dart';
import 'domain/planning.dart';
import 'presentation/app_theme.dart';
import 'presentation/history_page.dart';
import 'presentation/planning_page.dart';
import 'presentation/plans_page.dart';

class AireLibreApp extends StatelessWidget {
  const AireLibreApp({super.key, required this.repository, this.plans});
  final ClimateRepository repository;
  final PlanRepository? plans;
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    locale: const Locale('es'),
    supportedLocales: const [Locale('es')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    title: 'AireLibre Ecuador',
    theme: aireLibreTheme(),
    home: _HomePage(repository: repository, plans: plans),
  );
}

class _HomePage extends StatelessWidget {
  const _HomePage({required this.repository, required this.plans});
  final ClimateRepository repository;
  final PlanRepository? plans;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
    return Scaffold(
      appBar: AppBar(
        leading: const Icon(Icons.landscape_outlined),
        title: const Text('AireLibre Ecuador'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1160),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.all(28),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final copy = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'EXPLORA ECUADOR, MES A MES',
                          style: TextStyle(
                            color: Color(0xFFD3E8CB),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Semantics(
                          container: true,
                          header: true,
                          child: Text(
                            'Planifica tu próxima actividad',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Encuentra los meses que coinciden con tus preferencias. '
                          'Explora Quito, Guayaquil y Cuenca con históricos de NASA POWER.',
                          style: TextStyle(color: Colors.white, height: 1.5),
                        ),
                      ],
                    );
                    if (constraints.maxWidth < 780) return copy;
                    return Row(
                      children: [
                        Expanded(child: copy),
                        const SizedBox(width: 28),
                        const ExcludeSemantics(
                          child: SizedBox(
                            width: 260,
                            height: 180,
                            child: CustomPaint(painter: _LandscapePainter()),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 26),
              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 660 ? 3 : 1;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 16) / columns;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: [
                      if (plans != null)
                        SizedBox(
                          width: width,
                          child: _RouteTile(
                            icon: Icons.explore_outlined,
                            title: 'Comparar meses',
                            description:
                                '${Activity.values.length} actividades y preferencias a tu medida.',
                            onTap: () => open(
                              PlanningPage(climate: repository, plans: plans!),
                            ),
                          ),
                        ),
                      SizedBox(
                        width: width,
                        child: _RouteTile(
                          icon: Icons.bar_chart_rounded,
                          title: 'Consultar históricos',
                          description:
                              'Temperatura, lluvia y viento de 2001 a 2024.',
                          onTap: () =>
                              open(HistoryPage(repository: repository)),
                        ),
                      ),
                      if (plans != null)
                        SizedBox(
                          width: width,
                          child: _RouteTile(
                            icon: Icons.bookmarks_outlined,
                            title: 'Mis planes',
                            description: 'Tus actividades guardadas en este dispositivo.',
                            onTap: () => open(PlansPage(repository: plans!)),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              const Text(
                'Los patrones históricos no son un pronóstico diario ni '
                'garantizan condiciones seguras para una actividad.',
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => open(const _ScopePage()),
                  label: const Text('Conocer el alcance'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RouteTile extends StatelessWidget {
  const _RouteTile({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: title,
    hint: description,
    onTap: onTap,
    excludeSemantics: true,
    child: Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 30,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(description),
            ],
          ),
        ),
      ),
    ),
  );
}

class _ScopePage extends StatelessWidget {
  const _ScopePage();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Alcance del proyecto')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const SectionHeading('Históricos para tus planes'),
        const Text('Ciudades propuestas: Quito, Guayaquil y Cuenca.'),
        const SizedBox(height: 16),
        Text('Actividades: ${Activity.values.map((a) => a.label).join(', ')}.'),
        const SizedBox(height: 16),
        const Text(
          'Flujo: elegir ciudad y actividad, comparar meses, consultar la explicación y guardar un plan.',
        ),
      ],
    ),
  );
}

class _LandscapePainter extends CustomPainter {
  const _LandscapePainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      Offset(size.width * .78, size.height * .24),
      28,
      Paint()..color = const Color(0xFFF3CD7A),
    );
    final back = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * .45, 14)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(back, Paint()..color = const Color(0xFF719F79));
    final front = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width * .12, 75)
      ..lineTo(size.width * .38, 125)
      ..lineTo(size.width * .68, 52)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(front, Paint()..color = const Color(0xFFB5D0A1));
  }

  @override
  bool shouldRepaint(covariant _LandscapePainter oldDelegate) => false;
}
