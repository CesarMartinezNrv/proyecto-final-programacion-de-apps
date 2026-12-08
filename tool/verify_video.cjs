const { chromium } = require('playwright');
const fs = require('node:fs/promises');
const path = require('node:path');
const { pathToFileURL } = require('node:url');

(async () => {
  const directory = path.resolve(process.argv[2] || 'evidencias/cumplimiento_20261207');
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
    await page.goto(pathToFileURL(path.join(directory, 'demo.webm')).href);
    await page.waitForFunction(() => {
      const v = document.querySelector('video');
      return v && v.readyState >= 2 && Number.isFinite(v.duration) && v.duration > 0;
    });
    const result = await page.locator('video').evaluate(async v => {
      v.pause();
      const sought = new Promise(resolve => v.addEventListener('seeked', resolve, { once: true }));
      v.currentTime = v.duration / 2;
      await sought;
      return { durationSeconds: v.duration, width: v.videoWidth, height: v.videoHeight, checkedFrameAt: v.currentTime, mediaError: v.error?.code || null };
    });
    if (result.mediaError || !result.width || !result.height) throw new Error('No se pudo decodificar el video.');
    await page.screenshot({ path: path.join(directory, 'video-comprobado.png') });
    await fs.writeFile(path.join(directory, 'video-verificado.json'), JSON.stringify({ ok: true, ...result }, null, 2) + '\n');
    console.log('Video decodificado en Chrome:', JSON.stringify(result));
  } finally { await browser.close(); }
})().catch(e => { console.error(e); process.exitCode = 1; });
