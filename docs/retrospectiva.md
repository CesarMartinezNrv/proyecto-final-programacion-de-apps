# Retrospectiva

## Qué funcionó

El contrato ClimateDatasetStore permitió integrar la persistencia de josef3883
sin modificar el parser ni los gráficos de César. Las reglas simples y las
razones visibles mantienen el resultado verificable. Una copia NASA real
incluida permite demostrar el flujo sin depender de una consulta en vivo.

## Qué corregimos

La copia local estaba desactualizada respecto al avance de B. Consultar GitHub
antes del cierre evitó reemplazar su trabajo: se conservó su esquema y se
añadió migración 1→2. El flujo automatizado descubrió una devolución de Future
desde setState al volver de edición; las pruebas aisladas de dominio no
habrían detectado ese fallo de interfaz.

## Aportes y alcance

César: consulta climática, datos, pruebas y accesibilidad de A.
josef3883: AppDatabase, almacenamiento climático SQLite y evidencias de T09a.
Cierre del 06/12: comparación y planes con ayuda de Codex a petición de César,
integrando ambas ramas. No se fabrican revisiones ni aportes individuales.
Se mantuvo el alcance original; sin login, mapas, pagos o chatbot.

## Límites y próximos pasos

El navegador puede borrar almacenamiento; no hay sincronización ni backups.
El plan nuevo conserva la copia de medias, cobertura y procedencia utilizadas;
no se archivan todos los conjuntos NASA. La migración v3 conserva planes
antiguos sin inventar una copia que no tenían y los identifica en su detalle.
Falta resolver y verificar humanamente el hallazgo de Narrador registrado por B;
las pruebas de accesibilidad de A no lo cierran. APK no validado.
La revisión cruzada, release en main y defensa requieren participación real de
los integrantes. Mejoraría la entrega una exportación de planes y una validación
con lector de pantalla, previa nueva especificación del alcance.
