---
description: "Every FullCalendar example and fullcalendar.io demo, running live in Ember with fullcalendar-ember."
---

# Examples

Every example in FullCalendar's repository, running in Ember: the 18 standard and 22 premium example
pages (`standard/packages/vanilla/examples`, `premium/packages/vanilla-scheduler/examples`) and the two
demo projects (`examples/vue3`, `examples/vue3-scheduler`), plus the fullcalendar.io demos and a few Ember-specific ones. Each page
shows the live example, the upstream file it ports, and the code.

The same components run in the [examples app](https://github.com/betocantu93/fullcalendar-ember/tree/main/examples/ember)
(`pnpm dev`), where Playwright checks each one in Chromium, Firefox and WebKit.

Start with the [demo app](./demo-app), [custom rendering](./custom-rendering),
[selectable](./selectable), [external dragging](./external-dragging-builtin) or the
[resource timeline](./timeline).

The eight demos on [fullcalendar.io/demos](https://fullcalendar.io/demos) are ported too, with the
site's theme, palette and light/dark picker: [month](./demos-month), [week](./demos-week),
[year grid](./demos-year-grid), [year stacked](./demos-year-stacked),
[year continuous](./demos-year-continuous), [list](./demos-list),
[resource timeline](./demos-timeline) and [resource columns](./demos-resource-columns).

Content injection, live: [named blocks and components mixed](./custom-rendering),
[components with `renderComponent`](./component-content) and
[components in a hand-built calendar with `createContentRenderer`](./hand-built-calendar).
