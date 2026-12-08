# Cobertura de la teoría y de la rúbrica

Revisión local del 08/12/2026. Se contrastaron las presentaciones originales de
las semanas 1–14, el documento `Proyecto_Final.pdf` (7 páginas), documentación,
código, pruebas y workflow. Los archivos privados del profesor no se copian al
repositorio. Referencias por nombre de archivo y página/diapositiva para poder
abrirlos desde el material de clase. Se revisó texto extraído; no se auditaron
contenidos exclusivos de videos enlazados ni diagramas sin texto.

**Conclusión:** el proyecto abarca la mayor parte de la estructura exigida:
requisitos, capas/MVVM, API y asincronía, estado, persistencia, pruebas, CI,
MCP documentado, seguridad e investigación aplicada. Hay cierre humano y remoto
pendiente. No se puede afirmar cumplimiento total ni una nota a partir de contar
carpetas. La rúbrica distingue núcleo obligatorio y un bloque avanzado; no pide
implementar todas las tecnologías mostradas en las diapositivas.

## Contraste por semana

| Semana y fuente | Conceptos revisados | Evidencia concreta | Evaluación y límites |
| --- | --- | --- | --- |
| 1 · `Semana1_IA_en_Programacion.pdf`, pp. 11, 17–18, 24–35 | Rol del agente, alucinaciones, revisión, fundamentos Dart/Flutter | [bitácora](bitacora_ia.md), lib/, test/ | Aplicado y declarado; comprensión individual se demuestra en defensa |
| 2 · `Semana2_Vibe_vs_Agentic.pdf`, pp. 8–14 | Vibe vs ingeniería agentic, deuda, verificación | spec/, AGENTS.md, bitácora, gate | Aplicado; no aceptar que generar documentación pruebe por sí solo el proceso |
| 3 · `Semana3_Git_y_GitHub.pdf`, pp. 15, 18–23, 25–27 | Commits, ramas, colaboración y PR | Historial Git; [guía PR](revision_pr_companero.md) | Historial disponible; revisiones propias de ambos y main final deben comprobarse |
| 4 · `Semana4_ClienteServidor_REST.pdf`, pp. 5, 10–20 | Cliente/servidor, HTTP, JSON, Future/async/await | [API](api.md), nasa_api.dart, nasa_parser.dart, climate_repository_test | Aplicado con NASA; sin API propia. No necesita backend propio según rúbrica p. 2 |
| 5 · `Semana5_Arquitectura_POO_SOLID.pptx`, diap. 8–23 | POO, cohesión, SOLID, capas, MVVM | [arquitectura](arquitectura.md), domain/data/presentation, repositorios inyectados | Estructura aplicada. S/D/I con ejemplos; sustitución en pruebas. SRP/OCP parciales: cálculo genera textos y catálogo requiere editar enum |
| 6 · `Semana6_Estado_Persistencia_TiempoReal.pptx`, diap. 5, 7–15, 18–34 | Estado local/compartido, persistencia SQL, async y tiempo real | ViewModels, SQLite, migraciones, app_database_test | Estado y persistencia aplicados. Sin Supabase, autenticación, RLS ni Streams de tiempo real: opciones de clase, no necesarias para este MVP |
| 7 · `Semana7_SDLC_ContextEng_SDD.pptx`, diap. 8–18, 23–31, 35 | Contexto persistente y constitution/specify/clarify/plan/tasks/analyze/converge | AGENTS.md, [índice SDD](../spec/README.md), historial y commits previos | Ahora segmentado y trazable. Organización manual; no ejecución de Spec Kit. Archivos nuevos son consolidación posterior, no prueba retroactiva |
| 8 · `Semana8_Calidad_TDD_Refactor - Copy.pptx`, diap. 5–13, 16–23 | BDD, rojo/verde/refactor, lint, revisión, límites de cobertura | [BDD](../spec/escenarios_bdd.md), test/, check.ps1, cobertura, bitácora | Pruebas y lint aplicados, flujo completo. No afirmar TDD de toda la app; revisión cruzada final pendiente |
| 9 · `Semana9 CICD Agentic Up.pptx`, diap. 4–15, 17–27 | CI, entrega, protección, secretos, checks y revisión | [.github/workflows/ci.yml](../.github/workflows/ci.yml), artefactos y [cierre](cierre_entrega.md) | Pipeline análisis/test/build definido; build local comprobable. Release y reglas exactas de main pendientes. Docker/CD automático no exigidos para build web |
| 10 · `Semana10_MCP V4.pptx`, diap. 5–17, 23 | Host/cliente/servidor, tools/resources/prompts, API vs MCP | [mcp.md](mcp.md), operaciones reales de desarrollo | Uso documentado de servidor existente cumple la alternativa de rúbrica; no servidor propio ni MCP en runtime. Scopes efectivos pendientes |
| 11 · `Semana11_Orquestacion_A2A_A2UI.pptx`, diap. 4–22 | Orquestación, HITL/HOTL, A2A y A2UI | Decisiones humanas y límites del agente en bitácora | Orquestación y A2A/A2UI no implementados. No elegidos como bloque avanzado; no presentarlos como propios |
| 12 · `Semana12_Agent_Skills - Copy.pptx`, diap. 4–18, 21–24 | Skill, AGENTS, MCP, plugins y evaluación de activación | AGENTS.md y MCP documentados | No hay skill propio evaluado del proyecto. No elegido como bloque avanzado; usar skills del entorno no equivale a crearlo |
| 13 · `Semana13_Seguridad_Agentic.pptx`, diap. 4–21 | Secretos, prompt injection, supply chain, sandbox y hooks | [seguridad](seguridad.md), scanner, lockfile, pre-push, evidencias/hooks_cierre/ | Controles y amenazas documentados. Hook Git bloquea main/test fallido; no es hook de herramientas del agente ni protege por sí solo el remoto |
| 14 · `Semana14_Seguridad_II_Evaluacion_NUEVO.pptx`, diap. 4–8, 10, 14–20 | Autoridad mínima, checkpoints, observabilidad, evaluación y firma humana | Seguridad, bitácora, evidencias y decisiones de usuario | Cobertura parcial: no policy server/JIT, benchmark de agente, juez LLM ni SDAD completo. No acreditar permisos mínimos sin comprobarlos; tests del producto no son evals del agente |
| 15–16 · `Proyecto_Final.pdf`, pp. 3–7 | Integración, documentación, release y defensa | README, [presentación](presentacion.md), [defensa](defensa.md), [release](release_v1.0.md) | Documentos preparados; release publicado y defensa individual pendientes. No se encontraron presentaciones independientes de estas semanas |

