# Repetición de Chrome con Narrador

Confirmación humana posterior al arreglo 5f9103e, 07/12/2026: después de
recargar Chrome y solicitar lectura de la portada, el usuario responde
«ok ahora si lee». Se registra lectura de portada confirmada por el usuario;
no se extiende esa confirmación a históricos, comparación, errores ni planes.
Ese recorrido y texto al 200 % siguen pendientes de escucha humana.

Seguimiento previo del 07/12: el usuario confirma que en 21d79c1 todavía solo
se leen botones y título. Se detectó una diferencia concreta entre el árbol UIA
y su texto de documento: la explicación de portada era etiqueta de un grupo con
un encabezado hijo y no aparecía como texto del documento. El mismo patrón
afectaba introducciones y tarjetas con controles. Se separaron títulos y párrafos
como nodos hoja, sin convertirlos en botones ni añadirlos al recorrido de Tab.
Ocho pruebas específicas pasan; registro en evidencias/lector_parrafos_20261207.md.
En ese momento la nueva escucha humana seguía pendiente; la confirmación
posterior de portada está registrada al inicio de este documento.

Estado parcial: portada confirmada; resto del recorrido pendiente. El usuario reportó
lectura desordenada y texto omitido en Chrome; no recuerda el texto exacto.
Las nuevas pruebas automáticas no se anotan como validación humana.

Resultado parcial comunicado por el usuario el 07/12, antes del segundo diseño:
con la corrección de foco, Tab sí lee los tres botones y el título. No leyó el
texto de la portada al usar Tab. Se registra como comprobación de controles,
sin atribuir una lectura continua satisfactoria del contenido. Siguen pendientes
la navegación por encabezados/texto y el resto del recorrido del documento.

Seguimiento 07/12: el usuario concreta que Tab alterna entre el navegador y un
recuadro grande del documento que anuncia AireLibre Ecuador. UIA expone los
nombres de las tarjetas, y una prueba visual de Tab las resalta. Un test nuevo
detectó que su semántica carecía de foco: el ExcludeSemantics exterior ocultaba
el Focus interno de InkWell. Se desplaza la etiqueta/exclusión al contenido,
conservando la semántica de foco y acción del control. Se prueban capacidad de
foco, Tab, Mayús+Tab y Enter. Es una corrección de código comprobable; falta
escuchar su resultado real con Narrador. El build terminó con salida 0 y se
recargó Chrome en el mismo origen; se observó el avance visual de foco entre
las dos primeras tarjetas y el retorno con Mayús+Tab, sin acreditar audio.

## Preparar

Usar la nueva versión, con el árbol accesible activado por la app y controles
Material en español. Mantener la ventana del servidor abierta y abrir su URL
en Chrome. No abrir index.html directamente. Registrar commit, URL/puerto,
Windows y versión de Chrome (menú ⋮ → Ayuda → Información de Google Chrome).

Para encender y apagar Narrador, usar Ctrl + Windows + Enter si el atajo está
habilitado. Para recorrer controles, Tab y Mayús+Tab; para activarlos, Enter
o Espacio según el control. Para lectura continua o navegación por encabezados,
usar los comandos habituales del lector; Tab por sí solo recorre controles,
no todo el texto. [Comandos oficiales](https://support.microsoft.com/en-us/accessibility/windows/narrator/appendix-b-narrator-keyboard-commands-and-touch-gestures).

## Recorrido y resultado esperado

1. Inicio: leer título, explicación de históricos y límite de pronóstico. El
   encabezado y los cuatro botones deben estar disponibles sin descubrir un
   botón Enable accessibility. Recorrerlos en su orden visual.
2. Consultar históricos: escuchar Ciudad, Actualizar, variable, procedencia,
   período y unidades. En Enero, escuchar temperatura, lluvia y viento con su
   cobertura. Desplazarse hasta Diciembre y repetir. El dibujo no debe duplicar
   la lectura de esos valores; no se exige interpretar colores.
3. Cambiar ciudad y variable. Comprobar que el anuncio corresponde a la selección.
   Repetir con texto de Chrome al 200 % y sin perder controles por desbordamiento.
4. Volver con Atrás. Comparar meses: elegir actividad, editar preferencias,
   introducir un rango invertido y escuchar el error. El texto escrito debe
   conservarse y los resultados anteriores desaparecer. Corregir y comparar.
5. Abrir un mes: escuchar puntaje 0–3, razones, unidades y cobertura; diferenciar
   Cumple y No cumple. No presentar la afinidad como probabilidad.
6. Guardar un plan llamado Prueba de lector, sin información personal. Ir a Mis
   planes → Ver detalle; escuchar copia de valores, período, fuente y reglas.
   Editar título/notas, recargar y comprobar que se conserva.
7. Eliminar ese plan de prueba: primero Cancelar y comprobar que sigue; después
   confirmar. Comprobar que se anuncia el estado vacío si no había otros planes.

Si algo falla, anotar pantalla, último control usado, frase exacta esperada y
frase oída, si el contenido estaba visible y si se había desplazado. No marcar
todo como correcto por haber escuchado únicamente los botones.

## Registro para completar después de ejecutar

- Persona/fecha: pendiente.
- Commit y URL: pendiente.
- Windows, Chrome y lector/versiones: pendiente.
- Inicio, controles y encabezados: pendiente.
- Enero/Diciembre, unidades/cobertura: pendiente.
- Errores, comparación, detalle y CRUD: pendiente.
- Texto al 200 %: pendiente.
- Problemas reproducidos y corrección verificada: pendiente.
- Resultado final: pendiente; no se da por corregido el hallazgo anterior.

La documentación actual de Flutter incluye cambios posteriores a 3.47.1.
Las correcciones de este proyecto se comprobaron contra el SDK fijado y no
se presentan como soporte probado de todas las combinaciones de navegador/lector.
