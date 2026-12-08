# Especificación inicial

## Precisión de las pruebas de persistencia (08/12/2026, antes del ajuste)

La revisión de César en el PR #5 detectó que el caso de edición interrumpida
acepta cualquier excepción. Debe exigir `DatabaseException` para acreditar
que alcanzó el fallo forzado de SQLite, conservando las aserciones del plan
intacto y del reintento. La importación de procedencia inválida debe exigir
`FormatException`: una avería de la base no demuestra validación de entrada.
Se mantienen contratos, datos, reglas y comportamiento de la aplicación.

Durante la publicación desde VS Code se observa que `pwsh` no está en PATH.
El hook podrá recibir la ruta del ejecutable PowerShell 7 mediante la
configuración local `airelibre.pwsh`, sin rutas personales en Git. Si no hay
configuración usará PATH; si la ruta configurada es inválida bloqueará la
subida. Debe seguir bloqueando main antes de invocar herramientas y propagar
el código de salida de scripts/check.ps1, sin omitir comprobaciones.

## Ajustes de interfaz solicitados por César (07/12/2026)

- Quitar el bloque de procedencia, URL y explicación general bajo Resultados;
  conservar avisos de error/sin datos, razones por mes y procedencia en históricos.
- Separar ciudad/actividad del campo Título del plan con 24 px de espacio.
- Mostrar mediciones y preferencias con máximo dos decimales, sin ceros finales.
  La puntuación y la copia guardada conservan precisión original. Si el redondeo
  oculta un incumplimiento, explicar que se compara antes de redondear.
  Este criterio sustituye la presentación de precisión completa del rol B.
- Eslogan: «Tu próxima salida, con menos imprevistos. Descubre cuándo disfrutar
  de tus actividades favoritas y prepara tu próxima aventura al aire libre.»
- Convertir los indicadores de ciudades y actividades en botones que abren
  diálogos con sus catálogos completos, desplazables y accesibles por teclado.
  Quitar el indicador de calendario de la portada.

Aceptación: abrir/cerrar ambos catálogos, recorrerlos a 320 px y texto 200 %,
comparar sin el bloque retirado y guardar con campos separados. El redondeo
no altera puntuaciones, persistencia ni unidades.

## Lectura de párrafos con Narrador (07/12/2026, antes del código)

El usuario confirma que el texto de la portada sigue sin leerse; el arreglo de
foco solo resolvió controles. Chrome/UIA muestra la explicación como etiqueta
de un grupo con un encabezado hijo; el texto del documento omite esa explicación.
PageIntro presenta el mismo patrón en comparación. No se acredita corrección
auditiva por la presencia de nombres en el árbol de accesibilidad.

Los títulos y párrafos de portada y encabezados compartidos deben conservar
nodos separados, completos y en orden visual. Una descripción no se fusiona
con un título ni queda como etiqueta de un contenedor con otros hijos. Los
datos decorativos de la portada también deben tener texto accesible separado.
El mismo criterio se aplica a procedencia/mediciones de históricos, razones de
comparación y datos/notas de planes que comparten contenedores con controles.
No se inventan roles de botón ni se añade Tab a cada párrafo. Se conservan
acciones y foco de los botones, diseño y reglas. Prueba de regresión primero,
verificación del texto real de Chrome después del build y escucha humana final.

## Segundo diseño elegido por el usuario (07/12/2026, previo al código)

El usuario confirma que Tab ya anuncia los tres botones y el título. La lectura
continua de la portada sigue por comprobar; Tab no acredita lectura de texto.
Solicita un diseño menos simple y elige naturaleza/aventura, paisaje, verde
oscuro, crema y acentos cálidos. Se conserva la corrección de foco de InkWell.

Cambios visuales: portada con ilustración paisajística decorativa local,
jerarquía tipográfica mayor, acciones de navegación con tratamiento diferenciado,
encabezados coherentes en comparación/históricos/planes y formularios agrupados.
La imagen se identifica como ilustración, sin representar datos NASA ni una
fotografía documentada. No añade dependencias ni peticiones externas al usarla.
No se añaden funciones, actividades, reglas ni umbrales.

