# Custom toolbar (controller)

FullCalendar 7 can be driven by a `CalendarController`, so you can render your own toolbar outside the
calendar. `useCalendarController()` (as in `@fullcalendar/vue3`) returns a controller whose reads are
tracked: templates that read `controller.view?.title` or a button state re-render when the date or view
changes.

```gts
import Component from '@glimmer/component';
import { on } from '@ember/modifier';
import FullCalendar, { useCalendarController } from 'fullcalendar-ember';

export default class MyCalendar extends Component {
  controller = useCalendarController();

  prev = () => this.controller.prev();
  next = () => this.controller.next();

  <template>
    <header>
      <button type="button" {{on "click" this.prev}}>‹</button>
      <h2>{{this.controller.view.title}}</h2>
      <button type="button" {{on "click" this.next}}>›</button>
    </header>
    <FullCalendar @options={{this.options}} @controller={{this.controller}} @headerToolbar={{false}} />
  </template>
}
```
