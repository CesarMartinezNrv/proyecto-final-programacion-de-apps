# Bitácora de IA

## Respuesta a la revisión de SQLite del PR #5 · 08/12/2026

El usuario autorizó revisar pendientes y abrir los PR necesarios. Se consultaron
los PR y la revisión `COMMENTED` de César sobre `66873b8`: señaló que la prueba
de edición SQL aceptaba cualquier `Object`. Se actualizó la copia local desde
`8c22537`, cuya CI de PR y push ya pasó, y se preparó una rama independiente.

El contrato previo está en spec/spec.md. La prueba de rollback de planes exige
ahora `DatabaseException`; así no pasa por un `ArgumentError` anterior al SQL.
El segundo matcher genérico del mismo archivo exige `FormatException` para
la procedencia inválida. Se conservan las aserciones de datos intactos y reintento.
No se modifica código de aplicación, esquema, NASA, reglas ni interfaz.

Verificación del agente: cinco pruebas de app_database_test.dart aprobadas;
formato de 39 archivos sin cambios; análisis sin incidencias; suite completa
de 59 pruebas con cobertura y concurrencia 1, salida 0. Flutter se ejecutó con
`--no-pub` usando las dependencias existentes. El intento de scripts/check.ps1
pasó SDK e integridad NASA, pero se interrumpió al quedar la descarga de paquetes
sin avanzar; pub get offline tampoco resolvió el caché. No se presenta ese intento
como gate completo aprobado. La CI del nuevo SHA debe comprobarse tras publicar.

La observación de César es una revisión real registrada, no una aprobación de
#4 ni de este ajuste. No se hace merge ni se atribuye validación humana de NASA,
Narrador o comprensión del código a estas pruebas. Los materiales nuevos de
defensa del usuario siguen fuera de este PR.

## Cierre de requisitos solicitado por César · 07/12/2026

El usuario pidió completar los requisitos y aprender a revisar el PR de su
compañero. Autorizó correcciones necesarias de lógica sin añadir funciones y
pidió aprobar primero propuestas de estética. No se cambió el diseño ni la
lógica meteorológica en este cierre. Los cambios locales previos de catálogos
y redondeo se conservaron y verificaron.

Confirmó que en clase se vio SQLite básico y autorizó investigar SQLite web
con WASM/IndexedDB y persistencia entre procesos. Se reescribió investigación
con ese alcance y evidencia existente, conservando accesibilidad en documento
aparte. No se presenta SQLite básico como novedad ni se inventa una aprobación
del profesor.

GitHub leído de nuevo: #3 de josef3883 abierto, #5 integrado en la rama de #4,
#4 abierto, cero revisiones formales en #1–#5 y sin releases. Main figura
protegida; reglas detalladas inaccesibles al conector. La política visible del
MCP no expone scopes efectivos. Se preparó guía de revisión humana del PR #3,
sin aprobarlo ni escribir como si César ya lo hubiese revisado.

Verificación inicial: check.ps1 -Build completo con 59 pruebas, análisis,
formato, hashes NASA, worker y build correctos; cobertura 1224/1262 líneas.
Nueva sonda Chrome: write/read PASS, 864 observaciones, esquema 3, planes y
copia archivada. Nuevo recorrido de producción con recarga y CRUD sin errores
de página; se grabó video. Resultados en evidencias/cumplimiento_20261207/.

Se añadió un escáner de secretos para historial y archivos, con tres pruebas
de comportamiento y control en CI. Nunca muestra los valores encontrados.
El primer servidor en otro contexto provocó timeout de loopback; se corrigió
el lanzador para iniciar y detener su propio servidor junto al navegador.
Los selectores antiguos de grupos accesibles se cambiaron a títulos de texto
separados, conservando las verificaciones CRUD y de recarga.

La revisión de archivos por el agente y sus ejecuciones no acreditan revisión
humana, escucha de Narrador, ensayo ni defensa. Se preparan artefacto y notas
de release, conservando estos requisitos humanos abiertos.

El ZIP candidato 1.0.0 se extrajo en otra carpeta y se repitió el recorrido con
perfil limpio. Un primer intento coincidió con las animaciones al cancelar y
reabrir el diálogo de borrado: el selector se desprendió del DOM. Se esperan
el cierre semántico y las transiciones antes del siguiente clic. El recorrido
posterior pasó conservando todas las aserciones. El resultado ahora elimina un
PASS anterior al iniciar y registra `ok: false` si falla, evitando evidencia vieja.
La versión del build se registra en el JSON. No se cambió lógica de la app.

