/*
Ember-specific behavior that upstream's adapter tests don't cover: component-valued options,
teardown of content components (no leaks), @ref, @deepChangeDetection, and a performance check of a
month view with a few hundred custom-rendered events.
*/
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, click, render, settled } from '@ember/test-helpers';
import { on } from '@ember/modifier';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import type { TOC } from '@ember/component/template-only';
import { TrackedArray, TrackedObject } from 'tracked-built-ins';
import FullCalendar, {
  useCalendarController,
  type CalendarOptions,
  type EventDisplayInfo,
  type FullCalendarRef,
} from 'fullcalendar-ember';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import { createRef } from '../helpers/index.ts';

const INITIAL_DATE = '2019-05-15';
const OPTIONS: CalendarOptions = {
  plugins: [dayGridPlugin],
  initialDate: INITIAL_DATE,
  initialView: 'dayGridMonth',
  timeZone: 'UTC',
  eventClass: 'my-event',
};

let live = 0;
let created = 0;
class Chip extends Component<{ Args: { arg: EventDisplayInfo } }> {
  constructor(owner: Owner, args: { arg: EventDisplayInfo }) {
    super(owner, args);
    live++;
    created++;
    registerDestructor(this, () => live--);
  }
  <template>
    <span class="chip">{{@arg.event.title}}</span>
  </template>
}

module('ember: content components', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(() => {
    live = 0;
    created = 0;
  });

  test('a component given directly as a content option renders with @arg', async function (assert) {
    const events = [{ title: 'event0', start: INITIAL_DATE }];
    await render(
      <template>
        <FullCalendar
          @options={{OPTIONS}}
          @events={{events}}
          @eventContent={{Chip}}
        />
      </template>,
    );
    assert.dom('.my-event .chip').hasText('event0');
  });

  test('a function returning different components per event', async function (assert) {
    const AllDay: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
      <b class="all-day">{{@arg.event.title}}</b>
    </template>;
    const Timed: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
      <i class="timed">{{@arg.event.title}}</i>
    </template>;
    const eventContent = (arg: EventDisplayInfo) =>
      arg.event.allDay ? AllDay : Timed;
    const events = [
      { title: 'a', start: INITIAL_DATE },
      { title: 't', start: `${INITIAL_DATE}T10:00:00` },
    ];
    await render(
      <template>
        <FullCalendar
          @options={{OPTIONS}}
          @events={{events}}
          @eventContent={{eventContent}}
        />
      </template>,
    );
    assert.dom('.all-day').hasText('a');
    assert.dom('.timed').hasText('t');
  });

  test('removing events destroys their content components', async function (assert) {
    const events = new TrackedArray([
      { title: 'a', start: INITIAL_DATE },
      { title: 'b', start: INITIAL_DATE },
      { title: 'c', start: '2019-05-20' },
    ]);
    await render(
      <template>
        <FullCalendar
          @options={{OPTIONS}}
          @events={{events}}
          @eventContent={{Chip}}
        />
      </template>,
    );
    assert.strictEqual(live, 3);

    events.splice(0, 2);
    await settled();
    assert.strictEqual(live, 1);
    assert.dom('.chip').exists({ count: 1 });
  });

  test('navigating away and back leaves no orphaned content components', async function (assert) {
    const ref = createRef<FullCalendarRef>();
    const events = [{ title: 'a', start: INITIAL_DATE }];
    await render(
      <template>
        <FullCalendar
          @options={{OPTIONS}}
          @events={{events}}
          @eventContent={{Chip}}
          @ref={{ref.set}}
        />
      </template>,
    );
    const api = ref.current!.getApi();
    for (let i = 0; i < 5; i++) {
      api.next();
      await settled();
      api.prev();
      await settled();
    }
    assert.strictEqual(live, 1);
    assert.dom('.chip').exists({ count: 1 });
  });

  test('destroying the calendar destroys every content component and calls @ref with null', async function (assert) {
    const refs: (FullCalendarRef | null)[] = [];
    const setRef = (r: FullCalendarRef | null) => refs.push(r);
    const events = Array.from({ length: 20 }, (_, i) => ({
      title: `e${i}`,
      start: `2019-05-${10 + (i % 10)}`,
    }));
    await render(
      <template>
        <FullCalendar
          @options={{OPTIONS}}
          @events={{events}}
          @eventContent={{Chip}}
          @ref={{setRef}}
        />
      </template>,
    );
    assert.strictEqual(live, 20);

    await clearRender();
    assert.strictEqual(live, 0);
    assert.strictEqual(refs.length, 2);
    assert.ok(refs[0]);
    assert.strictEqual(refs[1], null);
  });

  test('a rerendered block keeps its component instance', async function (assert) {
    class State {
      @tracked suffix = '';
    }
    const state = new State();
    const events = [{ title: 'a', start: INITIAL_DATE }];
    await render(
      <template>
        <FullCalendar @options={{OPTIONS}} @events={{events}}>
          <:eventContent as |arg|><Chip
              @arg={{arg}}
            />{{state.suffix}}</:eventContent>
        </FullCalendar>
      </template>,
    );
    state.suffix = '!';
    await settled();
    assert.strictEqual(created, 1);
    assert.dom('.my-event').hasText('a!');
  });
});

