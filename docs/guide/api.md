---
description: "Reach the FullCalendar Calendar API (getApi) from Ember through the @ref callback, and the utilities the package re-exports."
---

# Calendar API

The other adapters expose `getApi()` on the component (`ref.current.getApi()` in React, a template ref
in Vue, `@ViewChild` in Angular). Ember has no component refs, so `<FullCalendar>` takes a `@ref`
callback. It is called with the component once the calendar exists, and with `null` when it is
destroyed.

```gts
import Component from '@glimmer/component';
import FullCalendar, { type Calendar, type FullCalendarRef } from 'fullcalendar-ember';

export default class Scheduler extends Component {
  calendar: Calendar | null = null;

  setCalendar = (fullCalendar: FullCalendarRef | null) => {
    this.calendar = fullCalendar?.getApi() ?? null;
  };

  goToToday = () => this.calendar?.today();

  <template>
    <button type="button" {{on "click" this.goToToday}}>Today</button>
    <FullCalendar @options={{this.options}} @ref={{this.setCalendar}} />
  </template>
}
```

`getApi()` returns FullCalendar's [`Calendar`](https://fullcalendar.io/docs/Calendar): `gotoDate`,
`changeView`, `addEvent`, `getEvents`, `getEventById`, `select`, `unselect`, `refetchEvents`, and so on.
Callbacks also get it as `info.view.calendar`.

The calendar is created in a microtask after the first render, so `@ref` fires after your component's
template has rendered; in tests it has fired by the time `await render()` returns.

## Utilities

`fullcalendar-ember` re-exports FullCalendar's public API (like `@fullcalendar/vue3` does):
`formatDate`, `formatRange`, `sliceEvents`, `CalendarController`, `JsonRequestError`, `globalLocales`,
`globalPlugins` and all the types.
