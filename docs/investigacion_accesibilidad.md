# Accesibilidad aplicada a históricos climáticos

## Párrafos omitidos por el lector · seguimiento 07/12

El usuario volvió a confirmar que solo se anuncian controles y título. UIA en
Chrome 158.0.8127.108 expone los textos de portada como nombre de un grupo con
hijos, pero el texto de documento omite esa explicación. Se contrastó con el
motor incluido en Flutter 3.47.1: engine/src/flutter/lib/web_ui/lib/src/engine/
semantics/semantics.dart (SemanticGeneric) y label_and_value.dart. Los grupos
usan aria-label; los nodos de texto sin hijos se representan como texto DOM.

Se introdujeron límites semánticos para conservar cada párrafo como nodo hoja y
se separaron títulos y explicaciones en portada, encabezados, históricos y
planes. No se asigna a texto estático un rol de control ni se agrega foco Tab.
Pruebas rojo/verde y observación del documento en
evidencias/lector_parrafos_20261207.md. Las pruebas no sustituyen la nueva
escucha humana ni confirman que el tema sea novedoso frente a la clase.

## 1. Qué se investigó y por qué

Un gráfico de lluvia debe servir también a quien no distingue colores, usa lector
de pantalla o necesita texto grande. Se investigó la API de accesibilidad de
Flutter, Semantics, escalado y representación textual equivalente. La consulta
permite conocer los mismos valores y cobertura sin interpretar el dibujo.
La novedad frente al curso debe confirmarla el equipo con el profesor; no se
presenta como una confirmación ya obtenida.

Se contrastaron semanas 4, 5, 6, 8 y 9, participación 5 y el resumen del curso en
07_Participacion/Prompts/CONTEXTO_DEL_CURSO.md. Se conservaron capas,
ChangeNotifier, escenarios concretos y pruebas antes de código.

## 2. Fuentes consultadas