El primer guardado de la presentación pasó validaciones y falló al crear un
enlace de archivo por EPERM. La repetición con permisos completó finalización,
importación y guardado; se inspeccionaron las diapositivas. La actualización
conserva diseño y cambia contenido de investigación/resultados. El FFmpeg
incluido no soporta el muxer null usado para comprobar el video; se preparó
comprobación de decodificación y cuadro intermedio en Chrome, por separado.

## Confirmación humana de la portada · 07/12/2026

Después de cargar el arreglo 5f9103e en Chrome y pedir la repetición de lectura,
el usuario responde «ok ahora si lee». Se registra la confirmación humana de
portada, manteniendo pendientes históricos, comparación, errores, planes y
texto al 200 %. Se actualizan evidencia, resultados y cierre sin cambiar código
de aplicación ni atribuir una ejecución adicional de tests. El PR #4 sigue
abierto en 21d79c1: la corrección aún necesita publicación y CI propia.

## Corrección de texto omitido por Narrador · 07/12/2026

El usuario aclara que solo oye botones y título; el arreglo previo de foco no
resolvió el contenido. Se inspeccionó Chrome con Computer Use: la explicación
de portada era nombre de grupo con un encabezado hijo, pero no figuraba en
el texto de documento. PageIntro repetía el patrón. Se contrastó el motor
incluido en Flutter 3.47.1, que representa etiquetas de grupos mediante
aria-label y los nodos hoja mediante texto DOM. El contrato se registró en
c4004ac y se amplió a tarjetas de datos en 0ad9e17 antes de modificarlas.

Cuatro regresiones nuevas detectaron fusiones de portada, comparación,
procedencia y datos de planes. Las aserciones fallaron y los procesos rojos
acabaron con -1073741816. Se añadió ReadingText para separar párrafos en
nodos hoja y container a encabezados. Se conserva texto, estilo, datos,
acciones y foco. La suite de ocho pruebas de accesibilidad terminó con salida 0.

La primera ejecución no accedió al lockfile del SDK; otra quedó bloqueada por
socket local. Se solicitaron permisos de caché y red para ejecutar las pruebas.
Un primer gate se interrumpió para ampliar la corrección al mismo patrón en
históricos/planes. El gate posterior pasó formato y análisis, pero no avanzó
tras 52 casos durante varios minutos y se detuvo. No se cuenta como aprobado:
se conserva en evidencias/lector_parrafos_20261207/gate-interrumpido.txt y se
repiten las pruebas con concurrencia 1, worker y build por separado.

Los resultados finales y el contraste del documento de Chrome se registran en
evidencias/lector_parrafos_20261207.md. La escucha humana posterior al arreglo
continúa pendiente. No se marca resuelto por observar UIA o por pasar tests;
no se aprueba por el usuario, no se hace merge y la CI anterior no valida este
arreglo todavía local.

La suite completa con concurrencia 1 terminó con 56 pruebas y salida 0; worker
y build web también terminaron con salida 0 por separado. Se recargó Chrome
y se observaron nodos text (texto) independientes para portada e introducción
de comparación. Document text del helper devolvió la barra de direcciones
enfocada y no se utilizó como evidencia de extracción completa. Se conservan
ambas observaciones y se dejó la portada cargada para la prueba humana.

## Diseño naturaleza y aventura · 07/12/2026

El usuario eligió paisaje, verde oscuro, crema y acentos cálidos. Se registró
el alcance antes de implementar en 04df17e. Codex modificó portada, tema,
encabezados, agrupación del formulario y presentación de planes. Se conserva
el foco accesible corregido en 13fdcf6. No cambia datos, perfiles, reglas,
repositorios ni esquema SQLite.

La ilustración se generó con image_gen integrado, sin CLI ni clave API.
El prompt exacto, su carácter imaginario y el asset local están registrados en
docs/recursos_visuales.md. La imagen es decorativa y no representa una muestra
NASA. Se revisó antes de incorporarla y no requiere red para mostrarse.

