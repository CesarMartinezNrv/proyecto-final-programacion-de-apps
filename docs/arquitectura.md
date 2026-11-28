# Arquitectura propuesta

Flutter 3.47.1 / Dart 3.13.1. Plataformas generadas: Android y web; la CI inicial entrega build web para evitar depender del SDK Android en la primera integración.

## Implementado en la consulta del rol A

```mermaid
flowchart TD
  Main[main.dart: composición] --> View[HistoryPage]
  View --> VM[HistoryViewModel: ChangeNotifier]
  VM --> Contract[ClimateRepository: contrato de dominio]
  Impl[ClimateRepositoryImpl] -. implementa .-> Contract
  Impl --> Bundle[BundledClimateSource: copia NASA real]
  Impl --> API[NasaApi: HTTP y timeout]
  API --> Parser[NasaParser: validación y normalización]
  Impl --> Store[ClimateDatasetStore]
  Memory[MemoryClimateDatasetStore] -. implementa .-> Store
  SQLite[Adaptador SQLite: pendiente de B] -. implementará .-> Store
```

`domain` no importa Flutter, HTTP ni JSON. Define entidades, resúmenes puros y
contratos. `data` resuelve assets, HTTP, parseo y caché de sesión. `presentation`
solo recibe ClimateRepository y publica estados con ChangeNotifier; no crea HTTP
ni conoce cómo se leen los assets. `main.dart` conecta dependencias y cierra el
cliente HTTP al destruirse la raíz.

El ViewModel diferencia carga/listo/vacío/error; usa número de solicitud para
descartar respuestas de otra ciudad y evita notificar después de dispose.
La vista usa ListenableBuilder, suficiente para una pantalla sin añadir Provider.
La agregación simple vive como función de dominio; no se añade un caso de uso
que solo reenvíe una llamada. Los tests sustituyen contratos sin modificar la vista.

Continuidad del curso: semana 5 diap. 13–21 y participación 5 (inversión de
dependencias y composición); semana 6 diap. 5–14 (estado/ChangeNotifier);
semana 4 pp. 14–20 (status HTTP/JSON/async). Se adaptan principios, no se copia
la implementación deliberadamente mezclada de la primera etapa de participación.

Entidades previstas: Ciudad, ConjuntoDatos, ObservacionMensual, ResumenMes, Actividad, Plan. Unicidad de observaciones por ciudad/conjunto/año/mes. Plan conserva preferencias y versión de conjunto/reglas.

Coordenadas solicitadas/devueltas, unidades, respuestas originales y fechas están
registradas en assets/nasa/manifest.json y docs/api.md. PRECTOTCORR es mm/day.
Los gráficos usan escala común para todos los meses, cero explícito y valores en
texto con cobertura; soportan temperaturas negativas. No dependen solo del color.

Primera afinidad propuesta: 0–3 preferencias cumplidas (temperatura en rango, lluvia y viento bajo sus máximos), con razones visibles. Umbrales por acordar; no atribuirlos a NASA.

T07–T09 de B conservan preferencias/afinidad/comparación/planes y SQLite. El
contrato ClimateDatasetStore permite reemplazar la caché por un adaptador
transaccional sin cambiar parser ni vista. En la implementación actual las
actualizaciones de red solo duran la sesión y la copia distribuida es inmutable.
No se anuncia persistencia SQLite ni CRUD implementados.

Dependencia añadida: http 1.6.0 del editor dart.dev, con archivo lock y hashes.
Sin login, mapas, chatbot ni servicios de pago.
