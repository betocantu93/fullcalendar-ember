---
description: "How fullcalendar-ember keeps option diffing and content rendering cheap, with measured numbers for 300 events."
---

# Performance

Measured by `tests/integration/ember-test.gts` (QUnit, headless Chromium, on the CI-class machine this
was developed on): a month view with **300 events**, each rendered by a named block.

| Step | Time |
|---|---|
| Initial render (calendar + 300 blocks) | ~110 ms |
| Re-render all 300 blocks after a tracked change they read | ~19 ms |
| Teardown (calendar and 300 block components destroyed) | ~13 ms |

The test fails if the first two exceed 3 s and 1 s, which only an accidental quadratic path would do.

## Named blocks vs components

Content arrives two ways, and both are cheap. `tests/integration/render-content-test.gts` renders the
same 300-event month with each strategy, five rounds in rotating order, and reports medians (two
runs, headless Chromium, ms):

| Strategy | Initial render | Update all 300 | Teardown |
|---|---|---|---|
| Named block (`in-element`) | 53-56 | 8 | 15-17 |
| Component option, `renderComponent` (default) | 54-60 | 7-8 | 15-22 |
| Component option, `@contentRenderer="in-element"` | 46-55 | 7-8 | 18-19 |
| `createContentRenderer` in a hand-written modifier (no `<FullCalendar>`) | 43-44 | 7 | 15 |

The differences between the `<FullCalendar>` strategies are within run-to-run noise, so pick by API,
not speed. What `renderComponent` changes is timing: it fills each container synchronously, so
FullCalendar measures the real content on its first pass instead of re-measuring a microtask later.
The hand-written modifier is fastest because it skips `<FullCalendar>`'s option diffing (and with it,
tracked data updating in place).

How it stays cheap:

- FullCalendar re-renders only what changed (its Preact tree memoizes), and reports only the content
  containers it touched. `<FullCalendar>` coalesces those reports into one Glimmer update per
  microtask, and an `each` loop keyed by container id keeps every unchanged block as it is.
- Options are diffed before anything reaches the calendar, so a parent re-render that passes equal
  values costs a comparison, not a calendar render.
- For very large `events` arrays that you always replace wholesale, `@deepChangeDetection` set to `false`
  skips the deep comparison.