Errores reales: se corrigió un paréntesis durante formato. La portada más alta
dejó controles de las pruebas fuera de la pantalla; se desplazan hasta ser
pulsables conservando las aserciones de foco y navegación. El flujo completo
detectó que la confirmación temporal de guardado tapaba Editar; el test espera
su desaparición antes de continuar. Una captura aislada salió sin el paisaje
por no haber esperado su decodificación: se añadió precacheImage al capturador.
También se ajustó la tipografía a 320 px con texto al 200 % para evitar partir
palabras del título. Las capturas finales se inspeccionan después de regenerar.

El gate completo pasó 52 pruebas, análisis, formato, worker y build web con
salida 0, también al repetir tras el ajuste final de tipografía. La suite específica
de actividades y accesibilidad pasó ocho casos con salida 0 después de esos
ajustes. Logs y resultados vigentes: evidencias/diseno_naturaleza_20261207/.

El usuario confirmó que Tab anuncia tres botones y título antes del rediseño.
Se observó el diseño cargado en Chrome, sin atribuirle una prueba auditiva:
la lectura continua de portada y el recorrido restante siguen pendientes.
La sonda SQLite y la CI del usuario en 856b795 se conservan como evidencia de
esa versión anterior. No se ha publicado este diseño ni realizado merge,
aprobación humana, video nuevo o release.

## Seguimiento del PR #5 y lector · 06/12/2026

El usuario pidió continuar tras crear el PR. Se verificó la CI real de 66873b8
y se versionó el JSON SQLite que ejecutó desde CMD. El conector permitió lectura
pero devolvió 403 al editar el PR; se corrigieron sus metadatos por la sesión
de GitHub en Chrome y se contrastaron con get_pr_info, sin aprobar ni integrar.

Para el hallazgo de Narrador se consultó documentación oficial, contrastándola
con el SDK 3.47.1 para no usar APIs de 3.50. Se escribió primero el alcance en
21a0e82. Se implementó Semantics activo al iniciar web y controles Material
en español. Caso rojo observado: Expected Atrás / Actual Back; verde posterior.
Dependencia intl comprobada antes de incorporarla; no se inventan datos NASA.

Errores reales del agente en esta fase: supuso que Semantics empezaba siempre
desactivada en el test; falló y se cambió para respetar el estado de la plataforma.
La prueba previa de flujo dependía de pageBack con tooltip inglés; se corrigió
para accionar el BackButton de la app localizada. Un intento de lectura buscó
traducciones en un archivo Dart inexistente; se localizaron los ARB reales del SDK.

Verificación final por fases: 47 tests seriales con cobertura/código 0, formato
limpio, worker y build web. Los reanálisis imprimieron No issues found, pero
terminaron con -1073741816; el gate final queda por confirmar en CMD/CI.
Los comandos paralelos sufrieron fallos
del entorno y se conservan; no se los presenta como checks aprobados. El nuevo
flujo web no pudo completarse contra el servidor local desde este entorno.
No se atribuye lectura humana satisfactoria: el usuario solo confirmó Chrome.
Guion de repetición y defensa preparados; resultados en evidencias/accesibilidad_rol_b.md.

## Cierre funcional solicitado por César (06/12/2026)

Solicitud: completar la parte faltante y explicar el programa. Codex realizó
comparación, actividades/preferencias, CRUD, migración, pruebas y documentación.
No usó subagentes ni atribuyó este cierre como trabajo del compañero.

El diagnóstico local inicial no contenía el avance remoto de B. La consulta MCP
GitHub identificó codex/t09-base-datos de josef3883 (68eaeac5). Se descargó e
integró la rama conservando su AppDatabase, SqliteClimateDatasetStore, pruebas,
scripts y evidencias; la versión 2 añade planes sin destruir los datos de v1.
El primer borrador de SQLite del agente se sustituyó por esa integración.

Verificaciones del agente: 32 pruebas, análisis, hashes y build web; SQLite
real de archivo con cierre/reapertura y migración v1→v2; dos procesos Chrome
con mismo perfil descartable y 864 observaciones más planes; consulta de las
54 versiones hosted en pub.dev. No son revisiones humanas del estudiante.

