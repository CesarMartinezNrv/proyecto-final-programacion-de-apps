# Cierre de requisitos · 7 de diciembre de 2026

Este es el estado vigente. Los registros antiguos permanecen en Git y en
evidencias; sus resultados corresponden a sus versiones, no al código nuevo.
No se acredita una actividad humana por haberla preparado con el agente.

## Producto y comprobaciones actuales

| Requisito | Evidencia actual | Estado |
| --- | --- | --- |
| Problema acotado, gratuito, frontend y datos persistentes | README, propuesta, Flutter web, copia NASA y SQLite | Implementado |
| Especificación y BDD antes del código | spec/spec.md y commits de contrato/implementación | Evidencia en historial |
| Arquitectura y datos | docs/arquitectura.md, docs/api.md, contratos y migraciones | Documentado e implementado |
| Pruebas, linter y build | check.ps1 -Build repetido: 59 pruebas, análisis y formato limpios, hashes, worker y build web, salida 0 | Aprobado localmente |
| Cobertura | 1224/1262 líneas, 96,99 % | Reportada, sin asumir cobertura absoluta |
| Persistencia navegador | Nueva sonda write/read: 864 observaciones, esquema 3, planes y copia archivada | PASS en procesos Chrome distintos |
| Flujo completo | Comparar, crear, leer detalle, recargar, editar, cancelar y borrar | PASS, sin errores de página |
| Video de respaldo | evidencias/cumplimiento_20261207/demo.webm | Nuevo recorrido automatizado sin narración |
| MCP | Lecturas reales GitHub útiles; permisos visibles documentados en docs/mcp.md | Uso acreditado; scopes efectivos pendientes |
| Bloque avanzado | Hooks bloquean main y test fallido; copia corregida aceptada | Evidencia en evidencias/hooks_cierre/ |
| Seguridad | Modelo de amenazas, entradas, parámetros SQL, dependencias y escáner histórico | Control añadido; no garantiza ausencia absoluta de secretos |
| Investigación | SQLite WASM/IndexedDB, migraciones y prueba entre procesos | Aplicada; César confirmó que en clase solo se vio SQLite básico |
| Accesibilidad complementaria | docs/investigacion_accesibilidad.md y docs/prueba_narrador.md | Portada confirmada; resto de escucha pendiente |
| Artefacto candidato | ZIP web 1.0.0 con manifiesto, instrucciones, licencias y hashes | Preparado; no equivale a release publicado |
| Licencia, créditos y retrospectiva | LICENSE, README y docs/ | Disponibles |

Resultados nuevos: `evidencias/cumplimiento_20261207/`. Se ejecutaron sobre
HEAD `9a18af7` más cambios locales de catálogos/redondeo y cierre. El manifiesto
del ZIP identifica explícitamente el árbol con cambios. Para el release final,
repetir empaquetado desde el commit limpio integrado y su CI verde.

## Estado remoto contrastado

- Repositorio público. `main` devolvió `protected: true`. El conector no puede
  leer reglas administrativas detalladas (403): falta comprobar aprobación,
  check obligatorio y ausencia de bypass desde Settings.
- PR #1 abierto: preparación, autor César, base main.
- PR #2 abierto: consulta NASA, autor César, base codex/preparacion-inicial.
- PR #3 abierto: SQLite v1 de josef3883, base codex/datos-y-consulta.
- PR #4 abierto: aplicación completa, autor César, base main. Último head leído
  `9a18af71ceb2f1f370dc4cb8c991ff7a678f64f0`. CI del PR 47961614440 aprobada,
  con artefactos web, cobertura y sonda SQLite. La ejecución push del mismo SHA
  registró startup_failure; no se afirma que ambas ejecuciones pasaron.
- PR #5 integrado en codex/completar-planificador: `66873b8`, autor josef3883.
  No se integró en main. No seguir instrucciones antiguas que lo llaman abierto.
- Revisiones formales de #1–#5: ninguna registrada al consultar.
- Releases: colección vacía al consultar. No hay v1.0 publicado acreditado.

Las lecturas anteriores a estos cambios no validan la nueva configuración de CI.
Después del push hay que comprobar el SHA nuevo y sus artefactos.

## Lo que hacen los integrantes antes de entregar

1. César revisa el PR #3 del compañero con la [guía por archivo](revision_pr_companero.md).
   josef3883 revisa #4 y los PR de César que se vayan a integrar. Cada persona
   escribe lo que realmente comprobó desde su propia cuenta.
2. Resolver dependencias de #1/#2/#3 y el plan de integración de #4 sin duplicar
   cambios ya incluidos. Releer diff, base, aprobación y CI antes de cada merge.
   La presencia de commits compartidos no obliga a fusionar todos a ciegas.
3. En Settings de GitHub comprobar reglas de main y permisos de la aplicación
   conectada. Registrar opciones observadas sin claves ni datos privados.
4. Repetir escucha completa de Narrador en la versión final y registrar problemas
   concretos. No sustituir audio por una inspección del árbol accesible.
5. Ambos ensayan docs/defensa.md, explican cualquier capa y modifican un caso en
   vivo. La documentación no acredita comprensión individual.
6. Integrar con revisión humana y CI verde. Empaquetar desde el commit limpio,
   probar el ZIP extraído y publicar tag/release v1.0 con ese artefacto.
   Usar [notas y procedimiento](release_v1.0.md).

## Comandos reproducibles

```powershell
pwsh -File scripts/check.ps1 -Build
pwsh -File scripts/check-sqlite-web.ps1
pwsh -File scripts/package-release.ps1
```

El escáner y sus tres pruebas se ejecutan con Python 3:

```powershell
python scripts/test_audit_secrets.py
python scripts/audit_secrets.py --output build/security-audit.json
```

Para grabar, instalar/disponer Playwright, Chrome y FFmpeg de Playwright;
configurar NODE_PATH cuando el paquete no esté en el proyecto y ejecutar
`scripts/record-demo.ps1 -PythonExecutable <ruta-a-python-real>`.
Usa un perfil descartable y detiene únicamente el servidor que inicia.

Ninguno de esos comandos aprueba PR, hace merge, crea tag o publica release.
