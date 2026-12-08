import fs from 'node:fs/promises';
import path from 'node:path';
import { pathToFileURL } from 'node:url';

const runtime = process.env.RUNTIME_NODE_MODULES;
if (!runtime) throw new Error('Define RUNTIME_NODE_MODULES con el runtime de Artifact Tool.');
const { FileBlob, PresentationFile } = await import(pathToFileURL(path.join(runtime, '@oai/artifact-tool/dist/artifact_tool.mjs')).href);
const dir = path.resolve('build/defense-update');
await fs.mkdir(dir, { recursive: true });
const source = path.join(dir, 'original.pptx');
try { await fs.access(source); } catch { await fs.copyFile('docs/defensa_airelibre.pptx', source); }
const presentation = await PresentationFile.importPptx(await FileBlob.load(source));
const inspected = await presentation.inspect({ select: '$.slides[*]', include: ['id', 'index', 'elements.id', 'elements.name', 'elements.text', 'elements.position', 'notes.text'] });
await fs.writeFile(path.join(dir, 'before.json'), JSON.stringify(inspected.records, null, 2));
for (let i = 0; i < presentation.slides.items.length; i++) {
  const png = await presentation.export({ slide: presentation.slides.items[i], format: 'png', scale: 1 });
  await fs.writeFile(path.join(dir, `before-${i+1}.png`), new Uint8Array(await png.arrayBuffer()));
}
console.log(inspected.ndjson);
