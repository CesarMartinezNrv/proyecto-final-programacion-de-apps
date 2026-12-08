# Comprobaciones de cierre · 7 de diciembre de 2026

Base: HEAD 9a18af7 más los cambios locales de catálogos/redondeo y cierre de
requisitos. Estos resultados locales no acreditan una aprobación humana.

- `verificacion.json`: comandos y resultados observados del gate completo.
- `sqlite-web.json`: nueva sonda, dos procesos Chrome, 864 observaciones,
  esquema 3, planes y copia archivada PASS.
- `web_ui_result.json`: resultado vigente del flujo sobre el ZIP extraído.
  Comprueba versión 1.0.0, recarga y CRUD. Solo `ok: true` acredita éxito.
- `demo.webm`: grabación automática sin narración de ese recorrido.
- `video-verificado.json` y `video-comprobado.png`: Chrome cargó el video,
  obtuvo sus dimensiones/duración y decodificó un cuadro intermedio.
- Capturas `inicio`, `comparacion-resultados`, `guardar-plan`, `planes` y
  `detalle-plan`: aplicación compilada. `web-ui-failure.png` es una captura de
  un intento fallido previo, conservada como registro, no como evidencia PASS.
- `secretos.json`: escáner de patrones en historial alcanzable y archivos,
  con límites explícitos y sin imprimir credenciales.
- `artefacto.json`: candidato ZIP, hash SHA-256 y verificación de sus 52 hashes
  de archivos. Tiene cambios locales declarados; no acredita release publicado.
- `presentacion-validacion.json`: validación del PPTX de 11 diapositivas,
  conservando geometría/fuente y notas. No acredita apertura en PowerPoint.

Incidencias corregidas: loopback al lanzar servidor/navegador en contextos
distintos; selectores antiguos de grupos accesibles; espera entre cancelación
y reapertura de diálogos. El último recorrido pasó todas las aserciones sin
modificar la lógica de la aplicación. La bitácora conserva los detalles.

Revisión cruzada, configuración administrativa, escucha humana y defensa siguen
requiriendo a los integrantes. El ZIP final de v1.0 debe generarse desde el
commit limpio integrado con CI verde.