Aceptación: mismos nombres y orden de controles; Tab/Mayús+Tab/Enter conservan
foco semántico; el título de portada sigue siendo encabezado. A 320 px/200 %
todo se puede recorrer sin desbordamiento. Comparar, guardar y gestionar planes
conserva datos, cobertura, unidades y tratamiento de errores. Capturas verificadas
de escritorio y móvil antes de entregar, junto con check.ps1 -Build.

## Corrección de foco accesible comunicada por el usuario (07/12/2026)

En Chrome, Tab llega al documento y Narrador anuncia AireLibre Ecuador, pero no
anuncia las tarjetas de inicio. La inspección UIA muestra sus nombres y roles;
una comprobación visual con Tab resalta Comparar meses. No se acredita lectura
humana correcta por esos dos resultados. Se comprobará que el nodo semántico
del botón conserva también la capacidad de foco y su estado al navegar.

BDD: con la app y Semantics activos, Comparar meses, Consultar históricos y
Mis planes exponen nombre, rol, acción y capacidad de foco. Tab y Mayús+Tab
actualizan ese foco semántico en el mismo orden visual; Enter abre la pantalla
del control enfocado. Los textos e iconos decorativos no duplican el nombre ni
ocultan la semántica de Focus de InkWell. La escucha real de Narrador se repite
después del build y continúa pendiente hasta que el usuario confirme el resultado.

## Ampliación solicitada: actividades e interfaz (07/12/2026, antes del código)

El usuario solicita mejorar colores, distribución y textos, y ampliar los deportes
en codex/completar-planificador. Se conserva la versión completa de César junto
con las correcciones posteriores de B de SQLite v3 y accesibilidad. No se integra
main ni se modifica el contrato climático.
RF01 conserva las tres ciudades y amplía la selección de tres a nueve actividades.

- Añadir correr, senderismo, fútbol, baloncesto, tenis y voleibol a las tres
  actividades existentes. Conservar los identificadores walking/cycling/picnic
  de los planes guardados. Las nuevas usan inicialmente el perfil editable
  común 15–26 °C, lluvia ≤3 mm/día, viento ≤5 m/s, ya existente en caminar.
  Este perfil sirve para empezar a editar, sin recomendaciones deportivas o NASA.
- La actividad elegida se conserva al comparar y guardar/reabrir un plan. Cambiar
  actividad invalida la comparación anterior y conserva borradores por actividad.
- Mantener la regla affinity-v1, unidades, cobertura y exclusión de faltantes.
- Renovar inicio, tema y presentación de comparación/planes con colores de bosque,
  superficies claras y jerarquía de títulos. Iconos acompañan siempre al texto.
  Controles con etiquetas y objetivos táctiles adecuados, sin depender del color.
- En escritorio agrupar campos por columnas; en móvil apilarlos. Con ancho 320 px
  y texto al 200 % se debe poder desplazar, elegir actividad, editar y comparar
  sin desbordamientos. Mantener Semantics inicial y controles en español.

BDD: seleccionar Fútbol, ajustar preferencias, comparar con copia NASA y guardar
conserva activity=football y sus preferencias tras reabrir SQLite. Un plan walking
anterior continúa legible. Los nueve perfiles producen resultados deterministas;
un dato faltante permanece sin puntuación. Un cambio de actividad oculta resultados
anteriores. La pantalla compacta con texto grande conserva todos los controles.

La especificación inicial se conserva con sus contratos y decisiones históricas.
El cierre de implementación del 06/12/2026 añade RF03–RF05 sin ampliar RF01–RF06.

## Requisitos propuestos

- RF01: elegir una de tres ciudades y una de tres actividades.
- RF02: mostrar históricos mensuales con unidades, período, fuente y cobertura.
- RF03: comparar meses con preferencias editables de temperatura, lluvia y viento.
- RF04: explicar cada resultado con valores y reglas; no presentar probabilidades inventadas.
- RF05: crear, leer, actualizar y eliminar planes persistentes.
- RF06: completar la demo con datos reales precargados cuando no haya red.

## Aceptación

