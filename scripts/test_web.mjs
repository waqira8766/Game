import { chromium } from '/kaggle/working/astra-env/tools/npm/lib/node_modules/playwright/index.mjs';
import fs from 'fs';

const URL = process.env.TEST_URL || 'http://127.0.0.1:8099/';
const OUT = '/kaggle/working/astra-env/logs';
const browser = await chromium.launch({
  headless: true,
  args: [
    '--no-sandbox',
    '--use-gl=angle',
    '--use-angle=swiftshader',
    '--enable-unsafe-swiftshader',
    '--disable-gpu-sandbox',
    '--ignore-gpu-blocklist',
    '--enable-webgl',
  ],
});
const ctx = await browser.newContext({ viewport: { width: 1280, height: 720 } });
const page = await ctx.newPage();
const consoleLogs = [];
const errors = [];
page.on('console', m => { consoleLogs.push(`[${m.type()}] ${m.text()}`); });
page.on('pageerror', e => { errors.push(String(e)); });
page.on('requestfailed', r => { errors.push(`REQUEST_FAILED ${r.url()} ${r.failure()?.errorText}`); });

const result = { url: URL, started: new Date().toISOString(), console: consoleLogs, pageErrors: errors };
try {
  await page.goto(URL, { waitUntil: 'domcontentloaded', timeout: 60000 });
  await page.waitForFunction(() => window.__astra && window.__astra.ready === true, { timeout: 180000 });
  await page.waitForTimeout(3500);
  result.gl = await page.evaluate(() => {
    const c = document.createElement('canvas');
    const gl = c.getContext('webgl2');
    const dbg = gl && gl.getExtension('WEBGL_debug_renderer_info');
    return gl ? {
      version: gl.getParameter(gl.VERSION),
      vendor: dbg ? gl.getParameter(dbg.UNMASKED_VENDOR_WEBGL) : gl.getParameter(gl.VENDOR),
      renderer: dbg ? gl.getParameter(dbg.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER),
      maxTexture: gl.getParameter(gl.MAX_TEXTURE_SIZE),
    } : null;
  });
  result.initial = await page.evaluate(() => window.__astra);
  await page.screenshot({ path: `${OUT}/web-initial.png` });

  const before = await page.evaluate(() => window.__astra);
  await page.keyboard.down('ArrowUp');
  await page.waitForTimeout(1400);
  await page.keyboard.up('ArrowUp');
  await page.waitForTimeout(800);
  const afterMove = await page.evaluate(() => window.__astra);

  await page.keyboard.press('Space');
  await page.waitForTimeout(900);
  const afterInteract = await page.evaluate(() => window.__astra);
  await page.screenshot({ path: `${OUT}/web-after-interaction.png` });

  // Click interaction
  await page.mouse.click(640, 360);
  await page.waitForTimeout(700);
  const afterClick = await page.evaluate(() => window.__astra);

  result.before = before;
  result.afterMove = afterMove;
  result.afterInteract = afterInteract;
  result.afterClick = afterClick;
  result.moved = Math.abs(afterMove.player[2] - before.player[2]) > 0.2;
  result.interactionRegistered = afterInteract.interactions > before.interactions && afterClick.interactions >= afterInteract.interactions;
  result.anim = afterMove.anim;
  result.canvas = await page.evaluate(() => {
    const c = document.querySelector('canvas');
    if (!c) return null;
    const gl = c.getContext('webgl2') || c.getContext('webgl');
    return { width: c.width, height: c.height, hasGL: !!gl };
  });
  result.canvasPixels = await page.evaluate(() => {
    const c = document.querySelector('canvas');
    if (!c) return null;
    const tmp = document.createElement('canvas');
    tmp.width = 64; tmp.height = 64;
    const ctx = tmp.getContext('2d');
    ctx.drawImage(c, 0, 0, 64, 64);
    const d = ctx.getImageData(0, 0, 64, 64).data;
    let sum = 0, nonBlack = 0, uniq = new Set();
    for (let i = 0; i < d.length; i += 4) {
      const lum = d[i] + d[i+1] + d[i+2];
      sum += lum; if (lum > 12) nonBlack++;
      uniq.add(`${d[i]>>4},${d[i+1]>>4},${d[i+2]>>4}`);
    }
    return { mean: sum / (64*64*3), nonBlackPct: 100*nonBlack/(64*64), uniqueColors: uniq.size };
  });
  result.ok = result.moved && result.interactionRegistered && errors.filter(e => !/favicon/i.test(e)).length === 0;
} catch (e) {
  result.fatal = String(e);
  result.ok = false;
  try { await page.screenshot({ path: `${OUT}/web-failure.png` }); } catch {}
}
result.console = consoleLogs;
result.pageErrors = errors;
fs.writeFileSync(`${OUT}/web-test-result.json`, JSON.stringify(result, null, 2));
console.log(JSON.stringify(result, null, 2));
await browser.close();
