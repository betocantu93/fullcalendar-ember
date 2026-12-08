/*
The shell around each port of fullcalendar.io/demos: the site's theme picker (theme, palette, light
or dark) and the toolbar it builds per theme (`Ur` in the site's bundle), with the "Add Event" /
"Add Resource" button. The calendar options per demo are in the demos-*.gts files.
*/
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { modifier } from 'ember-modifier';
import FullCalendar, { type CalendarOptions, type PluginInput } from 'fullcalendar-ember';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import monarchThemePlugin from 'fullcalendar-ember/themes/monarch';
import breezyThemePlugin from 'fullcalendar-ember/themes/breezy';
import formaThemePlugin from 'fullcalendar-ember/themes/forma';
import pulseThemePlugin from 'fullcalendar-ember/themes/pulse';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/monarch/theme.css';
import 'fullcalendar-ember/themes/breezy/theme.css';
import 'fullcalendar-ember/themes/forma/theme.css';
import 'fullcalendar-ember/themes/pulse/theme.css';
import './demo.css';

type ThemeName = 'monarch' | 'forma' | 'breezy' | 'pulse' | 'classic';

const THEMES: Record<ThemeName, { plugin: PluginInput; palettes: string[] }> = {
  monarch: { plugin: monarchThemePlugin, palettes: ['purple', 'red', 'green', 'blue', 'yellow'] },
  forma: { plugin: formaThemePlugin, palettes: ['blue', 'red', 'green', 'purple'] },
  breezy: { plugin: breezyThemePlugin, palettes: ['indigo', 'rose', 'emerald', 'amber'] },
  pulse: { plugin: pulseThemePlugin, palettes: ['red', 'blue', 'purple', 'green'] },
  classic: { plugin: classicThemePlugin, palettes: [''] },
};

// Palettes set CSS variables on :root, so only one per theme could be global. Like the site, load
// them as text and scope each to the demos that use it.
const PALETTES: Record<string, () => Promise<{ default: string }>> = {
  'monarch-purple': () => import('fullcalendar-ember/themes/monarch/palettes/purple.css?raw'),
  'monarch-red': () => import('fullcalendar-ember/themes/monarch/palettes/red.css?raw'),
  'monarch-green': () => import('fullcalendar-ember/themes/monarch/palettes/green.css?raw'),
  'monarch-blue': () => import('fullcalendar-ember/themes/monarch/palettes/blue.css?raw'),
  'monarch-yellow': () => import('fullcalendar-ember/themes/monarch/palettes/yellow.css?raw'),
  'forma-blue': () => import('fullcalendar-ember/themes/forma/palettes/blue.css?raw'),
  'forma-red': () => import('fullcalendar-ember/themes/forma/palettes/red.css?raw'),
  'forma-green': () => import('fullcalendar-ember/themes/forma/palettes/green.css?raw'),
  'forma-purple': () => import('fullcalendar-ember/themes/forma/palettes/purple.css?raw'),
  'breezy-indigo': () => import('fullcalendar-ember/themes/breezy/palettes/indigo.css?raw'),
  'breezy-rose': () => import('fullcalendar-ember/themes/breezy/palettes/rose.css?raw'),
  'breezy-emerald': () => import('fullcalendar-ember/themes/breezy/palettes/emerald.css?raw'),
  'breezy-amber': () => import('fullcalendar-ember/themes/breezy/palettes/amber.css?raw'),
  'pulse-red': () => import('fullcalendar-ember/themes/pulse/palettes/red.css?raw'),
  'pulse-blue': () => import('fullcalendar-ember/themes/pulse/palettes/blue.css?raw'),
  'pulse-purple': () => import('fullcalendar-ember/themes/pulse/palettes/purple.css?raw'),
  'pulse-green': () => import('fullcalendar-ember/themes/pulse/palettes/green.css?raw'),
  'classic-default': () => import('fullcalendar-ember/themes/classic/palette.css?raw'),
};
const injected = new Set<string>();

async function injectPalette(theme: ThemeName, palette: string): Promise<string> {
  const key = `${theme}-${palette || 'default'}`;
  if (!injected.has(key)) {
    injected.add(key);
    const css = (await PALETTES[key]?.())?.default ?? '';
    const style = document.createElement('style');
    style.dataset['fcPalette'] = key;
    style.textContent = css
      .replaceAll(':root', `[data-fc-palette="${key}"]`)
      .replaceAll('[data-color-scheme=dark]', `[data-fc-palette="${key}"][data-color-scheme=dark]`);
    document.head.append(style);
  }
  return key;
}

