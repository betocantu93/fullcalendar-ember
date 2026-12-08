/*
Port of fullcalendar-workspace standard/packages/vue3/tests/render.test.ts (7.1.5), test for test,
same names. Vue's `mount`/`setProps`/`reactive`/slots map to `render`, tracked state, tracked
collections and named blocks. See DESIGN.md (Parity).
*/
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, settled } from '@ember/test-helpers';
import Component from '@glimmer/component';
import Service, { service } from '@ember/service';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import type Owner from '@ember/owner';
import type { TOC } from '@ember/component/template-only';
import { TrackedArray, TrackedObject } from 'tracked-built-ins';
import FullCalendar, {
  type CalendarOptions,
  type EventApi,
  type FullCalendarRef,
} from 'fullcalendar-ember';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import { anyElsIntersect, createRef, wait } from '../helpers/index.ts';

const INITIAL_DATE = '2019-05-15';
const DEFAULT_OPTIONS: CalendarOptions = {
  initialDate: INITIAL_DATE,
  initialView: 'dayGridMonth',
  timeZone: 'UTC',
  plugins: [classicThemePlugin, dayGridPlugin],
};

const weekendClass = (info: { date: Date }) => {
  const day = info.date.getUTCDay();
  return day === 0 || day === 6 ? 'my-weekend' : '';
};

const I: TOC<{ Args: { arg: { event: EventApi } } }> = <template>
  <i>{{@arg.event.title}}</i>
</template>;

