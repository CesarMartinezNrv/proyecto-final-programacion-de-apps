# Escenarios BDD vigentes

08/12/2026. Casos de aceptación consolidados, con Dado/Cuando/Entonces.
La [matriz de tareas](tasks.md) enlaza las pruebas existentes; no se afirma
que estos identificadores se usaron antes de implementar ni que toda prueba
automatizada cubra comprobaciones humanas.

## BDD01 · Catálogo (RF01)

**Dado** el inicio, **cuando** abro ambos catálogos y elijo Fútbol en comparación,
**entonces** encuentro tres ciudades y nueve actividades, puedo cerrar los
diálogos y la selección `football` permanece al comparar y guardar.

## BDD02 · Media y cobertura (RF02)

**Dadas** temperaturas de enero 10 y 20 y 22 faltantes en 24 años,
**cuando** agrego enero, **entonces** obtengo 15 °C y cobertura 2/24, nunca 1.25.
Con tasas válidas 2 y 4 obtengo 3 mm/día, sin rotularlo mm/mes.

## BDD03 · Importación (RF02)

**Dada** una respuesta con `YYYY13`, `-999`, null, texto y no finitos,
**cuando** importo, **entonces** excluyo el agregado anual y preservo faltantes;
lluvia/viento negativos no se usan. Unidades ajenas rechazan el conjunto.
Reimportar una ciudad válida deja 288 observaciones sin duplicados.

## BDD04 · Red y copia (RF02, RF06, RNF01)

**Dada** una copia local válida, **cuando** falla actualizar desde NASA,
**entonces** sigo consultando los doce meses con fecha, fuente y aviso de fallo.
Sin copia válida y con fallo de red, se ofrece error recuperable y reintento.

## BDD05 · Límites y desempate (RF03, RF04)

**Dados** temperatura 20, lluvia 2, viento 4 y preferencias 20–20 / 2 / 4,
**cuando** comparo, **entonces** obtengo 3/3. Con viento 4.01 obtengo 2/3 y su
razón. Empates se ordenan por mes ascendente; incompletos al final sin puntaje.

## BDD06 · Validación (RF03, RNF05)

**Dados** rango invertido, números no finitos, temperatura fuera de −60–60,
lluvia fuera de 0–1000 o viento fuera de 0–150, **cuando** intento comparar,
**entonces** se rechazan, con mensaje y sin guardar resultados incoherentes.

## BDD07 · Precisión (RF03, RF04)

**Dados** viento 4.0001 y máximo 4, **cuando** comparo,
**entonces** incumple aunque ambos textos se vean como 4; se aclara comparación
sin redondear. La presentación tiene hasta dos decimales sin ceros finales.

## BDD08 · CRUD persistente (RF01, RF05, RNF04)

**Dado** un plan válido de Fútbol con evidencia, **cuando** guardo, cierro/reabro
SQLite y edito título/notas, **entonces** conserva ID, actividad, preferencias,
mes y evidencia. Un plan `walking` anterior sigue legible. Borrar otro ID no lo afecta.

## BDD09 · Cancelación y doble clic (RF05, RNF05)

**Dado** un formulario válido, **cuando** hago dos clics rápidos en guardar,
**entonces** se crea un solo plan. **Dado** un diálogo de borrado,
**cuando** cancelo, **entonces** hay cero escrituras y el plan permanece.

## BDD10 · Respuestas obsoletas (RF03, RNF01)

**Dadas** dos consultas, **cuando** la primera termina después de la segunda,
**entonces** no reemplaza la selección nueva. Cambiar ciudad/actividad/textos
invalida comparación anterior; cerrar durante carga no notifica tras dispose.

## BDD11 · Accesibilidad y disposición (RF02, RNF02, RNF03)

**Dado** ancho 320 px y texto 200 %, **cuando** recorro consulta, catálogos y
comparación, **entonces** alcanzo controles y último mes sin desbordamientos.
Botones con nombres, foco Tab/Mayús+Tab/Enter y navegación en español; valores
textuales y párrafos separados. Semantics se activa incluso al abrir SQLite y
libera solo su propio handle. Escuchar Narrador en todo el flujo es verificación
humana adicional pendiente, no resultado de estos tests.

## BDD12 · Evidencia y migración (RF05, RNF04)

**Dado** un plan archivado, **cuando** reemplazo datos NASA y reabro la base,
**entonces** conserva medias, cobertura y puntuación originales. Migrar v1/v2→v3
conserva filas; un plan anterior sin copia lo informa sin inventarla.
Intentar cambiar mes/contexto/evidencia del mismo ID se rechaza.

## BDD13 · Fallos recuperables (RF05, RNF01)

**Dado** un fallo al guardar o un ID desaparecido, **cuando** intento editar,
**entonces** aparece error y puedo reintentar sin perder título/notas ni quedar
en Guardando. Lectura vacía y lectura fallida tienen estados distintos.

## BDD14 · Integridad de SQLite (RF05, RNF05)

**Dado** texto SQL en notas, **cuando** guardo, **entonces** se conserva como
texto. Reimportación repetida no duplica; una transacción fallida conserva el
conjunto anterior. Una versión de base superior se rechaza sin borrar datos.

## BDD15 · Flujo principal sin red (RF06)

**Dada** la copia NASA incluida, **cuando** consulto → comparo → guardo → abro
detalle → recargo → edito título/notas → cancelo borrado → elimino,
**entonces** completo el flujo con datos reales y sin depender de una descarga.
Pruebas de widgets y prueba de navegador tienen alcances distintos.
