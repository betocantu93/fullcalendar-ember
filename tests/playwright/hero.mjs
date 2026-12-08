// Renders docs/public/hero.webp, the home page's hero image: a real render of the `showcase` example
// (examples/ember/app/examples/showcase.gts), framed as a card on a transparent background.
//
//   pnpm build && pnpm --filter ember-examples build
//   node tests/playwright/hero.mjs       # needs python3 with Pillow for the WebP encode
import { chromium } from '@playwright/test';
import { execFileSync, spawn } from 'node:child_process';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '../..');
const png = join(root, 'tmp-hero.png');
const out = join(root, 'docs/public/hero.webp');
const port = 4219;

const server = spawn('pnpm', ['--filter', 'ember-examples', 'exec', 'vite', 'preview', '--port', String(port), '--strictPort'], {
  cwd: root,
  stdio: 'ignore',
});
await new Promise((r) => setTimeout(r, 3000));

const executablePath = process.env.PLAYWRIGHT_CHROMIUM_PATH;
const browser = await chromium.launch(executablePath ? { executablePath } : {});
try {
  const page = await browser.newPage({ viewport: { width: 1160, height: 900 }, deviceScaleFactor: 1.35 });
  await page.goto(`http://localhost:${port}/examples/showcase`, { waitUntil: 'networkidle' });
  await page.addStyleTag({
    content: `
      html, body { background: transparent !important; }
      .examples-nav { display: none !important; }
      .examples-main { transform: none !important; min-height: 0 !important; }
      .ex-showcase { padding: 36px !important; }
      .ex-showcase .calendar {
        background: #fff;
        border-radius: 18px;
        padding: 18px 20px 20px;
        box-shadow: 0 18px 40px -12px rgba(15, 23, 42, 0.35), 0 2px 6px rgba(15, 23, 42, 0.12);
      }`,
  });
  await page.locator('.ex-showcase .showcase-event').first().waitFor();
  await page.waitForTimeout(500);
  await page.locator('.ex-showcase').screenshot({ path: png, omitBackground: true });
} finally {
  await browser.close();
  server.kill();
}

execFileSync('python3', [
  '-c',
  `from PIL import Image; im = Image.open(${JSON.stringify(png)}); im.save(${JSON.stringify(out)}, 'WEBP', quality=82, method=6); print(im.size)`,
], { stdio: 'inherit' });
execFileSync('rm', ['-f', png]);
console.log(`hero: wrote ${out}`);
