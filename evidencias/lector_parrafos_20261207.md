# Lectura de párrafos con Narrador · 07/12/2026

Confirmación posterior al arreglo 5f9103e: el usuario respondió «ok ahora si lee»
al repetir la lectura de portada en Chrome. Se acredita esa confirmación de
portada; no una escucha completa de históricos, comparación o gestión de planes.

Versión publicada donde se comunica el fallo: 21d79c1. El usuario confirma que
solo oye los botones y el título. Se conserva como hallazgo abierto; no se
atribuye al usuario una prueba satisfactoria de lectura continua.

## Antes del cambio

Chrome 158.0.8127.108, http://127.0.0.1:8767/. La inspección UIA muestra un grupo
con la explicación como nombre y el título como hijo. Su texto de documento
incluye el título y los controles, pero omite la explicación y las cifras de
portada. En comparación, PLANIFICA A TU RITMO y su explicación también están
fusionadas como nombre de grupo con un encabezado hijo.

Las dos primeras regresiones fallaron porque el texto devuelto para la frase
NATURALEZA A TU RITMO incluía otros cinco textos y porque la introducción de
comparación fusionaba dos frases. Dos regresiones adicionales detectaron el
mismo patrón en procedencia y datos de planes. Logs rojo-portada.txt y
rojo-datos.txt en el directorio homónimo; ambos procesos finalizaron con
-1073741816 después de imprimir las aserciones fallidas.

## Cambio y comprobación

Contrato previo c4004ac y ampliación 0ad9e17. ReadingText conserva un nodo hoja
por párrafo. Los encabezados conservan su propio nodo. Aplicado a portada,
PageIntro, SectionHeading, InfoNote, procedencia, mediciones, razones y datos
de planes/detalle/editor. No cambia valores, unidades, reglas, SQLite o diseño.
Los controles conservan sus etiquetas, acciones y foco semántico.

Suite de accesibilidad: ocho casos, salida 0. Cuatro casos nuevos comprueban
texto completo en nodos independientes sin hijos; conserva las cuatro
regresiones de activación semántica y navegación. Log verde.txt.
Suite completa con cobertura y concurrencia 1: 56 casos, salida 0; log
pruebas-completas.txt. El gate completo pasó dependencias, formato y análisis,
pero quedó sin avanzar tras 52 casos durante varios minutos y se detuvo.
Se conserva como gate-interrumpido.txt; no se acredita como gate aprobado.
Worker SQLite y build web compilados por separado con salida 0. Logs worker.txt
y build.txt. La suite completa, formato/análisis y compilación están comprobados
por componentes; check.ps1 -Build de una sola ejecución sigue sin acreditarse.

Se recargó Chrome con Ctrl+Mayús+R sobre el mismo origen y se inspeccionaron
portada y comparación: la explicación, cifras, crédito y descripción de sección
aparecen como nodos text (texto), separados de text (título). La introducción
de comparación también expone la explicación como text (texto). Se volvió a
la portada para la prueba humana. Extracto en despues-uia.txt. En esta inspección,
Document text de la herramienta devolvió la barra de direcciones enfocada; no
se usa ese campo como prueba de extracción completa ni se acredita audio.

## Límites

La escucha de portada fue confirmada por el usuario; el resto del recorrido
continúa pendiente. Que el texto
aparezca en UIA o en el documento no acredita que se haya escuchado bien. No se
realiza merge, aprobación humana ni publicación del arreglo como parte de esta
comprobación. La CI verde de 21d79c1 corresponde al código anterior al arreglo.
