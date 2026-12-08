// Generates the modules that mirror one-to-one what upstream generates per adapter
// (`@fullcalendar/vue3/locales/*` comes from `scripts/generate-locales.ts` there):
// - src/locales/<code>.ts: `export { default } from 'fullcalendar/locales/<code>'`, one per locale
//   shipped by the installed `fullcalendar`.
// - dist-css/: the stylesheets (`skeleton.css`, `themes/<name>/theme.css`, palettes), copied from
//   `fullcalendar` so `import 'fullcalendar-ember/skeleton.css'` works like `@fullcalendar/vue3/skeleton.css`.
import {
  cpSync,
  mkdirSync,
  readdirSync,
  rmSync,
  statSync,
  writeFileSync,
} from 'node:fs';
import { createRequire } from 'node:module';
import { dirname, join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(join(root, 'package.json'));
const fcRoot = dirname(require.resolve('fullcalendar/package.json'));

const localesDir = join(root, 'src/locales');
rmSync(localesDir, { recursive: true, force: true });
mkdirSync(localesDir, { recursive: true });
const codes = readdirSync(join(fcRoot, 'locales')).filter((d) =>
  statSync(join(fcRoot, 'locales', d)).isDirectory(),
);
for (const code of codes) {
  writeFileSync(
    join(localesDir, `${code}.ts`),
    `export { default } from 'fullcalendar/locales/${code}';\n`,
  );
}

const cssOut = join(root, 'dist-css');
rmSync(cssOut, { recursive: true, force: true });
const css = [];
function walk(dir) {
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    const full = join(dir, entry.name);
    if (entry.isDirectory()) walk(full);
    else if (entry.name.endsWith('.css')) css.push(relative(fcRoot, full));
  }
}
walk(fcRoot);
for (const file of css) {
  if (file.startsWith('node_modules')) continue;
  mkdirSync(dirname(join(cssOut, file)), { recursive: true });
  cpSync(join(fcRoot, file), join(cssOut, file));
}
console.log(`generate: ${codes.length} locales, ${css.length} stylesheets`);