- -999 y valores no finitos se tratan como faltantes.
- Importar el mismo conjunto dos veces no duplica observaciones.
- Si falta una variable requerida, indicar datos insuficientes y no clasificar.
- Mismos datos y preferencias producen el mismo orden; empate por mes.
- Guardar y reiniciar conserva el plan; cancelar eliminación no lo modifica.
- Validar entradas y mostrar estados cargando, error recuperable, vacío y sin datos.
- Los gráficos tendrán alternativa textual.

## BDD

Dado un conjunto NASA validado, cuando elijo ciudad y actividad, entonces consulto meses y razones con su período y unidades.

Dado un -999, cuando comparo, entonces no lo uso como medición.

Dado un plan guardado, cuando reinicio, entonces puedo abrirlo y editarlo.

Dada una descarga fallida, cuando uso la copia local, entonces el flujo funciona indicando procedencia y fecha.

## Contrato de la primera implementación (28/11/2026, rol A de César)

Se conserva el alcance de RF01–RF06. A implementa T03/T04/T05/T06; B mantiene
preferencias, afinidad, comparación y SQLite/planes. No se simula autoría de B.

- Tres puntos representativos de ciudad: Quito (-0.1807, -78.4678), Guayaquil
  (-2.1894, -79.8891), Cuenca (-2.9006, -79.0045). Son puntos de consulta,
  no mediciones de estación ni rutas; la rejilla NASA puede diferir del punto.
- NASA POWER mensual, comunidad AG, 2001–2024: T2M en C, PRECTOTCORR en
  mm/day, WS2M en m/s. Se muestran medias de los valores mensuales de cada
  enero, febrero, etc. Cada año válido pesa igual. No se calcula total de lluvia
  ni promedio diario ponderado por días. Se excluye el agregado anual YYYY13.
- Cada resumen expone media nullable y conteo válido por variable / 24 años.
  Un faltante no se convierte en cero. Cualquier mes sin las tres medias tiene
  datos insuficientes para la futura clasificación de B.
- Las respuestas originales, URL, fecha UTC, versión, coordenadas y SHA-256
  se conservan en assets/nasa. Carga inicial local; actualizar solicita NASA.
  Un fallo de actualización conserva la copia con aviso y fecha, sin anunciar
  que se actualizó. Sin red y sin copia se muestra error y reintento.
- Reimportar reemplaza atómicamente un conjunto por ciudad/período, nunca
  añade filas duplicadas. ClimateDatasetStore define read/replace; se entrega
  implementación de sesión y copia distribuida. El adaptador SQLite de B se
  conecta al contrato sin modificar las vistas ni el parser.
- La consulta no incluye todavía actividades ni planes (T07–T09 de B).

### BDD verificable de A

1. Dadas 24 observaciones de enero con temperaturas 10 y 20 y 22 faltantes,
   al consultar enero la media es 15 C y la cobertura 2/24, nunca 1.25 C.
2. Dadas tasas 2 y 4 mm/day, al consultar su resumen veo 3 mm/día;
   no se rotula 3 mm/mes ni se suman como 6 mm de lluvia total.
3. Dado un -999, null, texto o número no finito, al importar queda faltante.
   Unidades distintas de las acordadas rechazan el conjunto completo.
4. Dado YYYY13, al importar no genera un mes 13. Hay 288 registros por ciudad.
5. Dado el mismo conjunto dos veces, al importar hay un conjunto y 288 claves
   únicas; una respuesta inválida no reemplaza la copia anterior.
6. Dada una copia real local, al iniciar sin red veo los 12 meses, período,
   fuente, unidades y fecha. Al fallar actualización sigo viendo esa copia y aviso.
7. Dadas consultas simultáneas de Quito y Cuenca, si Quito termina después,
   la pantalla permanece en Cuenca. Al cerrar la pantalla no se notifica al widget.
8. Dado texto al 200% y ancho de 320 px, puedo recorrer la consulta sin
   desbordamientos. Cada barra tiene etiqueta y valor textual; las diferencias
   no dependen únicamente del color. Se prueban etiquetas, contraste y objetivos.