/** The site's per-theme toolbar (`Ur`). */
export function toolbarFor(theme: ThemeName, views: string[]) {
  switch (theme) {
    case 'monarch':
    case 'forma':
      return { start: 'add today prev,next title', end: views.join(',') };
    case 'breezy':
    case 'pulse':
      return { start: 'add prev,today,next', center: 'title', end: views.join(',') };
    case 'classic':
      return { start: 'add today prev,next', center: 'title', end: views.join(',') };
  }
}

export interface DemoSpec {
  id: string;
  title: string;
  blurb: string;
  premium: boolean;
  plugins: PluginInput[];
  options: CalendarOptions;
  availableViews: string[];
  initialView: string;
}

export default class FcioDemo extends Component<{ Args: { demo: DemoSpec } }> {
  @tracked theme: ThemeName = 'monarch';
  @tracked palette = 'purple';
  @tracked colorScheme: 'light' | 'dark' = 'light';
  @tracked paletteKey = '';

  themes = Object.keys(THEMES) as ThemeName[];

  get palettes() {
    return THEMES[this.theme].palettes.filter(Boolean);
  }

  get plugins(): PluginInput[] {
    return [THEMES[this.theme].plugin, ...this.args.demo.plugins];
  }

  get headerToolbar() {
    return toolbarFor(this.theme, this.args.demo.availableViews);
  }

  get buttons() {
    const isScheduler = this.args.demo.options.resources !== undefined;
    const add = {
      text: isScheduler ? 'Add Resource' : 'Add Event',
      click() {
        alert(`handle add ${isScheduler ? 'resource' : 'event'}...`);
      },
    };
    return {
      ...this.args.demo.options.buttons,
      add: this.theme === 'classic' ? add : { isPrimary: true, ...add },
    };
  }

  applyPalette = modifier((element: HTMLElement, [theme, palette]: [ThemeName, string]) => {
    void injectPalette(theme, palette).then((key) => {
      element.dataset['fcPalette'] = key;
    });
  });

  changeTheme = (event: Event) => {
    this.theme = (event.target as HTMLSelectElement).value as ThemeName;
    this.palette = THEMES[this.theme].palettes[0]!;
  };

  changePalette = (event: Event) => {
    this.palette = (event.target as HTMLSelectElement).value;
  };

  toggleDark = (event: Event) => {
    this.colorScheme = (event.target as HTMLInputElement).checked ? 'dark' : 'light';
  };

  isTheme = (theme: string) => theme === this.theme;
  isPalette = (palette: string) => palette === this.palette;

  <template>
    <section class="fcio-demo ex-demos-{{@demo.id}}" data-color-scheme={{this.colorScheme}}>
      <header class="fcio-demo__header">
        <div>
          <h2>{{@demo.title}}{{#if @demo.premium}} <span class="fcio-demo__premium">Premium</span>{{/if}}</h2>
          <p>{{@demo.blurb}}</p>
        </div>
        <div class="fcio-demo__controls">
          <label>Theme
            <select {{on "change" this.changeTheme}}>
              {{#each this.themes as |theme|}}
                <option value={{theme}} selected={{this.isTheme theme}}>{{theme}}</option>
              {{/each}}
            </select>
          </label>
          {{#if this.palettes.length}}
            <label>Color
              <select {{on "change" this.changePalette}}>
                {{#each this.palettes as |palette|}}
                  <option value={{palette}} selected={{this.isPalette palette}}>{{palette}}</option>
                {{/each}}
              </select>
            </label>
          {{/if}}
          <label><input type="checkbox" {{on "change" this.toggleDark}} /> dark</label>
        </div>
      </header>
      <div class="fcio-demo__calendar" data-color-scheme={{this.colorScheme}} {{this.applyPalette this.theme this.palette}}>
        <FullCalendar
          class="calendar"
          @options={{@demo.options}}
          @plugins={{this.plugins}}
          @headerToolbar={{this.headerToolbar}}
          @buttons={{this.buttons}}
          @initialView={{@demo.initialView}}
          @colorScheme={{this.colorScheme}}
        />
      </div>
    </section>
  </template>
}
