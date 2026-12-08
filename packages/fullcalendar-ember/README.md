# fullcalendar-ember

[FullCalendar](https://fullcalendar.io) 7 for Ember: the `<FullCalendar>` component, ported from the
official React, Vue and Angular adapters.

- **Every option is an arg** (or pass them in `@options`), diffed like the Angular adapter: only
  changed options reach `resetOptions`, and tracked arrays/objects update the calendar in place.
- **Content injection with named blocks or components** for all 24 content options (`eventContent`,
  `dayHeaderContent`, `slotHeaderContent`, `resourceCellContent`, ...), rendered with `in-element`
  into FullCalendar's own containers, with full teardown.
- **`@ref` → `getApi()`**, `useCalendarController()` for custom toolbars, typed signatures (Glint).
- Standard and premium plugins; premium comes from `fullcalendar-scheduler` (commercial, see below).

```gts
import FullCalendar from "fullcalendar-ember";
import dayGridPlugin from "fullcalendar-ember/daygrid";
import classicThemePlugin from "fullcalendar-ember/themes/classic";
import "fullcalendar-ember/skeleton.css";
import "fullcalendar-ember/themes/classic/theme.css";
import "fullcalendar-ember/themes/classic/palette.css";

const plugins = [classicThemePlugin, dayGridPlugin];

<template>
  <FullCalendar
    @plugins={{plugins}}
    @initialView="dayGridMonth"
    @events={{@events}}
  >
    <:eventContent as |arg|>
      <b>{{arg.timeText}}</b>
      <i>{{arg.event.title}}</i>
    </:eventContent>
  </FullCalendar>
</template>
```

**Docs and live examples:** https://betocantu93.github.io/fullcalendar-ember/

## Parity

See [PARITY.md](https://github.com/betocantu93/fullcalendar-ember/blob/main/PARITY.md) (generated, checked in CI):

- 81 of the 96 upstream adapter test cases (React, Vue 3, Angular, React/Angular scheduler) are
  ported to QUnit with the same names; the other 15 exercise React-only features (Strict Mode,
  `<Activity>`, `<Suspense>`).
- All 43 upstream examples (vanilla standard and premium example pages, the Vue demo projects) and
  the 8 demos on fullcalendar.io/demos run in the [examples app](https://github.com/betocantu93/fullcalendar-ember/tree/main/examples/ember) and the docs.

## FullCalendar Premium

The scheduler plugins (`fullcalendar-scheduler`) are commercial software, licensed separately by
FullCalendar LLC (commercial, CC BY-NC-ND, or AGPLv3: https://fullcalendar.io/license). They are
not part of this package. No license key is stored in this repository: the docs, examples and tests
use FullCalendar's public evaluation key, `CC-Attribution-NonCommercial-NoDerivatives`, as
FullCalendar's own adapter tests do.

## License

MIT. FullCalendar (standard) is MIT; FullCalendar Premium is not (see above).
