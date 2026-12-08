# Investigación: SQLite persistente en navegador con WebAssembly e IndexedDB

## 1. Qué investigamos y por qué

La investigación va más allá de crear tablas SQLite: ejecuta el motor en el
navegador con WebAssembly, un worker y almacenamiento IndexedDB. Permite que
una web app Flutter conserve históricos y planes sin servidor propio ni costo.
Una base en memoria o una prueba SQLite nativa no demuestra esa persistencia.

El 07/12/2026 César confirmó que en clase se vio SQLite básico y autorizó este
enfoque avanzado como investigación. Se registra su confirmación; la valoración
académica final corresponde al profesor. Accesibilidad permanece como mejora
complementaria en `docs/investigacion_accesibilidad.md`, con sus límites reales.

Pregunta verificable: ¿podemos cerrar Chrome y, al abrir otro proceso con el
mismo perfil y origen, recuperar los 864 meses y la comparación archivada de
un plan, conservando datos al migrar el esquema o fallar una transacción?

## 2. Fuentes consultadas

Fuentes oficiales consultadas nuevamente el 07/12/2026:

- [sqflite_common_ffi_web 1.3.2](https://pub.dev/packages/sqflite_common_ffi_web/versions/1.3.2):
  implementación web con SQLite WASM, IndexedDB y worker; archivos necesarios
  `sqlite3.wasm` y `sqflite_sw.js`. Se usa el backend de este paquete.
- [Código del paquete y documentación](https://github.com/tekartik/sqflite/tree/master/packages_web/sqflite_common_ffi_web):
  configuración, worker y límites. Las garantías de múltiples pestañas dependen
  del worker y navegador; no se acredita una prueba concurrente en este proyecto.
- [Persistencia de SQLite WASM](https://www.sqlite.org/wasm/doc/trunk/persistence.md):
  alternativas y restricciones en modos privados. OPFS y kvvfs se estudiaron
  como alternativas; **no se implementaron** ni sustituyen IndexedDB aquí.
- [Transacciones SQLite](https://www.sqlite.org/lang_transaction.html):
  consistencia, commit/rollback y concurrencia de escrituras. El adaptador usa
  las transacciones de sqflite; no se supone que un fallo individual siempre
  haga rollback sin intervención del adaptador.
- [API sqflite](https://pub.dev/packages/sqflite): versiones de esquema,
  callbacks de migración y consultas parametrizadas.

## 3. Aplicación al código e historial

| Decisión aplicada | Código | Evidencia histórica |
| --- | --- | --- |
| Inyectar implementación web sin acoplar dominio a navegador | `lib/data/database_factory_web.dart`, `database_factory.dart`, `main.dart` | [PR #3, SQLite de josef3883](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/3), head 68eaeac |
| Ejecutar SQLite en WASM y distribuir el worker | `scripts/setup-sqlite.ps1`, `web/sqlite3.wasm`, `web/sqflite_sw.js` | PR #3; hash del WASM verificado antes de compilar |
| Conservar datos y procedencia al reemplazar una ciudad | `lib/data/sqlite_climate_dataset_store.dart` | Transacción y pruebas de rollback de T09a |
| Migrar 1/2→3 sin borrar históricos o planes | `lib/data/app_database.dart` | [PR #5](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/5), head 66873b8 |
| Congelar las mediciones que explican un plan | `lib/data/sqlite_plan_repository.dart`, `lib/domain/planning.dart` | PR #5; columna `evidence_json`, planes antiguos identificados sin inventar datos |
| Probar persistencia con procesos independientes | `tool/sqlite_web_probe.dart`, `tool/verify_sqlite_web.dart`, `scripts/check-sqlite-web.ps1` | CI por PR y JSON write/read |

La base inicial de josef3883 y la consulta de César se conservaron en el historial.
Las ampliaciones y correcciones asistidas están declaradas en la bitácora.
No se atribuye una revisión humana a una prueba ejecutada por el agente.

## 4. Resultados y límites

En la repetición del 07/12/2026 sobre HEAD `9a18af7` más los cambios locales de
presentación numérica/catálogos, el comando de navegador terminó con código 0.
Write y read recuperaron **864 observaciones, esquema 3, planes PASS y copia
archivada PASS**, en procesos Chrome distintos con un perfil descartable.
Resultado conservado en `evidencias/cumplimiento_20261207/sqlite-web.json`.

El recorrido de producción también completó comparación, creación, lectura,
recarga, edición, cancelación y borrado sin errores JavaScript de página.
Resultado y video en `evidencias/cumplimiento_20261207/`.

La persistencia depende de origen, puerto y perfil. Borrar datos del sitio o
usar modo privado puede perderlos. No hay sincronización, cifrado, backup ni
garantía ante expulsión del almacenamiento. No se validó APK ni escritura
concurrente entre pestañas. Una copia congelada de un plan no archiva todos los
conjuntos históricos ni predice el tiempo. Probaríamos exportación/backup y
concurrencia en un trabajo futuro, sin presentarlos como implementados.

## 5. Verificación y errores del agente corregidos

Reproducir desde la raíz, conservando el SDK fijado:

```powershell
pwsh -File scripts/check.ps1 -Build
pwsh -File scripts/check-sqlite-web.ps1
```

`test/sqlite_climate_store_test.dart` verifica reimportación sin duplicados,
nulos, procedencia, lectura consistente, SQL como texto y rollback forzado.
`test/app_database_test.dart` verifica migraciones 1→3/2→3, IDs y evidencia
archivada. La sonda añade el comportamiento del almacenamiento web real.

Errores reales documentados: el agente empezó un esquema paralelo sin integrar
el de B; la consulta MCP permitió recuperar e integrar su trabajo. La primera
versión de planes conservaba procedencia pero no las mediciones originales;
el PR #5 añadió la copia y migraciones. Tras cambiar de esquema, una prueba
seguía esperando versión 1: se corrigió y se añadieron casos de migración,
sin modificar registros antiguos para fabricar evidencia que nunca tuvieron.

En esta repetición, lanzar navegador y servidor en contextos distintos provocó
un timeout de loopback. `scripts/record-demo.ps1` inicia ambos en un contexto y
detiene su propio servidor al finalizar; el recorrido posterior pasó. El selector
antiguo esperaba títulos fusionados en un grupo; se adaptó al texto separado
accesible, conservando todas las aserciones CRUD y la recarga.
