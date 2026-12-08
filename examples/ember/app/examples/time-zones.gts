// Ember addition (fullcalendar.io's own time zone demo was unreachable from where this was ported):
// switching the `timeZone` option at runtime. FullCalendar 7 handles named zones itself, through
// Temporal (temporal-polyfill), so no time zone plugin is needed.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import type { TOC } from '@ember/component/template-only';
import FullCalendar, { type CalendarOptions, type EventDisplayInfo } from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './time-zones.css';

const ZONES = ['local', 'UTC', 'America/New_York', 'America/Mexico_City', 'Europe/Madrid', 'Asia/Tokyo'];

const TimedEvent: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
  <div class="tz-event">
    {{#if @arg.timeText}}<b>{{@arg.timeText}}</b>{{/if}}
    <span>{{@arg.event.title}}</span>
  </div>
</template>;

export default class TimeZones extends Component {
  @tracked timeZone = 'local';

  options: CalendarOptions = {
    plugins: [...plugins, classicThemePlugin],
    initialDate: '2023-01-12',
    initialView: 'timeGridWeek',
    headerToolbar: {
      left: 'prev,next today',
      center: 'title',
      right: 'dayGridMonth,timeGridWeek,timeGridDay,listWeek',
    },
    nowIndicator: true,
    editable: true,
    // fixed instants (UTC offsets): they move on the grid when the zone changes
    events: [
      { title: 'Standup (09:00 UTC)', start: '2023-01-10T09:00:00Z', end: '2023-01-10T09:30:00Z' },
      { title: 'Review (16:00 UTC)', start: '2023-01-12T16:00:00Z', end: '2023-01-12T17:30:00Z' },
      { title: 'Launch (13:00 -06:00)', start: '2023-01-13T13:00:00-06:00' },
      { title: 'All-day offsite', start: '2023-01-11' },
    ],
  };

  zones = ZONES;

  changeZone = (event: Event) => {
    this.timeZone = (event.target as HTMLSelectElement).value;
  };

  isCurrent = (zone: string) => zone === this.timeZone;

  <template>
    <div class="example ex-time-zones">
      <div class="toolbar">
        <label>
          Time zone:
          <select {{on "change" this.changeZone}}>
            {{#each this.zones as |zone|}}
              <option value={{zone}} selected={{this.isCurrent zone}}>{{zone}}</option>
            {{/each}}
          </select>
        </label>
      </div>
      <FullCalendar class="calendar" @options={{this.options}} @timeZone={{this.timeZone}}>
        <:eventContent as |arg|>
          <TimedEvent @arg={{arg}} />
        </:eventContent>
      </FullCalendar>
    </div>
  </template>
}

