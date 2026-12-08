// Ember addition: Ember components in a calendar built with FullCalendar's plain JavaScript API,
// without <FullCalendar>. createContentRenderer plugs Ember's renderComponent into
// `new Calendar()`: each event's component gets FullCalendar's argument as @arg, updates in place,
// and is destroyed with its container.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import { getOwner } from '@ember/owner';
import type Owner from '@ember/owner';
import type { TOC } from '@ember/component/template-only';
import { modifier } from 'ember-modifier';
import { Calendar } from 'fullcalendar';
import { createContentRenderer, type EventDisplayInfo } from 'fullcalendar-ember';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import interactionPlugin from 'fullcalendar-ember/interaction';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './hand-built-calendar.css';

const EventCard: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
  <div class="hb-event">
    <span class="hb-dot" style="background: {{@arg.event.color}}"></span>
    {{@arg.event.title}}
  </div>
</template>;

export default class HandBuiltCalendar extends Component {
  @tracked mounted = 0;
  calendar: Calendar | null = null;

  setup = modifier((element: HTMLElement) => {
    const content = createContentRenderer(getOwner(this) as Owner, { eventContent: EventCard });
    const calendar = (this.calendar = new Calendar(element, {
      plugins: [classicThemePlugin, dayGridPlugin, interactionPlugin],
      initialDate: '2023-01-12',
      headerToolbar: { left: 'prev,next today', center: 'title', right: '' },
      editable: true,
      events: [
        { id: '1', title: 'All Day Event', start: '2023-01-01' },
        { id: '2', title: 'Long Event', start: '2023-01-07', end: '2023-01-10', color: '#16a34a' },
        { id: '3', title: 'Conference', start: '2023-01-11', end: '2023-01-13', color: '#9333ea' },
        { id: '4', title: 'Meeting', start: '2023-01-12T10:30:00' },
        { id: '5', title: 'Birthday Party', start: '2023-01-13T07:00:00', color: '#db2777' },
      ],
      ...content.options,
    }));
    calendar.render();
    return () => {
      calendar.destroy();
      content.destroy();
      this.calendar = null;
    };
  });

  // the Calendar API changes the event; its EventCard re-renders in place
  rename = () => {
    const event = this.calendar?.getEventById('4');
    event?.setProp('title', event.title === 'Meeting' ? 'Meeting (moved online)' : 'Meeting');
  };

  <template>
    <div class="example ex-hand-built-calendar">
      <p class="hb-toolbar">
        <button type="button" {{on "click" this.rename}}>Rename "Meeting" through the Calendar API</button>
      </p>
      <div class="calendar" {{this.setup}}></div>
    </div>
  </template>
}