## Núcleo y bloque avanzado según Proyecto_Final.pdf

La tabla de pp. 2–3 exige semanas 1–10 y 13–16. La p. 3 pide **al menos una**
opción avanzada, no las cuatro. El proyecto elige **hooks de calidad/seguridad**:
`pre-push` rechaza main y corta por tests fallidos; ver
[evidencia de cierre](cierre_entrega.md) y `evidencias/hooks_cierre/`.
Se comprueba fallo y corrección; no se afirma ejecución tras cada edición.
HITL, orquestación o skill propio no se acreditan como bloques adicionales.

La p. 4 exige investigación nueva aplicada con fuentes, cambios, resultados y
verificación. SQLite básico aparece en semana 6; por eso la investigación
principal es **SQLite en navegador con WASM/worker/IndexedDB, migraciones y
persistencia entre procesos**, no «usar SQLite» en general. César confirmó
que este enfoque avanzado no se vio en su clase. Fuente y evidencias en
[investigacion.md](investigacion.md); la valoración académica corresponde al profesor.

## Qué falta para afirmar cumplimiento completo

1. Verificar revisiones cruzadas propias de ambos integrantes y aportes en Git.
   El comentario asistido del [PR #5](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/5#pullrequestreview-6244441536)
   no es una aprobación del compañero al PR de César. Los estados remotos
   de documentos anteriores son fotografías fechadas, no una consulta nueva.
2. Comprobar en Settings los checks obligatorios, revisión y bypass de main,
   además del alcance efectivo de permisos de las integraciones MCP.
3. Integrar con aprobación humana y CI verde del SHA final; publicar `v1.0`
   con artefacto generado desde ese commit limpio y verificar su apertura.
4. Ensayar ambos cualquier capa y una modificación en vivo; completar escucha
   Narrador del flujo y respaldo de demo del commit entregado.

No añadir Supabase, Docker, A2A o un chatbot solo para aumentar una cuenta de
temas: no resuelven esos pendientes de entrega. Esta revisión es local; no
consultó ni modificó el estado actual de GitHub ni publicó un release.
