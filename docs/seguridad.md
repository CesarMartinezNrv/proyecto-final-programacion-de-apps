# Seguridad inicial

## Revisión reproducible de historial · 07/12/2026

`scripts/audit_secrets.py` inspecciona blobs alcanzables por las referencias
locales de Git y archivos de trabajo, incluyendo nombres sensibles ignorados.
Busca formatos reconocibles de tokens y claves privadas, además de `.env`
reales/keystores. Nunca imprime valores coincidentes. `.env.example` se permite.
La primera ejecución examinó 394 blobs y 209 archivos, con cero hallazgos;
el reporte vigente se regenera en `evidencias/cumplimiento_20261207/secretos.json`.

Tres pruebas del escáner verifican detección sin exponer el valor, excepción
del ejemplo y detección de un marcador sintético eliminado del último commit
pero presente en el historial, más un `.env` ignorado. La CI descarga historial
completo, ejecuta estas pruebas y bloquea el cambio si el escáner encuentra algo.
Este control no cubre objetos inalcanzables, referencias remotas no descargadas,
contenido binario/cifrado ni todos los formatos posibles de credenciales.
No equivale a demostrar ausencia absoluta de secretos.

Sin secretos ni autenticación necesarios para esta base. .env.example no contiene valores reales.

Amenazas a tratar al implementar: respuestas externas malformadas (validación), SQL no parametrizado (repositorios parametrizados), importación parcial (transacciones), filtración de notas (usar ejemplos sin datos personales) y herramientas con permisos amplios (mínimo privilegio).

CI con contents: read; acciones fijadas a commits consultados en repositorios oficiales. Main debe exigir PR, aprobación y check obligatorio; verificar configuración remota antes de considerarla activa.

No usar pull_request_target para ejecutar código propuesto. No registrar claves, credenciales, contenido privado del curso ni datos personales en evidencias.

## Consulta NASA implementada (rol A)

Endpoint HTTPS fijo, ciudades de enum, sin claves ni entrada de URL del usuario.
Validación de status, JSON, período, punto y unidades antes de reemplazar datos.
Timeout 20 s y límite comprobado de 2 MB tras recibir la respuesta; no es un
límite de streaming ni protege ante cualquier consumo de memoria del cliente.
Respuestas inválidas no destruyen la copia disponible. Assets con SHA-256
verificados en CI; el hash detecta cambios, no demuestra calidad meteorológica.
No se ejecuta contenido de respuestas ni se renderiza como HTML.

Dependencia añadida verificada en pub.dev: http 1.6.0, editor dart.dev. El
28/11/2026 se consultaron advisories de http y transitivas http_parser, typed_data
y web. http registra GHSA-4rgh-jx4f-qfcq para versiones anteriores a 0.13.3;
1.6.0 no está afectada por ese aviso. Las otras tres no tenían advisories
publicados en esos endpoints. No equivale a una auditoría exhaustiva ni a garantía
de ausencia de vulnerabilidades. B completa la revisión del lock y modelo de
amenazas de SQLite/planes en T10.