Pendientes humanos: revisión de propuesta/contrato por B; aprobación de PR #1;
validación con lector de pantalla y confirmación de que investigación es nueva
para el curso. Ninguna prueba automatizada acredita estas revisiones.

## Cierre funcional solicitado por César (06/12/2026)

Registro de la implementación original del PR #4. Las decisiones de edición,
redondeo y almacenamiento quedan sustituidas por la verificación de B al final.

El usuario solicita completar toda la parte faltante. Se implementan T07–T09
con ayuda de Codex, sin atribuir estas modificaciones al compañero.

- Plataforma de entrega comprobada: web. SQLite mediante sqflite_common_ffi_web,
  worker y WASM incluidos en web/. Persistencia del navegador por origen (URL y
  puerto); no garantiza conservar información si se borran datos del sitio,
  se usa modo privado o el navegador deniega/expulsa almacenamiento.
- Android conserva adaptador sqflite nativo; no se afirma validación APK.
- Actividades: caminar, ciclismo recreativo, picnic. Valores iniciales editables:
  caminar 15–26 °C, 3 mm/día, 5 m/s; ciclismo 16–28 °C, 2 mm/día, 4 m/s;
  picnic 18–28 °C, 1 mm/día, 3 m/s. Son ejemplos del producto, no NASA.
- Reglas affinity-v1: un punto por temperatura dentro del rango inclusivo,
  lluvia ≤ máximo y viento ≤ máximo. Resultado entero 0–3; no es porcentaje,
  probabilidad ni recomendación de seguridad. Empates por mes ascendente.
  Un faltante, -999 o no finito impide clasificar. Las razones muestran valores
  redondeados a dos decimales; la comparación utiliza la precisión original.
- Validación: temperaturas finitas entre −60 y 60 y mínimo ≤ máximo; lluvia
  0–1000 mm/día; viento 0–150 m/s. Son límites de entrada, no umbrales de seguridad.
- Plan: ID, título 1–100 caracteres, ciudad, actividad, mes 1–12, preferencias,
  conjunto/período, fecha de descarga, versión de reglas y notas hasta 2000.
  Se editan título, mes y notas. Para cambiar ciudad/actividad/preferencias se
  crea otro plan desde comparación; editar un mes no afirma recalcular afinidad.
- SQLite v2: conserva climate_datasets y climate_observations del adaptador de
  josef3883 (rama codex/t09-base-datos, 68eaeac5). Migración 1→2 añade
  plans con ID autoincremental y columnas de preferencias/procedencia.
  Reemplazo climático transaccional y consultas de planes parametrizadas.
  Los planes conservan procedencia y preferencias, no una copia de mediciones.
  Una nueva importación puede reemplazar datos de esa ciudad.

### BDD de cierre

1. Dada temperatura 20, lluvia 2 y viento 4 y preferencias 20–20, 2, 4,
   comparar devuelve 3/3; viento 4.01 devuelve 2/3 y explica el incumplimiento.
2. Dados dos meses con igual puntaje, el de menor número aparece primero;
   meses sin todas las variables aparecen al final sin puntaje.
3. Dado un plan guardado, cerrar/reabrir SQLite conserva ID y valores.
   Editar ese ID no modifica otro registro; borrar elimina solo el elegido.
4. Dado un diálogo de eliminación, Cancelar conserva el registro sin escribir.
5. Dada entrada SQL en notas, se almacena como texto y no se ejecuta.
6. Dado un conjunto importado dos veces, persiste una sola fila de ciudad
   con 288 observaciones; un fallo de validación/transacción conserva el anterior.
7. Dada la copia NASA incluida sin red, comparar → guardar → consultar →
   editar → cancelar eliminación → eliminar completa el flujo del producto.

## Verificación del rol B sobre PR #4 (06/12/2026, previa a correcciones)

Se conserva el cierre de César y su autoría. Esta rama de verificación parte
de 37e26e3, sin merge a main y sin sustituir la rama local T07 de josef3883.
Se corrigen diferencias con la guía, sin incorporar funciones nuevas al MVP.

