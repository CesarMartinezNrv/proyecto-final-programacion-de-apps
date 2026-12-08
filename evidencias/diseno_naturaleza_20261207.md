# Segundo diseño: naturaleza y aventura · 07/12/2026

El usuario eligió paisaje, verde oscuro, crema y acentos cálidos después de
considerar demasiado simple el diseño anterior. Contrato registrado previamente
en 04df17e. Este cambio modifica presentación y un asset, sin alterar reglas,
actividades, datos NASA, contratos de repositorio ni esquema de SQLite.

- Portada con paisaje ilustrado local, degradado para contraste y título real.
- Tres acciones con foco de InkWell conservado, textos y orden accesibles.
- Formulario de comparación agrupado, encabezados coherentes e iconos cálidos.
- Planes con títulos destacados y acciones; los metadatos completos continúan
  en Ver detalle. Las notas de lista admiten dos líneas y se leen completas en detalle.
- Identificación del paisaje como ilustración. Asset y prompt en
  docs/recursos_visuales.md; no se presenta como fotografía de un lugar real.

## Comprobación

scripts/check.ps1 -Build superado con salida 0: 52 pruebas, formato, análisis,
worker, hash de SQLite y build web. Log check-final.txt en el directorio homónimo.
Suite específica de actividades y accesibilidad: ocho casos, salida 0. Comprueba
320 px/200 %, recorrido por teclado y persistencia de las nueve actividades.
Los tests ahora desplazan los controles hasta que sean pulsables y esperan la
confirmación temporal de guardado antes de editar. No se eliminan aserciones.

Se revisaron renders Flutter de inicio y comparación en escritorio y de texto
grande en móvil. Se recargó el Chrome del usuario en http://127.0.0.1:8767:
portada nueva, imagen cargada, títulos y tres botones presentes en UIA. La prueba
auditiva de este diseño no se da por realizada por observar el árbol accesible.

## Confirmaciones humanas y pendientes

El usuario confirmó que Tab anuncia los tres botones y el título en la corrección
de foco anterior a este diseño. Falta lectura continua de la portada y el resto
del recorrido con Narrador. El PASS SQLite ejecutado por el usuario en 856b795
se conserva como sqlite-user-856b795.json; no se atribuye a la versión nueva.
La CI verde de 856b795 es anterior a estos cambios. Publicación y CI de este
diseño, revisión cruzada, permisos/protección, video, ensayo y release pendientes.
