# Analyze y Converge · revisión del 08/12/2026

## Consistencia

| Hallazgo | Resolución documental |
| --- | --- |
| RF01 inicial decía tres actividades y la ampliación nueve | spec vigente fija nueve; historial completo conserva secuencia |
| Primer cierre permitía editar mes y no archivaba mediciones | spec vigente usa v3: solo título/notas y evidencia inmutable |
| Revisión de B pedía precisión completa, ajuste posterior dos decimales | Mostrar hasta dos decimales; calcular/guardar originales y explicar límites ocultos |
| Constitución, requisitos, diseño y cambios mezclados | Constitución separada; spec, aclaraciones, plan, tareas y BDD enlazados |
| Guion aún atribuía investigación principal a Semantics | Actualizar a SQLite web; accesibilidad complementaria |
| Un índice SDD podía sugerir uso de Spec Kit | Se declara organización manual y fecha real |

Los RF01–RF06 tienen escenarios y pruebas en [tasks.md](tasks.md). Los RNF
remiten a controles y casos, sin inventar mediciones de rendimiento. La revisión
de [teoría](../docs/cobertura_teoria.md) identifica temas cubiertos y límites.

## Lo que esta reorganización no demuestra

- No transforma documentación posterior en especificación previa. Revisar
  `git show e6ba77a:spec/spec.md` y `git show 21a0e82:spec/spec.md` y comparar
  con commits de implementación posteriores; el archivo archivado conserva
  también la cronología que ya estaba escrita.
- No acredita TDD para cada función. Hay casos reales registrados en bitácora;
  tener tests hoy no prueba que se escribieron primero.
- No sustituye revisión cruzada, comprensión individual, permisos efectivos,
  configuración remota de main, CI del SHA final ni release publicado.
- Las decisiones históricas contradictorias quedan etiquetadas como sustituidas,
  no como contratos simultáneamente vigentes.

## Validación de esta revisión

Verificado localmente: archivo histórico idéntico byte a byte al blob
`8c22537:spec/spec.md`; enlaces de nueve documentos, quince escenarios y doce
requisitos; referencias de tests existentes. `scripts/check.ps1 -Build` terminó
con salida 0: 59 pruebas, formato sin cambios, análisis sin incidencias, hashes
NASA, worker SQLite y compilación web. Cobertura: 1224/1262 líneas (96,99 %).
El build emitió una advertencia de fuente CupertinoIcons; no se modificaron
dependencias ni código para esta reorganización.

Las tres pruebas del escáner pasaron; escaneo de 445 blobs históricos y 241
archivos de trabajo: cero hallazgos de los patrones comprobados. No certifica
ausencia absoluta de secretos. Resultados y límites en
[evidencia de esta revisión](../evidencias/reorganizacion_sdd_20261208.md).
`git diff --check` sin errores. No se hizo push, merge ni publicación.

Para cerrar la entrega completa, resolver T013/T014 y la escucha humana de T007.
El [cierre anterior](../docs/cierre_entrega.md) conserva resultados y estados
fechados; no es una lectura remota actualizada en esta revisión local.