Además se ejecutó la app compilada con Playwright y Chrome: comparar, guardar,
listar, recargar, editar, cancelar borrado y eliminar, sin errores de página.
Capturas inspeccionadas y demo sin narración en evidencias/. Los primeros
selectores buscaban un título individual y role dialog; Flutter expone el plan
como grupo y AlertDialog como alertdialog. Se corrigieron los selectores del
test y se ejecutó el flujo completo. No era un fallo de persistencia de la app.

Errores reales durante el cierre:

1. `setState(() => pending = repository.list())` devolvía Future por la expresión
   de asignación. El flujo de edición lanzó la aserción de Flutter. Se cambió
   a un bloque síncrono, también en reintento de apertura; el flujo pasó.
2. La prueba de pantallas buscaba resultados fuera del viewport y luego elegía
   un Scrollable ambiguo entre los campos. Se dirigió al scroll de ListView y
   se comprobó el flujo real completo sin aumentar artificialmente la pantalla.
3. La prueba histórica esperaba esquema 1 tras introducir migración v2. Se
   actualizaron expectativas y el caso de downgrade a versión 3; se añadió un
   caso explícito de migración desde las dos tablas originales, conservando NASA.
4. El formateador detectó siete bloques if sin llaves y un import no usado.
   Se corrigieron y el análisis final no presenta incidencias.

No se presenta esta sesión como TDD estricto de cada función: se escribieron
pruebas durante implementación e integración. Se mantienen los registros TDD
anteriores y la separación entre fallos reales y fallos intencionales del hook.

## T09a: adaptador SQLite (29/11/2026)

Verificación posterior ejecutada por el estudiante desde CMD: prueba de SQLite
web correcta (write/read, 864 observaciones, cierre y reapertura de Chrome) y
demostración del hook correcta (salidas 1/1/0). Compartió captura; el agente
contrastó el JSON de resultados y los tres logs locales y conservó copias en
evidencias. Se distingue ejecución humana del comando de revisión manual del
código o del cálculo NASA, que no se acreditan por esa ejecución automática.

Codex implementó AppDatabase y SqliteClimateDatasetStore a partir de los criterios
ya escritos en spec y el contrato de A. Usó SQLite real en pruebas de archivo,
SQL parametrizado y un trigger de fallo para verificar rollback. No se alteró
el contrato de dominio ni se implementaron todavía preferencias/planes.
Evidencia y límites: evidencias/t09a_sqlite.md. El estudiante informó buen
funcionamiento visual de la consulta y lectura desordenada/incompleta con
Narrador; se registró como hallazgo abierto, sin inventar una reproducción.

Errores reales corregidos: una URI de paquete sin barra final hizo que el script
de worker resolviera un archivo fuera de su directorio; se añadió la barra y se
volvió a compilar. El probe supuso que getVersion estaba en la API base; el
compilador detectó la extensión ausente y se usó PRAGMA user_version. El script
de prueba intentó crear un perfil temporal bajo un padre inexistente; se creó
primero el directorio padre. El análisis detectó imports relativos desde tool
hacia lib y se cambiaron a package imports. Los fallos de arranque de Chrome
no se presentaron como pruebas de persistencia aprobadas.

## Inicio del rol B (29/11/2026)

Codex leyó la consigna y guía locales, el contrato, el código y los PR #1/#2
mediante GitHub autenticado como josef3883. El usuario eligió web para la
entrega. Se preparó codex/t09-base-datos y se escribieron criterios T09a antes
del adaptador. Evidencia de comprobaciones y límites: evidencias/rol_b_inicio.md.
No se presenta una comprobación del agente como revisión humana ni se han
aprobado o integrado PR. SQLite y los módulos de B todavía no están implementados.

Incidencias comprobadas: el agente intentó importar pymupdf, ausente del runtime;
leyó los PDF con pypdf y renderizó páginas con Poppler. La caché Dart elegida por
el aislamiento era distinta de la instalada; se fijó PUB_CACHE y se utilizó Dart
del SDK Flutter. La revisión visual por servidor local dio timeout en ambos
navegadores; no se registró como prueba de navegación satisfactoria.

## Preparación del repositorio

Herramienta: Codex. Tarea: estructura Flutter inicial, guía de PR, scripts locales y CI. El usuario debe revisar los archivos y ejecutar la aplicación antes de defenderlos.

Verificación: registrar resultados reales de análisis, pruebas y compilación en evidencias/preparacion.md.

