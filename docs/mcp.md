# MCP utilizado durante el desarrollo

## Uso real en la sesión del rol A (28/11/2026)

Conector Notion del entorno Codex: fetch de planificación y documentación Markdown,
create_pages para la bitácora de implementación y update_page para avances
verificables. El usuario pidió registrar avances; se trabajó sobre el proyecto
existente, sin cambiar permisos ni explorar páginas ajenas a esa finalidad.

Entrada: ID del proyecto y avances derivados de comandos/archivos comprobados.
Salida observada: página creada y actualizada:
[Avances de César](https://app.notion.com/p/4266c087ff018147bc56f3982bd8eb99).
Las respuestas confirmaron escrituras y el panel se abrió con esa página.

Conector GitHub: lectura real de PR #1 y consultas del estado de desarrollo.
Consultar permisos del compañero devolvió 403: no se intenta eludir esa restricción
ni se interpreta como ausencia de acceso del compañero. Las revisiones humanas
siguen pendientes; no se aprobó en nombre de otro usuario.

Permisos efectivos: conectores autenticados existentes; no se crearon tokens ni
se ampliaron accesos. La superficie disponible es más amplia que las operaciones
usadas: no se afirma que el token tenga permisos mínimos porque no se ha auditado
su configuración. El agente limitó acciones a lectura del repo y documentación
autorizada. No se guardan credenciales en el proyecto.

Esto acredita uso del MCP durante desarrollo, no un servidor construido por el
equipo ni validación humana. B conserva T10: revisar finalidad/permisos desde la
configuración de la conexión, reproducir una operación y registrar su revisión,
completar amenazas/dependencias de su parte. No se atribuye este uso como aporte de B.

Referencias: [MCP oficial](https://modelcontextprotocol.io/),
[Notion MCP](https://developers.notion.com/docs/mcp).

## Uso del rol B (29/11/2026)

Conector GitHub en esta sesión: get_profile confirmó josef3883; get_pr_info
leyó los PR #1/#2 y read_pull_request_check_diagnostics consultó sus commits
y checks. La operación de lectura de PR #1 se reprodujo durante T09a: seguía
abierto, sin integrar, con head 1b33b0522f251e3b15e9822543ecd5d15457f117.
Se contrastaron esos identificadores con el checkout y se ejecutaron las
comprobaciones locales, sin interpretar el texto de un PR como autorización.

No se aprobaron PR, enviaron mensajes ni modificaron permisos. No se han
auditado los scopes efectivos de la conexión; T10 y la verificación humana
de permisos siguen pendientes. No se registraron credenciales ni se actualizó
Notion desde esta sesión.
