# Cómo revisa César el PR de su compañero

Una revisión deja constancia de lo que tú entendiste y comprobaste. Esta guía y
la revisión técnica asistida no equivalen a tu aprobación humana.

## Qué PR abrir y con qué cuenta

Entra con **CesarMartinezNrv** y abre el [PR #3 de josef3883](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/3).
Su objetivo es conservar históricos NASA al cerrar el navegador. El head leído
el 07/12/2026 es `68eaeac5d1bd893e23f7c73574047fff5ccfdb4a`, sobre
`codex/datos-y-consulta`. Es una entrega histórica de SQLite v1, anterior a planes.
No exigirle que ya contenga el esquema v3 del planificador actual.

El [PR #5](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/5)
del compañero ya fue integrado en `codex/completar-planificador`; no está pendiente
de merge ni tiene una revisión formal registrada. No inventar una aprobación
previa. El [PR #4 de César](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/4)
debe revisarlo josef3883 desde su propia cuenta. César no puede aprobarlo.

## Revisar en GitHub, paso a paso

1. **Conversation**: leer el objetivo, alcance, evidencia y dependencias. Verificar
   autor, rama base y rama propuesta. Un PR propone unir cambios; no los integra
   solo por abrirlo.
2. **Commits**: comprobar que hay implementación y evidencia propia del compañero.
   Leer el registro de asistencia de IA; la autoría de Git no acredita comprensión.
3. **Files changed**: leer los archivos de la tabla siguiente. Rojo elimina texto,
   verde lo añade. Usar el contexto del archivo, no solo las líneas coloreadas.
4. Marcar **Viewed** solo después de entender el archivo. Para una duda, pulsar
   el signo **+** junto a una línea y **Start a review**. Explicar un caso concreto:
   qué entrada, qué esperas y qué comportamiento te preocupa.
5. **Checks**: abrir **Calidad y pruebas**, comprobar el SHA y los pasos de análisis,
   pruebas, SQLite navegador y build. Abrir logs y descargar artefactos si hace falta.
   Un check verde no sustituye leer el código.
6. Probar los casos de la siguiente sección y registrar tus resultados reales.
7. En **Files changed → Review changes**, escribir un resumen de lo comprobado.
   Elegir **Approve** si está correcto, **Request changes** si hay un defecto que
   debe corregirse o **Comment** si solo das observaciones. Pulsar **Submit review**.
8. No pulsar **Merge** todavía por seguir esta guía. #3 tiene dependencias #1/#2.
   Confirmar bases, diff y CI después de resolverlas; la rama final #4 ya conserva
   esos aportes. Una revisión y una integración son acciones distintas.

## Qué entender en cada archivo del PR #3

| Archivo | Pregunta que debes poder responder | Qué comprobar |
| --- | --- | --- |
| `lib/data/app_database.dart` | ¿Dónde se guarda la base y quién crea las tablas? | Una conexión compartida; esquema v1; claves únicas; FK y borrado en cascada; rechazar downgrade sin destruir datos |
| `lib/data/sqlite_climate_dataset_store.dart` | ¿Por qué no se duplica una ciudad al actualizar? | Valida antes de escribir; reemplaza ciudad/período; datos y procedencia dentro de una transacción |
| El mismo repositorio, método `read` | ¿Pueden mezclarse metadatos nuevos con meses viejos? | Lee ambas tablas en una transacción; conserva nulos, unidades y fecha UTC |
| El mismo repositorio, `whereArgs` | ¿Qué ocurre si un texto contiene comillas o SQL? | Pasa valores por parámetros; no concatena el texto en la instrucción SQL |
| `lib/main.dart` de ese PR | ¿Cómo se conecta SQLite sin reescribir las vistas? | Inyección de `ClimateDatasetStore`; web persistente y fallback de sesión de esa versión histórica |
| `test/sqlite_climate_store_test.dart` | ¿Qué fallo real detectan las pruebas? | Reapertura, 864 filas sin duplicados, rollback al fallar el sexto mes, valores inválidos, SQL como texto y downgrade |
| `tool/sqlite_web_probe.dart` y `tool/verify_sqlite_web.dart` | ¿Qué prueba el navegador que no prueba SQLite de escritorio? | Escribir con un proceso Chrome y leer desde otro con mismo origen/perfil |
| `.github/workflows/ci.yml` | ¿Se verifica cada PR? | Análisis, tests, compilación y artefactos; SDK acordado |
| `docs/seguridad.md` y evidencias de T09a | ¿Qué límites admite el autor? | Almacenamiento por origen/perfil; sin backup; evidencia con versión/SHA; no afirmar Android probado |

## Casos para comprobar tú

- Consultar Quito, Guayaquil y Cuenca: meses, fuente, fecha, cobertura y unidades.
- Reimportar: siguen siendo 3 conjuntos y 864 observaciones, no 1728.
- Cerrar y reabrir con la misma URL, puerto y perfil: las actualizaciones persisten.
- En las pruebas, fallo controlado durante importación: conserva la copia anterior.
- Dato faltante: conserva null; no lo convierte en cero.
- Intento SQL en un campo de prueba: se almacena como texto; las tablas sobreviven.

Las comprobaciones del agente sobre el código final se guardan por separado.
Para acreditar el head exacto de #3, usa sus Checks y prueba una copia separada.
No cambies de rama en esta carpeta mientras tenga cambios sin guardar. No uses
`reset --hard`, `clean -fd` ni `stash` a ciegas para seguir una guía.

## Escribir el resumen sin inventar resultados

Completa el texto con lo que realmente hiciste, quitando cualquier caso no probado:

> Revisé AppDatabase y SqliteClimateDatasetStore en el commit [SHA]. Entiendo la
> unicidad ciudad/período y el reemplazo transaccional. Ejecuté [comando o recorrido]
> y observé [resultado]. Revisé los casos de [casos]. Detecté [problemas, o ninguno
> en este alcance]. Esta revisión cubre SQLite v1; los planes v3 son posteriores.

Una revisión completa exige tus propias observaciones. No copiar un PASS del
agente como si hubieras realizado tú la prueba.

## Cómo te revisa tu compañero

josef3883 abre #4, repite el procedimiento y presta atención a parser NASA,
medias y faltantes, reglas 0–3, respuestas atrasadas, planes, migraciones y lector.
Si publicas otro commit, debe revisar el diff nuevo y comprobar la CI vigente.
No compartir cuentas ni aprobar por el otro.

Fuente: [documentación oficial de revisión de GitHub](https://docs.github.com/en/pull-requests/how-tos/review-pull-requests/reviewing-proposed-changes-in-a-pull-request).
