# Cierre de entrega comprobado el 07/12/2026

Esta lista contrasta la guía de Pepe y Proyecto_Final.pdf con la evidencia real.
No acredita actividades humanas que aún no se han realizado.

Estado vigente después de publicar 21d79c1: las dos CI de ese commit terminaron
correctamente y la sonda SQLite del usuario conserva 864 observaciones,
esquema 3, planes y comparación archivada. Tras corregir la fusión de párrafos
con encabezados/controles en 5f9103e, el usuario confirma que la portada ya se
lee. El arreglo sigue local: falta publicarlo y comprobar su CI. La escucha
de históricos, comparación, errores y planes sigue pendiente.
Pasaron 56 pruebas con concurrencia 1 y worker/build por separado; el gate
completo se interrumpió al no avanzar y no se acredita como aprobado.
Chrome muestra los párrafos separados como texto accesible. Registro vigente:
evidencias/lector_parrafos_20261207.md. Se conservan a continuación los
seguimientos de las versiones anteriores.

Seguimiento de Narrador: el usuario confirma que Tab ya anuncia los tres botones
y el título después de corregir el foco. La lectura continua del texto de portada
y el resto de pantallas sigue pendiente. El nuevo diseño de naturaleza conserva
esa corrección; su publicación y CI se comprobarán sobre el commit nuevo.
La CI verde de 856b795 corresponde al código anterior a ese foco y al segundo diseño.
Registro del arreglo y límites en docs/prueba_narrador.md y evidencias/foco_20261207/.

Segundo diseño elegido por el usuario: naturaleza y aventura, con ilustración
local y sin cambios de reglas. Superó check.ps1 -Build completo con 52 pruebas,
análisis, formato, worker y build web (salida 0). Se mostró en Chrome. Registro
vigente: evidencias/diseno_naturaleza_20261207.md. Falta publicar estos cambios
y comprobar su CI; las confirmaciones humanas pendientes se conservan.

| Entregable | Estado y siguiente paso |
| --- | --- |
| RF01–RF06, SQLite y planes | Implementados; contratos, pruebas y límites en spec/spec.md y docs/arquitectura.md |
| Especificación, arquitectura, seguridad y bitácora | Versionadas. Revisar su explicación durante el ensayo |
| Pruebas del arreglo de lectura | 56 pruebas y cobertura con concurrencia 1; formato/análisis y worker/build comprobados por componentes. El gate completo se interrumpió sin avanzar. Logs en evidencias/lector_parrafos_20261207/ |
| SQLite en Chrome | PASS del usuario sobre 21d79c1: 864 observaciones, esquema 3, planes y comparación archivada. JSON en evidencias/lector_parrafos_20261207/sqlite-user-21d79c1.json. No se atribuye al arreglo posterior de lectura |
| CI final | Ambas CI de 21d79c1 verdes. Falta publicar el arreglo posterior de lectura y comprobar su SHA; la CI anterior no valida esos cambios |
| MCP | Operación GitHub real y límites documentados. Falta comprobar permisos efectivos de la instalación desde GitHub |
| Bloque avanzado | Hooks con evidencia real de bloqueo y corrección, sin desactivarlos |
| Investigación | Aplicada al código y documentada. Portada confirmada por el usuario con Narrador; falta el resto del recorrido y confirmar novedad en clase |
| Presentación | Copia local actualizada en docs/defensa_airelibre.pptx, 11 diapositivas con notas para ambos. Incluye nueve actividades y gate de 51 pruebas. La copia anterior de Spaces sigue desactualizada: el servicio no respondió al intentar editar |
| Artefacto web | ZIP de revisión de 64cb2ca preparado, 50 entradas y hash en evidencias/cierre_20261207/artefacto.json. No es release publicado ni sustituye la prueba de instalación limpia en Chrome |
| Video de respaldo | Existe el de César de una versión anterior. Grabar y reproducir el recorrido del commit final antes de usarlo como evidencia final |
| Revisión cruzada | Sigue pendiente la revisión real de cada integrante. El agente no la sustituye |
| Integración y release v1.0 | Pendientes por indicación del usuario de aplazar merge |

## Comprobaciones y publicación pendientes

En este equipo, outputs/verificar-y-subir-interfaz.cmd prepara PATH y ejecuta
check.ps1 -Build, sonda SQLite y push normal a codex/completar-planificador con
el hook activo, según la rama solicitada por el usuario. Si un paso falla, se
detiene. No hace merge. outputs/ver-interfaz.cmd recompila y sirve la app en
http://127.0.0.1:8767 para comprobarla en Chrome.

El agente superó el gate completo sobre 64cb2ca, pero Chrome volvió a terminar
con -2147483645 en la sonda. El push con el Git incluido en el runtime falló
en git credential-manager, con error de acceso de sh.exe a BaseNamedObjects.
Los fallos están registrados; no se cambian credenciales ni se omite el hook.
Tampoco se acredita una grabación nueva: el navegador no llegó a arrancar.

No interpretar «All tests passed» como éxito del comando si su proceso devuelve
un código distinto de cero. Guardar la salida completa y contrastar la CI del SHA.
Logs históricos en evidencias/rol_b_20261207/ e interfaz_20261207/; resultados
de este cierre en evidencias/cierre_20261207/.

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

La consulta de protección de main devolvió 403 de la integración; no acredita
protección ausente ni protección comprobada en esta sesión. La colección de
releases devolvió []: no hay release publicado al consultar. Falta contrastar
los permisos efectivos y la protección desde una cuenta con acceso administrativo.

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
