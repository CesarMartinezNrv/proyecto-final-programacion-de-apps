# Cierre de entrega comprobado el 07/12/2026

Esta lista contrasta la guía de Pepe y Proyecto_Final.pdf con la evidencia real.
No acredita actividades humanas que aún no se han realizado.

| Entregable | Estado y siguiente paso |
| --- | --- |
| RF01–RF06, SQLite y planes | Implementados; contratos, pruebas y límites en spec/spec.md y docs/arquitectura.md |
| Especificación, arquitectura, seguridad y bitácora | Versionadas. Revisar su explicación durante el ensayo |
| Pruebas del código 3e223a5 | 47 resultados satisfactorios el 07/12, pero Dart termina con -1073741816 y el gate completo falla. Formato y análisis sí superados dentro de esa ejecución |
| SQLite en Chrome | PASS de la ejecución del usuario sobre 66873b8 conservado. Repetición del agente el 07/12 bloqueada: Chrome termina con -2147483645 |
| CI final | Pendiente de publicar los commits locales y comprobar el SHA nuevo. Un run verde de 66873b8 no valida 3e223a5 |
| MCP | Operación GitHub real y límites documentados. Falta comprobar permisos efectivos de la instalación desde GitHub |
| Bloque avanzado | Hooks con evidencia real de bloqueo y corrección, sin desactivarlos |
| Investigación | Aplicada al código y documentada. Falta escuchar Narrador en Chrome y confirmar novedad en clase |
| Presentación | Preparada en Spaces, con 11 diapositivas y notas para ambos. Contenido y fuentes en presentacion.md. Exportar desde Spaces para añadir el archivo final al repositorio |
| Video de respaldo | Existe el de César de una versión anterior. Grabar y reproducir el recorrido del commit final antes de usarlo como evidencia final |
| Revisión cruzada | Sigue pendiente la revisión real de cada integrante. El agente no la sustituye |
| Integración y release v1.0 | Pendientes por indicación del usuario de aplazar merge |

## Comprobaciones y publicación pendientes

En este equipo, el archivo externo outputs/actualizar-y-probar-lector.cmd prepara
PATH, ejecuta check.ps1 -Build, sonda SQLite y git push con el hook activo. Si un
paso falla, se detiene. Publica sobre el mismo PR #5, sin crear otro ni integrar.
Después sirve build/web en http://127.0.0.1:8767 para la prueba de Narrador.

No interpretar «All tests passed» como éxito del comando si su proceso devuelve
un código distinto de cero. Guardar la salida completa y contrastar la CI del SHA.
Logs del 07/12 en evidencias/rol_b_20261207/.

## Dependencias de revisión, sin ejecutar merge

Lecturas GitHub del 07/12: los PR #1–#5 continúan abiertos, sin integrar.

1. #1: base main, preparación inicial de César.
2. #2: base temporal codex/preparacion-inicial, consulta NASA de César.
3. #3: base temporal codex/datos-y-consulta, SQLite de josef3883.
4. #4: base main, planificador de César que conserva el historial anterior.
5. #5: base codex/completar-planificador, correcciones de B. Head remoto
   66873b8 al comprobarlo; commits de accesibilidad todavía locales.

Revisar primero #1 y después #2, como se acordó. Antes de integrar, actualizar
las bases dependientes con la rama ya revisada y volver a comprobar el diff y
la CI. El historial compartido no implica que cada PR se deba fusionar a ciegas.
Cada autor necesita la revisión del compañero, sin autoaprobación.

## Borrador del release v1.0 para después de la integración

Título: AireLibre Ecuador v1.0.

Descripción propuesta: comparación de históricos NASA POWER 2001–2024 de Quito,
Guayaquil y Cuenca con preferencias editables, afinidad explicada de 0–3 y planes
SQLite persistentes que conservan los valores originales de su comparación.
Incluye copia NASA distribuida y actualización HTTPS con aviso si falla.

Plataforma comprobable: navegador Chrome. No anunciar APK validado.
Datos por origen y perfil, sin sincronización ni respaldo remoto. Borrar datos
del sitio puede eliminarlos. Los históricos no son pronóstico ni garantía de
seguridad. Indicar el resultado real de Narrador y cualquier límite que persista.

Antes de publicar: seleccionar el commit integrado con CI verde, crear tag v1.0
en ese commit y adjuntar el ZIP de su build web, con licencias, worker y WASM.
Publicar también el video del mismo commit y exportación de la presentación.
Verificar descarga, extracción, arranque por HTTP en perfil limpio y flujo completo.
No se ha creado el tag ni publicado el release desde esta sesión.
