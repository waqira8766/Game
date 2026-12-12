import fs from 'fs';
import path from 'path';
import { createRequire } from 'module';

const ROOT = process.env.ASTRA_ENV || '/kaggle/working/astra-env';
const require = createRequire(import.meta.url);
const { chromium } = require(`${ROOT}/tools/npm/lib/node_modules/playwright`);
const OUT = path.join(ROOT, 'assets/quaternius');
const CACHE = path.join(ROOT, 'cache/assets/quaternius');
fs.mkdirSync(OUT, { recursive: true });
fs.mkdirSync(CACHE, { recursive: true });

const PACKS = [
  'medieval-village-megakit',
  'fantasy-props-megakit',
  'universal-base-characters',
  'universal-animation-library',
  'universal-animation-library-2',
  'modular-character-outfits-fantasy',
];

const browser = await chromium.launch({ headless: true, args: ['--no-sandbox'] });
const ctx = await browser.newContext({ acceptDownloads: true });
let failures = 0;

for (const slug of PACKS) {
  const extracted = path.join(OUT, slug);
  if (fs.existsSync(extracted) && fs.readdirSync(extracted).length > 0) {
    console.log(`SKIP ${slug} (already extracted)`);
    continue;
  }
  let done = false;
  for (let attempt = 1; attempt <= 2 && !done; attempt++) {
    const page = await ctx.newPage();
    try {
      await page.goto(`https://quaternius.itch.io/${slug}`, { waitUntil: 'domcontentloaded', timeout: 90000 });
      await page.waitForTimeout(2000);
      await page.getByText('Download Now', { exact: true }).first().click({ timeout: 30000 });
      await page.waitForTimeout(1500);
      const noThanks = page.getByText('No thanks, just take me to the downloads', { exact: false });
      if (await noThanks.count()) {
        await noThanks.first().click();
        await page.waitForTimeout(3000);
      }
      const btn = page.locator('a.download_btn').first();
      if (!(await btn.count())) throw new Error('no download button (probably rate-limited)');
      const name = await page.locator('.upload_name strong').first().innerText();
      const [dl] = await Promise.all([page.waitForEvent('download', { timeout: 900000 }), btn.click()]);
      const zipPath = path.join(CACHE, `${slug}.zip`);
      await dl.saveAs(zipPath);
      console.log(`DOWNLOADED ${slug} ${name} ${fs.statSync(zipPath).size}`);
      const { execFileSync } = await import('child_process');
      fs.mkdirSync(extracted, { recursive: true });
      execFileSync('unzip', ['-q', '-o', zipPath, '-d', extracted]);
      const crypto = await import('crypto');
      const hash = crypto.createHash('sha256').update(fs.readFileSync(zipPath)).digest('hex');
      fs.appendFileSync(path.join(OUT, 'ARCHIVE_SHA256.txt'), `${hash}  ${slug}.zip\n`);
      fs.unlinkSync(zipPath);
      done = true;
    } catch (e) {
      console.log(`FAIL ${slug} attempt ${attempt}: ${e.message.split('\n')[0]}`);
      if (attempt < 2) await new Promise(r => setTimeout(r, 45000));
    } finally {
      await page.close();
    }
  }
  if (!done) failures++;
  await new Promise(r => setTimeout(r, 12000));
}
await browser.close();
if (failures) {
  console.error(`${failures} Quaternius pack(s) still missing. Re-run later; itch.io rate-limits aggressively.`);
  process.exit(1);
}
console.log('Quaternius downloads complete.');
