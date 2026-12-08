# fullcalendar-ember: design

Ember port of FullCalendar's framework adapters (`@fullcalendar/react`, `@fullcalendar/vue3`,
`@fullcalendar/angular`, and their `-scheduler` counterparts) for FullCalendar 7.
npm: `fullcalendar-ember`. Design date: 2026-12-08.

Reference checkout: `fullcalendar/fullcalendar-workspace` (`standard/` is what is mirrored to
`fullcalendar/fullcalendar`, `premium/` holds the scheduler), version 7.1.5 (npm `latest`).

## 0. Verified facts this design rests on

| Fact | Source |
|---|---|
| FullCalendar's current major is 7 (7.1.5, npm `latest`; 6.1.22 is `legacy`). In v7 the per-plugin packages (`@fullcalendar/daygrid`, ...) are gone: everything is subpaths of `fullcalendar` (`fullcalendar/daygrid`, `fullcalendar/themes/classic`, `fullcalendar/locales/es`, `fullcalendar/skeleton.css`). Premium plugins are subpaths of `fullcalendar-scheduler`. | `npm view`, tarballs |
| v7 renders with Preact, synchronously (`flushSync`) on `render()` and `resetOptions()`. | `standard/packages/vanilla/src/Calendar.tsx` |
| `@fullcalendar/react` 7 is not an adapter any more: its source is the Preact source compiled against React (`scripts/src-generate.sh`), so React content is plain JSX in the same tree. | repo |
| `@fullcalendar/vue3` and `@fullcalendar/angular` are adapters over the vanilla `Calendar`: they pass `handleCustomRendering` and `customRenderingMetaMap`, collect the `CustomRendering`s in a `CustomRenderingStore`, and render each one into its `containerEl` (Vue: `<Teleport>`; Angular: a "transport container" moved into the element). | `vue3/src/FullCalendar.ts`, `angular/lib/src/full-calendar.component.ts` |
| A content option's return value that is not vanilla content (string, `{html}`, `{domNodes}`, `true`, a Preact node) is "exotic" and handed over as `generatorMeta`. When the option is unset, `customRenderingMetaMap[optionName]` is the `generatorMeta`. | `preact/src/content-inject/ContentInjector.ts` |
| There are 24 content options in v7 (standard + premium); names changed from v6 (`dayCellContent` → `dayCellTopContent`, `slotLabelContent` → `slotHeaderContent`, `nowIndicatorContent` → `nowIndicatorHeaderContent`/`nowIndicatorLineContent`, `resourceLabelContent` → `resourceCellContent`/`resourceDayHeaderContent`). | `preact/src/options.ts`, `preact-scheduler/src` |
| `@fullcalendar/vue3-scheduler` and `@fullcalendar/angular-scheduler` only re-export `fullcalendar-scheduler/*` (plus an "all" component). | `premium/packages/*-scheduler/src` |
| The scheduler's evaluation keys are `CC-Attribution-NonCommercial-NoDerivatives` and `AGPL-My-Frontend-And-Backend-Are-Open-Source`; upstream's own adapter tests use the first. | `preact-scheduler/src/common/license.tsx`, `angular-scheduler/src/full-calendar-scheduler.spec.ts` |
| In ember-source 7.4.2, modifiers install/update in `env.commit()`, outside `runInTrackingTransaction`, and the renderer records the "last revision" after commit. So tracked state written during commit raises no backtracking assertion but also schedules no re-render. | `ember-source/dist/dev/packages/shared-chunks/render-*.js` (`inTransaction`, `TemplateIteratorImpl.sync`) |
| No maintained Ember port exists: `ember-fullcalendar` (2021, FullCalendar 4/5), `@mariana-tek/ember-fullcalendar` (2020, FullCalendar 4, Ember 3.13). | npm, GitHub search |

## 1. Is the port worth it?

Yes. The Ember layer is not a pass-through: FullCalendar renders its own DOM and calls back for
every content slot, so Ember has to (1) render Glimmer blocks and components into containers it
does not own, with correct teardown, (2) diff options coming from tracked state and feed only the
changes to `resetOptions`, (3) make in-place changes to tracked arrays/objects (events, resources)
reach the calendar. This is the same work the Vue and Angular adapters do.

## 2. Repo layout

