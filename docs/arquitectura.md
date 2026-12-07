# Arquitectura de AireLibre Ecuador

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

Afinidad affinity-v1: 0–3 preferencias cumplidas (temperatura en rango inclusivo,
lluvia y viento ≤ máximos), con razones visibles. Preferencias editables y
ejemplos iniciales propios del producto, sin atribuirlos a NASA.

El cierre de T07–T09 integra el adaptador de B y añade comparación y CRUD de
planes. ClimateDatasetStore mantiene parser/vistas independientes de SQLite.

Dependencia añadida: http 1.6.0 del editor dart.dev, con archivo lock y hashes.
Sin login, mapas, chatbot ni servicios de pago.

## T09a: SQLite (rol B, plataforma web)

`AppDatabase` recibe una `DatabaseFactory`, abre una sola conexión y administra
la versión del esquema. `SqliteClimateDatasetStore` implementa el contrato de
dominio sin importar Flutter, HTTP ni APIs del navegador. `main.dart` inyecta
`databaseFactoryFfiWeb` en web mediante import condicional. Android tiene
adaptador sqflite nativo; no se declara APK probado en esta entrega.

Esquema v1: `climate_datasets` conserva ID, ciudad, período, URL, fecha UTC,
versión API y coordenadas; tiene UNIQUE(ciudad, primer año, último año).
`climate_observations` tiene PK(conjunto, año, mes), FK con borrado en cascada,
valores nullable y límites SQL de año/mes y lluvia/viento no negativos.
La migración inicial se ejecuta en la transacción de apertura de sqflite. Una
base más reciente se rechaza, no se borra. La versión 2 añade la tabla plans
durante migración 1→2 sin alterar las tablas climáticas.

`replace` valida toda la entrada, después borra/inserta conjunto y observaciones
en una transacción. Las sentencias llevan parámetros; un fallo SQL revierte la
versión anterior. `read` consulta metadatos y observaciones en una misma
transacción y devuelve meses ordenados por año/mes. Conserva nulos y fuente.
El período vigente viene de las constantes del contrato de A (2001–2024).

El worker oficial se compila con el lockfile del proyecto mediante
`scripts/setup-sqlite.ps1`, sin resolver otro árbol de dependencias con webdev.
WASM: release oficial sqlite3-3.9.3; SHA-256 revisado en ese script. El navegador
guarda SQLite en IndexedDB, por origen y perfil. Para repetir la demo hay que
conservar también el puerto: `run -d chrome --web-port 8080`.

Fuentes: [sqflite web](https://pub.dev/packages/sqflite_common_ffi_web),
[API compartida](https://pub.dev/packages/sqflite_common),
[SQLite wasm](https://pub.dev/packages/sqlite3).

## Comparación y planes (cierre 06/12/2026)

```mermaid
flowchart TD
  Composition[main.dart] --> Database[AppDatabase v3]
  Comparison[PlanningPage: formulario y resultados] --> VM[PlanningViewModel]
  VM --> Climate[ClimateRepository]
  VM --> Rules[compareMonths: dominio puro]
  Comparison --> Editor[PlanEditorPage]
  List[PlansPage: consulta y confirmación] --> Plans[PlanRepository]
  Editor --> Plans
  SQL[SqlitePlanRepository] -. implementa .-> Plans
  SQL --> Database
  Climate --> Store[SqliteClimateDatasetStore]
  Store --> Database
```

PlanningViewModel conserva la consulta y preferencias que produjeron los
resultados; descarta respuestas obsoletas y no notifica tras dispose.
Las vistas gestionan formulario, navegación y confirmación; dominio valida y
calcula afinidad. Los repositorios asíncronos realizan SQL fuera de las vistas.
La lista usa FutureBuilder para carga/error/vacío/listo; guardado bloquea doble
clic, devuelve error recuperable y solo sale cuando termina la escritura.

plans: id, title, city, activity, month, min_temp, max_temp, rain, wind,
dataset, downloaded, rules, notes, evidence_json. El ID determina qué registro se modifica.
No lleva FK a climate_datasets: el plan conserva procedencia incluso si una
importación posterior reemplaza los históricos. evidence_json contiene una copia
versionada de medias, conteos, puntuación, período, URL, API y coordenadas; no se
modifica al editar título/notas. PlanEvidence es dominio inmutable y la codificación
JSON pertenece al repositorio de datos. La migración 2→3 añade esa columna
nullable; las filas antiguas quedan sin copia, identificadas en el detalle, y
las nuevas la requieren. La migración 1→3 crea plans directamente en su forma
vigente. Las tablas del contrato climático no cambian. Editar el contexto exige
crear otro plan; el repositorio protege esta condición dentro de una transacción.
No existe backend propio, login ni sincronización entre dispositivos.

AppSemantics envuelve la composición en web y mantiene vivo un SemanticsHandle
durante la vida de la raíz; no calcula reglas ni accede a repositorios. La
localización Material en español se configura tanto en la app como durante la
apertura/error de SQLite. Se usa flutter_localizations del SDK fijado; el árbol
semántico está disponible sin que el usuario descubra el botón invisible del motor.
