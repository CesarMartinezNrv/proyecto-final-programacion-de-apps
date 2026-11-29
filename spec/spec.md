# Especificación inicial

La especificación inicial precede a las funciones de negocio. La rama incluye
consulta histórica y adaptador SQLite T09a; afinidad, comparación y planes
siguen pendientes. Los criterios y la evidencia distinguen implementación de
verificación humana e integración.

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

## T09a: criterios previos al adaptador SQLite (rol B, 29/11/2026)

El usuario eligió web en navegador como plataforma de entrega. El adaptador
implementará `ClimateDatasetStore.read/replace` sin cambiar el contrato de A.
Estos criterios se definieron antes de implementar. Su verificación y límites
están registrados en evidencias/t09a_sqlite.md. El estudiante ejecutó la prueba
específica de navegador: las dos fases de escritura/lectura pasaron con 864
observaciones después de cerrar y reabrir Chrome. Revisión e integración siguen
pendientes; este resultado no equivale a proyecto completo.

- Migración inicial versionada. Un conjunto por ciudad/período y observaciones
  únicas por ciudad/período/año/mes, con claves foráneas y SQL parametrizado.
- Validar el conjunto completo antes de escribir. Conservar ID, período,
  ciudad, fuente, fecha UTC, versión API, coordenadas y valores nulos.
- Reemplazar metadatos y observaciones en una sola transacción. Un fallo
  dentro de esa transacción conserva íntegra la versión anterior.
- `read` devuelve null si no existe conjunto; tras cerrar/reabrir reconstruye
  el conjunto guardado. Ciudades distintas no se sobrescriben.
- La prueba de persistencia web debe usar SQLite real y el almacenamiento
  del navegador. Un mock en memoria o un build correcto no bastan.

### Escenarios de aceptación T09a

1. Dada una base nueva, al abrirla se aplica la migración inicial una sola vez.
2. Dado Quito importado dos veces, al leer y contar quedan 288 observaciones;
   con las tres ciudades hay 864 y no hay claves duplicadas.
3. Dado un conjunto con valores nulos, al guardar y reabrir conserva los nulos,
   los valores y todos los metadatos de procedencia.
4. Dada una copia válida anterior, al fallar una escritura después de comenzar
   el reemplazo, la transacción revierte y la copia anterior queda intacta.
5. Dado un conjunto inválido o con claves duplicadas, replace lo rechaza sin
   modificar la base. El error permite reintentar sin una importación parcial.
6. Dada una actualización guardada, al recargar la página y cerrar/reabrir el
   navegador en el mismo origen y perfil, la copia sigue disponible sin red.

Antes de elegir la dependencia se comprobarán soporte web, licencia,
mantenimiento y avisos de seguridad. T07 requiere todavía documentar los
umbrales y reglas de afinidad; no se fijan en este cambio de preparación.
