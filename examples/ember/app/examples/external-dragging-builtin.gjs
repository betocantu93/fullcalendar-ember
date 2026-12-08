// Port of fullcalendar-workspace standard/packages/vanilla/examples/external-dragging-builtin.html
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import { draggable } from '../lib/draggable.js';
import './external-dragging-builtin.css';

export default class ExternalDraggingBuiltin extends Component {
  /* the external events: upstream hardcodes them in the HTML */
  @tracked externalEvents = ['My Event 1', 'My Event 2', 'My Event 3', 'My Event 4', 'My Event 5'];
  @tracked removeAfterDrop = false;

  eventData = (eventEl) => {
    return {
      title: eventEl.innerText.trim(),
    };
  };

  toggleRemoveAfterDrop = (event) => {
    this.removeAfterDrop = event.target.checked;
  };

  options = {
    plugins: [...plugins, classicThemePlugin],
    headerToolbar: {
      left: 'prev,next today',
      center: 'title',
      right: 'dayGridMonth,timeGridWeek,timeGridDay,listWeek',
    },
    editable: true,
    droppable: true, // this allows things to be dropped onto the calendar
    drop: (info) => {
      // is the "remove after drop" checkbox checked?
      if (this.removeAfterDrop) {
        // if so, remove the element from the "Draggable Events" list
        const title = info.draggedEl.innerText.trim();
        const index = this.externalEvents.indexOf(title);
        this.externalEvents = this.externalEvents.filter((_, i) => i !== index);
      }
    },
  };

  <template>
    <div class="example ex-external-dragging-builtin">
      <div id="wrap">
        <div id="external-events">
          <h4>Draggable Events</h4>

          <div id="external-events-list" {{draggable itemSelector=".fc-event" eventData=this.eventData}}>
            {{#each this.externalEvents as |title|}}
              <div class="fc-event fc-h-event fc-daygrid-event fc-daygrid-block-event">
                <div class="fc-event-main">{{title}}</div>
              </div>
            {{/each}}
          </div>

          <p>
            <input type="checkbox" id="drop-remove" checked={{this.removeAfterDrop}} {{on "change" this.toggleRemoveAfterDrop}} />
            <label for="drop-remove">remove after drop</label>
          </p>
        </div>

        <div id="calendar-wrap">
          <FullCalendar class="calendar" @options={{this.options}} />
        </div>
      </div>
    </div>
  </template>
}
