# Estado de entrega · 06/12/2026

## Producto

RF01–RF06 implementados: ciudades/actividades, históricos con procedencia,
preferencias, afinidad explicada, planes persistentes y copia NASA para demo
sin consulta remota. Se integró codex/t09-base-datos de josef3883 sin perder
historial; la migración v2 conserva el esquema climático de B.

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