```
fullcalendar-ember/
├── packages/fullcalendar-ember/   # v2 addon (Vite/rollup, TypeScript, .gts, ember-tsc)
│   ├── src/components/full-calendar.gts
│   ├── src/-private/{content,options,obj}.ts
│   ├── src/{daygrid,timegrid,list,multimonth,interaction,all,locales-all}.ts, themes/*, locales/* (generated)
│   ├── scripts/generate.mjs      # locales modules + dist-css (copied stylesheets)
│   └── tests/                    # QUnit: ported upstream adapter tests, by upstream file
├── examples/ember/               # Vite + Embroider app: every ported example, one route each
├── docs/                         # VitePress, live demos (the same example components)
├── tests/playwright/             # docs smoke + examples smoke (every route renders, no errors)
└── scripts/parity.mjs            # counts ported tests/examples against UPSTREAM.json, --check in CI
```

## 3. Public API

### 3.1 `<FullCalendar>`

```gts
import FullCalendar from 'fullcalendar-ember';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';

<template>
  <FullCalendar
    class="my-calendar"
    @options={{this.calendarOptions}}
    @events={{this.events}}
    @ref={{this.setCalendar}}
  >
    <:eventContent as |arg|>
      <b>{{arg.timeText}}</b> <i>{{arg.event.title}}</i>
    </:eventContent>
  </FullCalendar>
</template>
```

| Upstream | Ember | Notes |
|---|---|---|
| React: every option is a prop (`<FullCalendar initialView="..." />`) | every option is an arg (`@initialView="..."`) | args are enumerated with `Object.keys(this.args)` |
| Vue: `:options="calendarOptions"`; Angular: `[options]` | `@options={{this.calendarOptions}}` | explicit args win over `@options` keys (Angular: inputs win) |
| Angular: `[events]`, `[eventSources]`, `[resources]` inputs | `@events`, `@eventSources`, `@resources` (any arg) | |
| Angular: `deepChangeDetection` (default false) | `@deepChangeDetection` (default **true**) | see 3.3 |
| React `ref.current.getApi()`, Vue template ref `.getApi()`, Angular `@ViewChild` `.getApi()` | `@ref={{this.setCalendar}}` gets the component (with `getApi()`) after the calendar exists, `null` on teardown | Ember has no element/component refs |
| Vue `attrs` on the root div, React `className` option | `...attributes` on the root `<div>` | the `class` option works too |
| Vue slots `v-slot:eventContent="arg"`, Angular `<ng-template #eventContent let-arg>` | named blocks `<:eventContent as |arg|>` | all 24 content options |
| React: function returning JSX; Vue: function returning a VNode | function returning a component, or a component directly; it gets `@arg`; rendered with `renderComponent` (or `createContentRenderer` for a hand-made `Calendar`) | `eventContent: EventChip` or `eventContent: (arg) => arg.event.allDay ? AllDay : Timed` |
| Vue `useCalendarController()` / React hook | `useCalendarController()` | a `CalendarController` whose reads are tracked |
| `@fullcalendar/vue3/all` (component with all plugins) | `fullcalendar-ember/all` exports `plugins` (array) | Glimmer can't forward arbitrary args and blocks through a wrapper |
| `@fullcalendar/vue3-scheduler/resource-timeline` etc. | import `fullcalendar-scheduler/resource-timeline` directly | upstream's scheduler adapters are pure re-exports; keeps commercial code out of this MIT package |

Subpaths mirror `@fullcalendar/vue3`: `/daygrid`, `/timegrid`, `/list`, `/multimonth`,
`/interaction`, `/all`, `/locales-all`, `/locales/<code>`, `/themes/<name>`, `/skeleton.css`,
`/themes/<name>/theme.css`, palettes. The root re-exports `fullcalendar/public-api` (types,
`formatDate`, `sliceEvents`, `CalendarController`, ...). `CalendarOptions` is widened so content
options also accept components.

### 3.2 Content injection

Two first-class paths, promoted equally in the docs and mixable in one calendar:

- **Named blocks** (Vue slots / Angular templates): rendered with `in-element` from `<FullCalendar>`'s
  template. Blocks only exist in templates, so this path is template-bound.
