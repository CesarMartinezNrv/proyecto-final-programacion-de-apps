# Seguimiento de accesibilidad del rol B · 06/12/2026

Se escribió spec antes del código en 21a0e82. El usuario confirmó Chrome y
Narrador, sin recordar qué texto se omitía. El hallazgo sigue abierto para
repetición humana; no se atribuye una lectura satisfactoria a estas pruebas.

## Cambios

AppSemantics mantiene Semantics desde la raíz web, también al abrir SQLite,
y libera únicamente su propio handle. La app ya no depende de descubrir el
botón invisible del motor. Se localizan los controles Material en español y
se marcan encabezados de inicio y resultados de comparación. El texto final
de históricos dirige al flujo que ya existe, sin anunciarlo como trabajo futuro.

flutter_localizations viene del SDK fijado; intl 0.20.3 es la única dependencia
hosted nueva. Existencia/advisories comprobados antes de incorporarla y licencia
BSD-3-Clause leída. Respuesta en rol_b_20261206/intl-localizacion.json.

## Resultados observados

- Caso rojo real: app_accessibility_test esperaba Atrás y recibió Back.
  [Log rojo](rol_b_20261206/accesibilidad-rojo.txt). La prueba pasó después del cambio de localización.
- Suite final serial: **47 pruebas aprobadas y código 0**, incluyendo exposición
  inicial del encabezado, navegación y liberación del handle sin cerrar otro.
  Comando: scripts/flutter.ps1 test --coverage --concurrency=1.
  [Log final](rol_b_20261206/accesibilidad-pruebas-final.txt).
- Formato: 34 archivos, 0 cambios. Análisis: No issues found. Comprobados dentro
  de check.ps1, log accesibilidad-check.txt; análisis final repetido en
  [análisis final](rol_b_20261206/accesibilidad-analisis-final.txt).
  Los dos reanálisis finales imprimieron No issues found, pero el proceso
  terminó con -1073741816. No cuentan como una ejecución final con código 0;
  se requiere confirmar ese gate desde CMD/CI. No se desactiva el análisis.
- Worker/WASM: setup-sqlite.ps1 completó con código 0 tras repetir esa fase.
  Log accesibilidad-worker.txt.
- Build: scripts/flutter.ps1 build web --release --no-web-resources-cdn,
  código 0 y Built build/web. [Log de build](rol_b_20261206/accesibilidad-build.txt). El dry run opcional
  de WASM sufrió -1073741816; esto acredita el build JavaScript, no entrega WASM.

Cobertura del reporte final: 971/1016 líneas (95.57 %) de los archivos lib
incluidos en lcov. No incluye automáticamente código ausente del reporte ni
prueba la lectura humana. Detalle en rol_b_20261206/cobertura-accesibilidad.json.

check.ps1 -Build no terminó verde de una sola vez en este entorno: hubo procesos
de tests interrumpidos con Unexpected end of input/-1073741816 y un intento de
compilación del worker fallido. Se mantuvieron esos controles y se ejecutaron
las fases afectadas; la suite final serial pasó completa. El CMD y CI conservan
el comando normal: se debe comprobar el commit definitivo fuera de este entorno.

La primera versión del nuevo test suponía Semantics inicialmente desactivada.
La plataforma ya podía tenerla activada; se corrigió para conservar el estado
previo y no interferir con lectores externos. No se fuerza desactivar el lector.
La localización también reveló que WidgetTester.pageBack presupone tooltip Back;
el flujo usa ahora el BackButton real, manteniendo comprobación de navegación.

## Navegador y pendientes

tool/web_ui_smoke.cjs se actualizó para iniciar sin pulsar Enable accessibility,
buscar Atrás y verificar el detalle archivado. El nuevo recorrido de producción
no se declara aprobado: Chrome y el navegador integrado devolvieron
ERR_CONNECTION_TIMED_OUT al servidor iniciado desde este entorno en 8766.
No se cambiaron proxy, firewall ni permisos del navegador para eludirlo.
Debe repetirse desde el servidor normal del equipo y grabarse el build final.

La prueba SQLite v3 anterior sí pasó en Windows y CI para 66873b8; su JSON se
conservó en 21a0e82. Es evidencia de persistencia, no del lector de pantalla.
PR #5 quedó con título/descripción claros y base codex/completar-planificador,
verificados con GitHub después de editar por Chrome. Sigue abierto, sin merge.
Los nuevos commits requieren publicación, CI y revisión del compañero.

Recorrido humano: docs/prueba_narrador.md. Preparación de ambos: docs/defensa.md.
No se crea un release v1.0 antes de la revisión/integración acordadas.