module('ember: option diffing', function (hooks) {
  setupRenderingTest(hooks);

  test('@deepChangeDetection={{false}} compares deep options by identity', async function (assert) {
    const events = new TrackedArray([
      new TrackedObject({ title: 'event0', start: INITIAL_DATE }),
    ]);
    class State {
      @tracked events = events;
    }
    const state = new State();
    await render(
      <template>
        <FullCalendar
          @options={{OPTIONS}}
          @events={{state.events}}
          @deepChangeDetection={{false}}
        />
      </template>,
    );

    events[0]!.title = 'changed in place';
    await settled();
    assert
      .dom('.my-event')
      .includesText('event0', 'an in-place change is not seen');

    state.events = new TrackedArray([
      { title: 'new array', start: INITIAL_DATE },
    ]);
    await settled();
    assert.dom('.my-event').includesText('new array', 'a new array is');
  });

  test('an arg wins over the same key in @options, and removing it restores @options', async function (assert) {
    class State {
      @tracked weekends: boolean | undefined = false;
    }
    const state = new State();
    const options: CalendarOptions = {
      ...OPTIONS,
      weekends: true,
      dayCellClass: 'day',
    };
    await render(
      <template>
        <FullCalendar @options={{options}} @weekends={{state.weekends}} />
      </template>,
    );
    assert.dom('.day').exists({ count: 30 }); // 6 weeks x 5 weekdays

    state.weekends = undefined;
    await settled();
    assert.dom('.day').exists({ count: 42 });
  });

  test('changing one option resets only that option', async function (assert) {
    let datesSetCnt = 0;
    class State {
      @tracked eventColor = 'red';
    }
    const state = new State();
    const options: CalendarOptions = {
      ...OPTIONS,
      events: [{ title: 'e', start: INITIAL_DATE }],
      datesSet: () => datesSetCnt++,
    };
    await render(
      <template>
        <FullCalendar @options={{options}} @eventColor={{state.eventColor}} />
      </template>,
    );
    assert.strictEqual(datesSetCnt, 1);

    state.eventColor = 'blue';
    await settled();
    assert.strictEqual(datesSetCnt, 1, 'dates were not reset');
  });
});

module('ember: useCalendarController', function (hooks) {
  setupRenderingTest(hooks);

  test('a custom toolbar reads tracked view and button state, and drives the calendar', async function (assert) {
    const controller = useCalendarController();
    const buttons = controller.getButtonState();
    const today = () => controller.today();
    const next = () => controller.next();
    const options: CalendarOptions = {
      ...OPTIONS,
      controller,
      headerToolbar: false,
    };
    await render(
      <template>
        <div class="toolbar">
          <button
            type="button"
            class="today"
            {{on "click" today}}
          >{{buttons.today.text}}</button>
          <button type="button" class="next" {{on "click" next}}>next</button>
          <div class="toolbar-title">{{controller.view.title}}</div>
        </div>
        <FullCalendar @options={{options}} />
      </template>,
    );
    assert.dom('.toolbar-title').hasText('May 2019');
    assert.dom('.today').hasText('Today');

    await click('.next');
    assert.dom('.toolbar-title').hasText('June 2019');
  });
});

module('ember: performance', function (hooks) {
  setupRenderingTest(hooks);

  test('month view with 300 custom-rendered events', async function (assert) {
    const events = Array.from({ length: 300 }, (_, i) => ({
      id: String(i),
      title: `Event ${i}`,
      start: `2019-05-${String(1 + (i % 31)).padStart(2, '0')}T${String(8 + (i % 10)).padStart(2, '0')}:00:00`,
    }));
    class State {
      @tracked suffix = '';
    }
    const state = new State();
    const options: CalendarOptions = { ...OPTIONS, dayMaxEvents: false };

    let t0 = performance.now();
    await render(
      <template>
        <FullCalendar @options={{options}} @events={{events}}>
          <:eventContent as |arg|><b>{{arg.timeText}}</b>
            <i>{{arg.event.title}}{{state.suffix}}</i></:eventContent>
        </FullCalendar>
      </template>,
    );
    const initial = performance.now() - t0;
    assert.dom('.my-event i').exists({ count: 300 });

    t0 = performance.now();
    state.suffix = '*';
    await settled();
    const blockUpdate = performance.now() - t0;
    assert.dom('.my-event i').exists({ count: 300 });

    t0 = performance.now();
    await clearRender();
    const teardown = performance.now() - t0;

    console.log(
      `PERF month view, 300 events: initial render ${initial.toFixed(0)}ms, ` +
        `update all blocks ${blockUpdate.toFixed(0)}ms, teardown ${teardown.toFixed(0)}ms`,
    );
    // generous bounds: CI machines vary; these catch an accidental O(n^2)
    assert.true(initial < 3000, `initial render ${initial}ms`);
    assert.true(blockUpdate < 1000, `block update ${blockUpdate}ms`);
  });
});
