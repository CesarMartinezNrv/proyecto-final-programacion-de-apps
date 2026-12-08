# Cómo funciona AireLibre Ecuador

## Qué problema resuelve

Ayuda a comparar qué meses han tenido condiciones históricas más cercanas a
tus preferencias para caminar, ciclismo recreativo, picnic, correr, senderismo,
fútbol, baloncesto, tenis o voleibol en Quito, Guayaquil
y Cuenca. No predice el tiempo del día de una salida.

## Ejecutar

Desde la carpeta del repositorio, con Flutter 3.47.1 y PowerShell 7:

```powershell
pwsh -File scripts/flutter.ps1 pub get --enforce-lockfile
pwsh -File scripts/setup-sqlite.ps1
pwsh -File scripts/flutter.ps1 run -d chrome --web-port 8080
```

Para el build compilado:

```powershell
python -m http.server 8765 --bind 127.0.0.1 --directory build/web
```

Abrir http://127.0.0.1:8765. Mantener dirección, puerto y perfil de navegador
para recuperar los mismos planes. No abrir index.html como file://.

## Recorrido por el programa

1. **Consultar históricos**: elegir ciudad y variable. Cada mes muestra media,
   unidades y cobertura. La fuente y fecha están visibles. La consulta comienza
   con SQLite si tiene datos; en caso contrario importa la copia NASA incluida.
2. **Actualizar desde NASA**: consulta la API real. Solo reemplaza datos después
   de validar toda la respuesta. Si falla, conserva la copia con un aviso.
3. **Comparar meses**: elegir ciudad y actividad, editar temperaturas mínima y
   máxima, lluvia máxima en mm/día y viento máximo en m/s. Comparar aplica
   exactamente esos valores y presenta los meses ordenados.
4. Expandir un mes: leer qué cumple, qué no, valores, umbrales y cobertura.
5. **Guardar plan**: escribir título y notas; confirmar Guardar cambios.
6. **Mis planes**: abrir Ver detalle, editar título/notas o eliminar.
   Cancelar el diálogo de eliminación conserva el registro.
7. Recargar el navegador: SQLite conserva los planes del mismo origen y perfil.

Los formularios aceptan coma o punto decimal. Los valores iniciales de cada
actividad son ejemplos editables. Para cambiar ciudad, actividad o preferencias
o mes de un plan, crear otro desde una nueva comparación. El detalle conserva
las medias, cobertura, puntuación y procedencia originales aunque NASA se actualice.
Los planes antiguos sin esa copia lo indican; no se rellenan con datos actuales.
Los borradores de preferencias por actividad se conservan mientras está abierta
la pantalla. Editar la selección o el texto retira los resultados hasta comparar de nuevo.

## Cómo se calculan los históricos

NASA entrega T2M (°C), PRECTOTCORR (mm/día) y WS2M (m/s), mes a mes entre 2001
y 2024. Hay 24 años × 12 meses = 288 observaciones por ciudad. Para cada enero
se promedian los eneros válidos de esos años; igual para los demás meses.
Cada año válido pesa lo mismo. Se excluyen los agregados YYYY13.

Por ejemplo, si solo dos eneros tienen temperatura válida de 10 y 20 °C,
el resultado es (10+20)/2 = 15 °C, con cobertura 2/24. Los 22 faltantes no se
convierten en cero. -999, null y valores no finitos son faltantes.
Una lluvia de 3 mm/día sigue siendo una tasa: no se presenta como 3 mm/mes.

## Cómo se decide el orden de los meses

Cada mes puede cumplir tres preferencias:

| Preferencia | Regla | Puntaje |
| --- | --- | --- |
| Temperatura | mínima ≤ media histórica ≤ máxima | 1 si cumple |
| Lluvia | media histórica ≤ máximo | 1 si cumple |
| Viento | media histórica ≤ máximo | 1 si cumple |

