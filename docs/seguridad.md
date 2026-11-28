# Seguridad inicial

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
