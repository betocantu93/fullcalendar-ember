// Ember addition: FullCalendar 7's five themes and their palettes, switchable at runtime. Each theme
// is a plugin plus a stylesheet; switching changes the `plugins` arg, which `<FullCalendar>` diffs
// and resets like any other option.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import FullCalendar, { type CalendarOptions, type PluginInput } from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import monarchThemePlugin from 'fullcalendar-ember/themes/monarch';
import breezyThemePlugin from 'fullcalendar-ember/themes/breezy';
import formaThemePlugin from 'fullcalendar-ember/themes/forma';
import pulseThemePlugin from 'fullcalendar-ember/themes/pulse';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import 'fullcalendar-ember/themes/monarch/theme.css';
import 'fullcalendar-ember/themes/monarch/palettes/purple.css';
import 'fullcalendar-ember/themes/breezy/theme.css';
import 'fullcalendar-ember/themes/breezy/palettes/indigo.css';
import 'fullcalendar-ember/themes/forma/theme.css';
import 'fullcalendar-ember/themes/forma/palettes/blue.css';
import 'fullcalendar-ember/themes/pulse/theme.css';
import 'fullcalendar-ember/themes/pulse/palettes/green.css';
import './theming.css';

const THEMES: Record<string, PluginInput> = {
  classic: classicThemePlugin,
  monarch: monarchThemePlugin,
  breezy: breezyThemePlugin,
  forma: formaThemePlugin,
  pulse: pulseThemePlugin,
};

export default class Theming extends Component {
  @tracked theme = 'monarch';

  themes = Object.keys(THEMES);

  get plugins(): PluginInput[] {
    return [...plugins, THEMES[this.theme]!];
  }

  options: CalendarOptions = {
    initialDate: '2023-01-12',
    headerToolbar: {
      left: 'prev,next today',
      center: 'title',
      right: 'dayGridMonth,timeGridWeek,timeGridDay,listMonth',
    },
    navLinks: true,
    editable: true,
    selectable: true,
    dayMaxEvents: true,
    events: [
      { title: 'All Day Event', start: '2023-01-01' },
      { title: 'Long Event', start: '2023-01-07', end: '2023-01-10' },
      { title: 'Conference', start: '2023-01-11', end: '2023-01-13' },
      { title: 'Meeting', start: '2023-01-12T10:30:00', end: '2023-01-12T12:30:00' },
      { title: 'Lunch', start: '2023-01-12T12:00:00' },
      { title: 'Birthday Party', start: '2023-01-13T07:00:00' },
    ],
  };

  changeTheme = (event: Event) => {
    this.theme = (event.target as HTMLSelectElement).value;
  };

  isCurrent = (theme: string) => theme === this.theme;

  <template>
    <div class="example ex-theming">
      <div class="toolbar">
        <label>
          Theme:
          <select {{on "change" this.changeTheme}}>
            {{#each this.themes as |theme|}}
              <option value={{theme}} selected={{this.isCurrent theme}}>{{theme}}</option>
            {{/each}}
          </select>
        </label>
      </div>
      <FullCalendar class="calendar" @options={{this.options}} @plugins={{this.plugins}} />
    </div>
  </template>
}