module('vue3: render.test.ts', function (hooks) {
  setupRenderingTest(hooks);

  test('renders', async function (assert) {
    await render(
      <template>
        <FullCalendar class="test-root" @options={{DEFAULT_OPTIONS}} />
      </template>,
    );
    assert.dom('.test-root').exists();
  });

  test('unmounts and calls destroy', async function (assert) {
    let unmounted = false;
    const options: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      viewWillUnmount() {
        unmounted = true;
      },
    };

    await render(<template><FullCalendar @options={{options}} /></template>);
    await clearRender();
    assert.true(unmounted);
  });

  test('handles a single prop change', async function (assert) {
    const options: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      weekends: true,
      dayCellClass: weekendClass,
    };
    class State {
      @tracked options = options;
    }
    const state = new State();

    await render(
      <template><FullCalendar @options={{state.options}} /></template>,
    );
    assert.dom('.my-weekend').exists();

    // it's easy for the component to detect this change because the whole options object changes.
    // a more difficult scenario is when a component updates its own nested prop.
    // there's a test for that below (COMPONENT_FOR_OPTION_MANIP).
    state.options = {
      ...options,
      weekends: false, // good idea to test a falsy prop
    };
    await settled();
    assert.dom('.my-weekend').doesNotExist();
  });

  test('renders events with Date objects', async function (assert) {
    // necessary to test copy util
    const options: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: [
        { title: 'event', start: new Date(INITIAL_DATE) },
        { title: 'event', start: new Date(INITIAL_DATE) },
      ],
    };
    await render(<template><FullCalendar @options={{options}} /></template>);
    assert.dom('.my-event').exists({ count: 2 });
  });

  test('handles multiple prop changes, including event reset', async function (assert) {
    let viewMountCnt = 0;
    let eventRenderCnt = 0;
    const options: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      dayCellClass: weekendClass,
      events: [{ title: 'event0', start: INITIAL_DATE }],
      viewDidMount() {
        viewMountCnt++;
      },
      eventContent() {
        eventRenderCnt++;
      },
    };
    class State {
      @tracked options = options;
    }
    const state = new State();

    await render(
      <template><FullCalendar @options={{state.options}} /></template>,
    );

    assert.dom('.my-event').exists({ count: 1 });
    assert.dom('.my-weekend').exists();
    assert.strictEqual(viewMountCnt, 1);
    assert.strictEqual(eventRenderCnt, 1);

    viewMountCnt = 0;
    eventRenderCnt = 0;

    state.options = {
      ...options,
      direction: 'rtl',
      weekends: false,
      events: [
        { title: 'event0', start: INITIAL_DATE },
        { title: 'event1', start: INITIAL_DATE },
      ],
    };
    await settled();

    assert.dom('.my-event').exists({ count: 2 });
    assert.dom('.my-weekend').doesNotExist();
    assert.strictEqual(viewMountCnt, 0);
    assert.strictEqual(eventRenderCnt, 2);
  });

  test('should expose an API', async function (assert) {
    const ref = createRef<FullCalendarRef>();
    await render(
      <template>
        <FullCalendar @options={{DEFAULT_OPTIONS}} @ref={{ref.set}} />
      </template>,
    );
    const calendarApi = ref.current!.getApi();
    assert.ok(calendarApi);

    const newDate = new Date(Date.UTC(2000, 0, 1));
    calendarApi.gotoDate(newDate);
    assert.strictEqual(calendarApi.getDate().valueOf(), newDate.valueOf());
  });

  test('should expose an API in $refs', async function (assert) {
    // COMPONENT_FOR_API: a parent component that keeps the ref and calls getApi() in its methods
    let instance: ComponentForApi | undefined;
    class ComponentForApi extends Component {
      fullCalendar: FullCalendarRef | null = null;
      setFullCalendar = (fc: FullCalendarRef | null) => {
        this.fullCalendar = fc;
      };
      constructor(owner: Owner, args: object) {
        super(owner, args);
        instance = this; // eslint-disable-line @typescript-eslint/no-this-alias
      }
      gotoDate(newDate: Date) {
        this.fullCalendar!.getApi().gotoDate(newDate);
      }
      getDate() {
        return this.fullCalendar!.getApi().getDate();
      }
      <template>
        <div><FullCalendar
            @options={{DEFAULT_OPTIONS}}
            @ref={{this.setFullCalendar}}
          /></div>
      </template>
    }

    await render(<template><ComponentForApi /></template>);
    const newDate = new Date(Date.UTC(2000, 0, 1));
    instance!.gotoDate(newDate);
    assert.strictEqual(instance!.getDate().valueOf(), newDate.valueOf());
  });

  test('should handle multiple refs', async function (assert) {
    const ref0 = createRef<FullCalendarRef>();
    const ref1 = createRef<FullCalendarRef>();
    const ref2 = createRef<FullCalendarRef>();
    await render(
      <template>
        <div>
          <FullCalendar @options={{DEFAULT_OPTIONS}} @ref={{ref0.set}} />
          <FullCalendar @options={{DEFAULT_OPTIONS}} @ref={{ref1.set}} />
          <FullCalendar @options={{DEFAULT_OPTIONS}} @ref={{ref2.set}} />
        </div>
      </template>,
    );
    const api0 = ref0.current!.getApi();
    const api1 = ref1.current!.getApi();
    const api2 = ref2.current!.getApi();
    assert.notStrictEqual(api0, api1);
    assert.notStrictEqual(api1, api2);
    assert.notStrictEqual(api2, api0);
  });

  // toolbar/event non-reactivity

  function buildOptionManip(
    calendarViewDidMount?: () => void,
    calendarEventContent?: () => void,
  ) {
    // COMPONENT_FOR_OPTION_MANIP: `reactive({...})` becomes a TrackedObject
    const calendarOptions = new TrackedObject<CalendarOptions>({
      ...DEFAULT_OPTIONS,
      viewDidMount: calendarViewDidMount,
      eventContent: calendarEventContent,
      headerToolbar: {
        left: 'prev,next today',
        center: 'title',
        right: 'dayGridMonth,timeGridWeek,timeGridDay,listWeek',
      },
      eventClass: 'my-event',
      dayCellClass: weekendClass,
      events: [{ title: 'event0', start: INITIAL_DATE }],
      weekends: true,
    });
    class State {
      @tracked something = 0;
    }
    const state = new State();
    return {
      calendarOptions,
      state,
      changeSomething() {
        state.something++;
      },
      disableWeekends() {
        calendarOptions.weekends = false;
      },
    };
  }

  test('handles an object change when prop is reassigned', async function (assert) {
    const c = buildOptionManip();
    await render(
      <template>
        <div>
          <div>calendarHeight: {{c.calendarOptions.height}}</div>
          <FullCalendar @options={{c.calendarOptions}} />
        </div>
      </template>,
    );
    assert.dom('.my-weekend').exists();

    c.disableWeekends();
    await settled();
    assert.dom('.my-weekend').doesNotExist();
  });

  test('avoids rerendering unchanged toolbar/events', async function (assert) {
    let viewMountCnt = 0;
    let eventRenderCnt = 0;

    const c = buildOptionManip(
      () => {
        viewMountCnt++;
      },
      () => {
        eventRenderCnt++;
      },
    );
    await render(
      <template>
        <div>
          <div>calendarHeight:
            {{c.calendarOptions.height}}
            {{c.state.something}}</div>
          <FullCalendar @options={{c.calendarOptions}} />
        </div>
      </template>,
    );

    assert.strictEqual(viewMountCnt, 1);
    assert.strictEqual(eventRenderCnt, 1);

    viewMountCnt = 0;
    eventRenderCnt = 0;

    c.changeSomething();
    await settled();
    assert.strictEqual(viewMountCnt, 0);
    assert.strictEqual(eventRenderCnt, 0);
  });

  // event reactivity

  function buildEventManip() {
    // COMPONENT_FOR_EVENT_MANIP
    const events = new TrackedArray([
      new TrackedObject({ title: 'event0', start: INITIAL_DATE }),
    ]);
    const calendarOptions = new TrackedObject<CalendarOptions>({
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events,
    });
    return {
      calendarOptions,
      addEvent() {
        events.push(
          new TrackedObject({ title: 'event1', start: INITIAL_DATE }),
        );
      },
      updateTitle(title: string) {
        events[0]!.title = title;
      },
    };
  }

  test('reacts to event adding', async function (assert) {
    const c = buildEventManip();
    await render(
      <template><FullCalendar @options={{c.calendarOptions}} /></template>,
    );
    assert.dom('.my-event').exists({ count: 1 });

    c.addEvent();
    await settled();
    assert.dom('.my-event').exists({ count: 2 });
  });

  test('reacts to event property changes', async function (assert) {
    const c = buildEventManip();
    await render(
      <template><FullCalendar @options={{c.calendarOptions}} /></template>,
    );
    assert.dom('.my-event').includesText('event0');

    c.updateTitle('another title');
    await settled();
    assert.dom('.my-event').includesText('another title');
  });

  // event reactivity with fetch function

  test('can receive an async event function', async function (assert) {
    // EVENT_FUNC_COMPONENT
    function fetchEvents(
      _fetchInfo: unknown,
      successCallback: (events: object[]) => void,
    ) {
      setTimeout(() => {
        successCallback([
          { title: 'event0', start: INITIAL_DATE },
          { title: 'event1', start: INITIAL_DATE },
        ]);
      }, 0);
    }
    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: fetchEvents,
    };

    await render(
      <template><FullCalendar @options={{calendarOptions}} /></template>,
    );
    await wait(100); // more than event function's setTimeout
    assert.dom('.my-event').exists({ count: 2 });
  });

  // event reactivity with computed prop

  test('reacts to computed events prop', async function (assert) {
    // EVENT_COMP_PROP_COMPONENT: a getter over tracked state stands for Vue's `computed`
    class State {
      @tracked first = true;

      get calendarOptions(): CalendarOptions {
        return {
          ...DEFAULT_OPTIONS,
          eventClass: 'my-event',
          events: this.first
            ? []
            : [
                { title: 'event0', start: INITIAL_DATE },
                { title: 'event1', start: INITIAL_DATE },
              ],
        };
      }

      markNotFirst() {
        this.first = false;
      }
    }
    const state = new State();

    await render(
      <template><FullCalendar @options={{state.calendarOptions}} /></template>,
    );
    assert.dom('.my-event').exists({ count: 0 });

    state.markNotFirst();
    await settled();
    assert.dom('.my-event').exists({ count: 2 });
  });

  // component with vue slots

  test('renders and rerenders a custom slot', async function (assert) {
    // COMPONENT_WITH_SLOTS
    const calendarOptions = new TrackedObject<CalendarOptions>({
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: [{ title: 'event0', start: INITIAL_DATE }],
    });
    function resetEvents() {
      calendarOptions.events = [{ title: 'event0', start: INITIAL_DATE }];
    }

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent as |arg|><b>{{arg.timeText}}</b><i
            >{{arg.event.title}}</i></:eventContent>
        </FullCalendar>
      </template>,
    );

    assert
      .dom('i', document.querySelectorAll('.my-event')[0])
      .exists({ count: 1 });

    resetEvents();
    await settled();
    assert
      .dom('i', document.querySelectorAll('.my-event')[0])
      .exists({ count: 1 });
  });

  test('calls nested vue lifecycle methods when in custom content', async function (assert) {
    let mountedCalled = false;
    let beforeUnmountCalled = false;
    let unmountedCalled = false;

    class EventContent extends Component<{ Args: { event: EventApi } }> {
      constructor(owner: Owner, args: { event: EventApi }) {
        super(owner, args);
        mountedCalled = true;
        registerDestructor(this, () => {
          unmountedCalled = true;
        });
      }
      willDestroy() {
        super.willDestroy();
        beforeUnmountCalled = true;
      }
      <template>
        <div>{{@event.title}}</div>
      </template>
    }

    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      events: [{ title: 'event0', start: INITIAL_DATE }],
    };

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent as |arg|><EventContent
              @event={{arg.event}}
            /></:eventContent>
        </FullCalendar>
      </template>,
    );
    assert.true(mountedCalled);

    await clearRender();
    assert.true(beforeUnmountCalled);
    assert.true(unmountedCalled);
  });

  // component with eventContent (two multi-day events)

  test('renders two multi-day events positioned correctly', async function (assert) {
    // COMPONENT_WITH_SLOTS_MULTIDAY_EVENTS
    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: [
        { title: 'all-day 1', start: INITIAL_DATE, end: '2019-05-18' }, // 3 day
        { title: 'all-day 2', start: INITIAL_DATE, end: '2019-05-17' }, // 2 day
      ],
    };

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent as |arg|><b>{{arg.timeText}}</b><i
            >{{arg.event.title}}</i></:eventContent>
        </FullCalendar>
      </template>,
    );
    await wait(100);

    const eventEls = [...document.querySelectorAll('.my-event')];
    assert.strictEqual(eventEls.length, 2);
    assert.false(anyElsIntersect(eventEls));
  });

  // component with eventContent (multi-day & timed)

  test('renders a multi-day and timed event positioned correctly', async function (assert) {
    // COMPONENT_WITH_SLOTS_MULTIDAY_AND_TIMED
    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: [
        { title: 'all-day 1', start: INITIAL_DATE, end: '2019-05-18' }, // 3 day
        { title: 'all-day 2', start: INITIAL_DATE + 'T12:00:00' },
      ],
    };

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent as |arg|><b>{{arg.timeText}}</b><i
            >{{arg.event.title}}</i></:eventContent>
        </FullCalendar>
      </template>,
    );
    await wait(100);

    const eventEls = [...document.querySelectorAll('.my-event')];
    assert.strictEqual(eventEls.length, 2);
    assert.false(anyElsIntersect(eventEls));
  });

  // component with vue slots AND custom render func

  test('render function can return jsx', async function (assert) {
    // COMPONENT_WITH_SLOTS2: the option returns a component (Vue: a VNode), which wins over the block
    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: [{ title: 'event0', start: INITIAL_DATE }],
      eventContent: () => I,
    };

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent as |arg|><b>{{arg.timeText}}</b><i
            >{{arg.event.title}}</i></:eventContent>
        </FullCalendar>
      </template>,
    );

    assert
      .dom('i', document.querySelectorAll('.my-event')[0])
      .exists({ count: 1 });
  });

  // component with vue slots AND custom render func that returns vanilla-js-style objects

  test('render function can return vanilla-js-style objects', async function (assert) {
    // COMPONENT_WITH_SLOTS3
    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: [{ title: 'event0', start: INITIAL_DATE }],
      eventContent: (info) => {
        return { html: `<i>${info.event.title}</i>` };
      },
    };

    await render(
      <template><FullCalendar @options={{calendarOptions}} /></template>,
    );

    assert
      .dom('i', document.querySelectorAll('.my-event')[0])
      .exists({ count: 1 });
  });

  // event rendering and did-mount hooks

  test(`during foreground custom event rendering, receives el`, async function (assert) {
    let didMountCalled = false;
    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      events: [{ title: 'Event 1', start: INITIAL_DATE }],
      eventDidMount: (eventInfo) => {
        assert.ok(eventInfo.el);
        didMountCalled = true;
      },
    };

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent as |arg|><i>{{arg.event.title}}</i></:eventContent>
        </FullCalendar>
      </template>,
    );
    assert.true(didMountCalled);
  });

  test(`during background custom event rendering, receives el`, async function (assert) {
    let didMountCalled = false;
    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      events: [
        { title: 'Event 1', start: INITIAL_DATE, display: 'background' },
      ],
      backgroundEventDidMount: (eventInfo) => {
        assert.ok(eventInfo.el);
        didMountCalled = true;
      },
    };

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent as |arg|><i>{{arg.event.title}}</i></:eventContent>
        </FullCalendar>
      </template>,
    );
    assert.true(didMountCalled);
  });

  //

  test('can use component defined in higher contexts', async function (assert) {
    // COMPONENT_USING_ROOT_OPTIONS_IN_SLOT
    const OtherComponent = <template>
      <i>other component</i>
    </template>;
    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: [{ title: 'event0', start: INITIAL_DATE }],
    };

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent><OtherComponent /></:eventContent>
        </FullCalendar>
      </template>,
    );

    assert
      .dom('i', document.querySelectorAll('.my-event')[0])
      .exists({ count: 1 });
  });

  test('allows plugin access for slots', async function (assert) {
    // vue-i18n stands for "an app-level plugin": in Ember, a service looked up from the owner
    const helloJp = 'こんにちは、世界';
    class I18n extends Service {
      t(key: string) {
        return key === 'message.hello' ? helloJp : key;
      }
    }
    this.owner.register('service:i18n', I18n);

    class Hello extends Component {
      @service declare i18n: I18n;
      <template>
        <b>{{this.i18n.t "message.hello"}}</b>
      </template>
    }

    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: [{ title: 'event0', start: INITIAL_DATE }],
    };

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent><Hello /></:eventContent>
        </FullCalendar>
      </template>,
    );

    assert.dom(document.querySelectorAll('.my-event')[0]).hasText(helloJp);
  });

  // dynamic events

  // https://github.com/fullcalendar/fullcalendar-vue/issues/122
  test('renders dynamically imported event', async function (assert) {
    // COMPONENT_WITH_DYNAMIC_SLOTS: `defineAsyncComponent(() => import(...))` becomes a component
    // loaded with import() and rendered once it arrives
    class Loader {
      @tracked DynamicEvent?: typeof import('./dynamic-event.gts').default;
      constructor() {
        void import('./dynamic-event.gts').then(
          (m) => (this.DynamicEvent = m.default),
        );
      }
    }
    const loader = new Loader();
    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: [{ title: 'event0', start: INITIAL_DATE }],
    };

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent as |arg|>
            {{#if loader.DynamicEvent}}<loader.DynamicEvent
                @event={{arg.event}}
              />{{/if}}
          </:eventContent>
        </FullCalendar>
      </template>,
    );
    await wait(100);
    await settled();

    assert
      .dom('.dynamic-event', document.querySelectorAll('.my-event')[0])
      .exists({ count: 1 });
  });

  // slots data binding

  test('slot rendering reacts to bound parent state', async function (assert) {
    class State {
      @tracked isBold = false;
      turnBold() {
        this.isBold = true;
      }
    }
    const state = new State();
    const calendarOptions: CalendarOptions = {
      ...DEFAULT_OPTIONS,
      eventClass: 'my-event',
      events: [{ title: 'event0', start: INITIAL_DATE }],
    };

    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:eventContent as |arg|>
            {{#if state.isBold}}<b>Event:</b>{{else}}<i>Event:</i>{{/if}}
            {{arg.event.title}}
          </:eventContent>
        </FullCalendar>
      </template>,
    );

    const eventEl = document.querySelectorAll('.my-event')[0]!;
    assert.dom('b', eventEl).doesNotExist();
    assert.dom('i', eventEl).exists({ count: 1 });

    state.turnBold();
    await settled();
    assert.dom('b', eventEl).exists({ count: 1 });
    assert.dom('i', eventEl).doesNotExist();
  });
});
