# Presentación de defensa de AireLibre Ecuador

Versión vigente: [defensa_airelibre.pptx](defensa_airelibre.pptx), actualizada el
07/12/2026, 11 diapositivas editables, 1280 × 720, con notas y fuentes. Incluye
nueve actividades, 59 pruebas, cobertura 96,99 % y la investigación principal
SQLite web WASM/IndexedDB. La actualización conserva el diseño original.
El archivo local es la copia vigente; la copia anterior de Spaces no se actualizó.

Se inspeccionaron los renders de todas las diapositivas. Los validadores de
paquete/layout y la importación de Artifact Tool superaron la comprobación.
El primer guardado falló por EPERM al crear el enlace del archivo. La repetición
con permisos de ejecución completó el finalizador y guardó la copia validada.
Alcance en evidencias/cumplimiento_20261207/presentacion-validacion.json.
No se afirma inspección en PowerPoint ni ensayo realizado. Existe video nuevo
automatizado sin narración; la exposición de ambos sigue pendiente.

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
8. **59 pruebas y build web comprobados.** Límites, datos faltantes,
   migraciones, rollback y CRUD. Gate completo con salida 0, incluido build.
   Cobertura 1224/1262 líneas. Nueva sonda Chrome write/read PASS: 864 meses,
   esquema 3 y planes. Comprobar la CI del commit nuevo al publicarlo.
9. **MCP y hooks aportan controles verificables.** Lectura GitHub útil y
   contraste del SHA. Bloqueos de main y test fallido, corrección permitida.
   Falta revisión humana de los permisos efectivos de la instalación.
10. **Validamos entradas y protegemos las escrituras.** SQL como texto,
    transacciones y errores recuperables. Lockfile, credenciales y documentos
    externos. Explicar la pérdida posible al borrar los datos del sitio.
11. **SQLite web conserva datos entre sesiones.** Motor WASM, worker, IndexedDB,
    migraciones y prueba entre procesos. Mostrar rollback y copia del plan.
    Relatar los errores de integración/esquema y planes sin mediciones archivadas.
    Revisión cruzada, integración, release y escucha completa siguen pendientes.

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
