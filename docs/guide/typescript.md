---
description: "Glint and TypeScript types for <FullCalendar>: signatures, block arguments, content components and premium augmentation."
---

# TypeScript

The package ships Glint-ready types. `<FullCalendar>`'s signature types every option arg, every named
block's argument (`<:eventContent as |arg|>` gives an `EventDisplayInfo`) and `...attributes` on a
`<div>`.

```ts
import type {
  CalendarOptions, // FullCalendar's options, with content options that also accept components
  ContentComponent, // ComponentLike<{ Args: { arg: Arg } }>
  ContentArg, // ContentArg<'eventContent'> = EventDisplayInfo
  FullCalendarRef, // what @ref receives
  FullCalendarSignature,
  EventApi,
  EventInput,
  DateSelectInfo,
} from 'fullcalendar-ember';
```

Premium options and arguments (`resources`, `resourceCellContent`, `info.resource`) are typed once
`fullcalendar-scheduler` is imported somewhere in your program: it augments FullCalendar's types.
