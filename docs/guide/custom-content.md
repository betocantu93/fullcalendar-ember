---
description: "Render FullCalendar content (eventContent, dayHeaderContent and 22 more) with Ember named blocks, components or functions."
---

# Custom content

FullCalendar's [content injection](https://fullcalendar.io/docs/content-injection) options
(`eventContent`, `dayHeaderContent`, `dayCellTopContent`, ...) take Ember content three ways.

<EmberDemo name="custom-rendering" />

## Named blocks

The Ember counterpart of Vue's slots and Angular's `<ng-template>`s. The block receives the same
argument the option function would:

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

Blocks are rendered with `in-element` into the containers FullCalendar creates. Components in them
are regular Glimmer components: services, modifiers and destructors all work, and they are destroyed
when FullCalendar removes the container (an event leaves the view, you navigate, or the calendar is
destroyed).

## Components

A component given as the option renders with the argument as `@arg`:

```gts
import type { TOC } from '@ember/component/template-only';
import type { EventDisplayInfo } from 'fullcalendar-ember';

const EventChip: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
  <span class="chip">{{@arg.event.title}}</span>
</template>;

<template>
  <FullCalendar @options={{options}} @eventContent={{EventChip}} />
</template>
```

A function can pick a component per call (like returning JSX in React or a VNode in Vue):

```js
eventContent: (arg) => (arg.event.allDay ? AllDayChip : TimedChip),
```

Components also work inside `views` (a custom view's `content` or `component`) and in
`resourceColumns` (`headerContent`, `cellContent`).

## Vanilla content

Everything FullCalendar's plain JavaScript API accepts still works: a string, `{ html: '...' }`,
`{ domNodes: [...] }`, or `true` from a function to keep the default content.

## Precedence

If an option is set *and* a block of the same name is passed, the option wins when it returns
something (as in Vue, where a render function beats a slot). If the option function returns nothing,
the block renders.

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