- **Components** (React JSX / Vue VNodes): rendered with `renderComponent` straight into each
  container (3.2.1), by default since the floor is 6.12.1; also available without `<FullCalendar>` via
  `createContentRenderer`. `@contentRenderer="in-element"` sends components through the template
  path instead.

Template path details: `customRenderingMetaMap` gets `{ block: name }` for every named block the caller passed (found with
`(has-block "...")`, passed to the modifier in a `hash`). The template renders:

```hbs
{{#each this.customRenderings key="id" as |cr|}}
  {{#in-element cr.containerEl insertBefore=null}}
    {{#if (isBlockMeta cr.generatorMeta)}} {{yield cr.renderProps to=<name>}} (if/else chain)
    {{else}} <cr.generatorMeta @arg={{cr.renderProps}} /> (when it is a component)
  {{/in-element}}
{{/each}}
```

- `key="id"` keeps one Glimmer block per container across re-renders: a container whose render
  props change re-renders in place (React test "rerenders content-injection with latest render-func
  closure" expects the same element).
- Teardown: when Preact unmounts a container it reports `isActive: false`; the entry leaves the map
  and Glimmer destroys the block (component destructors run). Destroying `<FullCalendar>` destroys
  the calendar and every block. No timers or listeners are left behind (ported lifecycle tests).
- Timing: Preact reports containers synchronously while rendering, which happens inside our
  modifier (Glimmer's commit phase) or inside FullCalendar's own event handlers. State written during
  commit does not schedule a re-render (section 0), so updates are coalesced into one microtask (a
  test waiter makes `settled()` wait for it). The containers are filled before the browser paints.
  Vue does the equivalent with a render counter and `nextTick`.
- Components given directly as an option are wrapped in a cached `() => Component`, since
  FullCalendar would call a class as a function. Same for `views.<name>.content/component`.
  Their containers then go to `renderComponent` (default) or to the template path.

### 3.2.1 Rendering from JavaScript (`renderComponent`)

`src/render-content.ts`: `createContentRenderer(owner, components)` returns FullCalendar options
(`handleCustomRendering`, `customRenderingMetaMap`) that render each container with
`renderComponent(component, { into: containerEl, owner, args })` from `@ember/renderer` (RFC
1099; public since ember-source 6.8, reliable from 6.12.1, section 4). `@arg` is an own getter over a `@tracked` field (renderComponent
builds args from `Object.keys`), so a re-rendered container updates in place; `isActive: false`
destroys it. Used standalone (a calendar you create yourself) and by `<FullCalendar
@contentRenderer="render-component">` for component-valued options; blocks always use `in-element`.

Timing: `createContentRenderer` renders new containers in a microtask by default (`sync: false`).
Found with the hand-built example: `renderComponent` can render synchronously inside a modifier's
autotracked install; the components' `@arg` reads were then recorded on the modifier, so the next
update re-ran it and re-created the calendar (with its original events). `<FullCalendar>` creates
its calendar in a microtask outside autotracking and passes `sync: true`, keeping the synchronous
fill. Updates (`args.arg = ...`, a write) and destroys are always synchronous.

Findings: `renderComponent` keeps one renderer per owner, separate from the app's; outside Ember's
render it fills the container synchronously (FullCalendar measures real content), during a modifier
install it waits for the next render. Measured against `in-element` at 300 events (see
docs/guide/performance): the same speed within noise (an earlier single run suggested 15-20% faster;
with five rotated rounds it did not hold). It is the default for component-valued options since the
floor moved to 6.12.1, for the synchronous fill; `@contentRenderer="in-element"` opts out. Named blocks
always use `in-element`.

### 3.3 Option diffing

Port of Angular's `ngDoCheck` (snapshot per option, report added/changed/removed names to
`resetOptions(options, changedNames)`) with Vue's reactivity:

- The modifier's `modify` is autotracked: it re-runs when any arg, any key of `@options`, or (for
  deep options) any value inside them changes. Unchanged options are never reset.