- [Flutter: accesibilidad](https://docs.flutter.dev/ui/accessibility): texto
  escalable, tecnologías de apoyo y límites de automatización.
- [Flutter: pruebas de accesibilidad](https://docs.flutter.dev/ui/accessibility/accessibility-testing):
  Guideline API para contraste, etiquetas y tamaño de objetivos.
- [Flutter: diseño accesible](https://docs.flutter.dev/ui/accessibility/ui-design-and-styling):
  objetivos legibles y ajuste del texto.
- [Flutter: accesibilidad web](https://docs.flutter.dev/ui/accessibility/web-accessibility):
  traducción de Semantics a estructura accesible del navegador.

Se usaron APIs presentes en Flutter 3.47.1; no funciones de versiones posteriores.
No se afirma certificación WCAG ni cumplimiento legal.

## 3. Aplicación en el código

- `lib/presentation/history_page.dart`: encabezados Semantics, avisos liveRegion,
  controles etiquetados, Wrap y scroll. Cada mes muestra tres valores con unidades
  y cobertura; barras decorativas excluidas de lectura para evitar duplicación.
  Escala común con cero explícito y soporte de temperaturas negativas.
- Selector de lluvia/temperatura/viento; la interpretación no exige distinguir
  colores. Los faltantes se muestran como «sin datos».
- `lib/app.dart`: Material y Roboto incluida localmente. No se bloquea el escalado
  del usuario. `web/index.html` declara español.
- `test/history_page_test.dart`: Guideline API, scroll y texto al 200%.
- Build con motor y fuentes locales para reducir dependencias de red en la demo.

Historial: rama `codex/datos-y-consulta`; [contrato previo al código](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/commit/7ff2b13),
[datos](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/commit/9924273)
y [interfaz accesible](https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/commit/1e61386).
No se atribuyen revisiones humanas a esos commits.

## 4. Resultados y límites

Pruebas a 320 px y texto al 200%: se llega a diciembre sin excepciones de layout.
Guideline API acepta etiquetas, objetivos Android y contraste de controles
visibles; se comprueba contraste otra vez tras desplazar a los meses. Los valores
textuales se observaron también en el árbol accesible del build web con datos reales.

No se realizó una sesión humana con TalkBack/VoiceOver/Narrador ni una auditoría
completa de teclado. Inspeccionar el árbol no sustituye escuchar la lectura;
los checks no cubren cualquier navegador/tema/dispositivo. El alcance es la
consulta climática, no las pantallas futuras de B.

## 5. Verificación y errores corregidos

Ejecutar `pwsh -File scripts/check.ps1 -Build`. Casos: etiquetas/contraste/objetivos,
320px al 200%, cambio de variable y lectura, carga/error/vacío/recuperación, flujo
con respuestas originales. Evidencia detallada en evidencias/rol_a.md.

La prueba de texto grande descubrió una colisión real de PageStorage: scroll
(double) y ExpansionTile (bool) heredaban una misma clave. Al reciclar la tarjeta
aparecía `type double is not a subtype of bool?`. Se dio clave propia a procedencia
por ciudad; el mismo caso pasó. También se corrigió un const inválido de Semantics
detectado por analyze.

Actualización de B (06/12/2026): el usuario informó que probó Narrador en Windows
y que leía textos desordenados y omitía contenido. Es un hallazgo abierto,
no una validación satisfactoria. No se dispone de navegador/versión y recorrido
exactos para reproducirlo. Las nuevas pruebas de comparación y detalle a 320 px
y 200% comprueban disposición, no que ese problema de lectura esté corregido.
El apartado anterior describe las comprobaciones originales de A.

### Correcciones posteriores al PR #5

Se verificó en la documentación oficial que Flutter web expone Semantics al DOM
después de activar un botón invisible, o si el programa solicita ensureSemantics.
La API está presente en el SDK 3.47.1 instalado; no se usan las mejoras que la
documentación actual reserva a Flutter 3.50. AppSemantics mantiene ese recurso
desde la raíz web, incluso mientras abre SQLite, y libera únicamente su handle
al desmontarse. Las pruebas verifican disponibilidad inicial y convivencia con
otro cliente. Inicio y resultados de comparación tienen encabezado semántico.

Se añadió flutter_localizations del mismo SDK para que controles Material se
anuncien en español. Una prueba real dio Expected Atrás / Actual Back antes
del cambio; después verifica Atrás y la navegación. intl 0.20.3 es la única
dependencia hosted añadida: revisión y licencia en docs/seguridad.md.
El flujo de producción actualizado ya no pulsa Enable accessibility para iniciar
la prueba. Que ese flujo esté preparado no significa que haya pasado; los
resultados reales de la nueva versión se registran por separado.

Estas correcciones atienden dos problemas comprobables. No se afirma que sean
la causa completa de la lectura desordenada reportada, ni que Narrador ya lea
todo correctamente. El usuario confirmó Chrome y no recuerda el texto exacto.
Repetición preparada en [prueba de Narrador](prueba_narrador.md).

Fuentes: [activación web](https://docs.flutter.dev/ui/accessibility/web-accessibility),
[lifetime del handle](https://api.flutter.dev/flutter/semantics/SemanticsBinding/ensureSemantics.html).

Para repetir la validación humana de B: recorrer consulta con lector, cambiar ciudad y variable,
escuchar encabezados/unidades/cobertura y repetir con texto grande. Registrar
dispositivo, lector y resultados reales; no marcar revisado antes de hacerlo.
# Seguimiento de foco: incidencia reproducida en Chrome (07/12/2026)

El usuario observó que el lector anunciaba solo el documento al recorrer la
web. Tener botones con nombre en UIA no acreditó que comunicasen foco. La prueba
nueva falló porque Comparar meses tenía isFocused=Tristate.none: no comunicaba
si podía enfocarse. Se conservaba el resaltado visual de InkWell, pero la
exclusión semántica exterior eliminaba la información del Focus interno.

Se mueve la etiqueta y exclusión del texto duplicado dentro de InkWell para
conservar nombre/rol/acción y estado de foco en el nodo del control. La prueba
comprueba todas las tarjetas, su orden con Tab, Mayús+Tab y activación con Enter.
No se marca como validación auditiva de Narrador hasta repetirla con una persona.

Fuentes contrastadas con el SDK fijado 3.47.1:
[Semantics.excludeSemantics](https://api.flutter.dev/flutter/widgets/Semantics/excludeSemantics.html)
y [Focus.includeSemantics](https://api.flutter.dev/flutter/widgets/Focus/includeSemantics.html).
Las páginas explican la exclusión de semántica descendiente y las propiedades
de foco que expone Focus. No se añadieron dependencias ni cambió el SDK.
