# Estado de entrega · seguimiento 07/12/2026

## Estado vigente después de completar comprobaciones

Consultar [cierre vigente](cierre_entrega.md): 59 pruebas y build web aprobados,
sonda Chrome write/read PASS con 864 observaciones y esquema 3, nuevo video y
paquete candidato. La investigación principal es SQLite web WASM/IndexedDB,
autorizada por César; accesibilidad queda como mejora complementaria.
El PR #5 ya se integró en la rama del planificador, #4 sigue abierto y las
revisiones formales continúan pendientes. Sin release publicado acreditado.
Las secciones posteriores son registros históricos con sus SHA originales.

Estado vigente, dependencias de PR y borrador del release en
[cierre de entrega](cierre_entrega.md). La presentación de 11 diapositivas tiene
su contenido y fuentes en [presentación](presentacion.md). Aún requiere actualizar
los resultados después de publicar e integrar, y ensayar. El archivo local
actualizado ya está en docs/defensa_airelibre.pptx; la versión de Spaces es anterior.

## Producto

RF01–RF06 implementados: ciudades/actividades, históricos con procedencia,
preferencias, afinidad explicada, planes persistentes y copia NASA para demo
sin consulta remota. Se integró codex/t09-base-datos de josef3883 sin perder
historial; las migraciones v3 conservan el esquema climático de B y los planes.

## Seguimiento del rol B y PR #5

El usuario publicó 66873b8 y abrió el PR #5. Se ajustaron título, descripción
y base codex/completar-planificador, manteniendo dependencia del PR #4 y sin
integrar ninguno. CI de push y PR confirmadas para 66873b8; sonda v3 ejecutada
en Windows por el usuario y leída por el agente, write/read con 864 observaciones,
planes y copia archivada PASS. JSON en evidencias/rol_b_20261206/sqlite-web-v3-user.json.

Los cambios posteriores de accesibilidad habilitan Semantics al abrir la raíz
web, localizan controles Material al español y añaden encabezados. Resultados
y límites en evidencias/accesibilidad_rol_b.md. Chrome/Narrador sigue pendiente
de repetición humana; no se confunde el test de layout con lectura satisfactoria.

## Verificación local original del PR #4 (César)

Los resultados de esta sección corresponden a 37e26e3. Las comprobaciones de
la rama posterior de B se documentan en [verificación del rol B](../evidencias/verificacion_rol_b.md).

- `scripts/check.ps1 -Build`: 32 pruebas aprobadas, formato limpio, análisis
  sin incidencias, hashes NASA correctos y build/web generado.
- `scripts/check-sqlite-web.ps1`: write PASS y read PASS en procesos Chrome
  distintos con un mismo perfil descartable; 864 observaciones, esquema 2 y
  planes PASS. Evidencia: `evidencias/sqlite_cierre_result.json`.
- `test/planning_flow_test.dart`: comparación con assets NASA reales, crear,
  consultar, editar, cancelar eliminación y eliminar.
- `test/app_database_test.dart`: archivo SQLite real tras cierre/reapertura,
  aislamiento por ID, SQL como texto y migración 1→2 conservando observaciones.
- Dependencias: 54 versiones hosted verificadas en pub.dev. Respuestas en
  `evidencias/dependencias_cierre.json`; alcance en docs/seguridad.md.
- Evidencia histórica del hook: `evidencias/rol_b_hooks/`, ejecución humana
  registrada por B. No se confunde esa evidencia con una nueva revisión de código.
- Demostración repetida por el agente durante este cierre: main bloqueado (1),
  aserción Expected 2 / Actual 1 bloqueada (1), copia corregida aceptada (0).
  Logs en `evidencias/hooks_cierre/`.
- `tool/web_ui_smoke.cjs`: build de producción en Chrome; comparar → crear →
  listar → recargar → editar → cancelar borrado → eliminar; sin errores de página.
  Evidencia `evidencias/web_ui_result.json`, capturas y `evidencias/demo.webm`.
  Requiere Playwright en NODE_PATH y FFmpeg de Playwright para grabar.

## Material para estudiar

[Guía de uso, reglas, código y defensa](como_funciona.md).
[Guion de defensa de ambos](defensa.md) y [prueba de Narrador](prueba_narrador.md).
README reúne instalación, fuente, equipo y enlaces. Diagrama y esquema en
arquitectura.md; decisiones y errores reales en bitacora_ia.md.

Implementación publicada para revisión en
[PR #4](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/4).
El repositorio exige al menos una aprobación; este PR conserva aportes de ambos
integrantes y no se ha integrado en main por el agente.

## Cierre humano y remoto

Estos puntos no los sustituye una prueba local ni la escritura del agente:

- Revisión cruzada real y aprobación de PR antes de integrar en main.
- CI remota verde del commit entregado y publicación del tag/release v1.0
  con artefacto. No se anuncia release publicado por tener un ZIP local.
- Corregir y volver a probar el hallazgo de Narrador comunicado por B;
  confirmar con el profesor que la investigación cumple la novedad requerida.
- Ambos integrantes deben ensayar la explicación y modificación del programa.
  Usar el guion de la guía para preparar la defensa conforme a la duración
  indicada por el profesor; la demo grabada no incluye narración.

La fecha límite registrada es 08/12/2026, pendiente de confirmar hora en aula.
