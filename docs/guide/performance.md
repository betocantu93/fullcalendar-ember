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

How it stays cheap:

- FullCalendar re-renders only what changed (its Preact tree memoizes), and reports only the content
  containers it touched. `<FullCalendar>` coalesces those reports into one Glimmer update per
  microtask, and an `each` loop keyed by container id keeps every unchanged block as it is.
- Options are diffed before anything reaches the calendar, so a parent re-render that passes equal
  values costs a comparison, not a calendar render.
- For very large `events` arrays that you always replace wholesale, `@deepChangeDetection` set to `false`
  skips the deep comparison.
