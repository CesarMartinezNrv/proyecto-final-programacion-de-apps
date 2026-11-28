# Bitácora de IA

## Preparación del repositorio

Herramienta: Codex. Tarea: estructura Flutter inicial, guía de PR, scripts locales y CI. El usuario debe revisar los archivos y ejecutar la aplicación antes de defenderlos.

Verificación: registrar resultados reales de análisis, pruebas y compilación en evidencias/preparacion.md.

Incidencias reales de preparación: el wrapper de Flutter de Windows no respondió en este entorno; la herramienta instalada sí respondió al invocarse con el Dart SDK y su snapshot. Se añadió scripts/flutter.ps1 para esa invocación sin modificar el SDK.

Durante la edición, el agente propuso un parche con contexto que no coincidía con la plantilla Flutter y fue rechazado; leyó el archivo exacto y corrigió el parche antes de aplicarlo.

## Errores reales detectados durante esta preparación

1. El agente intentó eliminar y añadir README en un mismo parche. La herramienta rechazó operaciones duplicadas antes de escribir. Se corrigió usando una actualización del archivo.
2. El parche del agente supuso una plantilla Flutter con líneas distintas a las generadas. La validación rechazó el contexto; se leyó main.dart y se ajustó al contenido exacto.
3. El script inicial asumió que Get-Command flutter devolvía un solo ejecutable. La prueba real produjo dos rutas concatenadas y falló. Se seleccionó explícitamente el primer resultado y la verificación completa pasó.

Son incidencias reales de preparación registradas por el agente. El equipo debe revisar su relevancia para la rúbrica y conservar también errores sustantivos de datos/lógica que detecte durante el desarrollo, sin inventarlos. Evidencia final local: evidencias/preparacion.md.

## Implementación del rol A · 28/11/2026

Solicitud: implementar la parte de César, coordinar por WhatsApp con Pepepancho,
documentar en Notion, contrastar consigna/diapositivas/participaciones y usar
commits naturales. César confirmó rol A en la sesión.

Herramientas: Codex basado en GPT-6 (sin variante exacta expuesta), terminal,
MCP Notion/GitHub, Computer Use para WhatsApp y navegador para build.
No se usaron subagentes ni se fabricó trabajo o revisión del compañero.

Decisiones: BDD/contrato antes del código; copia NASA real; lluvia en mm/día;
cobertura; capas del curso y ChangeNotifier; caché sustituible por SQLite de B;
accesibilidad textual; motor y fuentes locales en el build.

Verificaciones del agente: NASA, hashes, muestra Python Decimal, tests, análisis,
build y hook en copia descartable. Ver [evidencia](../evidencias/rol_a.md).
Revisión humana pendiente: interpretación, PR, lector y comprensión del código.
No se declara que César la hizo.

### Errores reales detectados y corregidos

1. Const en Semantics, cuyo constructor no es const en el SDK instalado. Analyze
   y compilación lo rechazaron; se retiró del contenedor y compilaron los tests.
2. El ExpansionTile heredaba la clave PageStorage del scroll; al reciclarse en
   320px/200%, se intentaba leer double como bool. Se asignó clave propia por
   ciudad; el mismo escenario pasó y queda como prueba de regresión.
3. La primera sonda de hook no estaba formateada: se bloqueó antes de tests.
   Leer el log mostró que no probaba lo previsto. Se añadió formato previo y
   validación de Expected 2 / Actual 1; se repitió rojo y corrección verde.
4. SemanticsHandle se liberaba en addTearDown, después del control de Flutter.
   Se liberó en finally dentro del test y pasó.
5. Un parche de documentación intentó borrar/añadir el mismo archivo en una
   operación; la herramienta lo rechazó sin editar. Se corrigió con update.

No se presenta el fallo esperado de la fase roja TDD como un error accidental,
ni estas verificaciones como sustituto del criterio humano de la asignatura.

### Diferencia real descubierta por CI

La primera CI del commit 2308e04 falló en formato: el check local invocaba Dart
global 3.12.2, aunque Flutter tenía Dart 3.13.1. El agente había supuesto que
ambos comandos usaban el mismo SDK. Se compararon versiones y logs: cuatro
archivos cambiaban de formato con el SDK correcto. Se creó scripts/dart.ps1,
se usó en check/CI/sonda y se añadió verificación de versión de Flutter/Dart.
Se reformateó con 3.13.1 y se volvió a ejecutar la verificación antes de subir.
Ejecución fallida conservada: https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/actions/runs/46191625189.
