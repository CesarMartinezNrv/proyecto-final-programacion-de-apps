// Run against a locally served release build. Requires Playwright in NODE_PATH.
const { chromium } = require('playwright');
const fs = require('node:fs/promises');
const path = require('node:path');
const assert = require('node:assert/strict');

(async () => {
  const base = process.env.AIRELIBRE_URL || 'http://127.0.0.1:8766';
  const output = path.resolve(process.env.AIRELIBRE_EVIDENCE_DIR || 'evidencias');
  await fs.mkdir(output, { recursive: true });
  await fs.rm(path.join(output, 'web_ui_result.json'), { force: true });
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const context = await browser.newContext({ viewport: { width: 1280, height: 900 },
    recordVideo: { dir: path.resolve('build/demo'), size: { width: 1280, height: 900 } } });
  const page = await context.newPage();
  const errors = [];
  page.on('pageerror', e => errors.push(e.message));
  const shot = async name => {
    await page.waitForTimeout(400); // Let Flutter route/expansion animations finish before capturing.
    return page.screenshot({ path: path.join(output, name + '.png') });
  };
  const button = name => page.getByRole('button', { name, exact: true });
  const enable = async () => {
    await page.goto(base);
    // The production bootstrap must expose semantics without the hidden opt-in.
    await button('Comparar meses').waitFor();
    assert.equal(await page.locator('html').getAttribute('lang'), 'es');
    await page.getByRole('heading', { name: 'Planifica tu próxima actividad', exact: true }).waitFor();
  };
  try {
    await enable();
    const versionResponse = await context.request.get(base + '/version.json');
    assert.equal(versionResponse.ok(), true);
    const buildVersion = await versionResponse.json();
    await shot('inicio');
    await button('Comparar meses').click();
    await button('Comparar con mis preferencias').click();
    await page.getByText('Resultados: Quito · Caminar', { exact: true }).waitFor();
    const month = page.getByRole('button', { name: /^Junio 3\/3/ });
    await month.click();
    await button('Guardar plan').waitFor();
    await button('Guardar plan').scrollIntoViewIfNeeded();
    await shot('comparacion-resultados');
    await button('Guardar plan').click();
    await page.getByRole('textbox', { name: 'Título del plan' }).fill('Demo: caminar en Quito');
    await page.getByRole('textbox', { name: 'Notas opcionales' }).fill('Plan de demostración sin datos personales.');
    await shot('guardar-plan');
    await button('Guardar cambios').click();
    await page.getByRole('heading', { name: 'Comparar meses', exact: true }).waitFor();
    await button('Atrás').click();
    await button('Mis planes').click();
    await page.getByText('Demo: caminar en Quito', { exact: true }).waitFor();
    await shot('planes');
    await button('Ver detalle').click();
    await page.getByText('Copia de la comparación · 2001–2024', { exact: true }).waitFor();
    await shot('detalle-plan');
    await button('Atrás').click();
    // New document, same browser profile and origin: production app reads SQLite.
    await enable();
    await button('Mis planes').click();
    await page.getByText('Demo: caminar en Quito', { exact: true }).waitFor();
    await button('Editar').click();
    await page.getByRole('textbox', { name: 'Título del plan' }).fill('Demo editada y persistida');
    await button('Guardar cambios').click();
    await page.getByText('Demo editada y persistida', { exact: true }).waitFor();
    await button('Eliminar').click();
    await button('Cancelar').click();
    await page.getByRole('alertdialog').waitFor({ state: 'hidden' });
    await page.waitForTimeout(400); // Flutter closes the route after removing its semantics.
    await page.getByText('Demo editada y persistida', { exact: true }).waitFor();
    await button('Eliminar').click();
    const confirmation = page.getByRole('alertdialog');
    await confirmation.waitFor();
    await page.waitForTimeout(400); // Complete the dialog's opening transition before clicking.
    await confirmation.getByRole('button', { name: 'Eliminar', exact: true }).click();
    await page.getByText('Todavía no hay planes. Compara meses y guarda uno.', { exact: true }).waitFor();
    assert.deepEqual(errors, []);
    await fs.writeFile(path.join(output, 'web_ui_result.json'), JSON.stringify({
      checkedAt: new Date().toISOString(), ok: true, buildVersion, automaticSemantics: true, locale: 'es', flow: ['compare real bundled NASA', 'create', 'list', 'archived detail', 'reload', 'edit', 'cancel deletion', 'delete'], pageErrors: errors,
    }, null, 2) + '\n');
    console.log('PASS: production build compare/create/read/reload/edit/cancel/delete; no page errors.');
  } catch (e) {
    await fs.writeFile(path.join(output, 'web_ui_result.json'), JSON.stringify({
      checkedAt: new Date().toISOString(), ok: false, error: e.message, pageErrors: errors,
    }, null, 2) + '\n');
    console.error(await page.locator('body').ariaSnapshot());
    await shot('web-ui-failure');
    throw e;
  } finally {
    const video = page.video();
    await context.close();
    if (video) await video.saveAs(path.join(output, 'demo.webm'));
    await browser.close();
  }
})().catch(e => { console.error(e); process.exitCode = 1; });
