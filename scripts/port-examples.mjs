// One-off porting aid (kept for re-syncing with upstream): converts FullCalendar's vanilla example
// pages (standard/packages/vanilla/examples, premium/packages/vanilla-scheduler/examples) into
// Ember components in examples/ember/app/examples/<name>.gjs + <name>.css.
//
//   node scripts/port-examples.mjs <path to fullcalendar-workspace> [--force]
//
// Pages with more than one calendar config and a `<div id="calendar">` (custom DOM, extra scripts)
// are reported as "manual" and skipped: those are ported by hand. Existing files are kept unless
// --force.
import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { basename, dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const [workspace, ...flags] = process.argv.slice(2);
const force = flags.includes('--force');
const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const outDir = join(root, 'examples/ember/app/examples');
mkdirSync(outDir, { recursive: true });

const sources = [
  ['standard', join(workspace, 'standard/packages/vanilla/examples')],
  ['premium', join(workspace, 'premium/packages/vanilla-scheduler/examples')],
];

function matchBrace(text, start) {
  let depth = 0;
  let quote = null;
  for (let i = start; i < text.length; i++) {
    const c = text[i];
    if (quote) {
      if (c === '\\') i++;
      else if (c === quote) quote = null;
      continue;
    }
    if (c === '/' && text[i + 1] === '/') i = text.indexOf('\n', i);
    else if (c === '/' && text[i + 1] === '*') i = text.indexOf('*/', i) + 1;
    else if (c === "'" || c === '"' || c === '`') quote = c;
    else if (c === '{') depth++;
    else if (c === '}' && --depth === 0) return i;
  }
  throw new Error('unbalanced');
}

function dedent(text, by) {
  return text
    .split('\n')
    .map((l) => (l.startsWith(' '.repeat(by)) ? l.slice(by) : l.trimStart() === '' ? '' : l))
    .join('\n');
}

/*
Scopes the page's stylesheet to the example's wrapper: `html`/`body` become the wrapper, every
other selector is prefixed with it, and `#calendar` becomes `.calendar` (the component's class).
*/
function scopeCss(css, scope) {
  const scopeSelector = (sel) =>
    sel
      .split(',')
      .map((part) => {
        let p = part.trim().replace(/#calendar(?![\w-])/g, '.calendar');
        if (/^(html|body)\b/.test(p)) return p.replace(/^(html|body)\b/, scope);
        return `${scope} ${p}`;
      })
      .join(', ');
  let out = '';
  let i = 0;
  while (i < css.length) {
    const open = css.indexOf('{', i);
    if (open < 0) {
      out += css.slice(i);
      break;
    }
    const head = css.slice(i, open);
    const comments = head.match(/^[\s\S]*\*\//)?.[0] ?? '';
    const sel = head.slice(comments.length);
    if (sel.trim().startsWith('@')) {
      const close = matchBrace(css, open);
      out += comments + sel + '{' + scopeCss(css.slice(open + 1, close), scope) + '}';
      i = close + 1;
    } else {
      const close = css.indexOf('}', open);
      const lead = sel.match(/^\s*/)[0];
      // dedupe `.ex-x, .ex-x` from `html, body`
      const scoped = [...new Set(scopeSelector(sel).split(', '))].join(', ');
      out += comments + lead + scoped + ' ' + css.slice(open, close + 1);
      i = close + 1;
    }
  }
  return out;
}

const report = { auto: [], manual: [] };

for (const [kind, dir] of sources) {
  for (const file of readdirSync(dir).filter((f) => f.endsWith('.html')).sort()) {
    const name = (kind === 'premium' && file === 'responsive.html' ? 'scheduler-' : '') + basename(file, '.html');
    const html = readFileSync(join(dir, file), 'utf8');
    const body = html.match(/<body>([\s\S]*)<\/body>/)[1].trim();
    const calls = html.match(/new FullCalendar\.Calendar\(/g)?.length ?? 0;
    const simpleBody = (body.match(/<div id='calendar'><\/div>/g) ?? []).length === 1;
    const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];
    const before = script.slice(script.indexOf('{', script.indexOf('DOMContentLoaded')) + 1, script.indexOf('var calendar = new'));
    const extraCode = before.replace(/var calendarEl = document\.getElementById\('calendar'\);/, '').trim();
    const ctor = script.indexOf('new FullCalendar.Calendar(calendarEl, ');
    if (calls !== 1 || !simpleBody || extraCode || ctor < 0) {
      report.manual.push(`${kind}/${file}`);
      continue;
    }
    const objStart = script.indexOf('{', ctor);
    const objEnd = matchBrace(script, objStart);
    const rest = script.slice(objEnd + 1);
    const closing = rest.match(/^\);\s*calendar\.render\(\);\s*\}\);/);
    if (!closing) {
      report.manual.push(`${kind}/${file}`);
      continue;
    }
    // helper functions declared after the DOMContentLoaded handler move to module scope
    const helpers = dedent(rest.slice(closing[0].length).replace(/^\n+/, ''), 2).trimEnd();
    const literal = dedent(script.slice(objStart, objEnd + 1), 4);
    // upstream's callbacks close over the page's `calendar` variable: Ember gets it from @ref
    const usesCalendar = /\bcalendar\./.test(literal);
    // global locale scripts register locales; modules pass them in the `locales` option
    const localeCodes = [...html.matchAll(/dist\/locales\/([\w-]+)\/global\.js/g)].map((m) => m[1]);
    const localeIdent = (code) => code.replace(/-(\w)/g, (_, c) => c.toUpperCase()) + 'Locale';
    const theme = html.match(/themes\/(\w+)\/theme\.css/)[1];
    const cssLinks = [...html.matchAll(/href='[^']*?dist\/((?:skeleton|themes\/[^']+)\.css)'/g)].map((m) => m[1]);
    const style = scopeCss(html.match(/<style>([\s\S]*?)<\/style>/)?.[1] ?? '', `.ex-${name}`);

    const lines = [
      `// Port of fullcalendar-workspace ${kind === 'standard' ? 'standard/packages/vanilla' : 'premium/packages/vanilla-scheduler'}/examples/${file}`,
      `import FullCalendar from 'fullcalendar-ember';`,
      `import { plugins } from 'fullcalendar-ember/all';`,
      `import ${theme}ThemePlugin from 'fullcalendar-ember/themes/${theme}';`,
      ...(kind === 'premium' ? [`import { plugins as schedulerPlugins } from 'fullcalendar-scheduler/all';`, `import { SCHEDULER_LICENSE_KEY } from '../lib/license.ts';`] : []),
      ...localeCodes.map((code) => `import ${localeIdent(code)} from 'fullcalendar-ember/locales/${code}';`),
      ...cssLinks.map((c) => `import 'fullcalendar-ember/${c}';`),
      `import './${name}.css';`,
      '',
      ...(usesCalendar
        ? [
            '// the Calendar API, for the callbacks below (upstream keeps it in a `calendar` variable)',
            'let calendar;',
            'const setCalendar = (fullCalendar) => {',
            '  calendar = fullCalendar?.getApi();',
            '};',
            '',
          ]
        : []),
      `const options = {`,
      `  plugins: [...plugins, ${kind === 'premium' ? '...schedulerPlugins, ' : ''}${theme}ThemePlugin],`,
      ...(kind === 'premium' ? ['  schedulerLicenseKey: SCHEDULER_LICENSE_KEY,'] : []),
      ...(localeCodes.length ? [`  locales: [${localeCodes.map(localeIdent).join(', ')}],`] : []),
      literal.slice(1, -1).replace(/^\n/, '').replace(/\s+$/, ''),
      '};',
      '',
      ...(helpers ? [helpers, ''] : []),
      `<template>`,
      `  <div class="example ex-${name}">`,
      ...dedent(body, 2)
        .replace("<div id='calendar'></div>", `<FullCalendar class="calendar" @options={{options}}${usesCalendar ? ' @ref={{setCalendar}}' : ''} />`)
        .split('\n')
        .map((l) => (l ? `    ${l}` : l)),
      `  </div>`,
      `</template>`,
      '',
    ];
    const target = join(outDir, `${name}.gjs`);
    if (existsSync(target) && !force) continue;
    writeFileSync(target, lines.join('\n'));
    writeFileSync(join(outDir, `${name}.css`), dedent(style.replace(/^\n+/, ''), 2).trimEnd() + '\n');
    report.auto.push(`${kind}/${file} -> ${name}.gjs`);
  }
}

console.log(`auto (${report.auto.length}):\n  ${report.auto.join('\n  ')}`);
console.log(`manual (${report.manual.length}):\n  ${report.manual.join('\n  ')}`);
