# Reorganización SDD y contraste de teoría · 08/12/2026

Base de revisión: `8c22537882538f629bdfe457bcd094ba2f6b3720`, rama
`codex/completar-planificador`. Cambios autorizados por César: documentación
segmentada, análisis por semanas y commit local. Sin cambios en lib/, test/,
dependencias ni workflow; sin push, revisión remota nueva o release.

## Material contrastado

Texto de 14 presentaciones originales (PDF/PPTX) y las siete páginas de
Proyecto_Final.pdf. Nombres, páginas/diapositivas y límites de lectura en
[cobertura de teoría](../docs/cobertura_teoria.md). No se incorporan textos
completos, archivos privados del profesor ni sus datos de contacto a Git.
No se atribuye revisión de videos enlazados o diagramas sin texto extraíble.

## Comprobaciones observadas

| Control | Resultado |
| --- | --- |
| Histórico vs blob de spec en commit base | Idéntico byte a byte; SHA-256 `44a90787ddde111dd9b75ad87361af8d5640d19fe1c0605c902f3bc633944ec8` |
| Enlaces locales de los nueve documentos SDD/teoría | Destinos existentes |
| Identificadores de aceptación | RF01–RF06, RNF01–RNF06 y BDD01–BDD15 presentes; archivos de test referidos existentes |
| `scripts/check.ps1 -Build` | Salida 0: versión, hashes NASA, dependencias bloqueadas, formato (39 archivos / 0 cambios), análisis, 59 pruebas, worker y build web |
| `coverage/lcov.info` | 1224/1262 líneas = 96,99 %; no mide comprensión ni garantiza ausencia de defectos |
| `scripts/test_audit_secrets.py` | 3 pruebas aprobadas |
| `scripts/audit_secrets.py --output build/security-audit-sdd-20261208.json` | 445 blobs históricos, 241 archivos de trabajo, 0 hallazgos; valores redactados |
| `git diff --check` | Sin errores de espacios |

Primera ejecución del gate bloqueada por permisos del lockfile del SDK instalado
fuera del workspace. Se repitió con acceso autorizado y terminó correctamente.
Al comprobar el archivo histórico, CRLF del checkout difería del blob LF; se
verificó igualdad del contenido y se conservó exactamente el blob original.

El build avisó sobre referencia a fuente CupertinoIcons sin encontrar esa
familia; compilación exitosa. No se lo presenta como build sin advertencias.
También informa versiones más nuevas fuera de las restricciones del lockfile;
no se actualizaron dependencias en un cambio documental.

No se repitieron las pruebas de navegador ni escucha Narrador: código sin
cambios; sus evidencias anteriores permanecen fechadas. CI remoto del nuevo
commit requiere push posterior y no está acreditado por este gate local.

## Repetición

Desde la raíz del repositorio, con PowerShell 7, Flutter acordado y Python real:

```powershell
pwsh -File scripts/check.ps1 -Build
python scripts/test_audit_secrets.py
python scripts/audit_secrets.py --output build/security-audit-sdd-20261208.json
git diff --check
```

Para contrastar la copia histórica después del commit, comparar su contenido
con `git show 8c22537:spec/spec.md`; Git puede normalizar finales de línea al
hacer checkout en Windows. Usar blobs Git al comparar hashes entre máquinas.