## Revisión y correcciones del rol B · 06/12/2026

Solicitud de josef3883: avanzar según la guía proporcionada, sin inventar
requisitos y conservando la decisión de no integrar aún. Herramientas: Codex,
terminal, conector GitHub y consulta de permisos del cliente. No se usaron
subagentes ni se publicaron mensajes o cambios en Notion.

Se descubrió el PR #4 de César antes de duplicar T08/T09b. La rama de revisión
parte de 37e26e3, conserva esa autoría y no sustituye codex/t07-preferencias,
que sigue local con la implementación anterior de B. Se escribió primero
el alcance de corrección en spec (commit e6ba77a). Se mantienen los ejemplos
editables definidos en el PR #4; la guía no fija valores numéricos definitivos.
No se presentan como umbrales NASA ni como límites de seguridad.

Hallazgos sustantivos:

1. Durante la implementación de la copia, la prueba de reapertura dio
   Expected: not null / Actual: null: el repositorio aún descartaba evidence.
   Se añadió su persistencia versionada, migración no destructiva y prueba
   con actualización climática y reapertura del archivo real.
2. Las razones originales redondeaban a dos decimales aunque comparaban la
   precisión original: 4.0001 podía explicarse como 4.00 incumpliendo máximo 4.
   Se conserva el valor decisivo y se prueban ambos lados de cada límite.
3. El repositorio lanza StateError al editar un ID que desapareció; la vista
   capturaba solo Exception y podía permanecer en Guardando. Se controla el
   error, conserva texto y permite reintento; prueba de widget con StateError.
4. Editar preferencias dejaba visibles resultados de otra entrada. Ahora
   invalida consulta y solicitudes pendientes; se prueba edición y orden de
   respuestas. El contexto y copia de un plan ya guardado son inmutables.

También se controla guardado duplicado antes de que el botón se redibuje y se
prueba que Cancelar borrado produzca cero llamadas de eliminación. No se
añadieron dependencias. Resultados y límites actuales en
evidencias/verificacion_rol_b.md, diferenciados de las evidencias previas de A.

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
# Seguimiento de cierre 07/12/2026

Solicitud del usuario: avanzar en los pendientes después de estimar el avance
general. Se mantiene su decisión de aplazar el merge.

Codex leyó las guías extraídas y volvió a consultar los cinco PR con MCP GitHub:
todos abiertos, sin integrar. PR #5 conserva head remoto 66873b8, base
codex/completar-planificador; los dos commits de accesibilidad siguen locales.

check.ps1 -Build: SDK, hashes NASA, dependencias, formato y análisis superados.
Las 47 pruebas muestran All tests passed, pero Dart devuelve -1073741816;
el script se detiene correctamente. No se atribuye éxito al gate ni un nuevo build
en esa ejecución. La sonda SQLite compila y luego Chrome sale -2147483645,
sin PASS nuevo. Logs completos en evidencias/rol_b_20261207/. No se elimina
ni sustituye la evidencia PASS que ejecutó previamente el usuario en Windows.

Se preparó presentación en Spaces con 11 diapositivas editables, notas para
ambos y fuentes. Se inspeccionaron los renders de todas las diapositivas y se
corrigió una referencia inexistente a saved_plan.dart, usando planning.dart.
No se afirma ensayo realizado, grabación final, exportación al repo ni lector
humano validado. Contenido y fuentes versionados en docs/presentacion.md.

docs/cierre_entrega.md contrasta los entregables, dependencias de PR y borrador
del release. Se corrigió la ruta obsoleta de PowerShell en el CMD externo de
comprobación/publicación. Sin modificar código del producto, gates, permisos de
GitHub ni protección de main. Sin mensajes al compañero, aprobaciones o merge.
# Actividades e interfaz solicitadas por Pepe (07/12/2026)

El usuario pidió añadir deportes y mejorar la interfaz sobre la versión completa
de César. Se creó la rama local codex/completar-planificador desde el historial
de revisión de B, que ya contiene 37e26e3 y las correcciones de SQLite v3 y lector.
No se hizo merge a main ni se perdió la rama codex/verificacion-rol-b.

Especificación previa 6bc0190: seis actividades nuevas con un perfil común de
inicio editable ya existente en caminar. No se inventaron recomendaciones
meteorológicas para cada deporte. Se conservaron los nombres persistidos de
las tres actividades anteriores y las reglas. No se añadieron dependencias.