Ejemplo didáctico, no medición NASA: con preferencias 18–26 °C, 3 mm/día y
4 m/s, un mes con 22 °C, 2 mm/día y 5 m/s cumple temperatura y lluvia: 2/3.
No significa 67 % de probabilidad de buen clima. Se ordena por puntaje
descendente y, ante empate, por número del mes. Si falta una variable no se
clasifica. Las reglas y las razones usan la precisión original; 4.0001 m/s
no se muestra como 4.00 si el máximo es 4 m/s. Se conserva la cobertura parcial.

La función `compareMonths` en `lib/domain/planning.dart` hace este cálculo
sin Flutter, red ni SQLite. Esto permite probar límites y empates directamente.

## Qué hace cada parte del código

| Archivo/capa | Responsabilidad |
| --- | --- |
| lib/main.dart | Abre SQLite y conecta repositorios con la interfaz |
| lib/domain/climate.dart | Ciudad, observaciones y promedios mensuales |
| lib/domain/planning.dart | Actividades, preferencias, afinidad, planes y contrato |
| lib/data/nasa_api.dart | Petición HTTP con timeout al endpoint NASA |
| lib/data/nasa_parser.dart | Valida unidades, período, datos y procedencia |
| lib/data/climate_repository_impl.dart | Decide usar SQLite, copia incluida o actualización |
| lib/data/app_database.dart | Esquema SQLite y migraciones de versiones 1/2 a 3 |
| lib/data/sqlite_climate_dataset_store.dart | Importación atómica de históricos; aporte de B |
| lib/data/sqlite_plan_repository.dart | Crear, listar, actualizar y borrar con parámetros |
| lib/presentation/*view_model.dart | Estado asíncrono y conexión con las reglas |
| lib/presentation/*page.dart | Pantallas, formularios y navegación |

MVVM significa que la vista muestra y recibe acciones; el ViewModel prepara
estado y resultados; el modelo de dominio representa y valida el problema.
Un repositorio es el contrato para acceder a datos: las vistas no escriben SQL.

## Qué demuestra la calidad

```powershell
pwsh -File scripts/check.ps1 -Build
pwsh -File scripts/check-sqlite-web.ps1
pwsh -File scripts/prove-hook.ps1
```

El primer comando revisa hashes, formato, análisis, pruebas/cobertura y build.
El segundo usa dos procesos de Chrome con el mismo perfil descartable: uno
escribe y otro lee, además de comprobar transacciones y CRUD de planes.
El tercero demuestra bloqueo de main y de una prueba fallida en una copia;
después comprueba que la corrección deja pasar el control.

Pruebas clave: `planning_test.dart` (límites, empates, faltantes),
`app_database_test.dart` (persistencia real, ID, SQL como texto y migración),
`planning_flow_test.dart` (flujo de pantallas), `sqlite_climate_store_test.dart`
(rollback y procedencia), más las pruebas climáticas y de accesibilidad de A.
`guide_regressions_test.dart` verifica que actualizar NASA y reabrir no cambie
el plan; `planning_resilience_test.dart` prueba errores, respuestas atrasadas y
texto grande. Estas comprobaciones no acreditan que Narrador lea correctamente.

## Guion para explicar en la defensa

1. Mostrar el problema, las tres ciudades y las nueve actividades.
2. Recorrer consulta → comparación → explicación → guardar → Mis planes.
3. Recargar, abrir el plan, editarlo y cancelar una eliminación.
4. Abrir `compareMonths`: explicar las tres condiciones y el desempate.
5. Abrir `AppDatabase`: explicar por qué la migración añade planes y conserva
   históricos; mostrar el test de actualización de versión.
6. Mostrar spec/BDD, un PR real con revisión, CI y evidencias del hook.
7. Explicar MCP de desarrollo y la investigación de accesibilidad.

Preguntas para ensayar: ¿por qué -999 no es cero?, ¿por qué mm/día no es mm/mes?,
¿por qué no es un pronóstico?, ¿qué pasa sin red?, ¿qué conserva SQLite?,
¿cómo evito que editar cambie el plan incorrecto?, ¿qué comprueba una prueba
y qué necesita revisión humana? Ambos integrantes deben poder responder.
