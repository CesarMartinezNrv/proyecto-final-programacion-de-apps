# Fuente y contrato de datos

Fuente: [NASA POWER](https://power.larc.nasa.gov/), datos meteorológicos MERRA-2.
La app no tiene backend ni claves API. GET HTTPS al servicio mensual oficial:

`https://power.larc.nasa.gov/api/temporal/monthly/point`

Parámetros: `parameters=T2M,PRECTOTCORR,WS2M`, `community=AG`, `start=2001`,
`end=2024`, `format=JSON`, y coordenadas de la ciudad.

| Ciudad | Latitud | Longitud |
| --- | ---: | ---: |
| Quito | -0.1807 | -78.4678 |
| Guayaquil | -2.1894 | -79.8891 |
| Cuenca | -2.9006 | -79.0045 |

Son puntos representativos de consulta, no una estación ni una excursión. Las
coordenadas de `geometry` son las devueltas por NASA, redondeadas; **no se ha
deducido de ellas el centro de celda de la rejilla**. Los campos internos
gridLatitude/gridLongitude conservan esas coordenadas devueltas.

## Respuesta y limpieza

`header` contiene período, fill_value y versión; `parameters` define unidades;
`properties.parameter` contiene mapas por variable con claves YYYYMM.

| Campo | Unidad comprobada en las tres descargas | Tratamiento |
| --- | --- | --- |
| T2M | C | Temperatura a 2 m, media mensual |
| PRECTOTCORR | mm/day | Tasa media diaria de precipitación, **no mm/mes** |
| WS2M | m/s | Velocidad del viento a 2 m, media mensual |

El parser exige las unidades acordadas y el período exacto. Normaliza -999,
fill_value, null, texto y no finitos como faltantes; lluvia/viento negativos
también son faltantes. Rechaza estructura, punto o fecha inválidos; ignora YYYY13
(agregado anual). Genera 24 × 12 registros únicos, incluso cuando falten valores.

## Resúmenes y cobertura

Para cada mes del calendario calcula por separado la media de los años válidos:
`sum(valores válidos) / número de años válidos`. Cada año pesa igual. No es una
media diaria ponderada por días ni una suma de lluvia. Devuelve null si no hay
valores. Expone conteo válido / 24 por variable. Ver [contrato](contrato_clima.md).

La copia incluida contiene 864 filas ciudad/año/mes y 2592 valores mensuales
válidos (tres variables). Las claves anuales no forman parte de esos conteos.

## Procedencia, repetición y fallos

`assets/nasa/*.json` conserva bytes originales. `manifest.json` contiene URL,
fecha UTC, versión, punto solicitado/devuelto y SHA-256. Los archivos tienen
atributo Git `-text` para no alterar huellas entre Windows/Linux.
`scripts/verify-data.ps1` verifica integridad y cobertura en local y CI.

Para renovar las tres copias: `python scripts/download_nasa.py`; revisar diff,
manifest, unidades, créditos y pruebas antes de hacer commit. No ejecutar para
probar: los tests usan las copias versionadas, sin depender de disponibilidad NASA.

Carga inicial local sin red. Actualizar usa HTTP con timeout de 20 s, valida
status/JSON/unidades antes de reemplazar el conjunto persistente. Repetir importa
por reemplazo, no acumulación. Un error conserva la copia y muestra aviso y fecha.
Sin copia válida muestra error recuperable. La composición de entrega usa
SqliteClimateDatasetStore de T09a de B: las actualizaciones válidas sobreviven
reinicio en el mismo origen/perfil del navegador. MemoryClimateDatasetStore
se conserva como sustituto de pruebas, sin prometer persistencia.

Los planes tienen una copia de las medias, cobertura y procedencia usadas;
actualizar esta fuente no sustituye esa copia. Esquema/migraciones v3 en
docs/arquitectura.md y evidencia de dos procesos Chrome en
evidencias/rol_b_20261206/sqlite-web-v3-user.json.

## Créditos y referencias

Datos obtenidos del proyecto NASA POWER, financiado por NASA Applied Sciences,
con meteorología MERRA-2. NASA no avala las reglas de afinidad del producto.
La licencia MIT del repositorio corresponde al código original, no se presenta
como una relicencia de datos NASA.

- [Servicio mensual y anual](https://power.larc.nasa.gov/docs/services/api/temporal/monthly/).
- [Preguntas sobre datos y unidades](https://power.larc.nasa.gov/docs/faqs/data/).
- [NASA POWER](https://power.larc.nasa.gov/).

Verificación independiente de enero de Quito en evidencias/rol_a.md. El estudiante
debe reproducirla y comprobar su interpretación antes de defenderla.
