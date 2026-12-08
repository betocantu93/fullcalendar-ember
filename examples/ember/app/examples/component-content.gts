// Ember addition: content as components. A component passed as a content option gets FullCalendar's
// argument as @arg and is rendered with Ember's renderComponent, straight into each container
// (the default). Components are full Glimmer components: their own tracked state, {{on}}, services.
// - @eventContent: a function picking a component per event (all-day vs timed)
// - @dayHeaderContent: a component given directly
// Compare with the named-block style in the custom-rendering example.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import type { TOC } from '@ember/component/template-only';
import FullCalendar, { type CalendarOptions, type DayHeaderInfo, type EventDisplayInfo } from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './component-content.css';

/** A timed event, with its own state: star it (the star lives in the component). */
class TimedEvent extends Component<{ Args: { arg: EventDisplayInfo } }> {
  @tracked starred = false;

  toggle = (event: Event) => {
    event.stopPropagation(); // don't trigger eventClick
    this.starred = !this.starred;
  };

  <template>
    <div class="cc-event cc-timed {{if this.starred 'cc-starred'}}">
      <button type="button" class="cc-star" aria-pressed={{if this.starred "true" "false"}} {{on "click" this.toggle}}>
        {{if this.starred "★" "☆"}}
      </button>
      <b>{{@arg.timeText}}</b>
      <span>{{@arg.event.title}}</span>
    </div>
  </template>
}

/** An all-day event: a plain template-only component. */
const AllDayEvent: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
  <div class="cc-event cc-all-day">📌 {{@arg.event.title}}</div>
</template>;

const DayHeader: TOC<{ Args: { arg: DayHeaderInfo } }> = <template>
  <span class="cc-day-header">{{@arg.text}}</span>
</template>;

export default class ComponentContent extends Component {
  options: CalendarOptions = {
    plugins: [...plugins, classicThemePlugin],
    initialDate: '2023-01-12',
    initialView: 'timeGridWeek',
    headerToolbar: { left: 'prev,next today', center: 'title', right: 'dayGridMonth,timeGridWeek,listWeek' },
    slotMinTime: '08:00:00',
    slotMaxTime: '19:00:00',
    events: [
      { title: 'Conference', start: '2023-01-10', end: '2023-01-13' },
      { title: 'Standup', start: '2023-01-09T09:00:00', end: '2023-01-09T09:30:00' },
      { title: 'Meeting', start: '2023-01-12T10:30:00', end: '2023-01-12T12:30:00' },
      { title: 'Lunch', start: '2023-01-12T12:30:00', end: '2023-01-12T13:30:00' },
      { title: 'Happy Hour', start: '2023-01-12T17:30:00', end: '2023-01-12T18:30:00' },
      { title: 'Birthday Party', start: '2023-01-13T15:00:00', end: '2023-01-13T17:00:00' },
    ],
  };

  // a function picking a component per event, like returning JSX in React
  eventContent = (arg: EventDisplayInfo) => (arg.event.allDay ? AllDayEvent : TimedEvent);

  dayHeaderContent = DayHeader;

  <template>
    <div class="example ex-component-content">
      <FullCalendar
        class="calendar"
        @options={{this.options}}
        @eventContent={{this.eventContent}}
        @dayHeaderContent={{this.dayHeaderContent}}
      />
    </div>
  </template>
}
