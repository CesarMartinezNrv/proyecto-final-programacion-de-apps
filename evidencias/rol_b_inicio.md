# Inicio del rol B: revisión asistida y preparación

29/11/2026. Asistencia de Codex. Las verificaciones siguientes las ejecutó el
agente; no acreditan revisión manual humana, uso de lector ni aporte individual
sin comprensión y revisión del estudiante.

## Cuenta, ramas y alcance

- El conector GitHub devolvió la cuenta autenticada `josef3883`.
- Repositorio clonado en el equipo. Hook instalado con `scripts/setup.ps1`.
- PR #1: `1b33b0522f251e3b15e9822543ecd5d15457f117`.
- PR #2: `c9493e45b79dc83350352e9d0c63b7eb07fcbbf8`, con base temporal
  `codex/preparacion-inicial`. Ambos estaban abiertos, sin integrar.
- Los dos checks de cada commit devolvieron success en el conector GitHub.
- Rama local de B: `codex/t09-base-datos`, basada en el commit de PR #2.
  No se ha hecho push, merge ni aprobación.
- El usuario confirmó web en navegador. Se añadieron criterios T09a a spec
  antes de implementar persistencia. T07/T08/T09b/T10 siguen pendientes.

## Revisión de PR #1

Se leyeron especificación, código, prueba, CI, scripts, hook y reparto.
`pwsh -File scripts/check.ps1 -Build` terminó correctamente: formato de tres
archivos sin cambios, análisis limpio, una prueba aprobada y build web release.
El aviso de fuente CupertinoIcons no bloqueó la compilación.

Para este entorno aislado se fijó PUB_CACHE a la caché instalada y se antepuso
el directorio del ejecutable Dart 3.13.1 de Flutter al PATH. No se modificaron
fuentes del SDK ni el contenido del PR para hacer pasar la comprobación.

Los primeros intentos fallaron por permisos del SDK/cachés, una caché distinta
seleccionada por el aislamiento y el wrapper de Dart. No se cuentan como fallos
del producto ni como comprobaciones aprobadas. Se concedieron permisos para
las cachés y metadatos necesarios y se repitió el comando completo.

## Muestra NASA de PR #2

Cálculo independiente en Python Decimal sobre assets/nasa/quito.json,
sin invocar summarizeMonths. Enero de 2001 a 2024, 24 valores válidos:

| Variable | Suma | Media | Unidad de origen |
| --- | ---: | ---: | --- |
| T2M | 413.69 | 17.23708333333333333333333333 | C |
| PRECTOTCORR | 111.17 | 4.632083333333333333333333333 | mm/day |
| WS2M | 43.45 | 1.810416666666666666666666667 | m/s |

La lluvia se interpreta como media de tasas mensuales, no total mensual.
El agente reprodujo la muestra; falta que el estudiante compruebe y explique
el cálculo. La integridad SHA-256 de las tres copias pasó en check.ps1.

`pwsh -File scripts/check.ps1 -Build` también terminó correctamente en el
commit de PR #2: Flutter 3.47.1 / Dart 3.13.1, hashes válidos, formato de 14
archivos sin cambios, análisis limpio, 17 pruebas aprobadas y build web release
con recursos locales. El aviso de CupertinoIcons no bloqueó el build.

## Límite de revisión visual y humana

Actualización comunicada por el estudiante en este chat: ejecutó la aplicación
en Chrome y manifestó que el resto de la consulta funcionaba bastante bien.
Con Narrador observó textos en orden confuso y contenido que no se leía.
No se dispone de versión del lector ni reproducción aislada del fallo; el
hallazgo sigue abierto. No se declara accesibilidad aprobada. La comprobación
visual del usuario corresponde a la rama de consulta disponible, no demuestra
una ejecución independiente del commit de PR #1 ni revisión humana de la muestra.

Se intentó servir el build por HTTP local y abrirlo en navegador integrado y
Chrome. Ambos devolvieron timeout al acceder a loopback desde este entorno.
No se verificó la navegación visual ni un lector real. Se cerró la pestaña de
prueba creada en Chrome. No se declara accesibilidad humana aprobada.

Antes de aprobar: ejecutar la app fuera de este aislamiento, recorrer inicio,
consulta y regreso; en PR #2 cambiar ciudad/variable, comprobar valores y
fallback, y recorrer con lector real y texto grande. Registrar dispositivo,
lector y resultado. No se ha ejecutado prove-hook.ps1 en esta revisión.

Notion, las diapositivas y el aula virtual no se consultaron en esta sesión.
La fecha y hora definitivas de entrega se deben confirmar en el aula virtual.
