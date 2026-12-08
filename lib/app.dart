import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'domain/climate.dart';
import 'domain/climate_repository.dart';
import 'domain/planning.dart';
import 'presentation/app_theme.dart';
import 'presentation/activity_visuals.dart';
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
    void open(Widget page) =>
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => page));
    return Scaffold(
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(12),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.landscape_outlined,
              color: Color(0xFFF5EBD9),
              size: 24,
            ),
          ),
        ),
        title: const Text('AireLibre Ecuador'),
        actions: [
          if (MediaQuery.sizeOf(context).width >= 700)
            const Padding(
              padding: EdgeInsets.only(right: 28),
              child: Text(
                'NASA POWER · 2001–2024',
                style: TextStyle(fontSize: 12, letterSpacing: .4),
              ),
            ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            children: [
              const _HomeHero(),
              const SizedBox(height: 28),
              const SectionHeading(
                'Una salida empieza con una buena idea',
                description: 'Explora los históricos, compara tus preferencias y conserva tu plan.',
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final count = plans == null ? 1 : 3;
                  final columns = constraints.maxWidth >= 680 ? count : 1;
                  final width =
                      (constraints.maxWidth - (columns - 1) * 18) / columns;
                  return Wrap(
                    spacing: 18,
                    runSpacing: 18,
                    children: [
                      if (plans != null)
                        SizedBox(
                          width: width,
                          child: _RouteTile(
                            index: '01',
                            primary: true,
                            icon: Icons.explore_outlined,
                            title: 'Comparar meses',
                            description:
                                '${Activity.values.length} actividades. Tus preferencias. Los doce meses.',
                            onTap: () => open(
                              PlanningPage(climate: repository, plans: plans!),
                            ),
                          ),
                        ),
                      SizedBox(
                        width: width,
                        child: _RouteTile(
                          index: '02',
                          icon: Icons.bar_chart_rounded,
                          title: 'Consultar históricos',
                          description: 'Conoce la temperatura, la lluvia y el viento de cada ciudad.',
                          onTap: () =>
                              open(HistoryPage(repository: repository)),
                        ),
                      ),
                      if (plans != null)
                        SizedBox(
                          width: width,
                          child: _RouteTile(
                            index: '03',
                            icon: Icons.bookmarks_outlined,
                            title: 'Mis planes',
                            description: 'Guarda esa idea para volver a ella cuando quieras.',
                            onTap: () => open(PlansPage(repository: plans!)),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              const InfoNote(
                'Los patrones históricos no son un pronóstico diario ni '
                'garantizan condiciones seguras para una actividad.',
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  icon: const Icon(Icons.info_outline, size: 18),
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

class _HomeHero extends StatelessWidget {
  const _HomeHero();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final compact = constraints.maxWidth < 700;
      final largeText = MediaQuery.textScalerOf(context).scale(16) > 24;
      return ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/andino-hero.png',
                fit: BoxFit.cover,
                alignment: Alignment.centerRight,
                excludeFromSemantics: true,
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: compact
                        ? [const Color(0xF20C2F27), const Color(0xC713382A)]
                        : [
                            const Color(0xFA0C2F27),
                            const Color(0xDC12382B),
                            const Color(0x0012382B),
                          ],
                    stops: compact ? [0, 1] : [0, .43, 1],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(compact ? 24 : 40),
              child: Align(
                alignment: Alignment.centerLeft,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: compact ? double.infinity : 555,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0x332D6A4F),
                          border: Border.all(color: const Color(0xFF86A68C)),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const ReadingText(
                          'NATURALEZA A TU RITMO',
                          style: TextStyle(
                            color: Color(0xFFF2D6A3),
                            fontSize: 11,
                            letterSpacing: 1.8,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Semantics(
                        container: true,
                        header: true,
                        child: Text(
                          'Planifica tu próxima actividad',
                          style: TextStyle(
                            color: const Color(0xFFFFF8EB),
                            fontSize: compact ? (largeText ? 26 : 32) : 44,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -.8,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const ReadingText(
                        'Tu próxima salida, con menos imprevistos. Descubre cuándo '
                        'disfrutar de tus actividades favoritas y prepara tu próxima '
                        'aventura al aire libre.',
                        style: TextStyle(
                          color: Color(0xFFE2ECDD),
                          height: 1.55,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _HeroFact(
                            Icons.place_outlined,
                            '${City.values.length} ciudades',
                            onPressed: () =>
                                _showCatalog(context, cities: true),
                          ),
                          _HeroFact(
                            Icons.directions_run,
                            '${Activity.values.length} actividades',
                            onPressed: () =>
                                _showCatalog(context, cities: false),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      const ReadingText(
                        'Paisaje ilustrado · Históricos de NASA POWER',
                        style: TextStyle(
                          color: Color(0xFFD4E0CE),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _HeroFact extends StatelessWidget {
  const _HeroFact(this.icon, this.label, {required this.onPressed});
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: const Color(0xFFFFF8EB),
      backgroundColor: const Color(0xB30B3025),
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    icon: Icon(icon, size: 18, color: const Color(0xFFECC992)),
    label: Text(label, style: const TextStyle(fontSize: 14)),
  );
}

Future<void> _showCatalog(BuildContext context, {required bool cities}) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          cities ? 'Ciudades disponibles' : 'Actividades disponibles',
        ),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (cities)
              for (final city in City.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.place_outlined),
                  title: Text(city.label),
                )
            else
              for (final activity in Activity.values)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(activity.icon),
                  title: Text(activity.label),
                ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );

class _RouteTile extends StatelessWidget {
  const _RouteTile({
    required this.index,
    this.primary = false,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });
  final String index;
  final bool primary;
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final foreground = primary
        ? const Color(0xFFFFF8EC)
        : const Color(0xFF173B2B);
    return Card(
      margin: EdgeInsets.zero,
      color: primary ? const Color(0xFF173F30) : const Color(0xFFFFFEF9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        focusColor: primary ? const Color(0x55488A63) : const Color(0x336C8F6E),
        child: Semantics(
          button: true,
          label: title,
          hint: description,
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: primary
                            ? const Color(0xFFF0C68C)
                            : const Color(0xFFF1E6CF),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        icon,
                        size: 25,
                        color: const Color(0xFF244534),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      index,
                      style: TextStyle(
                        color: primary
                            ? const Color(0xFFB4CBB7)
                            : const Color(0xFF647968),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Text(
                    description,
                    style: TextStyle(
                      color: primary
                          ? const Color(0xFFD5E4D1)
                          : const Color(0xFF586B5E),
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Icon(
                  Icons.arrow_forward_rounded,
                  size: 22,
                  color: primary ? const Color(0xFFF0C68C) : foreground,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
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
