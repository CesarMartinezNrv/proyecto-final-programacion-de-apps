# Plan técnico y de verificación

Consolidación del diseño implementado, 08/12/2026; no se presenta como plan
previo al código. Requisitos en [spec.md](spec.md).

## Capas

`presentation → domain ← data`. Flutter 3.47.1 / Dart 3.13.1, MVVM con
ViewModels `ChangeNotifier`, vistas que escuchan cambios y repositorios
inyectados. `main.dart` conecta fuentes, cliente y base concreta. Dominio con
entidades, contratos, validación y `compareMonths`, sin Flutter/HTTP/SQLite.
Diagrama y esquema en [arquitectura](../docs/arquitectura.md).

| Responsabilidad | Archivo principal | Requisitos |
| --- | --- | --- |
| Medias y cobertura | [climate.dart](../lib/domain/climate.dart) | RF02 |
| Preferencias, afinidad, evidencia | [planning.dart](../lib/domain/planning.dart) | RF01, RF03–RF05 |
| HTTP y parser | [nasa_api.dart](../lib/data/nasa_api.dart), [nasa_parser.dart](../lib/data/nasa_parser.dart) | RF02, RF06 |
| Copia incluida y actualización | [climate_repository_impl.dart](../lib/data/climate_repository_impl.dart) | RF02, RF06 |
| Estado y solicitudes | [history_view_model.dart](../lib/presentation/history_view_model.dart), [planning_view_model.dart](../lib/presentation/planning_view_model.dart) | RF02–RF05, RNF01 |
| Esquema, migraciones y transacciones | [app_database.dart](../lib/data/app_database.dart), [sqlite_climate_dataset_store.dart](../lib/data/sqlite_climate_dataset_store.dart) | RF05–RF06, RNF04 |
| SQL parametrizado y evidencia archivada | [sqlite_plan_repository.dart](../lib/data/sqlite_plan_repository.dart) | RF05, RNF05 |

No se añaden clases vacías para imitar subcarpetas de diapositivas. SOLID tiene
límites: cálculo, razones y formato conviven en `planning.dart`; ampliar
actividades modifica el enum central. No se afirma SRP/OCP perfectos.

## API y almacenamiento

NASA POWER HTTPS/JSON, sin clave; no hay API propia. Parámetros, unidades y
errores en [api.md](../docs/api.md). Tablas `climate_datasets`,
`climate_observations`, `plans` y migraciones v1/v2→v3 en arquitectura.

SQLite web usa worker/WASM e IndexedDB con fábrica condicional web/nativo.
Claves únicas y reemplazo transaccional para históricos; operaciones por ID
para planes. `evidence_json` guarda valores, no un enlace a filas mutables.
[Investigación](../docs/investigacion.md) explica origen, puerto, perfil y prueba
entre procesos. Android no tiene validación APK en esta entrega.

## Secuencia y controles

1. Revisar constitución, requisitos, aclaraciones y contradicciones.
2. Verificar parser, reglas y repositorios antes de conectar pantallas; registrar
   rojo/verde solamente cuando ocurrió, sin atribuir TDD a toda la base.
3. Comprobar estados, carreras, persistencia y flujo completo con [BDD](escenarios_bdd.md).
4. Ejecutar `pwsh -File scripts/check.ps1 -Build`: hashes, SDK, dependencias,
   formato, análisis, pruebas y build. `check-sqlite-web.ps1` comprueba reapertura
   entre procesos; un widget test no lo reemplaza.
5. Aplicar controles de [seguridad](../docs/seguridad.md): secretos e historial,
   dependencias, validación y límites de permisos.
6. Revisar PR y CI del SHA final, verificar protección remota y empaquetar desde
   árbol limpio. Mantener pendientes humanos en [tasks.md](tasks.md).

El [pre-push](../.githooks/pre-push) bloquea main y ejecuta calidad. Es un hook
Git, no `PreToolUse` del agente ni un control tras cada edición. El bloque
avanzado elegido tiene evidencia de bloqueo y recuperación.
[MCP](../docs/mcp.md) se usa en desarrollo, no en runtime. No se construyó un
servidor MCP propio ni se implementaron A2A/A2UI.