Fuentes: [paquete oficial](https://pub.dev/packages/http),
[advisories de http](https://pub.dev/api/packages/http/advisories),
[aviso](https://github.com/advisories/GHSA-4rgh-jx4f-qfcq).

La app no solicita ubicación del dispositivo: usa puntos públicos seleccionados.
No se incluyen los PDFs ni diapositivas privadas del profesor en Git.

## T09a: amenazas de persistencia

| Activo / entrada | Amenaza y protección | Comprobación / límite |
| --- | --- | --- |
| Dataset NASA | Duplicados, faltantes convertidos en cero o valores inválidos; validación previa y claves únicas | Nulos conservados, duplicados rechazados y 864 filas tras reimportar las tres ciudades |
| Procedencia y mediciones | Escritura parcial; transacción de metadatos y observaciones con rollback | Trigger que aborta en el sexto mes; copia anterior intacta tras reabrir |
| Texto en metadatos | SQL inyectado; consultas parametrizadas | Cadena con comillas y DROP TABLE se conserva como texto |
| Base y migraciones | Borrar datos al cambiar versión; versión explícita, rechazo de downgrade | No se implementa migración destructiva; futuro esquema de planes necesita prueba v1 a v2 |
| Almacenamiento del navegador | Bloqueo, cuota, eliminación del perfil, modo privado o cierre abrupto | Fallback con aviso si falla lectura/escritura; no equivale a copia de seguridad ni garantiza conservación ante borrado del perfil o fallo del navegador |

No se añaden secretos ni datos de personas. El cierre incorpora los planes y
su modelo de amenazas en el apartado siguiente. Web usa el worker compartido oficial;
el paquete advierte que su implementación web es experimental. Sin soporte de
SharedWorker puede usar un worker básico: no se promete escritura simultánea
segura desde varias pestañas en esa configuración. Demo prevista en Chrome.

Revisión del 29/11/2026: los 20 paquetes nuevos o cambiados del lockfile se
consultaron en la API oficial pub.dev y sus endpoints de advisories. Ninguno
de esos endpoints devolvió avisos; no es una auditoría exhaustiva ni garantía
de ausencia de vulnerabilidades en SQLite o el navegador. Versiones, fechas y
URLs: `evidencias/dependencias_t09a.json`. Se conserva el lockfile; no se fuerza
una actualización incompatible con el SDK Flutter fijado por el proyecto.
Licencias sqflite BSD-2-Clause y sqlite3 MIT, copiadas en
`web/sqlite_licenses.txt`; avisos de otras dependencias en los NOTICES de Flutter.

Fuentes: [límites web](https://pub.dev/packages/sqflite_common_ffi_web),
[release wasm](https://github.com/simolus3/sqlite3.dart/releases/tag/sqlite3-3.5.2).

## Cierre de planes y dependencias (06/12/2026)

| Entrada / activo | Protección aplicada | Límite |
| --- | --- | --- |
| Preferencias | Números finitos, rango ordenado y límites de entrada; validación de dominio antes de comparar | Umbrales elegidos por usuario, sin garantías meteorológicas |
| Título/notas | 1–100 y hasta 2000 caracteres; Text de Flutter y parámetros SQL | Datos locales sin cifrado ni autenticación; usar ejemplos sin información personal |
| Identidad del registro | UPDATE/DELETE por id con whereArgs; guardar no reemplaza otro ID | Se rechaza actualizar un ID inexistente |
| Eliminación accidental | Diálogo explícito; Cancelar no llama al repositorio | No hay papelera tras confirmar |
| Migración | v3 añade evidence_json en la transacción de apertura; pruebas 1→3 y 2→3, downgrade rechazado | No es backup ante eliminación del perfil; planes antiguos sin evidencia se identifican |
| Conjunto reemplazado | Plan conserva copia de valores, conteos, puntuación, período y procedencia; edición solo de título/notas | No archiva todos los conjuntos NASA; solo lo usado por cada plan |
| Fallo al editar un plan | UPDATE por ID en transacción; un trigger que aborta deja registro y copia intactos | La UI conserva el texto y permite reintentar; no garantiza disponibilidad del almacenamiento |
| Respuesta atrasada o selección editada | Invalidación de comparación y contador de solicitudes en ViewModel | No equivale a verificar calidad de los datos externos |

SQLite web 1.3.2 y sqlite3 3.9.3: worker recompilado desde el paquete oficial con
el lockfile del proyecto. WASM oficial de
[sqlite3-3.9.3](https://github.com/simolus3/sqlite3.dart/releases/tag/sqlite3-3.9.3),
SHA-256 E7451780E78C56FF864FE9317A0FBCD6AEB2E8DE3BEBA7F5EFD963202F7EC3D9.
`setup-sqlite.ps1` exige ese hash antes del build. Licencias actualizadas en web/.

`scripts/audit_dependencies.py` consultó existencia de las 54 versiones hosted
del lockfile y sus endpoints de avisos de pub.dev, sin errores de consulta.
Respuestas originales en `evidencias/dependencias_cierre.json`.
El único aviso retornado es GHSA-4rgh-jx4f-qfcq de http anterior a 0.13.3;
la versión utilizada es 1.6.0. Los otros endpoints no devolvieron avisos.
Esto no certifica ausencia de vulnerabilidades ni es auditoría del navegador.
Las versiones permanecen bloqueadas; no se actualiza el SDK fuera del contrato.

La sesión de B repitió la consulta de las 54 versiones el 06/12/2026, con cero
errores y el mismo aviso histórico de http no aplicable a 1.6.0. Se conservaron
las respuestas en dependencias_cierre.json; no se añadieron paquetes para estas
correcciones. La comprobación de permisos registrada en docs/mcp.md muestra
la política del cliente; la herramienta no expone scopes efectivos de GitHub.
No se declara mínimo privilegio verificado ni se amplían accesos.

## Localización para el lector (seguimiento del PR #5)

flutter_localizations procede del mismo SDK oficial Flutter 3.47.1 fijado por
la CI, licencia BSD-3-Clause del SDK. Su pubspec requiere intl ^0.20.3; el lock
resolvió 0.20.3. Se verificaron existencia, fecha de publicación, repositorio
dart-lang/i18n y advisories en pub.dev antes de incorporarlo: cero avisos
devueltos en esa consulta. intl usa BSD-3-Clause, comprobado en su LICENSE;
los avisos de las dependencias se incluyen en NOTICES del build de Flutter.
No se actualizaron los otros paquetes del lock ni el SDK.

Respuesta y alcance en evidencias/rol_b_20261206/intl-localizacion.json.
La ausencia de avisos devueltos no certifica ausencia de vulnerabilidades.
Fuentes: [intl 0.20.3](https://pub.dev/packages/intl/versions/0.20.3),
[avisos](https://pub.dev/api/packages/intl/advisories).