Se implementaron tema, inicio adaptable con paisaje vectorial propio, selector
de nueve actividades, campos en columnas y presentación de planes. Se conservaron
unidades, cobertura y acciones de guardado. Pruebas sobre archivo SQLite real
comprueban las nueve identidades después de reabrir.

Errores reales: el primer borrador del test usó summarize en vez del contrato
summarizeMonths; se corrigió antes de registrar el rojo de catálogo (3 frente a
9). El hero fusionó la etiqueta de encabezado con otros textos: la prueba de
Semantics lo detectó y se aisló el encabezado. Al crecer la pantalla, las pruebas
intentaban pulsar controles fuera de vista; ahora se desplazan a elementos
hitTestable, conservando las comprobaciones. Primera captura usaba la fuente
de pruebas Ahem; se cargaron las fuentes reales para revisar el diseño.

Suite de cambios: 15 casos aprobados, proceso 0, con persistencia, flujo CRUD,
errores, semántica y 320 px/200 %. El gate completo siguió bloqueado por la salida
anómala -1073741816 del proceso Dart. No se declara CI o suite completa final verde.
Renders inspeccionados son de widgets Flutter, no de Chrome. Hallazgo humano
de Narrador sigue abierto. Registro y límites: evidencias/interfaz_20261207.md.
# Comprobación completa y empaquetado posteriores (07/12/2026)

Solicitud: ejecutar lo pendiente conforme a la guía, sin añadir funciones.
Se repitió scripts/check.ps1 -Build sobre 64cb2ca: SDK, datos NASA, lockfile,
formato, análisis, 51 pruebas, worker/hash y build web superados, salida 0.
Esta ejecución sustituye el bloqueo técnico como estado vigente de ese gate;
los fallos anteriores permanecen históricos. No hubo cambios de código posteriores.

La sonda SQLite volvió a compilar, pero Chrome salió -2147483645 antes de completar
la prueba. El push normal con Git del runtime y hook configurado falló al acceder
a git credential-manager (sh.exe/NtCreateDirectoryObject). No se omitió el hook,
no se usaron credenciales alternativas ni se atribuyó publicación exitosa.
GitHub confirmó PR #4 en 37e26e3, PR #5 en 66873b8; release list vacío.
Lectura de protección de main: 403, no se infiere protección ausente ni presente.

Artifact Session no respondió después de reconectar y repetir, por lo que se usó
el flujo local de la habilidad Presentations. Se generó PPTX de 11 diapositivas
con nueve actividades, resultados actuales y pendientes explícitos. Se revisaron
los renders y las notas del paquete. Los validadores y la importación superaron
sus comprobaciones; fs.link del paso final dio EPERM. Se copió el candidato
validado sin modificarlo y se verificó SHA-256. Registro de ese límite conservado.
Se corrigió una línea que tocaba la segunda columna; no se afirma uso de PowerPoint.

ZIP del build comprobado: 50 entradas, 15 MB aproximados, manifiesto/hash y SHA
de origen en evidencias/cierre_20261207/. Es un artefacto local para revisión,
sin tag ni release publicados. La presentación queda dentro del repositorio.
Narrador, revisión humana de datos/PR, permisos efectivos, ensayo y video final
siguen pendientes; integración/release se mantienen aplazados por el usuario.
# Corrección del lanzador CMD tras ejecución del usuario (07/12/2026)

El archivo verificar-y-subir-interfaz.cmd se detenía antes de las pruebas con
un aviso genérico. Se reprodujo: git branch --show-current mostraba la rama
correcta, pero la tubería a findstr /x devolvía 1 en CMD. Se sustituyó ese filtro
por lectura con for /f y comparación literal de la variable. También se añadió
el nombre del paso que falla y la carpeta/rama observadas para diagnosticarlo.
La lectura con for /f se comprobó en CMD: codex/completar-planificador. No se
ejecutó una nueva subida ni se atribuye éxito del gate por arreglar el lanzador.
# Corrección del foco de las tarjetas para el lector (07/12/2026)

