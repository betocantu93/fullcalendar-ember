// Port of fullcalendar-workspace examples/vue3-scheduler/src/DemoApp.vue
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import FullCalendar, {
  type CalendarOptions,
  type DateSelectInfo,
  type EventApi,
  type EventClickInfo,
} from 'fullcalendar-ember';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import timeGridPlugin from 'fullcalendar-ember/timegrid';
import interactionPlugin from 'fullcalendar-ember/interaction';
import resourceTimelinePlugin from 'fullcalendar-scheduler/resource-timeline';
import { RESOURCES, INITIAL_EVENTS_WITH_RESOURCES, createEventId } from '../lib/event-utils.ts';
import { SCHEDULER_LICENSE_KEY } from '../lib/license.ts';

import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import '../lib/demo-app.css';

export default class DemoAppScheduler extends Component {
  @tracked weekends = true;
  @tracked currentEvents: EventApi[] = [];

  handleEvents = (events: EventApi[]) => {
    this.currentEvents = events;
  };

  calendarOptions = {
    plugins: [
      classicThemePlugin,
      interactionPlugin, // needed for dateClick
      dayGridPlugin,
      timeGridPlugin,
      resourceTimelinePlugin,
    ],
    schedulerLicenseKey: SCHEDULER_LICENSE_KEY,
    headerToolbar: {
      left: 'prev,next today',
      center: 'title',
      right: 'dayGridMonth,timeGridWeek,resourceTimelineDay',
    },
    initialView: 'resourceTimelineDay',
    initialEvents: INITIAL_EVENTS_WITH_RESOURCES, // alternatively, use the `events` setting to fetch from a feed
    resources: RESOURCES,
    editable: true,
    selectable: true,
    selectMirror: true,
    dayMaxEvents: true,
    select: this.handleDateSelect,
    eventClick: this.handleEventClick,
    eventsSet: this.handleEvents,
    /* you can update a remote database when these fire:
    eventAdd:
    eventChange:
    eventRemove:
    */
  } as CalendarOptions;

  handleWeekendsToggle = () => {
    this.weekends = !this.weekends; // update a property: the @weekends arg below
  };

  handleDateSelect(selectInfo: DateSelectInfo) {
    const title = prompt('Please enter a new title for your event');
    const calendarApi = selectInfo.view.calendar;

    calendarApi.unselect(); // clear date selection

    if (title) {
      calendarApi.addEvent({
        id: createEventId(),
        resourceId: (selectInfo as DateSelectInfo & { resource?: { id: string } }).resource?.id,
        title,
        start: selectInfo.startStr,
        end: selectInfo.endStr,
        allDay: selectInfo.allDay,
      });
    }
  }

  handleEventClick(clickInfo: EventClickInfo) {
    if (confirm(`Are you sure you want to delete the event '${clickInfo.event.title}'`)) {
      clickInfo.event.remove();
    }
  }

  handlePrint = () => {
    window.print();
  };

  <template>
    <div class="demo-app ex-demo-app-scheduler">
      <div class="demo-app-sidebar">
        <div class="demo-app-sidebar-section">
          <h2>Instructions</h2>
          <ul>
            <li>Select dates and you will be prompted to create a new event</li>
            <li>Drag, drop, and resize events</li>
            <li>Click an event to delete it</li>
          </ul>
        </div>
        <div class="demo-app-sidebar-section">
          <label>
            <input type="checkbox" checked={{this.weekends}} {{on "change" this.handleWeekendsToggle}} />
            toggle weekends
          </label>
        </div>
        <div class="demo-app-sidebar-section">
          <button type="button" {{on "click" this.handlePrint}}>Print</button>
        </div>
        <div class="demo-app-sidebar-section">
          <h2>All Events ({{this.currentEvents.length}})</h2>
          <ul>
            {{#each this.currentEvents key="id" as |event|}}
              <li>
                <b>{{event.startStr}}</b>
                <i>{{event.title}}</i>
              </li>
            {{/each}}
          </ul>
        </div>
      </div>
      <div class="demo-app-main">
        <FullCalendar class="demo-app-calendar calendar" @options={{this.calendarOptions}} @weekends={{this.weekends}}>
          <:eventContent as |arg|>
            <b>{{arg.timeText}}</b>
            <i>{{arg.event.title}}</i>
          </:eventContent>
        </FullCalendar>
      </div>
    </div>
  </template>
}
