import fs from 'node:fs/promises';
import path from 'node:path';
import crypto from 'node:crypto';
import { pathToFileURL } from 'node:url';

const runtime = process.env.RUNTIME_NODE_MODULES;
const python = process.env.RUNTIME_PYTHON;
const skill = process.env.PRESENTATION_SKILL_DIR;
if (!runtime || !python || !skill) throw new Error('Define RUNTIME_NODE_MODULES, RUNTIME_PYTHON y PRESENTATION_SKILL_DIR.');
const { FileBlob, PresentationFile } = await import(pathToFileURL(path.join(runtime, '@oai/artifact-tool/dist/artifact_tool.mjs')).href);
const { finalizePresentation, makeSpeakerNotesParagraphs } = await import(pathToFileURL(path.join(skill, 'container_tools/artifact_tool_utils.mjs')).href);
const root = process.cwd();
const dir = path.join(root, 'build/defense-update');
const source = path.join(dir, 'original.pptx');
const presentation = await PresentationFile.importPptx(await FileBlob.load(source));
const before = await presentation.inspect({ select: '$.slides[*]', include: ['id', 'index', 'elements.id', 'elements.name', 'elements.text'] });
const edits = {
  6: {
    'Right body': 'PR #3: SQLite del compañero\nPR #5: integrado en rama de #4\nRevisiones formales pendientes',
    'Limit': 'El PR #4 reúne la aplicación. La integración en main requiere revisión humana.',
  },
  7: {
    'Title': '59 pruebas y build web comprobados',
    'Right body': 'Análisis y formato correctos\nCobertura de líneas: 96,99 %\nChrome conserva datos al reabrir',
    'Limit': 'La sonda recuperó 864 observaciones, esquema 3 y planes con su comparación.',
  },
  9: {
    'Right body': 'Dependencias y lockfile revisados\nEscáner de secretos en historial\nCI bloquea hallazgos de patrones',
  },
  10: {
    'Title': 'SQLite web conserva datos entre sesiones',
    'Panel heading left': 'Investigación aplicada',
    'Left body': 'Motor SQLite en WebAssembly\nWorker y almacenamiento IndexedDB\nMigraciones sin borrar históricos',
    'Panel heading right': 'Verificación reproducible',
    'Right body': 'Escribir y cerrar Chrome\nReabrir otro proceso y leer\nComprobar rollback y planes',
    'Limit': 'El cierre requiere revisión cruzada, release y defensa. Narrador sigue parcial.',
  },
};
for (const [index, changes] of Object.entries(edits)) {
  const record = before.records.find(r => r.index === Number(index));
  for (const [name, text] of Object.entries(changes)) {
    const matches = record.elements.filter(e => e.name === name);
    if (matches.length !== 1) throw new Error(`Se esperaba un elemento ${name} en ${index}`);
    const target = presentation.resolve(matches[0].id);
    target.text.replace(matches[0].text, text);
  }
}
const notes = {
  6: {
    cues: ['Ambos: abrir PR #3 y explicar SQLite v1. El PR #5 ya se integró en la rama del planificador. Ningún PR tenía revisión formal registrada al comprobarlo. El compañero debe revisar #4 desde su cuenta.', 'Mostrar especificación previa al código. No presentar las comprobaciones del agente como revisión humana.'],
    sources: ['docs/revision_pr_companero.md; spec/spec.md; GitHub leído 07/12/2026', 'https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/3', 'https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps/pull/4'],
  },
  7: {
    cues: ['Ambos: mostrar 59 pruebas aprobadas y check.ps1 -Build con salida 0. Cobertura de líneas 1224/1262 = 96,99 %. No confundir cobertura con corrección de todos los casos.', 'La sonda nueva pasó write/read en procesos Chrome distintos: 864 observaciones, esquema 3, planes y copia archivada. La demo de producción pasó CRUD con recarga y sin errores de página.', 'Estos resultados locales corresponden a HEAD 9a18af7 más cambios locales. La CI del nuevo commit se consulta después de publicarlo.'],
    sources: ['coverage/lcov.info; evidencias/cumplimiento_20261207/sqlite-web.json; evidencias/cumplimiento_20261207/web_ui_result.json', 'scripts/package-release.ps1; scripts/check.ps1'],
  },
  8: {
    cues: ['B: demostrar lectura útil de PR y comprobar su SHA. A: enseñar bloqueo de main y del test fallido, seguido de la copia corregida.', 'La rama main figura protegida. La integración devuelve 403 al leer reglas detalladas. Plugin Management muestra Allow low-risk actions, sin scopes registrados. Falta verificar permisos efectivos desde GitHub.'],
    sources: ['docs/mcp.md; .githooks/pre-push; evidencias/hooks_cierre/', 'https://github.com/CesarMartinezNrv/proyecto-final-programacion-de-apps'],
  },
  9: {
    cues: ['B: relacionar amenaza, protección y caso de fallo. El escáner inspecciona patrones y nombres sensibles en historial alcanzable y archivos actuales, sin imprimir secretos.', 'Tres pruebas comprueban detección histórica y un archivo ignorado. Cero hallazgos significa que esos patrones no coincidieron dentro del alcance, sin garantizar ausencia absoluta.', 'Explicar la pérdida posible al borrar el almacenamiento del navegador y por qué no hay backup.'],
    sources: ['docs/seguridad.md; scripts/audit_secrets.py; scripts/test_audit_secrets.py; evidencias/cumplimiento_20261207/secretos.json'],
  },
  10: {
    cues: ['Ambos: explicar qué añade la investigación sobre SQLite básico: motor WASM, worker, IndexedDB y persistencia entre procesos con el mismo origen/perfil.', 'César confirmó que en clase solo se vio SQLite básico y autorizó este enfoque. La evaluación final de novedad corresponde al profesor.', 'Explicar migraciones 1/2 a 3, rollback forzado y copia archivada del plan. OPFS no se implementó. Accesibilidad permanece como mejora complementaria y su prueba auditiva sigue parcial.', 'Ensayar preguntas individuales y modificación en vivo. Publicar v1.0 después de revisión humana, integración y CI del commit final.'],
    sources: ['docs/investigacion.md; docs/investigacion_accesibilidad.md; docs/bitacora_ia.md; docs/release_v1.0.md', 'https://pub.dev/packages/sqflite_common_ffi_web/versions/1.3.2', 'https://www.sqlite.org/lang_transaction.html', 'evidencias/cumplimiento_20261207/sqlite-web.json'],
  },
};
for (const [index, content] of Object.entries(notes)) presentation.slides.items[Number(index)].speakerNotes.text = makeSpeakerNotesParagraphs(content);
for (let i = 0; i < presentation.slides.items.length; i++) {
  const blob = await presentation.export({ slide: presentation.slides.items[i], format: 'png', scale: 1 });
  await fs.writeFile(path.join(dir, `after-${i+1}.png`), new Uint8Array(await blob.arrayBuffer()));
}
const draft = path.join(dir, 'candidate.pptx');
await (await PresentationFile.exportPptx(presentation)).save(draft);
const final = path.join(dir, 'final', `defensa-${Date.now()}.pptx`);
await fs.mkdir(path.dirname(final), { recursive: true });
const hash = crypto.createHash('sha256').update(await fs.readFile(source)).digest('hex');
await finalizePresentation({
  workspaceDir: root, candidatePath: draft, finalPath: final,
  pythonExecutable: python,
  integrityValidatorPath: path.join(skill, 'container_tools/inspect_presentation_package_integrity.py'),
  layoutValidatorPath: path.join(skill, 'container_tools/inspect_presentation_layout_geometry.py'),
  sourcePresentationPath: source,
  requestedSlideCount: 11,
  layoutArgs: ['--expected-slide-size-emu', '12192000,6858000', '--validate-bullet-geometry', '--cover-role', 'preserve'],
  fontPolicy: { basis: 'reference', families: ['Arial'], referencePath: source, referenceSha256: hash },
  verifyArtifactToolImport: true,
  receiptPath: path.join(dir, 'validation.json'),
});
await fs.copyFile(final, 'docs/defensa_airelibre.pptx');
console.log('Presentación actualizada y validada:', final);
