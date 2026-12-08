# Especificación vigente · AireLibre Ecuador

Consolidación del 08/12/2026, sin ampliar el producto. Define **qué** se acepta.
La [constitución](../.specify/memory/constitution.md) fija reglas permanentes;
el [plan](plan.md) explica cómo se implementan. Los contratos anteriores y su
cronología se conservan completos en [historial](historial/20261208-spec-anterior.md).
Esta reorganización no sustituye evidencia de especificación previa en Git.

## Problema y límites

Comparar meses históricos de tres ciudades ecuatorianas según preferencias
personales y conservar planes con la evidencia usada. Plataforma validada: web.
Adaptador Android disponible, APK sin validar. Sin autenticación ni backend
propio; copia real incluida para demo sin red. No es pronóstico diario,
probabilidad de éxito ni consejo de seguridad deportiva.

## Requisitos funcionales

| ID | Comportamiento y aceptación | Escenarios |
| --- | --- | --- |
| RF01 | Elegir Quito, Guayaquil o Cuenca y una de nueve actividades; catálogos completos y selección conservada al guardar | BDD01, BDD08 |
| RF02 | Doce resúmenes mensuales con valores, unidades, período, fuente, fecha y cobertura por variable; alternativa textual del gráfico | BDD02–BDD04, BDD11 |
| RF03 | Preferencias editables de temperatura, lluvia y viento; orden determinista e invalidación al cambiar entradas | BDD05–BDD07, BDD10 |
| RF04 | Explicar cumplimiento con valores y límites; datos insuficientes sin puntuación, sin probabilidades inventadas | BDD05–BDD07 |
| RF05 | Crear, listar, abrir, editar título/notas y eliminar planes persistentes; contexto y evidencia inmutables | BDD08, BDD09, BDD12–BDD14 |
| RF06 | Consulta → comparación → creación → lectura → edición → borrado con datos NASA incluidos sin requerir red | BDD04, BDD15 |

Actividades: caminar (`walking`), ciclismo recreativo (`cycling`), picnic,
correr, senderismo, fútbol, baloncesto, tenis y voleibol. Conservar identificadores
originales de planes ya guardados.

## Datos y cálculo

- Período 2001–2024, 24 años. Puntos de consulta: Quito (-0.1807, -78.4678),
  Guayaquil (-2.1894, -79.8891), Cuenca (-2.9006, -79.0045). No son estaciones;
  conservar también coordenadas de rejilla devueltas por NASA.
- NASA POWER mensual, comunidad AG: `T2M` en C (mostrar °C), `PRECTOTCORR`
  en mm/day (mm/día), `WS2M` en m/s. Conservar originales, URL, fecha UTC,
  versión y hashes. Detalles en [API](../docs/api.md).
- Media de cada mes del calendario entre años válidos, cada año con igual peso.
  No sumar tasas como lluvia total ni ponderar por días. Excluir `YYYY13`.
  Cobertura independiente por variable: años válidos / 24.
- `-999`, null, texto y no finitos son faltantes; lluvia/viento negativos también.
  No convertirlos en cero. Unidades/estructura ajenas al contrato se rechazan.
  Si falta una media requerida, el mes no recibe puntuación.
- Importación atómica por ciudad/período sin duplicados: 288 observaciones por
  ciudad, 864 para las tres. Fallos conservan la versión válida anterior.
- Carga inicial local; actualización explícita desde NASA. Fallos de red o
  escritura conservan copia disponible con aviso; sin copia válida, error y
  reintento. No anunciar actualización exitosa cuando falló.

## Preferencias y afinidad

Temperaturas finitas entre −60 y 60 °C, mínimo ≤ máximo. Lluvia máxima
0–1000 mm/día; viento máximo 0–150 m/s. Son límites de entrada.
Perfiles iniciales editables: caminar 15–26 °C / 3 mm/día / 5 m/s;
ciclismo 16–28 / 2 / 4; picnic 18–28 / 1 / 3. Las seis actividades nuevas
comparten el perfil de caminar; no son recomendaciones deportivas de NASA.

`affinity-v1`: un punto por temperatura en rango inclusivo, uno por lluvia
≤ máximo y uno por viento ≤ máximo. Orden por puntuación descendente (0–3),
empate por mes ascendente; incompletos al final sin puntuación.
Mismos datos/preferencias producen el mismo orden.

Mostrar mediciones y preferencias con máximo dos decimales, sin ceros finales.
Cálculo y persistencia conservan precisión original. Si el redondeo oculta un
incumplimiento, explicar que se compara sin redondear.

## Planes y persistencia

Conservar ID, título recortado de 1–100 caracteres, notas hasta 2000, ciudad,
actividad, mes 1–12, preferencias, ID del conjunto, fecha de descarga, versión
de reglas y copia de medias, cobertura, puntuación, período, URL, versión API
y coordenadas. Crear exige evidencia válida y coherente.

Solo se editan título y notas; otro mes/ciudad/actividad/preferencias exige
crear otro plan desde su comparación. Actualizar NASA no altera lo archivado.
SQLite v3 migra v1/v2 conservando datos; planes antiguos sin `evidence_json`
se identifican sin inventar mediciones actuales. Rechazar versiones superiores
sin borrar datos.

Cancelar borrado no escribe; borrar afecta solo al ID elegido. Doble clic al
guardar no duplica. Fallos permiten reintentar y mantienen el formulario.
Entradas como SQL se almacenan como texto.

## Requisitos no funcionales

| ID | Criterio verificable | Aceptación |
| --- | --- | --- |
| RNF01 | Estados carga, listo, vacío y error diferenciados; descartar respuestas obsoletas y posteriores a dispose | BDD04, BDD10, BDD13 |
| RNF02 | A 320 px y texto 200 %, desplazamiento y controles disponibles; no depender solo del color | BDD11 |
| RNF03 | Español, encabezados y párrafos separados; controles con nombre, foco Tab/Mayús+Tab y Enter | BDD11 |
| RNF04 | Persistir al cerrar/reabrir con mismo origen, puerto y perfil; documentar límites del navegador y borrado del sitio | BDD08, BDD12 |
| RNF05 | Sin secretos/datos personales; validar entradas y parametrizar SQL | BDD06, BDD09, BDD14 y plan de seguridad |
| RNF06 | Formato, análisis, pruebas y build con SDK acordado; hooks y CI del commit entregado | tasks.md / analysis.md |

No se ha fijado objetivo numérico de latencia ni SLA. Escucha completa con
Narrador pendiente: Semantics no sustituye audio humano. La portada sí tiene
confirmación humana registrada.

## Presentación ya acordada

Estilo naturaleza/aventura: verde oscuro, crema, acentos cálidos y paisaje;
iconos con texto, escritorio en columnas y móvil apilado. Inicio con catálogos
desplazables de ciudades/actividades, sin indicador de calendario. Eslogan:
«Tu próxima salida, con menos imprevistos. Descubre cuándo disfrutar de tus
actividades favoritas y prepara tu próxima aventura al aire libre.»

En resultados conservar razones, errores y avisos de datos insuficientes;
procedencia detallada en históricos y planes. Separar ciudad/actividad del
título del plan con 24 px. No añadir Tab a párrafos estáticos ni roles falsos.

## Verificación

[BDD](escenarios_bdd.md) → [tareas y pruebas](tasks.md) → [análisis](analysis.md).
Decisiones sustituidas en [clarificaciones](clarifications.md).
Contraste con [teoría del curso](../docs/cobertura_teoria.md).
