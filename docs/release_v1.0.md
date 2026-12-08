# AireLibre Ecuador v1.0

Notas preparadas para publicar después de revisión cruzada e integración.
Este documento no acredita un tag ni release publicado.

## Qué entrega

Planificador web con históricos NASA POWER 2001–2024 de Quito, Guayaquil y
Cuenca. Permite elegir nueve actividades, editar preferencias, comparar los
doce meses con razones y guardar, consultar, editar y eliminar planes.

SQLite WASM guarda datos en IndexedDB. Las migraciones conservan históricos
y planes; cada plan nuevo archiva los valores de su comparación original.
Incluye datos NASA para demostrar el flujo sin consulta remota.

## Comprobación y publicación

1. Cada integrante revisa el PR del otro desde su propia cuenta. Resolver
   dependencias, observaciones y CI del SHA elegido antes de integrar main.
2. Desde el commit limpio de main ejecutar `pwsh -File scripts/package-release.ps1`.
   El script vuelve a verificar formato, análisis, tests y build. No hace push,
   tag, merge ni publicación automática.
3. Extraer el ZIP, servir su contenido por HTTP en un perfil Chrome limpio y
   repetir el flujo. Contrastar SHA del commit y hash del ZIP en el manifiesto.
4. GitHub → Releases → Draft a new release. Crear tag **v1.0** en el commit
   integrado con CI verde, título **AireLibre Ecuador v1.0** y estas notas.
5. Adjuntar el ZIP comprobado y su SHA-256. Añadir video y presentación vigente.
   Publicar y comprobar que descarga y arranca desde otra carpeta.

## Ejecutar el artefacto

Extraer todo el ZIP. Abrir una terminal en la carpeta extraída y ejecutar
`python -m http.server 8080 --bind 127.0.0.1`. Abrir http://127.0.0.1:8080 en
Chrome. Se necesita Python 3 para este servidor de ejemplo; la aplicación no
necesita backend propio, claves ni servicios de pago.

## Límites

Datos locales por origen/puerto/perfil. Borrar almacenamiento puede eliminar
planes. Sin sincronización, backup, autenticación ni APK validado. Los históricos
no predicen el tiempo diario ni garantizan seguridad. La validación auditiva de
Narrador está confirmada para portada; el resto del recorrido sigue pendiente.

## Aportes y créditos

Consulta y datos climáticos de César, base SQLite de josef3883 y ampliaciones
asistidas por Codex declaradas en la bitácora. Código original MIT. Datos NASA
POWER/MERRA-2. Licencias de fuentes, Flutter y paquetes incluidas en el build.