- El plan debe conservar una copia de las medias usadas, sus conteos/cobertura,
  puntuación, período, URL, versión API y coordenadas, además de las preferencias,
  ID/fecha del conjunto y versión de reglas ya guardados. Actualizar NASA no
  modifica la explicación del plan. No se recalcula automáticamente.
- SQLite v3 añade una columna nullable evidence_json a plans. Una migración
  v2→v3 conserva todas las filas; los planes antiguos sin copia se identifican
  como tales y no se rellenan con mediciones actuales. También se prueba v1→v3.
- Crear un plan exige evidencia completa. Editar título y notas mantiene su
  ID y contexto original. Para otro mes/ciudad/actividad/preferencias se crea un
  plan desde la comparación correspondiente, evitando asociar valores a otro mes.
- El detalle de un plan muestra la copia guardada, unidades y cobertura, fecha,
  período y reglas. Un plan antiguo informa que no conserva las mediciones.
- Cambiar ciudad/actividad/textos invalida resultados anteriores. Una entrada
  inválida conserva lo escrito y las últimas preferencias válidas; no habilita
  guardar resultados de una selección anterior. Una respuesta obsoleta se descarta.
- Las razones muestran la precisión usada al comparar: un valor 4.0001 no se
  explica como 4.00 cuando el máximo es 4. Se excluyen tasas y vientos negativos.
- Errores de lectura/escritura se muestran y permiten reintentar. Fallar al
  guardar conserva el formulario y quita el estado Guardando; cancelar borrado
  no escribe y un doble clic no duplica la operación.

### Escenarios adicionales

1. Guardar desde datos reales, reemplazar el conjunto climático y reabrir la
   base conserva mediciones y explicación del plan original.
2. Migrar una base v2 con planes sin copia conserva ID, título y notas e indica
   evidencia ausente; guardar uno nuevo conserva su copia al reabrir.
3. Una escritura interrumpida o un ID desaparecido muestra error recuperable
   sin perder título/notas; cancelar eliminación produce cero llamadas de borrado.
4. Editar cualquier preferencia oculta los resultados anteriores; después de
   validar y comparar otra vez, mes, ciudad, preferencias y copia coinciden.
5. Comparaciones simultáneas y cierre durante carga no emiten resultados antiguos.

## Seguimiento del PR #5 y accesibilidad web (06/12/2026, antes del código)

El usuario confirmó que usó Narrador con Chrome, sin recordar el texto omitido.
Se conserva el hallazgo abierto. La documentación oficial y el SDK 3.47.1
confirman que ensureSemantics está disponible: se activará al montar la raíz
web, también mientras abre SQLite, manteniendo el handle durante su vida y
liberándolo al desmontarla. No se exigirá descubrir el botón invisible del motor.
No se usarán APIs nuevas de Flutter 3.50 ni se cambiará el SDK.

El idioma de la interfaz y de sus controles Material debe ser español, incluido
el botón de volver, selección y diálogos. Se incorpora flutter_localizations
del mismo SDK; se revisa intl resuelto por ese SDK antes de añadirlo al lock.
Se marcan como encabezados el título de inicio y los resultados de comparación.
No se impone un orden artificial a tarjetas que ya están en una columna; el
orden real con Narrador se vuelve a escuchar antes de declararlo corregido.

Escenarios previos:
1. Abrir el build web expone botones y encabezados al árbol accesible sin pulsar
   Enable accessibility; la espera de apertura SQLite también tiene etiqueta.
2. Entrar a una pantalla secundaria anuncia Volver/Atrás en español; regresar
   funciona sin cambiar datos ni preferencias. Se prueba la localización real.
3. El handle propio se libera al desmontar y no cierra el de otro cliente.
4. El flujo web automatizado inicia sin activar manualmente accesibilidad y
   comprueba comparar, crear, detalle archivado, recargar, editar y borrar.
5. La guía de repetición humana indica Chrome/Narrador, versión, recorrido y
   resultado; un check automático no se presenta como una lectura humana.

La ejecución Windows del usuario ya superó la sonda SQLite v3 en 66873b8;
se versiona su JSON sin volver a atribuir el fallo anterior del entorno como
resultado vigente. Se actualizan entrega y API con el almacenamiento real.
