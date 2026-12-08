---
description: "Install fullcalendar-ember and render a FullCalendar 7 calendar in Ember: plugins, themes, CSS and locales."
---

# Getting started

fullcalendar-ember is the Ember counterpart of FullCalendar's official
[React](https://fullcalendar.io/docs/react), [Vue](https://fullcalendar.io/docs/vue) and
[Angular](https://fullcalendar.io/docs/angular) components, for FullCalendar 7.

## Install

```sh
pnpm add fullcalendar-ember temporal-polyfill
```

`fullcalendar` comes along as a dependency. `temporal-polyfill` is a peer dependency of FullCalendar 7
(dates and time zones go through Temporal), so install it yourself, as with the other adapters.

Requirements: `ember-source` 6.12.1 or newer, an Embroider (Vite) or classic app (the addon is a v2
addon).

## A calendar

```gts
import FullCalendar from 'fullcalendar-ember';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';

import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';

const plugins = [classicThemePlugin, dayGridPlugin];
const events = [
  { title: 'event 1', date: '2026-04-01' },
  { title: 'event 2', date: '2026-04-02' },
];

<template>
  <FullCalendar @plugins={{plugins}} @initialView="dayGridMonth" @events={{events}} />
</template>
```

Every FullCalendar option is an arg. Or pass them all at once with `@options`, the way the Vue and
Angular components take them:

```gts
<FullCalendar @options={{this.calendarOptions}} />
```

Both can be combined; an explicit arg wins over the same key in `@options`.

## Plugins, themes and CSS

These subpaths mirror `@fullcalendar/vue3/*` (each is FullCalendar's own module):

| Import | What |
|---|---|
| `fullcalendar-ember/daygrid`, `/timegrid`, `/list`, `/multimonth`, `/interaction` | standard view and interaction plugins (`/interaction` also exports `Draggable`) |
| `fullcalendar-ember/all` | `plugins`: all five standard plugins |
| `fullcalendar-ember/themes/classic`, `monarch`, `breezy`, `forma`, `pulse` | theme plugins |
| `fullcalendar-ember/skeleton.css` | base styles (always) |
| `fullcalendar-ember/themes/<theme>/theme.css` and a palette (`palette.css` or `palettes/<name>.css`) | theme styles |
| `fullcalendar-ember/locales/<code>`, `fullcalendar-ember/locales-all` | locales, for the `locales` option |
| `fullcalendar-scheduler/<plugin>` | [premium plugins](./premium) |

The package is ESM with `"sideEffects"` limited to CSS, so plugins you don't import are not bundled.

## Next

- [Options and callbacks](./options): how args are diffed, and reactivity with tracked data
- [Content injection](./custom-content): named blocks or components for event content, day cells, headers...
- [Calendar API](./api): `getApi()` through `@ref`
- [Examples](/examples/): every upstream example, live
