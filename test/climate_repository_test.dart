import 'dart:convert';
import 'dart:io';

import 'package:airelibre_ecuador/data/climate_repository_impl.dart';
import 'package:airelibre_ecuador/data/nasa_api.dart';
import 'package:airelibre_ecuador/data/nasa_parser.dart';
import 'package:airelibre_ecuador/domain/climate.dart';
import 'package:airelibre_ecuador/domain/climate_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Future<String> loadFile(String path) => File(path).readAsString();

class FailingStore extends MemoryClimateDatasetStore {
  bool failRead = false;
  bool failWrite = false;
  @override
  Future<ClimateDataset?> read(City city) {
    if (failRead) throw StateError('Almacenamiento no disponible');
    return super.read(city);
  }

  @override
  Future<void> replace(ClimateDataset dataset) {
    if (failWrite) throw const FormatException('Escritura rechazada');
    return super.replace(dataset);
  }
}

void main() {
  test('error de almacenamiento conserva acceso a la copia incluida', () async {
    final source = BundledClimateSource(loadFile);
    final store = FailingStore()..failRead = true;
    final repo = ClimateRepositoryImpl(
      bundled: source,
      fetch: source.load,
      store: store,
    );
    final result = await repo.load(City.quito);
    expect(result.origin, ClimateOrigin.bundled);
    expect(result.notice, contains('No se pudo leer el almacenamiento'));
    expect(result.dataset.observations, hasLength(288));
  });

  test(
    'fallo al guardar no anuncia fallo NASA ni reemplaza copia anterior',
    () async {
      final source = BundledClimateSource(loadFile);
      final store = FailingStore();
      final original = await source.load(City.quito);
      await store.replace(original);
      store.failWrite = true;
      final repo = ClimateRepositoryImpl(
        bundled: source,
        fetch: source.load,
        store: store,
      );
      final result = await repo.load(City.quito, refresh: true);
      expect(result.dataset, same(original));
      expect(result.notice, contains('No se pudo guardar'));
      expect(
        result.notice,
        isNot(contains('No se pudo actualizar desde NASA')),
      );
    },
  );
  test(
    'las tres copias originales contienen 288 meses y procedencia real',
    () async {
      final source = BundledClimateSource(loadFile);
      for (final city in City.values) {
        final dataset = await source.load(city);
        expect(dataset.city, city);
        expect(dataset.apiVersion, isNotEmpty);
        expect(dataset.sourceUri.queryParameters['start'], '2001');
        expect(dataset.observations, hasLength(288));
        final months = summarizeMonths(dataset.observations);
        expect(months, hasLength(12));
        expect(months.every((m) => m.hasRequiredData), isTrue);
        expect(
          months.every(
            (m) =>
                m.temperatureYears == 24 &&
                m.rainYears == 24 &&
                m.windYears == 24,
          ),
          isTrue,
        );
      }
    },
  );

  test(
    'carga inicial no usa red; refresh fallido conserva copia y fecha',
    () async {
      var calls = 0;
      final repo = ClimateRepositoryImpl(
        bundled: BundledClimateSource(loadFile),
        fetch: (_) async {
          calls++;
          throw const ClimateFailure('Sin red');
        },
        store: MemoryClimateDatasetStore(),
      );
      final initial = await repo.load(City.quito);
      expect(calls, 0);
      final fallback = await repo.load(City.quito, refresh: true);
      expect(calls, 1);
      expect(initial.origin, ClimateOrigin.bundled);
      expect(fallback.origin, ClimateOrigin.session);
      expect(fallback.notice, contains('No se pudo actualizar'));
      expect(fallback.dataset.downloadedAt, initial.dataset.downloadedAt);
    },
  );

  test(
    'reimportar reemplaza sin duplicar y falla recuperable sin copia',
    () async {
      final source = BundledClimateSource(loadFile);
      final dataset = await source.load(City.quito);
      final store = MemoryClimateDatasetStore();
      final repo = ClimateRepositoryImpl(
        bundled: source,
        fetch: (_) async => dataset,
        store: store,
      );
      await repo.load(City.quito, refresh: true);
      await repo.load(City.quito, refresh: true);
      expect((await store.read(City.quito))!.observations, hasLength(288));
      expect((await repo.load(City.quito)).origin, ClimateOrigin.session);
      final empty = ClimateRepositoryImpl(
        bundled: BundledClimateSource(
          (_) async => throw const FormatException(),
        ),
        fetch: (_) async => throw const ClimateFailure('Sin red'),
        store: MemoryClimateDatasetStore(),
      );
      await expectLater(
        empty.load(City.quito, refresh: true),
        throwsA(isA<ClimateFailure>()),
      );
    },
  );

  test('HTTP valida estado, JSON y timeout; conserva copia tras respuesta inválida', () async {
    final source = BundledClimateSource(loadFile);
    final saved = await source.load(City.quito);
    final store = MemoryClimateDatasetStore();
    await store.replace(saved);
    final badClient = MockClient((request) async {
      expect(request.url.host, 'power.larc.nasa.gov');
      expect(request.url.queryParameters['parameters'], 'T2M,PRECTOTCORR,WS2M');
      return http.Response('{"messages":["error"]}', 200);
    });
    addTearDown(badClient.close);
    final repo = ClimateRepositoryImpl(
      bundled: source,
      fetch: NasaApi(badClient).fetch,
      store: store,
    );
    final result = await repo.load(City.quito, refresh: true);
    expect(result.dataset, same(saved));
    expect(result.notice, isNotNull);
    final failed = MockClient((_) async => http.Response('error', 503));
    addTearDown(failed.close);
    await expectLater(
      NasaApi(failed).fetch(City.quito),
      throwsA(isA<ClimateFailure>()),
    );
    final slow = MockClient((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 30));
      return http.Response('{}', 200);
    });
    addTearDown(slow.close);
    await expectLater(
      NasaApi(slow, timeout: const Duration(milliseconds: 1)).fetch(City.quito),
      throwsA(isA<Exception>()),
    );
  });

  test('enero de Quito coincide con cálculo independiente de la respuesta original', () async {
    final raw = jsonDecode(
      await loadFile('assets/nasa/quito.json'),
    ) as Map<String, dynamic>;
    final dataset = NasaParser().parse(
      raw,
      city: City.quito,
      sourceUri: NasaApi.uriFor(City.quito),
      downloadedAt: DateTime.utc(2026),
    );
    final series = raw['properties']['parameter']['T2M'] as Map;
    var sum = 0.0;
    for (var year = 2001; year <= 2024; year++) {
      sum += (series['${year}01'] as num).toDouble();
    }
    expect(
      summarizeMonths(dataset.observations).first.temperatureC,
      closeTo(sum / 24, 1e-10),
    );
  });
}
