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
  SQLite[SqliteClimateDatasetStore: rol B] -. implementa .-> Store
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

T07–T09 de B conservan preferencias/afinidad/comparación/planes. El contrato
ClimateDatasetStore permite reemplazar la caché sin cambiar parser ni vista.
T09a conecta el adaptador SQLite en web; la copia distribuida es inmutable.
La prueba específica del adaptador en navegador pasó escritura/lectura tras
cerrar y reabrir Chrome. CRUD de planes y la integración final siguen pendientes;
no se presentan como terminados por compilar el adaptador.

Dependencia añadida: http 1.6.0 del editor dart.dev, con archivo lock y hashes.
Sin login, mapas, chatbot ni servicios de pago.

## T09a: SQLite (rol B, plataforma web)

`AppDatabase` recibe una `DatabaseFactory`, abre una sola conexión y administra
la versión del esquema. `SqliteClimateDatasetStore` implementa el contrato de
dominio sin importar Flutter, HTTP ni APIs del navegador. `main.dart` inyecta
`databaseFactoryFfiWeb` en web. Otras plataformas mantienen caché de sesión;
no se declara persistencia Android en esta entrega.

Esquema v1: `climate_datasets` conserva ID, ciudad, período, URL, fecha UTC,
versión API y coordenadas; tiene UNIQUE(ciudad, primer año, último año).
`climate_observations` tiene PK(conjunto, año, mes), FK con borrado en cascada,
valores nullable y límites SQL de año/mes y lluvia/viento no negativos.
La migración inicial se ejecuta en la transacción de apertura de sqflite. Una
base más reciente se rechaza, no se borra. No existe versión anterior de este
esquema SQLite; las futuras tablas de planes requerirán migración v1 a v2.

`replace` valida toda la entrada, después borra/inserta conjunto y observaciones
en una transacción. Las sentencias llevan parámetros; un fallo SQL revierte la
versión anterior. `read` consulta metadatos y observaciones en una misma
transacción y devuelve meses ordenados por año/mes. Conserva nulos y fuente.
El período vigente viene de las constantes del contrato de A (2001–2024).

El worker oficial se compila con el lockfile del proyecto mediante
`scripts/setup-sqlite.ps1`, sin resolver otro árbol de dependencias con webdev.
WASM: release oficial sqlite3-3.5.2; SHA-256 revisado en ese script. El navegador
guarda SQLite en IndexedDB, por origen y perfil. Para repetir la demo hay que
conservar también el puerto: `run -d chrome --web-port 8080`.

Fuentes: [sqflite web](https://pub.dev/packages/sqflite_common_ffi_web),
[API compartida](https://pub.dev/packages/sqflite_common),
[SQLite wasm](https://pub.dev/packages/sqlite3).
