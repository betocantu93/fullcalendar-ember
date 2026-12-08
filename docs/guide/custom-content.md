---
description: "Render FullCalendar content (eventContent, dayHeaderContent and 22 more) with Ember named blocks or components, inside <FullCalendar> or in a calendar you build yourself."
---

# Content injection

FullCalendar's [content injection](https://fullcalendar.io/docs/content-injection) options
(`eventContent`, `dayHeaderContent`, `dayCellTopContent`, `resourceCellContent` and 20 more) take
Ember content. There are **two first-class ways**, and you can mix them in one calendar:

| | Named blocks | Components |
|---|---|---|
| Looks like | a `<:eventContent as \|arg\|>` block | `@eventContent` (or the option) set to a component |
| Best for | content written inline, closing over the surrounding component's state | reusable content, and content picked in JS per event |
| Rendered with | `in-element`, from `<FullCalendar>`'s template | Ember's `renderComponent`, straight into each container |
| Works without `<FullCalendar>` | no | yes, with `createContentRenderer` |

Both get the same argument FullCalendar's option function would, re-render in place when it changes,
work with services, modifiers and tracked state, and are destroyed when FullCalendar removes their
container (an event leaves the view, you navigate, or the calendar is destroyed).

<EmberDemo name="custom-rendering" />

The demo above mixes both: named blocks for events and the empty-list message, components for day
headers and the "+N more" link. More live examples: [components](/examples/component-content),
[a hand-built calendar](/examples/hand-built-calendar), [named blocks](/examples/custom-rendering).

## Named blocks

The Ember counterpart of Vue's slots and Angular's `<ng-template>`s. The block receives the
argument:

```gts
<FullCalendar @options={{this.calendarOptions}}>
  <:eventContent as |arg|>
    <b>{{arg.timeText}}</b>
    <i>{{arg.event.title}}</i>
  </:eventContent>
  <:dayHeaderContent as |arg|>
    <span class="weekday">{{arg.text}}</span>
  </:dayHeaderContent>
</FullCalendar>
```

Blocks close over your component, so they re-render when the tracked state they read changes, in
place (the same DOM element, no calendar re-render):

```gts
<:eventContent as |arg|>
  {{#if this.compact}}{{arg.event.extendedProps.emoji}}{{else}}{{arg.event.title}}{{/if}}
</:eventContent>
```

`<FullCalendar>` renders blocks with `in-element` into the containers FullCalendar creates, one
microtask after FullCalendar draws them (FullCalendar re-measures when they fill).

## Components

The Ember counterpart of returning JSX in React or a VNode in Vue. A component given as the option
receives the argument as `@arg`:

```gts
import type { TOC } from '@ember/component/template-only';
import type { EventDisplayInfo } from 'fullcalendar-ember';

const EventCard: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
  <span class="card">{{@arg.event.title}}</span>
</template>;

<template>
  <FullCalendar @options={{options}} @eventContent={{EventCard}} />
</template>
```

A function can pick a component per call:

```js
eventContent: (arg) => (arg.event.allDay ? AllDayCard : TimedCard),
```

Live: each timed event is a class component with its own state (click the star), all-day events are
a template-only component, and the day headers are a component too.

<EmberDemo name="component-content" />

Code: [component-content example](/examples/component-content).

Components render with Ember's [`renderComponent`](https://github.com/emberjs/rfcs/blob/main/text/1099-renderComponent.md)
(`@ember/renderer`) straight into each container, synchronously, so FullCalendar measures the real
content on its first pass. `@contentRenderer="in-element"` renders them from the template instead,
like blocks. Components also work inside `views` (a custom view's `content` or `component`) and in
`resourceColumns` (`headerContent`, `cellContent`).

### In a calendar you build yourself

`createContentRenderer` gives the same component rendering to a `Calendar` you create with
FullCalendar's plain JavaScript API, without `<FullCalendar>`:

```gts
import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import { getOwner } from '@ember/owner';
import { Calendar } from 'fullcalendar';
import dayGridPlugin from 'fullcalendar/daygrid';
import { createContentRenderer } from 'fullcalendar-ember';
import EventCard from './event-card';

export default class MyCalendar extends Component {
  calendar = modifier((element, [events]) => {
    const content = createContentRenderer(getOwner(this), { eventContent: EventCard });
    const calendar = new Calendar(element, { plugins: [dayGridPlugin], events, ...content.options });
    calendar.render();
    return () => {
      calendar.destroy();
      content.destroy();
    };
  });

  <template><div {{this.calendar @events}}></div></template>
}
```

Live (the button changes the event through the Calendar API; its component re-renders in place):

<EmberDemo name="hand-built-calendar" />

Code: [hand-built calendar example](/examples/hand-built-calendar).

Timing: `createContentRenderer` renders new boxes one microtask after FullCalendar draws them
(before the browser paints; `settled()` in tests waits for it). Rendering them synchronously inside
a modifier would record the components' tracked reads on the modifier, and the next content update
would re-run it, re-creating the calendar. If you create the calendar outside autotracking (in an
event handler, or after a microtask, as `<FullCalendar>` does), pass `{ sync: true }` as the third
argument to fill boxes while FullCalendar draws them.

You give up what `<FullCalendar>` adds on top (option diffing, tracked data updating in place, named
blocks), so this fits calendars whose options rarely change.

## Vanilla content

Everything FullCalendar's plain JavaScript API accepts still works: a string, `{ html: '...' }`,
`{ domNodes: [...] }`, or `true` from a function to keep the default content.

## Precedence

If an option is set *and* a block of the same name is passed, the option wins when it returns
something (as in Vue, where a render function beats a slot). If the option function returns nothing,
the block renders. Different options can use different styles: blocks for some, components for
others.

## All content options

| Block / option | Argument | |
|---|---|---|
| `eventContent` | `EventDisplayInfo` | |
| `backgroundEventContent` | `EventDisplayInfo` | |
| `rowEventBeforeContent`, `rowEventAfterContent` | `EventDisplayInfo` | |
| `dayHeaderContent` | `DayHeaderInfo` | |
| `dayCellTopContent` | `DayCellInfo` | v6: `dayCellContent` |
| `slotHeaderContent` | `SlotHeaderInfo` | v6: `slotLabelContent` |
| `allDayHeaderContent` | `AllDayHeaderInfo` | |
| `moreLinkContent` | `MoreLinkInfo` | |
| `noEventsContent` | `NoEventsInfo` | |
| `listDayHeaderContent` | `ListDayHeaderInnerInfo` | |
| `weekNumberHeaderContent`, `inlineWeekNumberContent` | week number info | |
| `nowIndicatorHeaderContent`, `nowIndicatorLineContent` | now indicator info | v6: `nowIndicatorContent` |
| `popoverCloseContent` | `{}` | |
| `resourceCellContent`, `resourceDayHeaderContent`, `resourceColumnHeaderContent`, `resourceExpanderContent`, `resourceGroupHeaderContent`, `resourceGroupLaneContent`, `resourceLaneTopContent`, `resourceLaneBottomContent` | resource infos | premium; v6: `resourceLabelContent`, `resourceAreaHeaderContent` |

The `*DidMount`/`*WillUnmount` hooks (`eventDidMount`, ...) are plain callbacks and receive the
element as usual.
