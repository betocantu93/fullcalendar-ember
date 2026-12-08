import { defineConfig } from 'vitepress';
import type { Plugin } from 'vite';
import { readFileSync } from 'node:fs';
import { ember, extensions } from '@embroider/vite';
import { babel } from '@rollup/plugin-babel';

// GitHub Pages serves the site from /fullcalendar-ember/; local dev and preview use /.
const base = process.env.DOCS_BASE ?? '/';

// written by scripts/gen-examples.mjs (runs before dev/build)
const catalog = JSON.parse(readFileSync(new URL('../examples/catalog.json', import.meta.url), 'utf8'));

/**
 * Vue owns `.md`/`.vue`; Ember compiles `.gjs`/`.gts` (the examples) and the addon's dist through
 * `@embroider/vite` and the Babel chain in `docs/babel.config.cjs`. Babel skips VitePress, Vue and
 * Markdown modules: they need none of the Ember transforms.
 *
 * Do not add `@glimmer/tracking` to docs/package.json: declared, the demos' imports resolve to the
 * npm package (with its own `@glimmer/validator`) instead of ember-source's, and `@tracked` fields
 * stop re-rendering. Undeclared, Embroider resolves it to ember-source. (Lesson from ember-flow.)
 */
const notEmber = [
  /\.vue($|\?)/,
  /\.md($|\?)/,
  /[\\/]node_modules[\\/](\.pnpm[\\/][^\\/]+[\\/]node_modules[\\/])?(vitepress|vue|@vue|@vueuse|shiki|@shikijs|@docsearch|minisearch|mark\.js|focus-trap|tabbable)[\\/]/,
];

/**
 * In `build`, Embroider's resolver emits `@embroider/virtual/vendor.{js,css}` (empty here). VitePress
 * links the first CSS asset of the client bundle as the site stylesheet, so the empty vendor.css would
 * replace the theme's CSS. Nothing imports these files.
 */
function dropEmbroiderVirtualAssets(): Plugin {
  return {
    name: 'docs:drop-embroider-virtual-assets',
    enforce: 'post',
    generateBundle(_options, bundle) {
      for (const [fileName, output] of Object.entries(bundle)) {
        if (output.type === 'asset' && /(^|\/)embroider-virtual-/.test(fileName)) {
          delete bundle[fileName];
        }
      }
    },
  };
}

export default defineConfig({
  title: 'fullcalendar-ember',
  description: 'FullCalendar for Ember: the <FullCalendar> component, with Glimmer content injection.',
  base,
  cleanUrls: true,
  lastUpdated: false,
  head: [
    ['link', { rel: 'icon', href: `${base}favicon.svg`, type: 'image/svg+xml' }],
    ['meta', { name: 'theme-color', content: '#3788d8' }],
    ['meta', { property: 'og:type', content: 'website' }],
    ['meta', { property: 'og:site_name', content: 'fullcalendar-ember' }],
    ['meta', { property: 'og:image', content: `https://betocantu93.github.io/fullcalendar-ember/hero.webp` }],
    ['meta', { name: 'twitter:card', content: 'summary_large_image' }],
  ],
  transformPageData(pageData) {
    // every page gets og:title / og:description from its own title and description
    const title = pageData.frontmatter.title ?? pageData.title;
    const description = pageData.frontmatter.description ?? pageData.description;
    pageData.frontmatter.head ??= [];
    pageData.frontmatter.head.push(
      ['meta', { property: 'og:title', content: title ? `${title} | fullcalendar-ember` : 'fullcalendar-ember' }],
      ['meta', { property: 'og:description', content: description || 'FullCalendar 7 for Ember.' }],
    );
  },

  themeConfig: {
    logo: '/favicon.svg',
    nav: [
      { text: 'Guide', link: '/guide/getting-started' },
      { text: 'Examples', link: '/examples/' },
      { text: 'API', link: '/guide/api' },
      { text: 'FullCalendar docs', link: 'https://fullcalendar.io/docs' },
    ],
    socialLinks: [{ icon: 'github', link: 'https://github.com/betocantu93/fullcalendar-ember' }],
    sidebar: {
      '/examples/': [
        { text: 'Examples', items: [{ text: 'Overview', link: '/examples/' }] },
        { text: 'fullcalendar.io demos', items: catalog.site },
        { text: 'Demo projects', items: catalog.demos },
        { text: 'Standard', collapsed: false, items: catalog.standard },
        { text: 'Premium (Scheduler)', collapsed: false, items: catalog.premium },
        { text: 'Ember additions', items: catalog.ember },
      ],
      '/': [
        {
          text: 'Guide',
          items: [
            { text: 'Installation', link: '/guide/getting-started' },
            { text: 'Options, handlers, modifying options', link: '/guide/options' },
            { text: 'Content injection', link: '/guide/custom-content' },
            { text: 'Calendar API', link: '/guide/api' },
            { text: 'Custom toolbar markup', link: '/guide/controller' },
            { text: 'FullCalendar Premium', link: '/guide/premium' },
            { text: 'TypeScript', link: '/guide/typescript' },
            { text: 'Performance', link: '/guide/performance' },
            { text: 'Differences from upstream', link: '/guide/differences' },
          ],
        },
      ],
    },
    search: { provider: 'local' },
    outline: { level: [2, 3] },
    footer: {
      message:
        'MIT licensed. FullCalendar is © Adam Shaw (MIT); FullCalendar Premium is commercial, see fullcalendar.io/license.',
    },
  },

  vite: {
    plugins: [
      ember(),
      babel({
        babelHelpers: 'inline',
        extensions,
        exclude: notEmber,
      }),
      dropEmbroiderVirtualAssets(),
    ],
    // ember() turns Vite's esbuild TypeScript transform off (Babel compiles Ember's TS so decorators
    // work). Turn it back on for the Vue side only: `<script lang="ts">` blocks and the theme's .ts.
    esbuild: {
      include: [/\.vue\?vue&.*lang\.ts$/, /[\\/]\.vitepress[\\/].*\.m?ts$/],
    },
    resolve: {
      // ember() replaces Vite's default extension list; keep Vue's.
      extensions: [...extensions, '.vue'],
    },
    build: {
      minify: 'esbuild',
    },
    server: {
      port: 5173,
      fs: { allow: ['..'] },
      watch: { ignored: ['!**/node_modules/fullcalendar-ember/**'] },
    },
  },
});
