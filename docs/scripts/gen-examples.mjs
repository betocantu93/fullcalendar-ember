// Writes one docs page per example (docs/examples/<name>.md) from tests/UPSTREAM.json: the live
// demo, a link to the upstream source it ports, and its code. Also writes the sidebar catalog.
import { existsSync, readFileSync, writeFileSync } from 'node:fs';
import { basename, dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const docs = join(dirname(fileURLToPath(import.meta.url)), '..');
const root = join(docs, '..');
const upstream = JSON.parse(readFileSync(join(root, 'tests/UPSTREAM.json'), 'utf8'));
const repo = `${upstream.repo}/blob/${upstream.commit}`;

const title = (name) =>
  name
    .replace(/^demo-app-scheduler$/, 'Demo app (scheduler)')
    .replace(/^demo-app$/, 'Demo app')
    .replace(/-/g, ' ')
    .replace(/^./, (c) => c.toUpperCase())
    .replace(/\bhscroll\b/, 'horizontal scroll')
    .replace(/\bes\b/, '(Spanish)')
    .replace(/\b2cals\b/, 'between two calendars');

// examples that fill their container (position: fixed) or demonstrate sticky headers while scrolling
const FIXED_HEIGHT = /full-height|sticky-header|demo-app/;

const groups = { demos: [], standard: [], premium: [], ember: [] };
const entries = [
  ...upstream.examples.map((e) => ({ ...e, group: e.upstream.startsWith('examples/') ? 'demos' : e.upstream.startsWith('premium/') ? 'premium' : 'standard' })),
  ...upstream.emberAdditions.map((port) => ({ port, group: 'ember' })),
];

for (const e of entries) {
  const name = basename(e.port).replace(/\.g[jt]s$/, '');
  const css = e.port.replace(/\.g[jt]s$/, '.css');
  const files = [e.port, ...(existsSync(join(root, css)) ? [css] : [])];
  const premium = e.group === 'premium' || /scheduler|license/.test(readFileSync(join(root, e.port), 'utf8'));
  const height = FIXED_HEIGHT.test(name) ? ' height="640px"' : '';
  const md = [
    '---',
    'pageClass: example-page',
    'aside: false',
    '---',
    '',
    `# ${title(name)}`,
    '',
    e.upstream
      ? `Port of [\`${e.upstream}\`](${repo}/${e.upstream}) from FullCalendar ${upstream.version}.`
      : 'An Ember addition: not a port of an upstream example.',
    ...(premium
      ? ['', '::: info Premium', 'Uses FullCalendar Premium plugins with the public evaluation license key. See [Premium plugins](/guide/premium).', ':::']
      : []),
    '',
    `<EmberDemo name="${name}"${height} />`,
    '',
    '::: code-group',
    '',
    ...files.map((f) => `<<< @/../${f}`),
    '',
    ':::',
    '',
  ].join('\n');
  writeFileSync(join(docs, 'examples', `${name}.md`), md);
  groups[e.group].push({ text: title(name), link: `/examples/${name}` });
}

writeFileSync(join(docs, 'examples', 'catalog.json'), JSON.stringify(groups, null, 2) + '\n');
console.log(`gen-examples: ${entries.length} pages`);
