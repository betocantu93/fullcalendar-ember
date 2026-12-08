---
description: "Pass FullCalendar options as args or @options, handle callbacks, and update options from tracked state with minimal resets."
---

# Options and callbacks

`<FullCalendar>` accepts every [FullCalendar option](https://fullcalendar.io/docs) (this site does not
repeat FullCalendar's option reference: the options are the same in every framework).

```gts
<FullCalendar
  @options={{this.calendarOptions}}
  @initialView="timeGridWeek"
  @weekends={{this.showWeekends}}
  @events={{this.events}}
  @eventClick={{this.handleEventClick}}
/>
```

- **`@options`** takes an object of options, like `:options` in Vue and `[options]` in Angular.
- **Any other arg** is an option too, like props in React. It wins over the same key in `@options`.
  An arg whose value is `undefined` is ignored, so `@options` applies again.
- **Callbacks** (`eventClick`, `dateClick`, `datesSet`, `eventsSet`, `eventDidMount`, ...) are options
  whose value is a function. Use arrow functions or bound methods so `this` is your component.

## What happens when something changes

`<FullCalendar>` reads its options inside an autotracked modifier. When anything it read changes, it
compares every option with what the calendar has (the same algorithm as the Angular adapter) and calls
[`calendar.resetOptions()`](https://fullcalendar.io/docs/Calendar-resetOptions) with only the names
that changed. Unchanged options never reset anything: re-rendering a parent that builds a new, equal
`headerToolbar` object does not re-render the toolbar.

Five options are compared **deeply**: `events`, `eventSources`, `resources`, `headerToolbar`,
`footerToolbar`. So in-place changes to tracked data reach the calendar:

```gts
import { tracked } from '@glimmer/tracking';
import { TrackedArray, TrackedObject } from 'tracked-built-ins'; // or trackedArray/trackedObject from '@ember/reactive/collections'

class Schedule {
  events = new TrackedArray([new TrackedObject({ id: '1', title: 'Standup', start: '2026-04-01T09:00:00' })]);

  add(event) {
    this.events.push(new TrackedObject(event)); // the calendar shows it
  }

  rename(title) {
    this.events[0].title = title; // the calendar shows it
  }
}
```

Replacing the whole array (`this.events = [...this.events, event]` on a `@tracked` field) works too.

For very large event arrays you can opt out of deep comparison with `@deepChangeDetection` set to `false`:
then only a new array (a new identity) is seen as a change, as in the Angular adapter's default.

### Calendar state vs. your state

FullCalendar keeps its own copy of events. Dragging an event changes the calendar's copy, not your
array. Either listen to `eventChange`/`eventAdd`/`eventRemove` and update your data (it is then
compared against the calendar again, and an identical value causes no work), or treat the calendar as
the owner, use `initialEvents`, and read back with `eventsSet` (as the [demo app](/examples/demo-app)
does).

## Timing

FullCalendar renders synchronously. `<FullCalendar>` creates the calendar and applies option changes in
a microtask after Ember's render: callbacks such as `datesSet` may then set tracked state that the same
render read, without tripping Ember's "updated a value after it was used" assertion. Everything still
happens before the browser paints, and `await settled()` in tests waits for it.

## Root element

`...attributes` go on the calendar's root `<div>`: `<FullCalendar class="my-calendar" id="calendar" />`.
