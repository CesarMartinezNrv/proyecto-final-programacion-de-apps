Completa AireLibre Ecuador: consulta de históricos NASA POWER 2001–2024 de
Quito, Guayaquil y Cuenca, nueve actividades y preferencias editables,
comparación explicada de meses y CRUD de planes persistentes.

Conserva la base SQLite de josef3883 y sus correcciones del PR #5. El esquema
v3 migra desde v1/v2 sin borrar históricos o planes. Cada plan nuevo conserva
sus valores, cobertura, reglas y procedencia originales. Actualizar NASA no
modifica esa copia. Los planes antiguos sin copia se identifican como tales.

El cierre añade investigación sobre SQLite WASM/IndexedDB y pruebas entre
procesos, escáner de secretos del historial en CI, guía de revisión del PR #3,
presentación actualizada y preparación reproducible del ZIP de entrega.
Conserva los ajustes previos solicitados de catálogos y formato numérico, sin
alterar puntuaciones ni precisión persistida.

Validación local del 07/12/2026:

- Gate `scripts/check.ps1 -Build` correcto: 59 pruebas, formato/análisis,
  integridad NASA, worker y build web. Cobertura 1224/1262 líneas (96,99 %).
- Sonda SQLite con procesos Chrome distintos: write/read PASS, 864
  observaciones, esquema 3, planes y comparación archivada PASS.
- ZIP extraído en carpeta independiente: comparar, guardar, consultar,
  recargar, editar, cancelar borrado y eliminar, sin errores de página.
- Video nuevo sin narración, decodificado en Chrome; presentación validada.
- Tres pruebas del escáner y cero coincidencias dentro del alcance documentado.

Evidencias: `evidencias/cumplimiento_20261207/`. Los resultados identifican HEAD
base más cambios locales. Consultar Checks del SHA nuevo después del push;
los verdes anteriores no validan la configuración nueva.

Aportes y asistencia declarados en la bitácora. La revisión del agente no
sustituye la revisión humana. Requiere revisión del compañero antes de main.
Faltan verificación administrativa de permisos/reglas, recorrido auditivo
completo, defensa y publicación v1.0 después de integrar con CI verde.
Datos por origen/perfil, sin sincronización ni backup; APK no validado.
