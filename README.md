# Proyecto final · Programación de apps

**AireLibre Ecuador**: planificador de actividades al aire libre con históricos de NASA POWER.

Flujo implementado: consultar históricos NASA POWER 2001–2024 de Quito,
Guayaquil y Cuenca, elegir entre nueve actividades, ajustar preferencias,
comparar los 12 meses con razones y guardar, listar, editar y eliminar planes.
SQLite conserva datos y planes en el navegador; migraciones v1/v2→v3 sin borrar
históricos. Integra la base de josef3883 y completa el flujo con ayuda de Codex.

[Cómo funciona y cómo defenderlo](docs/como_funciona.md) ·
[Guion para ambos integrantes](docs/defensa.md) ·
[Repetir Narrador en Chrome](docs/prueba_narrador.md) ·
[Estado de entrega](docs/entrega.md) ·
[Consulta de César](evidencias/rol_a.md) ·
[Base SQLite de josef3883](evidencias/t09a_sqlite.md).

Actividades: caminar, ciclismo recreativo, picnic, correr, senderismo, fútbol,
baloncesto, tenis y voleibol. Los perfiles iniciales son ejemplos editables.

![Inicio actual, build web en Chrome](evidencias/cumplimiento_20261207/inicio.png)
![Comparación actual, build web en Chrome](evidencias/cumplimiento_20261207/comparacion-resultados.png)

[Verificación del diseño](evidencias/diseno_naturaleza_20261207.md) ·
[Origen de la ilustración y prompt](docs/recursos_visuales.md).

Capturas anteriores del flujo completo:

![Comparación de meses y explicación](evidencias/comparacion-resultados.png)
![Planes guardados](evidencias/planes.png)

## Empezar

Git, Flutter **3.47.1** (Dart 3.13.1) y PowerShell 7. Android necesita además SDK Android; web no.

~~~powershell
pwsh -File scripts/flutter.ps1 pub get
pwsh -File scripts/setup.ps1
pwsh -File scripts/setup-sqlite.ps1
pwsh -File scripts/flutter.ps1 run -d chrome --web-port 8080
~~~

Cada integrante instala los hooks después de clonar. El script solo configura este repositorio.

## Comprobar antes de subir

~~~powershell
pwsh -File scripts/check.ps1
pwsh -File scripts/check.ps1 -Build
~~~

Comprueba dependencias, formato, análisis y pruebas con cobertura; -Build añade compilación web. El hook pre-push lo ejecuta automáticamente y bloquea pushes a main. El control remoto de GitHub se configura aparte: el hook local por sí solo se puede omitir.

También verifica hashes NASA; build incluye motor y fuentes locales. Para servir
el build: `python -m http.server 8765 --bind 127.0.0.1 --directory build/web` y abrir
http://127.0.0.1:8765. Python solo es necesario para ese servidor y renovar datos.

Para formatear usa `pwsh -File scripts/dart.ps1 format lib test`: así se ejecuta
el Dart 3.13.1 incluido en Flutter y se evita otro SDK global. check exige las
versiones acordadas; una comprobación con otro Dart no sustituye la CI.

Persistencia web: `pwsh -File scripts/check-sqlite-web.ps1` usa Chrome headless
con un perfil descartable y dos procesos separados. No usa el perfil personal.
Comprueba 864 observaciones, reimportación, nulos, procedencia, rollback y lectura
tras cerrar/reabrir. `CHROME_EXECUTABLE` permite indicar la ruta de Chrome.
Esta prueba necesita que el entorno permita arrancar Chrome y acceder a loopback;
un bloqueo del entorno no se cuenta como prueba aprobada.

Prueba del hook sin contactar GitHub: `pwsh -File scripts/prove-hook.ps1` en
Windows con Git Bash. Los logs quedan en una copia descartable dentro de build/.

## Flujo de pareja

~~~powershell
git switch main
git pull --ff-only
git switch -c codex/mi-funcion
# Editar archivos.
pwsh -File scripts/check.ps1
git add <archivos>
git commit -m "Ya se puede consultar el clima de cada ciudad"
git push -u origin codex/mi-funcion
~~~

GitHub: Compare & pull request → base main → explicar el cambio y las pruebas → Create pull request. El compañero revisa Files changed → Review changes → Approve. Integrar con CI verde y una aprobación. El autor no puede aprobar su propio PR.

Guías: [GitHub y PRs](docs/github.md), [propuesta](docs/propuesta.md), [especificación](spec/spec.md), [arquitectura](docs/arquitectura.md).

[Recorrido SDD: constitución, spec, aclaraciones, plan, tareas y análisis](spec/README.md) ·
[Escenarios BDD](spec/escenarios_bdd.md) ·
[Cobertura de la teoría por semanas y pendientes de rúbrica](docs/cobertura_teoria.md).
La separación documental del 08/12 conserva el archivo anterior y no acredita
uso de Spec Kit ni convierte esta reorganización en especificación previa.

Plan de equipo: [reparto equilibrado, PR paso a paso y matriz completa de rúbrica](docs/reparto_y_prs.md). Los puntos estiman esfuerzo pendiente; no equivalen a la nota ni acreditan implementación.

## Planificación y equipo

[Planificación en Notion](https://app.notion.com/p/4216c087ff0181008c3af580d5a69329).
César Martínez: consulta climática del rol A. Pepepancho (josef3883): base SQLite
del rol B, publicada en codex/t09-base-datos e integrada conservando su historial.
El cierre funcional del 06/12 se realizó con Codex a petición de César; no se
atribuye ese cierre como aporte del compañero.
[Avances](https://app.notion.com/p/4266c087ff018147bc56f3982bd8eb99).
La evidencia se conserva también en GitHub. El agente no aprueba por el compañero.

Fecha límite registrada: **8 de diciembre de 2026**; confirmar hora/cambios en aula
virtual. Última implementación documentada: **7 de diciembre de 2026**.

## Licencia y fuente

[Cierre de entrega y pendientes reales](docs/cierre_entrega.md).
[Cómo revisar el PR de tu compañero](docs/revision_pr_companero.md).
[Investigación: SQLite web con WASM/IndexedDB](docs/investigacion.md).
[Preparar el artefacto y publicar v1.0](docs/release_v1.0.md).
[Presentación: contenido y fuentes](docs/presentacion.md).
[Presentación editable actualizada](docs/defensa_airelibre.pptx).

MIT para código original. Datos [NASA POWER](https://power.larc.nasa.gov/)/MERRA-2;
procedencia y créditos en [docs/api.md](docs/api.md) y assets/nasa. Roboto de
Flutter, Apache 2.0, licencia en assets/fonts/roboto_license.txt.
Los históricos no son pronóstico diario ni garantía de seguridad. En web las
actualizaciones se guardan en SQLite dentro de IndexedDB; conserva origen, puerto
y perfil para recuperarlas. Borrar datos del sitio elimina esa copia. No subir datos personales,
documentos privados del curso ni tokens.
