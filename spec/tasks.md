# Tareas y trazabilidad

08/12/2026. Inventario del estado implementado y del cierre pendiente. Estos
IDs documentales no sustituyen los T03–T09 históricos ni atribuyen nueva autoría.
«Implementado» significa código/prueba local, no aprobación ni release.

| ID | Trabajo / requisitos | Depende de | Evidencia existente | Estado |
| --- | --- | --- | --- | --- |
| T001 | Catálogos, ciudades, actividades · RF01 | — | `activities_test.dart`, `home_catalog_test.dart` · BDD01 | Implementado |
| T002 | Parser, medias, unidades, cobertura · RF02 | — | `nasa_parser_test.dart`, `climate_repository_test.dart` · BDD02–BDD03 | Implementado |
| T003 | Copia local, actualización, errores · RF02, RF06, RNF01 | T002 | `climate_repository_test.dart`, `history_page_test.dart` · BDD04 | Implementado |
| T004 | Validación y afinidad explicable · RF03–RF04, RNF05 | T001, T002 | `planning_test.dart`, `guide_regressions_test.dart` · BDD05–BDD07 | Implementado |
| T005 | SQLite, migraciones, snapshot y CRUD · RF05, RNF04–RNF05 | T002, T004 | `app_database_test.dart`, `sqlite_climate_store_test.dart`, `guide_regressions_test.dart` · BDD08, BDD12, BDD14 | Implementado |
| T006 | Estado, invalidación y recuperación · RF03, RF05, RNF01 | T003–T005 | `history_view_model_test.dart`, `planning_resilience_test.dart` · BDD09–BDD10, BDD13 | Implementado |
| T007 | Disposición y semántica · RNF02–RNF03 | T001, T006 | `app_accessibility_test.dart`, `history_page_test.dart`, `home_catalog_test.dart`, `activities_test.dart` · BDD11 | Automático implementado; escucha completa pendiente |
| T008 | Flujo completo · RF06 | T003–T007 | `planning_flow_test.dart`; evidencias/cumplimiento_20261207/ · BDD15 | Implementado; evidencia de navegador anterior |
| T009 | Gate, hook y CI · RNF06 | T008 | scripts/check.ps1, .githooks/pre-push, .github/workflows/ci.yml; evidencias/hooks_cierre/ | Implementado; CI final remoto por verificar |
| T010 | Seguridad y MCP · RNF05 | — | docs/seguridad.md, docs/mcp.md, scripts/audit_secrets.py | Documentado; permisos efectivos pendientes |
| T011 | Investigación aplicada | T005 | docs/investigacion.md; scripts/check-sqlite-web.ps1; evidencias/de SQLite referidas allí | Implementada; novedad confirmada por César |
| T012 | Separar SDD y contrastar teoría | T001–T011 | spec/, .specify/memory/constitution.md, docs/cobertura_teoria.md; evidencias/reorganizacion_sdd_20261208.md | Completado y verificado localmente |
| T013 | Revisión cruzada, reglas main e integración | T009, T010 | Revisión humana en PR y Settings; no basta un documento | Pendiente de verificar para cierre |
| T014 | Release final y defensa | T013 | Tag v1.0 + artefacto del commit integrado; ensayo individual | Pendiente |

Los nombres de test se resuelven en [test/](../test/). Hay evidencia adicional
en [cierre de entrega](../docs/cierre_entrega.md); los resultados fechados no
certifican commits posteriores. Esta revisión registra su propia ejecución
en [analysis.md](analysis.md). El plan no incorpora funcionalidades nuevas.
