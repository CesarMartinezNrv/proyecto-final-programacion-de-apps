# T09a: adaptador SQLite del rol B

29/11/2026. Rama codex/t09-base-datos, basada en PR #2 c9493e4.
Trabajo asistido por Codex en la cuenta josef3883. El usuario confirmó web como
plataforma. El código y las comprobaciones del agente requieren revisión y
comprensión del estudiante; no se atribuyen como verificación manual humana.

## Resultado implementado

- AppDatabase, migración inicial v1, claves únicas, FK y rechazo de downgrade.
- ClimateDatasetStore.read/replace sin cambiar el contrato de A.
- Reemplazo con validación previa y transacción; lectura en una instantánea.
- Composición web con SQLite WASM + worker oficial + IndexedDB.
- Recuperación de copia incluida si falla lectura; aviso diferenciado al fallar
  almacenamiento frente a red. Persistencia de otras plataformas no implementada.
- Seguridad, arquitectura, lockfile, binario con hash y licencias documentados.

## Ciclo de pruebas observado

Primero se escribió el caso de rollback. Con las clases aún ausentes falló la
compilación; ese fallo solo detectó la falta de implementación. Se añadieron
interfaces ejecutables y el mismo caso falló con UnimplementedError:
«Reemplazo SQLite pendiente». Tras implementar transacción y validación, pasó.

Las siete pruebas específicas usan SQLite nativo real en archivos temporales,
no un mock: ida/vuelta y reapertura; tres ciudades e importación repetida con
864 filas; fallo SQL al insertar el sexto mes y rollback; duplicados/período/
no finitos; procedencia inválida; downgrade sin borrado; SQL parametrizado.
La comprobación de rollback vuelve a abrir el archivo y verifica también fuente
y metadatos anteriores. Dos pruebas del repositorio cubren fallos de lectura y
escritura con fallback y avisos correctos.

Se completó scripts/check.ps1 -Build con análisis limpio, integridad NASA,
formato, pruebas y build web. Después se añadieron los dos casos de procedencia
y downgrade: scripts/check.ps1 volvió a pasar con 26 pruebas. La prueba
específica de errores del repositorio se repitió tras ampliar el fallback para
errores de inicialización del almacenamiento y pasó sus siete casos.

Algunos intentos del entorno terminaron con -1073741816 después de imprimir
resultados correctos. Esos intentos completos no se contaron como aprobados;
se conservan aquí los límites y las repeticiones que sí devolvieron salida 0.

## Persistencia en navegador: comprobación separada

`pwsh -File scripts/check-sqlite-web.ps1` compila un probe con los mismos
AppDatabase/store/factory y lanza dos procesos Chrome con el mismo perfil de
prueba y origen. El primero importa dos veces y fuerza rollback; el segundo
solo lee. No contacta NASA ni usa el perfil personal de Chrome. Cada fase exige
864 observaciones, nulos y procedencia correctos. El perfil y logs quedan en
build/sqlite-web-probe. No valida la interfaz ni sustituye pruebas humanas.

En el entorno aislado del agente Chrome headless no pudo arrancar: salida
-2147483645; el primer intento esperó sin recibir resultado. Ese intento no se
contó como persistencia web verificada.

Después el estudiante ejecutó scripts/check-sqlite-web.ps1 desde CMD, fuera
del aislamiento, y compartió la captura con resultado correcto de ambas fases:
write PASS, read PASS, 864 observaciones y esquema 1. Se inspeccionó también
build/sqlite-web-probe/result.json: ambas fases tienen ok=true. Copia conservada
en [sqlite_web_result.json](sqlite_web_result.json). Esto verifica el adaptador
con SQLite WASM, worker e IndexedDB tras cerrar y reabrir Chrome. No acredita
por sí solo revisión manual de cada valor ni la interfaz de planes.
La CI incorpora la misma comprobación en Linux; su resultado remoto queda
pendiente de publicación y observación.

La demostración del hook se intentó con scripts/prove-hook.ps1. Git Bash no
pudo crear su objeto de sistema MSYS en este aislamiento (NtCreateDirectoryObject,
0xC0000022); el script detectó que no había fallado la aserción prevista y se
detuvo. Ese intento no se contó como bloqueo correcto ni se omitió el hook.

El estudiante repitió scripts/prove-hook.ps1 fuera del aislamiento con resultado
completo: main-blocked salida 1, test-blocked salida 1 y test-corrected salida 0.
Se leyeron los logs: bloqueo de main con el mensaje previsto; aserción
Expected 2 / Actual 1; 26 pruebas aprobadas tras retirar la sonda.
Logs en [rol_b_hooks](rol_b_hooks/); se sustituyó la ruta de la copia por
`<copia-descartable>` y se retiraron espacios finales de la salida de terminal,
sin cambiar resultados. La demostración no hizo git push. Publicación sigue pendiente.

El setup oficial con webdev también falló por la invocación interna de
`dart pub global list` en este entorno. Se compiló el punto de entrada oficial
web/sqflite_sw.dart con el lockfile del proyecto, sin modificar el paquete.
`scripts/setup-sqlite.ps1` reproduce esa compilación y verifica el hash WASM.

## Dependencias y límites

20 altas/cambios del lockfile consultados en pub.dev y advisories; resultados
en dependencias_t09a.json. Ningún endpoint devolvió avisos en esta revisión,
sin garantía de ausencia total de vulnerabilidades. Fuente, licencias y
limitaciones experimentales web se detallan en docs/seguridad.md.

Quedan revisión de César, CI remota y revisión humana del código,
integración tras PR #1/#2 y corrección/reprueba del hallazgo de Narrador.
No hay todavía afinidad, comparación ni CRUD de planes. No se anuncia proyecto
completo ni aprobación de los PR previos.
