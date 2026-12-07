import 'package:airelibre_ecuador/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/climate_repository.dart';

class UnusedRepository implements ClimateRepository {
  @override
  Future<ClimateHistory> load(City city, {bool refresh = false}) =>
      throw UnimplementedError();
}

void main() {
  testWidgets('muestra límites y permite consultar el alcance y regresar', (
    tester,
  ) async {
    await tester.pumpWidget(AireLibreApp(repository: UnusedRepository()));
    expect(find.text('AireLibre Ecuador'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('no son un pronóstico diario').hitTestable(),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('no son un pronóstico diario'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Conocer el alcance').hitTestable(),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Conocer el alcance'));
    await tester.pumpAndSettle();
    expect(find.text('Alcance del proyecto'), findsOneWidget);
    expect(find.textContaining('Quito, Guayaquil y Cuenca'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Planifica tu próxima actividad').hitTestable(),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Planifica tu próxima actividad'), findsOneWidget);
  });
}
