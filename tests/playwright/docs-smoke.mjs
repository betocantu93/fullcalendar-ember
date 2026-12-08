// Loads every page of the built docs site and fails on any page error, console error, failed request
// or demo that rendered no calendar. The docs build alone can't catch a demo that crashes at runtime.
//
//   pnpm build && DOCS_BASE=/fullcalendar-ember/ pnpm docs:build
//   node tests/playwright/docs-smoke.mjs [base=/fullcalendar-ember/]
import { chromium } from '@playwright/test';
import { createServer } from 'node:http';
import { readFile, readdir } from 'node:fs/promises';
import { extname, join, relative, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const dist = resolve(fileURLToPath(import.meta.url), '../../../docs/.vitepress/dist');
const base = process.argv.find((a) => a.startsWith('base='))?.slice(5) ?? process.env.DOCS_BASE ?? '/';
const types = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.svg': 'image/svg+xml', '.json': 'application/json', '.woff2': 'font/woff2' };

const server = createServer(async (req, res) => {
  const path = decodeURIComponent(new URL(req.url, 'http://x').pathname);
  if (!path.startsWith(base)) return res.writeHead(404).end();
  let file = join(dist, path.slice(base.length));
  if (file.endsWith('/')) file += 'index.html';
  try {
    const body = await readFile(file);
    res.writeHead(200, { 'content-type': types[extname(file)] ?? 'application/octet-stream' }).end(body);
  } catch {
    res.writeHead(404).end();
  }
});
await new Promise((r) => server.listen(0, r));
const origin = `http://localhost:${server.address().port}`;

async function htmlPages(dir) {
  const out = [];
  for (const entry of await readdir(dir, { withFileTypes: true })) {
    const full = join(dir, entry.name);
    if (entry.isDirectory()) out.push(...(await htmlPages(full)));
    else if (entry.name.endsWith('.html') && entry.name !== '404.html') out.push(relative(dist, full));
  }
  return out;
}

const browser = await chromium.launch(process.env.PLAYWRIGHT_CHROMIUM_PATH ? { executablePath: process.env.PLAYWRIGHT_CHROMIUM_PATH } : {});
const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
const problems = [];
let current = '';
page.on('pageerror', (e) => !e.message.startsWith('ResizeObserver loop') && problems.push(`${current}: ${e.message}`));
page.on('console', (m) => m.type() === 'error' && problems.push(`${current}: console: ${m.text()}`));
page.on('response', (r) => r.status() >= 400 && problems.push(`${current}: ${r.status()} ${r.url()}`));

let demos = 0;
for (const path of await htmlPages(dist)) {
  current = path;
  await page.goto(`${origin}${base}${path}`, { waitUntil: 'networkidle' });
  // every page: a title, a description, and no broken images
  const meta = await page.evaluate(() => ({
    title: document.title.trim(),
    description: document.querySelector('meta[name="description"]')?.getAttribute('content')?.trim() ?? '',
    ogTitle: document.querySelector('meta[property="og:title"]')?.getAttribute('content') ?? '',
    brokenImages: [...document.images].filter((img) => img.complete && img.naturalWidth === 0).map((img) => img.src),
  }));
  if (!meta.title) problems.push(`${path}: no <title>`);
  if (!meta.description) problems.push(`${path}: no meta description`);
  if (!meta.ogTitle) problems.push(`${path}: no og:title`);
  for (const src of meta.brokenImages) problems.push(`${path}: broken image ${src}`);

  const count = await page.locator('.ember-demo').count();
  for (let i = 0; i < count; i++) {
    const demo = page.locator('.ember-demo').nth(i);
    await demo.scrollIntoViewIfNeeded();
    try {
      await demo.locator('[role="grid"], [role="table"], [role="toolbar"], [role="list"]').first().waitFor({ timeout: 10_000 });
      demos++;
    } catch {
      problems.push(`${path}: demo ${i + 1} rendered no calendar`);
    }
  }
}
await browser.close();
server.close();

if (problems.length) {
  console.error(`docs smoke: ${problems.length} problem(s)\n${problems.join('\n')}`);
  process.exit(1);
}
console.log(`docs smoke: ${demos} demos rendered, every page has title and description meta, no errors`);
