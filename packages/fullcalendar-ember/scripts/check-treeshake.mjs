// Bundles a consumer that imports only `FullCalendar` and the daygrid plugin (Vite library build,
// Ember packages external) and checks that unused plugins (timegrid, list, multimonth, interaction)
// and the locales did not make it in. Run after `pnpm build`.
import { build } from 'vite';
import {
  mkdirSync,
  readFileSync,
  readdirSync,
  rmSync,
  writeFileSync,
} from 'node:fs';
import { join } from 'node:path';

// inside the package (tmp/ is gitignored), so `fullcalendar-ember` resolves to this package's exports
const dir = join(process.cwd(), 'tmp/treeshake');
rmSync(dir, { recursive: true, force: true });
mkdirSync(dir, { recursive: true });
const entry = join(dir, 'entry.js');
writeFileSync(
  entry,
  `import FullCalendar from 'fullcalendar-ember';\nimport dayGridPlugin from 'fullcalendar-ember/daygrid';\nexport { FullCalendar, dayGridPlugin };\n`,
);

await build({
  configFile: false,
  logLevel: 'error',
  root: process.cwd(),
  build: {
    outDir: join(dir, 'out'),
    minify: false,
    lib: { entry, formats: ['es'], fileName: 'bundle' },
    rollupOptions: {
      external: (id) => /^(@ember|@glimmer|ember-|@embroider)/.test(id),
    },
  },
});

const out = readdirSync(join(dir, 'out'))
  .map((f) => readFileSync(join(dir, 'out', f), 'utf8'))
  .join('\n');
const forbidden = {
  timegrid: /name:\s*['"]timegrid['"]/,
  list: /name:\s*['"]list['"]/,
  multimonth: /name:\s*['"]multimonth['"]/,
  interaction: /name:\s*['"]interaction['"]/,
  locales: /code:\s*['"]es['"]/,
};
const required = { daygrid: /name:\s*['"]daygrid['"]/ };
const found = Object.entries(forbidden)
  .filter(([, re]) => re.test(out))
  .map(([k]) => k);
const missing = Object.entries(required)
  .filter(([, re]) => !re.test(out))
  .map(([k]) => k);
const kb = (Buffer.byteLength(out) / 1024).toFixed(0);
if (found.length || missing.length) {
  console.error(
    `tree-shaking: unexpected ${found.join(', ') || '-'}; missing ${missing.join(', ') || '-'} (${kb} KB)`,
  );
  process.exit(1);
}
console.log(
  `tree-shaking: ok, FullCalendar + daygrid only (${kb} KB unminified, Ember external)`,
);
