# Guion de defensa para ambos integrantes

Preparación basada en Proyecto_Final.pdf y la guía recibida. Ajustar duración
a la indicación del profesor; no se inventa un tiempo obligatorio. No leer este
documento como evidencia de un ensayo ya realizado.

## Recorrido del producto

1. Presentar el problema: comparar meses históricos para actividades en Quito,
   Guayaquil y Cuenca, con preferencias personales. Mostrar el aviso de que no
   es un pronóstico diario ni una garantía de seguridad.
2. Consultar históricos: ciudad, variable, Enero/Diciembre, unidades, cobertura
   y procedencia. Explicar que PRECTOTCORR es tasa mm/día y WS2M es m/s.
3. Comparar: elegir actividad, confirmar límites, abrir un mes y explicar cada
   punto del 0–3. Mostrar un rango invertido, corregirlo y comparar de nuevo.
   El catálogo incluye nueve actividades; las seis nuevas comparten un perfil
   inicial editable, sin umbrales deportivos atribuidos a NASA.
4. Guardar un plan de ejemplo, abrir su detalle, recargar, editar título/notas,
   cancelar borrado y después eliminar solo ese plan de prueba.
5. Explicar que el plan conserva las medias y preferencias usadas, aunque la
   copia climática se actualice. Un plan antiguo sin copia lo informa.

Usar datos incluidos si no hay red. El video anterior de César demuestra su
versión de cierre; para respaldar la versión final, grabar el recorrido del
commit entregado y comprobar que el archivo se reproduce. No anunciar una
grabación actualizada antes de producirla.

## Recorrido del proceso y del código

Investigación principal vigente: explicar motor SQLite compilado a WASM,
worker, IndexedDB y la diferencia entre recargar una página y reabrir un
proceso con el mismo origen/perfil. Mostrar write/read de 864 observaciones,
migraciones 1/2→3 y rollback. Consultar docs/investigacion.md.
Accesibilidad continúa como mejora complementaria con lectura parcial real.
El video nuevo está en evidencias/cumplimiento_20261207/demo.webm.

| Mostrar | Qué explicar | Evidencia real |
| --- | --- | --- |
| spec/README.md, constitución y spec/spec.md | Diferenciar reglas, requisitos, plan, tareas y BDD; distinguir consolidación posterior de contratos previos | e6ba77a, 21a0e82 y sus implementaciones posteriores; spec/historial/ |
| PR #4 y #5 | Autoría, dependencia, revisión cruzada y CI; abrir no es aprobar | GitHub y evidencias/verificacion_rol_b.md |
| domain/planning.dart | compareMonths, límites inclusivos, desempate y datos insuficientes | planning_test y guide_regressions_test |
| domain/climate.dart | Media por mes del calendario entre años válidos, no suma de tasas | muestra_nasa_rol_b.json y pruebas de A |
| presentation/*view_model.dart | Estado, solicitudes obsoletas y dispose | history_view_model_test, planning_resilience_test |
| data/app_database.dart | Tablas climáticas y plans, migraciones 1/2→3 | app_database_test y sqlite_climate_store_test |
| data/sqlite_plan_repository.dart | SQL parametrizado, ID estable, copia e inmutabilidad del contexto | Reapertura, fallo SQL, actualización de NASA y edición por ID |
| .github/workflows/ci.yml | SDK fijado, tests, navegador y artefactos | Run verde del commit que realmente se entrega |
| .githooks/pre-push | Bloqueo local de main y de pruebas fallidas, con corrección | Logs reales en evidencias/rol_b_hooks; protección remota por separado |
| docs/mcp.md | Operación GitHub útil, entradas/salida contrastadas y permisos observados | Lectura de PR/CI; distinguir API del navegador y no afirmar mínimo privilegio |
| docs/investigacion.md | SQLite WASM, worker, IndexedDB, migraciones y límites por origen/perfil | check-sqlite-web.ps1 y evidencia write/read en procesos separados |
| docs/investigacion_accesibilidad.md | Mejora complementaria: Semantics, etiquetas y escalado | app_accessibility_test; escucha humana completa pendiente |

## Preguntas para ensayar por separado

- ¿Por qué null y -999 no se convierten en cero? Porque faltante no es una
  observación favorable; afecta cobertura y puede impedir clasificar.
- ¿Por qué 3/3 no equivale a probabilidad? Es el conteo de preferencias
  satisfechas por medias históricas, sin modelo de pronóstico.
- ¿Qué evita duplicados? Claves únicas ciudad/período y dataset/año/mes;
  replace valida y escribe metadatos/observaciones en una transacción.
- ¿Qué pasa si una escritura falla a mitad? Rollback conserva el conjunto o
  plan anterior; las vistas muestran error recuperable sin perder el formulario.
- ¿Qué conserva el reinicio? SQLite del mismo origen y perfil. Borrar datos del
  sitio puede borrarlo; no hay sincronización ni copia de seguridad remota.
- ¿Qué cambia al editar un plan? Título y notas. Contexto, preferencias y copia
  permanecen; otra comparación produce otro plan con ID propio.
- ¿Por qué MVVM/capas? Las vistas no hacen SQL/HTTP ni calculan afinidad;
  los contratos permiten probar lógica, coordinación y persistencia por separado.
- ¿Por qué los tests no prueban toda la accesibilidad? Las etiquetas, orden y
  layout automatizados ayudan, pero no sustituyen escuchar Narrador con Chrome.
- ¿Qué diferencia este proceso de aceptar código a ciegas? Criterios previos,
  casos rojos reales, lectura de errores, pruebas de integración, revisión y
  declaración explícita de lo que sigue sin verificación humana.

Para una modificación en vivo, escoger una regla pequeña, anticipar qué prueba
de límite debe cambiar, ejecutar el caso y explicar el resultado. No cambiar
unidades NASA ni presentar umbrales de preferencias como límites de seguridad.

## Cierre que debe comprobar el equipo

Revisiones cruzadas reales e integración acordada; CI del commit final; ensayo
individual de cualquier capa; repetición de Narrador y novedad de investigación;
presentación y video con resultados reales; tag/release v1.0 con artefacto y
apertura desde instalación limpia. Este guion prepara la defensa, no acredita
que esas actividades ya ocurrieron.