El usuario aclaró que Tab llega al documento y Narrador anuncia solo AireLibre
Ecuador. Se inspeccionó la app servida en Chrome mediante UIA: los nombres y
roles estaban presentes. Al enfocar la página y pulsar Tab, Comparar meses sí
se resaltaba visualmente. Ninguna de esas observaciones acredita audio correcto.

Se registró el contrato en 07860b8 y se añadió una prueba que falló: el nodo de
Comparar meses tenía isFocused=Tristate.none, sin capacidad de foco accesible.
La exclusión semántica exterior ocultaba el Focus interno de InkWell. La etiqueta
y exclusión se movieron al contenido del control para conservar su foco y acción.

Un primer ajuste produjo un nodo interior sin etiqueta: se corrigió sin quitar
la aserción. El test también necesitó liberar el SemanticsHandle en finally,
antes de la verificación final del framework. La suite de accesibilidad pasó
los cuatro casos con salida 0: nombre/rol/acción/foco, Tab, Mayús+Tab, Enter y
las regresiones anteriores. Rojo y verde en evidencias/foco_20261207/.

El gate completo se ejecutó: formato limpio y análisis sin incidencias impresas,
pero Dart terminó con -1073741816. Una suite completa separada quedó sin avanzar
al cargar climate_repository_test.dart tras 14 casos y se canceló; no se declara
éxito de esa suite ni se atribuye una causa no comprobada. Se intenta el build
por separado para repetir en Chrome. Narrador debe volver a escucharse con el
usuario; los tests no sustituyen esa validación humana.
El build separado terminó correctamente con salida 0 antes de que se atendiera
la petición de detener la espera. Se conserva ese resultado real, no se anota
como cancelado. La app servida puede cargar el arreglo después de recargar,
pero aún faltan el gate completo, publicación y escucha humana de este cambio.
No se reutiliza la CI verde anterior como evidencia del arreglo.
Se recargó el Chrome del usuario en http://127.0.0.1:8767 con Ctrl+Mayús+R.
La interfaz volvió a mostrar las tarjetas; Tab resaltó Comparar meses, el
siguiente Tab resaltó Consultar históricos y Mayús+Tab volvió al primero.
No se recibió ni se grabó audio de Narrador: su anuncio sigue por confirmar.
# Ajustes visuales solicitados por César (07/12/2026)

Codex aplica cinco observaciones de capturas aportadas por César: retirada del
bloque técnico de resultados, separación de título del plan, formato numérico
de máximo dos decimales, nuevo eslogan y catálogos de ciudades/actividades desde
portada sin indicador de calendario. La especificación registra el cambio antes
de implementarlo. El redondeo afecta al texto; puntuaciones y evidencia guardada
mantienen sus valores originales. Se conserva una aclaración en límites cuyo
resultado no se puede distinguir con dos decimales. Validación: scripts/check.ps1
-Build terminó con salida 0: integridad NASA, formato, análisis, 59 pruebas,
worker SQLite y compilación web. Los catálogos se verificaron a 320 px y texto
200 %. Dos pruebas fallaron inicialmente por posiciones de pantalla; se corrigió
el desplazamiento y se esperó el nuevo frame de la lista antes de buscar meses.
El navegador cargó el nuevo texto y los botones en su árbol accesible, pero
fallaron las capturas y el clic automatizado no permitió verificar los diálogos
en vivo. No se acredita escucha humana de Narrador ni publicación en GitHub.

## Publicación desde VS Code y PowerShell portable · 08/12/2026

El push desde la shell del agente falló en Git Credential Manager por el acceso
al espacio de nombres de MSYS. Desde la interfaz Git de VS Code llegó al hook,
pero este bloqueó el envío porque no encontraba pwsh en PATH. No se desactiva
el hook ni se cambia la autenticación. Se añade resolución de PowerShell 7 por
la opción local airelibre.pwsh, con fallo cerrado si la ruta no es ejecutable.
El contrato se escribió antes del cambio. No se guardan rutas personales en Git.

Se añade scripts/test_pre_push.py a CI: ejercita el hook real, bloqueo de main,
ejecutable configurado con espacios, propagación de éxito/fallo y ruta inválida.
Requiere shell POSIX; en Windows se omite explícitamente y debe pasar en Linux.
La sintaxis Python se revisó localmente. La comprobación de publicación y la CI
del nuevo SHA siguen por observar; no se atribuyen como realizadas de antemano.
