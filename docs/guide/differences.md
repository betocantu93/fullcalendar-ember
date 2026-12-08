---
description: "Where fullcalendar-ember deliberately differs from the React, Vue and Angular adapters, and why."
---

# Differences from upstream

The API follows the official adapters. Where Ember works differently, this is what changes (also in
[DESIGN.md](https://github.com/betocantu93/fullcalendar-ember/blob/main/DESIGN.md)).

| Upstream | fullcalendar-ember | Why |
|---|---|---|
| `ref.getApi()` (React ref, Vue template ref, Angular `@ViewChild`) | `@ref` callback receiving the component (with `getApi()`) | Ember has no component refs |
| Slots / templates / JSX for content | named blocks (`in-element`) and components (`renderComponent`, also usable without the component via `createContentRenderer`) | Glimmer's equivalents; blocks only exist in templates, components can render from JS |
| Angular compares options shallowly unless `deepChangeDetection` | deep comparison of the five complex options by default; `@deepChangeDetection` set to `false` to opt out | Ember only re-checks what it read, so in-place changes to tracked data must be read to be seen (Vue does the same with deep watchers) |
| `@fullcalendar/vue3/all` exports a component with all plugins | `fullcalendar-ember/all` exports the `plugins` array | a wrapper component can't forward arbitrary args and named blocks |
| `@fullcalendar/vue3-scheduler/*`, `@fullcalendar/angular-scheduler/*` | import `fullcalendar-scheduler/*` directly | those packages only re-export it; this keeps commercial code out of an MIT package |
| Calendar created in the mount hook, synchronously | created (and updated) in a microtask after Ember's render | lets callbacks set tracked state without Ember's backtracking assertion; still before paint |
| React lifecycle tests (Strict Mode, `<Activity>`, `<Suspense>`) | not ported | Ember has no equivalent; see PARITY.md |
