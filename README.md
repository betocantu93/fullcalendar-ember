# fullcalendar-ember

[FullCalendar](https://fullcalendar.io) 7 for Ember: the `<FullCalendar>` component, ported from the
official React, Vue and Angular adapters.

- **Every option is an arg** (or pass them in `@options`), diffed like the Angular adapter: only
  changed options reach `resetOptions`, and tracked arrays/objects update the calendar in place.
- **Content injection, two ways** for all 24 content options (`eventContent`, `dayHeaderContent`,
  `resourceCellContent`, ...):
  - **named blocks**, written inline and closing over your component's state (rendered with
    `in-element` into FullCalendar's containers);
  - **components**, passed as the option (rendered with Ember's `renderComponent` straight into
    each container, and usable in a calendar you build yourself via `createContentRenderer`).

  Mix them freely; both update in place and are torn down with their container.
- **`@ref` → `getApi()`**, `useCalendarController()` for custom toolbars, typed signatures (Glint).
- Standard and premium plugins; premium comes from `fullcalendar-scheduler` (commercial, see below).

```gts
import FullCalendar from 'fullcalendar-ember';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';

const plugins = [classicThemePlugin, dayGridPlugin];

// a named block...
<template>
  <FullCalendar @plugins={{plugins}} @initialView="dayGridMonth" @events={{@events}}>
    <:eventContent as |arg|>
      <b>{{arg.timeText}}</b> <i>{{arg.event.title}}</i>
    </:eventContent>
  </FullCalendar>
</template>
```

```gts
// ...or a component (it gets FullCalendar's argument as @arg)
const EventCard = <template><b>{{@arg.timeText}}</b> <i>{{@arg.event.title}}</i></template>;

<template>
  <FullCalendar @plugins={{plugins}} @initialView="dayGridMonth" @events={{@events}} @eventContent={{EventCard}} />
</template>
```

**Docs and live examples:** https://betocantu93.github.io/fullcalendar-ember/ · Requires `ember-source` 6.12.1+.

## Do you need this package?

Maybe not. If your calendar uses FullCalendar's default rendering (or HTML strings for custom
content) and its options rarely change, a small modifier is enough:

```gts
import { modifier } from 'ember-modifier';
import { Calendar } from 'fullcalendar';
import dayGridPlugin from 'fullcalendar/daygrid';

const calendar = modifier((element, [options]) => {
  const instance = new Calendar(element, { plugins: [dayGridPlugin], ...options });
  instance.render();
  return () => instance.destroy();
});

<template><div {{calendar @options}}></div></template>
```

If you want Ember components in that hand-made calendar, `createContentRenderer` from this package
plugs Ember's `renderComponent` into it (see
[Content injection](https://betocantu93.github.io/fullcalendar-ember/guide/custom-content)):

```gts
const content = createContentRenderer(getOwner(this), { eventContent: EventCard });
const instance = new Calendar(element, { ...options, ...content.options });
```

Reach for the `<FullCalendar>` component when you need one of these, which are where the work is:

- **Ember content inside the calendar, as named blocks or components.** Out of the box, `eventContent`,
  `dayCellTopContent`, `resourceCellContent` and the other content options take strings, HTML or
  DOM nodes. Rendering named blocks or components there (with services, modifiers and tracked
  state) means filling the empty boxes FullCalendar draws for each event, day or resource with
  Ember content, and destroying that content when FullCalendar removes a box (an event scrolls out
  of view, you change month). This is what the official Vue and Angular adapters do, and most of
  this package.
- **Tracked data that updates in place.** `this.events.push(...)` or `event.title = '...'` on
  tracked objects only reaches the calendar if something reads the data deeply and diffs it. This
  package resets only the options that changed. The modifier above re-creates the whole calendar,
  losing scroll position and view state.
- **Ember's timing traps.**
  - State written while a modifier installs doesn't trigger a re-render, so injected content never
    appears.
  - FullCalendar's synchronous callbacks (`datesSet`, `eventsSet`) that set tracked state trip
    Ember's "updated a value already used in this render" assertion.

  The component handles both.

The trade-off: the package uses `fullcalendar/protected-api`, so it is pinned to FullCalendar 7.1
(`~7.1.5`) and gets re-checked on each FullCalendar minor, with the ported upstream tests as the
safety net. The subpath re-exports (`fullcalendar-ember/daygrid`, themes, CSS) are conveniences;
importing from `fullcalendar` directly works too.

## Parity

See [PARITY.md](./PARITY.md) (generated, checked in CI):

- 81 of the 96 upstream adapter test cases (React, Vue 3, Angular, React/Angular scheduler) are
  ported to QUnit with the same names; the other 15 exercise React-only features (Strict Mode,
  `<Activity>`, `<Suspense>`).
- All 43 upstream examples (vanilla standard and premium example pages, the Vue demo projects) and
  the 8 demos on fullcalendar.io/demos run in the [examples app](./examples/ember) and the docs.

## FullCalendar Premium

The scheduler plugins (`fullcalendar-scheduler`) are commercial software, licensed separately by
FullCalendar LLC (commercial, CC BY-NC-ND, or AGPLv3: https://fullcalendar.io/license). They are
not part of this package. No license key is stored in this repository: the docs, examples and tests
use FullCalendar's public evaluation key, `CC-Attribution-NonCommercial-NoDerivatives`, as
FullCalendar's own adapter tests do.

## Repository

| Path | |
|---|---|
| `packages/fullcalendar-ember` | the addon (v2, TypeScript, `.gts`) and its QUnit tests |
| `examples/ember` | Vite + Embroider app with every ported example (`pnpm dev`) |
| `docs` | VitePress site with live demos (`pnpm docs:dev`) |
| `tests/playwright` | examples e2e (chromium, firefox, webkit) and the docs smoke test |
| `DESIGN.md` | design, API mapping, deliberate differences |
| `RELEASE.md` | release process and one-time setup |

```sh
pnpm install
pnpm build          # the addon
pnpm test           # QUnit
pnpm dev            # addon watch + examples app
pnpm test:e2e       # Playwright
```

## License

MIT. FullCalendar (standard) is MIT; FullCalendar Premium is not (see above).
