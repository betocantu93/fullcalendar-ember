// Port of fullcalendar-workspace premium/packages/vanilla-scheduler/examples/timeline-external-dragging.html
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import { plugins as schedulerPlugins } from 'fullcalendar-scheduler/all';
import { SCHEDULER_LICENSE_KEY } from '../lib/license.ts';
import { draggable } from '../lib/draggable.js';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './timeline-external-dragging.css';

export default class TimelineExternalDragging extends Component {
  /* the external events: upstream hardcodes them in the HTML */
  @tracked externalEvents = ['My Event 1', 'My Event 2', 'My Event 3', 'My Event 4', 'My Event 5'];
  @tracked removeAfterDrop = false;

  eventData = (eventEl) => {
    return {
      title: eventEl.innerText.trim()
    };
  };

  toggleRemoveAfterDrop = (event) => {
    this.removeAfterDrop = event.target.checked;
  };

  removeDragged(draggedEl) {
    const title = draggedEl.innerText.trim();
    const index = this.externalEvents.indexOf(title);
    this.externalEvents = this.externalEvents.filter((_, i) => i !== index);
  }

  options = {
    plugins: [...plugins, ...schedulerPlugins, classicThemePlugin],
    schedulerLicenseKey: SCHEDULER_LICENSE_KEY,
    now: '2023-01-07',
    editable: true, // enable draggable events
    droppable: true, // this allows things to be dropped onto the calendar
    aspectRatio: 1.8,
    scrollTime: '00:00', // undo default 6am scrollTime
    headerToolbar: {
      left: 'today prev,next',
      center: 'title',
      right: 'resourceTimelineDay,resourceTimelineThreeDays,timeGridWeek,dayGridMonth'
    },
    initialView: 'resourceTimelineDay',
    views: {
      resourceTimelineThreeDays: {
        type: 'resourceTimeline',
        duration: { days: 3 },
      }
    },
    buttons: {
      resourceTimelineThreeDays: {
        text: '3 days',
      }
    },
    resourceColumnHeaderContent: 'Rooms',
    resources: [
      { id: 'a', title: 'Auditorium A' },
      { id: 'b', title: 'Auditorium B', eventColor: 'green' },
      { id: 'c', title: 'Auditorium C', eventColor: 'orange' },
      { id: 'd', title: 'Auditorium D', children: [
        { id: 'd1', title: 'Room D1' },
        { id: 'd2', title: 'Room D2' }
      ] },
      { id: 'e', title: 'Auditorium E' },
      { id: 'f', title: 'Auditorium F', eventColor: 'red' },
      { id: 'g', title: 'Auditorium G' },
      { id: 'h', title: 'Auditorium H' },
      { id: 'i', title: 'Auditorium I' },
      { id: 'j', title: 'Auditorium J' },
      { id: 'k', title: 'Auditorium K' },
      { id: 'l', title: 'Auditorium L' },
      { id: 'm', title: 'Auditorium M' },
      { id: 'n', title: 'Auditorium N' },
      { id: 'o', title: 'Auditorium O' },
      { id: 'p', title: 'Auditorium P' },
      { id: 'q', title: 'Auditorium Q' },
      { id: 'r', title: 'Auditorium R' },
      { id: 's', title: 'Auditorium S' },
      { id: 't', title: 'Auditorium T' },
      { id: 'u', title: 'Auditorium U' },
      { id: 'v', title: 'Auditorium V' },
      { id: 'w', title: 'Auditorium W' },
      { id: 'x', title: 'Auditorium X' },
      { id: 'y', title: 'Auditorium Y' },
      { id: 'z', title: 'Auditorium Z' }
    ],
    events: [
      { id: '1', resourceId: 'b', start: '2023-01-07T02:00:00', end: '2023-01-07T07:00:00', title: 'event 1' },
      { id: '2', resourceId: 'c', start: '2023-01-07T05:00:00', end: '2023-01-07T22:00:00', title: 'event 2' },
      { id: '3', resourceId: 'd', start: '2023-01-06', end: '2023-01-08', title: 'event 3' },
      { id: '4', resourceId: 'e', start: '2023-01-07T03:00:00', end: '2023-01-07T08:00:00', title: 'event 4' },
      { id: '5', resourceId: 'f', start: '2023-01-07T00:30:00', end: '2023-01-07T02:30:00', title: 'event 5' }
    ],
    drop: (info) => {
      console.log('drop date: ' + info.dateStr)

      if (info.resource) {
        console.log('drop resource: ' + info.resource.id)
      }

      // is the "remove after drop" checkbox checked?
      if (this.removeAfterDrop) {
        // if so, remove the element from the "Draggable Events" list
        this.removeDragged(info.draggedEl);
      }
    },
    eventReceive: function(info) { // called when a proper external event is dropped
      console.log('eventReceive', info.event);
    },
    eventDrop: function(info) { // called when an event (already on the calendar) is moved
      console.log('eventDrop', info.event);
    }
  };

  <template>
    <div class="example ex-timeline-external-dragging">
      <div id="wrap">
        <div id="external-events" {{draggable itemSelector=".fc-event" eventData=this.eventData}}>
          <h4>Draggable Events</h4>
          {{#each this.externalEvents as |title|}}
            <div class="fc-event">{{title}}</div>
          {{/each}}
          <p>
            <input type="checkbox" id="drop-remove" checked={{this.removeAfterDrop}} {{on "change" this.toggleRemoveAfterDrop}} />
            <label for="drop-remove">remove after drop</label>
          </p>
        </div>

        <FullCalendar class="calendar" @options={{this.options}} />

        <div class="clear"></div>
      </div>
    </div>
  </template>
}
