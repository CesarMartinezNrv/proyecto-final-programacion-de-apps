# Verificación del rol B · 06/12/2026

Rama codex/verificacion-rol-b publicada, con PR #5 abierto por josef3883,
basada en PR #4 de César (37e26e3).
Se conserva la rama T07 previa de josef3883. Es una revisión técnica asistida,
no una aprobación humana ni una integración en main.

## Cambios comprobables respecto al PR #4

- Planes con copia de medias, conteos, puntuación, período y procedencia; detalle
  visible y contexto inmutable al editar título/notas. Actualizar NASA no
  modifica lo guardado. Planes antiguos sin copia se identifican sin inventar datos.
- SQLite v3, migraciones 1→3 y 2→3 conservando información, edición por ID y
  rollback ante fallo SQL. Se mantiene el contrato ClimateDatasetStore read/replace.
- Razones con precisión original, rechazo de lluvia/viento negativos y límites
  inclusivos probados a ambos lados. No cambian fórmula ni unidades del contrato.
- Comparaciones invalidadas al editar; borradores por actividad durante la
  pantalla; respuestas atrasadas descartadas, sin notificar tras dispose.
- Errores de guardado recuperables, texto conservado, protección ante doble clic
  y Cancelar borrado sin llamadas al repositorio.

## Comprobaciones de esta sesión

La ejecución final de scripts/check.ps1 -Build terminó con código 0: hashes NASA,
SDK fijado, formato limpio, análisis sin incidencias, **44 pruebas aprobadas**,
worker/WASM verificados y build web generado. Log completo en
rol_b_20261206/check.txt. El cierre fallido de Chrome se conserva en
rol_b_20261206/browser-error.txt.
Se retiraron únicamente espacios al final de líneas de estos logs para mantener
limpio el diff; no se cambian resultados, mensajes ni códigos de salida.

Pruebas nuevas o ampliadas: app_database_test (migración con plan v2, fallo SQL,
ID correcto), guide_regressions_test (copia con NASA real/actualización/reapertura),
planning_test (límites y precisión), planning_resilience_test (errores, doble clic,
respuestas obsoletas, edición y 320px/200%), planning_flow_test (CRUD y cancelación).
El mensaje de rechazo de downgrade dentro de su prueba es esperado.

check-sqlite-web.ps1 compiló worker y sonda v3, pero Chrome terminó al iniciar
con código -2147483645. Esta ejecución **no pasó**. No se ejecutó el nuevo flujo
web de producción porque depende del mismo navegador. Se requiere repetir desde
CMD fuera de este entorno. No se sustituyen las evidencias originales de A ni
el PASS humano anterior de B en v1 por un PASS de la nueva versión.

### Repetición posterior ejecutada por el usuario en Windows

El usuario ejecutó verificar-y-subir-rol-b.cmd y compartió la captura final de
publicación correcta de 66873b8. Se leyó build/sqlite-web-probe/result.json:
write y read ok, **864 observaciones, esquema 3, plans PASS y archivedComparison
PASS**. Copia exacta versionada en rol_b_20261206/sqlite-web-v3-user.json.
Esto verifica la sonda en dos procesos Chrome con el mismo perfil descartable;
no se presenta como prueba de Narrador ni del flujo de pantallas de producción.

GitHub confirmó el PR #5 abierto y el commit 66873b8. CI push
[47716108502](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/actions/runs/47716108502)
y job de PR
[47716498314](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/actions/runs/47716498314)
completados con success, incluidos SQLite web y build. Corresponden a 66873b8,
no certifican automáticamente los commits posteriores de accesibilidad.

Muestra NASA independiente con Python Decimal sobre el JSON original de Quito:
24 valores válidos de enero por variable, 2001–2024; T2M 17.2370833333333 °C,
PRECTOTCORR 4.6320833333333 mm/día, WS2M 1.8104166666667 m/s. Coincide con
la guía, sin sumar tasas ni convertir faltantes a cero. Respuesta, método y
unidades originales: muestra_nasa_rol_b.json. Es comprobación del agente,
no certificación de interpretación por una persona.

Dependencias: audit_dependencies.py consultó 54 versiones y advisories oficiales,
cero errores; el único aviso recibido afecta http anterior a 0.13.3, no al
1.6.0 bloqueado. Respuestas actualizadas en dependencias_cierre.json. No certifica
ausencia total de vulnerabilidades. MCP: lectura real de PR #4 contrastada con
checkout y política consultada; scopes completos no expuestos, detalle en docs/mcp.md.

## Pendientes reales

- Repetir instalación/demostración desde el build final. La sonda SQLite v3
  ya pasó en Windows y CI para 66873b8; cambios posteriores requieren sus checks.
- Narrador: usuario reportó orden extraño y contenido omitido en Windows.
  Sigue abierto; falta registrar navegador/versión, recorrido exacto y repetir
  lectura de encabezados, controles, valores/unidades/cobertura y errores.
- Revisiones cruzadas de PR y muestra/unidades por personas; confirmar permisos
  de instalación de GitHub y novedad de investigación respecto a lo visto en clase.
- Publicar los siguientes commits y comprobar su CI. Coordinar qué PR incorpora las
  correcciones antes de cualquier merge. No se aprobaron PR ni se hicieron merges.
- Release/tag y artefacto definitivo tras revisión, ensayo y defensa de ambos.

Los umbrales de la guía estaban por acordar. Se mantienen los ejemplos editables
documentados por César en spec; no se inventan umbrales obligatorios ni se presenta
esa elección como aprobación explícita del profesor o del compañero.

Intento de publicación de B: git push -u origin codex/verificacion-rol-b terminó
con código 1. sh/credential-manager falló con NtCreateDirectoryObject, acceso
denegado (0xC0000022), y no pudo obtener autenticación. No se desactivó el hook
ni se guardó ninguna credencial. El usuario la publicó después desde CMD.
El intento de ajustar base/título/descripción mediante el conector devolvió 403.
Después se actualizaron mediante la sesión de GitHub del usuario en Chrome.
get_pr_info confirmó título y descripción, base codex/completar-planificador,
3 commits y 28 archivos en 66873b8, abierto y sin integrar. No se aprobó ningún PR.
