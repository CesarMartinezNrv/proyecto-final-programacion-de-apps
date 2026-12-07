# Presentación de defensa de AireLibre Ecuador

Versión vigente: [defensa_airelibre.pptx](defensa_airelibre.pptx), actualizada el
07/12/2026, 11 diapositivas editables, 1280 × 720, con notas y fuentes. Incluye
nueve actividades y la comprobación completa de 51 pruebas sobre 64cb2ca.
Se generó localmente porque Artifact Session no respondió tras reconectar y
reintentar. La copia anterior de Spaces sigue desactualizada.

Se inspeccionaron los renders de todas las diapositivas. Los validadores de
paquete/layout y la importación de Artifact Tool superaron la comprobación.
El paso final de enlace duro del finalizador falló por EPERM del sistema; se
copiaron los mismos bytes validados y se contrastó SHA-256. Alcance registrado
en evidencias/cierre_20261207/presentacion-validacion.json. No se afirma inspección
en PowerPoint ni ensayo realizado. Video y exposición de ambos siguen pendientes.

## Contenido y apoyo de exposición

1. **AireLibre Ecuador.** Comparación de meses históricos para actividades al
   aire libre. César Martínez y josef3883. Presentar la pregunta y el reparto.
2. **Elegir un mes según preferencias personales.** Quito, Guayaquil y Cuenca;
   nueve actividades, conservando caminar, ciclismo recreativo y picnic. Consultar, comparar los 12 meses y
   gestionar planes. Explicar el límite de los históricos.
3. **NASA POWER y cobertura por variable.** T2M en °C, PRECTOTCORR en mm/día,
   WS2M en m/s. Media de años válidos con igual peso; excluir -999/no finitos.
   A explica la consulta y B contrasta la muestra de Quito enero.
4. **La afinidad cuenta preferencias cumplidas.** Un punto por variable,
   límites inclusivos, empate por mes. Faltan medias: datos insuficientes.
   B demuestra el ejemplo de prueba 20 °C, 2 mm/día y 4 m/s, límites 20–20/2/4.
   Da 3/3; viento 4.01 da 2/3. Es un caso de prueba, no una medición NASA.
5. **Cada plan conserva su comparación original.** Valores, cobertura,
   puntuación, preferencias, reglas y procedencia. Editar título/notas conserva
   el contexto. B demuestra crear, recargar, editar, cancelar y borrar.
6. **MVVM separa la interfaz de las reglas y SQLite.** Vistas, ViewModels,
   dominio y contratos de repositorio. SQL parametrizado, transacciones y
   migraciones 1/2→3. Ambos siguen una acción a través de las capas.
7. **La especificación precede al código.** 6bc0190 registra interfaz y actividades
   antes de 64cb2ca. PR #4 y #5 con autoría y dependencias claras.
   Abrir un diff real y explicar qué exige la revisión cruzada.
8. **51 pruebas y build web comprobados.** Límites, datos faltantes,
   migraciones, rollback y CRUD. Gate completo con salida 0, incluido build.
   SQLite en Chrome sigue bloqueado al arrancar el proceso. No atribuir la CI de
   66873b8 a los commits nuevos.
9. **MCP y hooks aportan controles verificables.** Lectura GitHub útil y
   contraste del SHA. Bloqueos de main y test fallido, corrección permitida.
   Falta revisión humana de los permisos efectivos de la instalación.
10. **Validamos entradas y protegemos las escrituras.** SQL como texto,
    transacciones y errores recuperables. Lockfile, credenciales y documentos
    externos. Explicar la pérdida posible al borrar los datos del sitio.
11. **Accesibilidad aplicada y errores corregidos.** Semantics inicial, controles
    en español, encabezados y texto al 200 %. Relatar errores reales: plan sin
    mediciones archivadas, redondeo 4.0001 y test que esperaba Back frente a Atrás.
    Narrador, revisiones, integración y release permanecen pendientes.

## Fuentes verificables

Proyecto_Final.pdf (documento privado, no incluido), guía de Pepe (privada),
spec/spec.md, docs/contrato_clima.md, docs/arquitectura.md, docs/mcp.md,
docs/seguridad.md, docs/investigacion.md, docs/bitacora_ia.md, test/ y evidencias/.
La muestra está en evidencias/muestra_nasa_rol_b.json. Persistencia humana:
evidencias/rol_b_20261206/sqlite-web-v3-user.json.

[Repositorio](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps).
[PR #5](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/5).

Antes de defender, actualizar la diapositiva 8 con el SHA final y su CI real,
y las diapositivas 7/9/11 cuando se completen sus pendientes. Mantener las
notas coherentes con lo comprobado. Usar docs/defensa.md para las preguntas
individuales y docs/prueba_narrador.md para registrar la escucha humana.
