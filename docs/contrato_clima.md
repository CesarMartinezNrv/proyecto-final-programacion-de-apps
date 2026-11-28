# Contrato para trabajar en pareja

César: rol A confirmado el 28/11/2026. Pepepancho: rol B comunicado por WhatsApp;
su aceptación y contribuciones se registrarán cuando ocurran. Usuario GitHub
indicado por él en el chat: josef3883. No se modifican sus archivos ni su autoría.

## Punto de integración

`lib/domain/climate.dart`: City, MonthlyObservation, ClimateDataset,
MonthlySummary, ClimateHistory y ClimateOrigin. Contratos en
`lib/domain/climate_repository.dart`.

`ClimateRepository.load(city, refresh: false)` entrega un ClimateHistory con
12 resúmenes ordenados por mes, copia original normalizada y procedencia.
B puede inyectar el repositorio en su ViewModel para comparar sin importar HTTP.
La consulta de A vive en `lib/presentation/history_page.dart`.

`MonthlySummary` expone temperatureC, rainMmPerDay, windMps y los conteos
temperatureYears, rainYears, windYears, expectedYears. `hasRequiredData` solo
significa que existen las tres medias, no que sean una garantía meteorológica.
B debe excluir de afinidad los meses que no cumplan ese predicado, mostrar
cobertura y conservar fecha/ID del conjunto en los planes.

`ClimateDatasetStore.read(City)` y `replace(ClimateDataset)` permiten añadir
SQLite. replace debe ser una transacción con unicidad ciudad/año/mes/período;
la validación termina antes de escribir. El store de sesión no se presenta como
SQLite ni como persistencia de planes. La copia incluida sí sobrevive a reinicios
como recurso inmutable de la aplicación. Las actualizaciones de red de sesión
necesitan el adaptador persistente de T09 para sobrevivir a reiniciar.

## Secuencia de B

1. Revisar PR #1 y ejecutar setup/check desde su cuenta, sin aprobar a ciegas.
2. Revisar este contrato; trabajar en su rama desde la base disponible.
3. T09a: esquema y adaptador SQLite, probado en la plataforma elegida.
4. T07: preferencias, validaciones y afinidad determinista con pruebas.
5. T08: comparación/detalle; T09b: CRUD, reinicio y cancelación.
6. T10: MCP/seguridad, bitácora y evidencias; revisiones cruzadas reales.

Plataforma de consulta verificada en esta rama: web. La entrega completa web o
Android se cierra con B al comprobar persistencia; un build no prueba SQLite.
Cambios al contrato se acuerdan y documentan antes de integrarlos.
