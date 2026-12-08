# Evidencia del rol A · 28 de noviembre de 2026

Asistencia: Codex basado en GPT-6, sin identificador de variante expuesto.
César confirmó rol A. No se sustituyen aportes ni revisión de B.

## Implementado y probado localmente

| Paquete | Resultado | Límite de cierre |
| --- | --- | --- |
| T03 | Parser NASA, tres descargas, normalización, resúmenes, cobertura, procedencia e importación por reemplazo | Adaptador SQLite y transacción dependen de T09a de B |
| T04 | Ciudad, ViewModel, gráficos, texto, carga/error/vacío/reintento y fallback | Revisión y contraste independiente por B pendientes |
| T05 | CI, integridad de datos, artefacto y demostración del pre-push | Estado remoto vigente en Actions; configuración administrativa requiere permiso |
| T06 | Investigación aplicada, fuentes, semántica, contraste/objetivos/escalado | Lector humano y confirmación de novedad pendientes |

No se declara el proyecto completo ni las tareas integradas a main. Propuesta y
contrato tienen desarrollo verificable; acuerdos/revisión humana siguen abiertos.

## TDD y calidad

Tres pruebas escritas antes del parser fallaron con UnimplementedError «Parser
pendiente del ciclo TDD». Tras implementar pasaron ocho de parser/repositorio.
Después se añadieron pruebas de ViewModel e interfaz.

Comando final: `pwsh -File scripts/check.ps1 -Build`.

- SHA-256 y cobertura de las tres respuestas: correctos.
- Formato y análisis: sin problemas.
- 17 pruebas: datos, HTTP, timeout, caché/fallback, concurrencia/dispose,
  navegación, consulta con datos reales, errores y accesibilidad.
- Cobertura local con Dart 3.13.1: 326/333 líneas (97.90%); mide fuentes cargadas por los tests,
  no garantiza corrección ni incluye toda futura funcionalidad.
- Build web release con motor local y fuentes incluidas. Aviso no bloqueante de
  CupertinoIcons, no utilizada por esta consulta.
- Navegador: copia local y actualización HTTPS real exitosa; valores y cobertura
  observados en árbol accesible y pantalla. No acredita CRUD ni SQLite.

## Muestra recalculada con herramienta independiente

Python Decimal sobre assets/nasa/quito.json, sin llamar al agregador Dart:
suma de enero 2001–2024 dividida por 24.

| Variable | Suma de 24 valores mensuales | Media esperada | Pantalla |
| --- | ---: | ---: | ---: |
| T2M | 413.69 | 17.2370833333 C | 17.24 °C |
| PRECTOTCORR | 111.17 | 4.6320833333 mm/day | 4.63 mm/día |
| WS2M | 43.45 | 1.8104166667 m/s | 1.81 m/s |

La suma de tasas no representa precipitación total. Cálculo del agente con otra
herramienta: **no es verificación manual humana**. B debe reproducir una muestra.

## Hook sin enviar a un remoto

`pwsh -File scripts/prove-hook.ps1` copia fuentes a build/hook-proof-UUID y pasa
referencias a la entrada del hook real. No ejecuta git push.

1. Destino main: salida 1, bloqueo antes de ejecutar pruebas.
2. Test temporal con expect(1, 2), formateado: análisis pasa, prueba falla,
   salida 1. El script exige Expected 2 / Actual 1 en el log.
3. Se retira solo ese archivo: pruebas pasan, salida 0.

Logs: [main-blocked](hooks/main-blocked.txt), [test-blocked](hooks/test-blocked.txt)
y [test-corrected](hooks/test-corrected.txt). Solo se sustituyó la ruta de la copia
por `<copia-descartable>`. La demostración se repitió con el wrapper del SDK
correcto y 17 tests; esos son los logs conservados aquí.

La primera sonda falló por formato antes de la aserción. No se contó como
evidencia de fallo de test; se formateó y se comprobó el motivo al repetir.

La primera CI remota detectó Dart global 3.12.2 frente a 3.13.1 de Flutter.
Se corrigió con scripts/dart.ps1 y comprobación de versiones; se reformatearon
cuatro archivos con el SDK acordado. El cambio de líneas de formato explica la
diferencia del reporte anterior (322/329, 97.87%); no se añadieron tests para inflarlo.

## Controles remotos observados

GET público de main: protected=true, check «Calidad y pruebas» requerido y
enforcement_level=everyone. PR #1 observado abierto sin integrar. El conector
devolvió 403 al consultar permisos del compañero; no demuestra que no sea
colaborador. No se modificaron accesos. Aprobación y configuración administrativa
completa corresponden a personas autorizadas; no se elude protección.

PR de consulta: [#2](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/2),
base temporal codex/preparacion-inicial; revisión solicitada a josef3883. Primero
se revisa/integra #1; después se actualiza rama y base a main.

[CI del push e255af7](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/actions/runs/46191875276):
success, artefactos airelibre-web y cobertura generados. El estado vigente de
nuevos commits y del PR se consulta en Checks; no se atribuye aprobación humana
a una ejecución de Actions.

## Material del profesor contrastado

Proyecto_Final.pdf: núcleo/bloque avanzado pp. 2–3; ciclo/investigación p. 4;
repositorio/IA p. 5; rúbrica y lista pp. 6–7. No se sube el PDF privado.

Semana 4 REST pp. 14–20; semana 5 arquitectura diap. 13–21 y participación 5;
semana 6 estado diap. 5–14; semana 8 BDD/TDD/refactor diap. 5–13 y 20–23;
semana 9 CI diap. 11–15 y 23–29. Son referencias, no acreditan comprensión humana.

## Para cerrar con el compañero

Revisar PR #1 y consulta, recalcular muestra, probar lector, conectar el adaptador
SQLite con transacción/idempotencia, cerrar plataforma y probar reinicio.
Integración, defensa y revisiones son compartidas; no se marca aceptación sin ellas.