- Deep options (`events`, `eventSources`, `resources`, `headerToolbar`, `footerToolbar`) are compared
  with `deepEqual` against a `deepCopy` snapshot. Both read every nested value, so pushing to a
  `trackedArray` or setting `event.title` on a tracked object re-runs the diff (Vue tests "reacts to
  event adding/property changes"). Default is deep, like Vue; `@deepChangeDetection={{false}}`
  compares by identity, like Angular's default. Deliberate difference: Angular defaults to shallow,
  but Angular change detection re-checks on every tick; Ember only knows about what it read.

## 4. Supported versions

- Ember: `ember-source >= 6.12.1` (tested: 6.12 LTS, latest, beta via `@embroider/try`).
  Components render with `renderComponent` (`@ember/renderer`, 3.2.1). It is public since 6.8 but
  verified broken for this use before 6.12.1: in 6.8.4, 6.9.0, 6.10.1 and 6.11.1 each call builds a
  new renderer and `destroy()` leaves the root registered, so a removed container crashes the next
  revalidation ("Cannot read properties of null (reading 'syscall')"); in 6.12.0 a component in a
  hand-built calendar misses arg updates. 6.12.1 is the current LTS. The addon's templates import `hash`; `eq` is a local function, so the
  7.1 built-in keywords are not required.
- FullCalendar: `fullcalendar ~7.1.5` (dependency; the protected API used here, `CustomRenderingStore`,
  can change in a minor). `temporal-polyfill ^1.0.7` peer, as upstream. `fullcalendar-scheduler
  ~7.1.5` optional peer.

## 5. Parity

Counted by `scripts/parity.mjs` against `tests/UPSTREAM.json` (CI fails if a ported test or example
disappears, or PARITY.md is stale). Full tables in `PARITY.md` (generated).

| Upstream | Ember | Status |
|---|---|---|
| `react/tests/index.tsx` (27 cases) | `tests/integration/react-index-test.gts` | 26 ported, 1 n/a (Strict Mode replay) |
| `react/tests/lifecycle.tsx` (8 specs x 2 modes) | `react-lifecycle-test.gts` | 2 ported ("normally"), 14 n/a (Strict Mode, Activity, Suspense) |
| `vue3/tests/render.test.ts` (26) | `vue3-render-test.gts` | 26 ported |
| `angular/.../full-calendar.component.spec.ts` (21) | `angular-test.gts` | 21 ported |
| `angular-scheduler/...spec.ts` (3), `react-scheduler/tests/index.tsx` (3) | `scheduler-test.gts` | 6 ported |
| `vanilla/examples/*.html` (18), `vanilla-scheduler/examples/*.html` (22) | `examples/ember/app/examples/*.gjs` | 40 ported (35 by `scripts/port-examples.mjs`, 5 by hand) |
| `examples/vue3`, `examples/vue3-scheduler` demo apps | `demo-app.gts`, `demo-app-scheduler.gts` | ported |
| fullcalendar.io/demos (8 demos, theme/palette/dark picker) | `demos-*.gts`, `lib/fcio/` | ported; event data from a seeded generator with the site's resources and title pools (the site's generator is not published as source) |
| (none) | `time-zones`, `theming`, `custom-rendering` | Ember additions |

Ember-only tests (`ember-test.gts`): component options, teardown and leaks, `@ref`, arg precedence,
`@deepChangeDetection`, `useCalendarController`, performance.

## 6. Risks

| Risk | Mitigation |
|---|---|
| `fullcalendar/protected-api` (`CustomRenderingStore`) changes in a minor | pin `~7.1`, tests cover every content path |
| Content arrives one microtask after FullCalendar's render, so its first measurement sees empty containers | FullCalendar re-measures with ResizeObserver; ported "positioned correctly" tests check no overlap |
| Chrome reports "ResizeObserver loop completed with undelivered notifications" in tests | ignored in the test page only (a browser notice, not an exception) |
| Deep compare cost on large event arrays | only runs when something read changed; `@deepChangeDetection={{false}}` opts out; measured in docs/guide/performance |

## 7. Milestones

- M0 scaffold, component, named blocks: done
- M1 port adapter tests (react, vue3, angular, angular-scheduler, react-scheduler): done, 81/96
- M2 examples app: every upstream example page, both demo apps, the 8 fullcalendar.io demos: done
- M3 docs (installation, options/handlers, content injection, calendar API, custom toolbar,
  premium/licensing, TypeScript, performance, differences, 54 example pages): done
- M4 CI (lint, types, publint, tree-shaking, parity, QUnit, try matrix 6.12/latest/beta,
  Playwright on 3 browsers, docs build + smoke), publish workflow, Pages deploy: written; first CI run
  pending the push
