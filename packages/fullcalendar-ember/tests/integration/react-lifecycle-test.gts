/*
Port of fullcalendar-workspace standard/packages/react/tests/lifecycle.tsx (7.1.5).

Upstream runs each spec twice, "normally" and "in Strict Mode". The specs about Strict Mode
replays, <Activity> and <Suspense> exercise React features Ember doesn't have; PARITY.md lists them
as not applicable. The two specs about plain mount/unmount are ported, in the "normally" mode.
*/
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, settled } from '@ember/test-helpers';
import FullCalendar, { type CalendarOptions } from 'fullcalendar-ember';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import timeGridPlugin from 'fullcalendar-ember/timegrid';

const OPTIONS: CalendarOptions = {
  plugins: [dayGridPlugin, timeGridPlugin],
  initialView: 'timeGridWeek',
  nowIndicator: true, // a second timer, on top of the calendar's own day timer
};

const EVENTS = [{ id: '1', title: 'original', start: '2024-01-15T10:00:00' }]; // stable

// Long-timer tracking
// -------------------------------------------------------------------------------------------------
// FullCalendar's now-timers wait up to a day. Counting only timers of 1s or more ignores Ember's
// own scheduling and test utilities

let liveLongTimers: Set<unknown>;
let origSetTimeout: typeof setTimeout;
let origClearTimeout: typeof clearTimeout;

function waitReal(ms: number): Promise<void> {
  return new Promise((resolve) => origSetTimeout(resolve, ms));
}

module('react: lifecycle.tsx', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(function () {
    liveLongTimers = new Set();
    origSetTimeout = globalThis.setTimeout;
    origClearTimeout = globalThis.clearTimeout;

    globalThis.setTimeout = ((
      callback: (...args: unknown[]) => void,
      ms = 0,
      ...args: unknown[]
    ) => {
      const id = origSetTimeout(() => {
        liveLongTimers.delete(id);
        callback(...args);
      }, ms);

      if (ms >= 1000) {
        liveLongTimers.add(id);
      }

      return id;
    }) as typeof setTimeout;

    globalThis.clearTimeout = ((id: ReturnType<typeof setTimeout>) => {
      liveLongTimers.delete(id);
      origClearTimeout(id);
    }) as typeof clearTimeout;
  });

  hooks.afterEach(function () {
    // clear leftovers, so a leaking spec doesn't keep timers alive
    for (const id of liveLongTimers) {
      origClearTimeout(id as ReturnType<typeof setTimeout>);
    }

    globalThis.setTimeout = origSetTimeout;
    globalThis.clearTimeout = origClearTimeout;
  });

  module('normally', function () {
    test('clears its long timers on unmount', async function (assert) {
      // Ember addition: the now-indicator timer waits until the next minute, which is a "long"
      // (>= 1s) timer only if the minute isn't about to turn. Start clear of that boundary.
      const msToMinute = 60000 - (Date.now() % 60000);
      if (msToMinute < 1500) {
        await waitReal(msToMinute + 50);
      }

      await render(<template><FullCalendar @options={{OPTIONS}} /></template>);

      assert.strictEqual(liveLongTimers.size, 2); // the calendar's day timer and the now-indicator's

      await clearRender();
      assert.strictEqual(liveLongTimers.size, 0);
    });

    test('renders the events of an async fetch that resolves after mount', async function (assert) {
      const events = (
        _info: unknown,
        successCallback: (events: object[]) => void,
      ) => {
        origSetTimeout(() => successCallback(EVENTS), 10);
      };
      await render(
        <template>
          <FullCalendar
            @options={{OPTIONS}}
            @initialDate="2024-01-15"
            @events={{events}}
          />
        </template>,
      );

      assert.dom().doesNotContainText('original');
      await waitReal(50);
      await settled();
      assert.dom().containsText('original');

      await clearRender();
    });
  });
});
