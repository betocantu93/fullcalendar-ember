/*
Port of fullcalendar-workspace standard/packages/react/tests/index.tsx (7.1.5), test for test, same
names. React props become args (`<FullCalendar @weekends={{false}} />`) or `@options`; `rerender`
becomes a change of tracked state; JSX content becomes named blocks or components.
React-only cases are listed in PARITY.md with the reason.
*/
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import Component from '@glimmer/component';
import { modifier } from 'ember-modifier';
import type { TOC } from '@ember/component/template-only';
import FullCalendar, {
  sliceEvents,
  type CalendarOptions,
  type EventApi,
  type FullCalendarRef,
  type ViewContentInfo,
} from 'fullcalendar-ember';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import listPlugin from 'fullcalendar-ember/list';
import { anyElsIntersect, createRef, wait } from '../helpers/index.ts';

const NOW_DATE = new Date();
const TEST_TOOLBAR_CLASS = 'test-toolbar';
const TEST_EVENT_CLASS = 'test-event';
const TEST_WEEKEND_CLASS = 'test-weekend';

const DEFAULT_OPTIONS: CalendarOptions = {
  plugins: [classicThemePlugin, dayGridPlugin, listPlugin],
  initialView: 'dayGridMonth',
  headerToolbar: {
    start: 'prev,next today',
    end: 'title',
  },
  toolbarClass: TEST_TOOLBAR_CLASS,
  eventClass: TEST_EVENT_CLASS,
  dayCellClass: ({ date }: { date: Date }) => {
    const day = date.getDay();
    return day === 0 || day === 6 ? TEST_WEEKEND_CLASS : '';
  },
};

const ItalicTitle: TOC<{ Args: { arg: { event: EventApi } } }> = <template>
  <i>{{@arg.event.title}}</i>
</template>;

module('react: index.tsx', function (hooks) {
  setupRenderingTest(hooks);

  test('should render without crashing', async function (assert) {
    await render(
      <template><FullCalendar @options={{DEFAULT_OPTIONS}} /></template>,
    );
    assert.dom(`.${TEST_TOOLBAR_CLASS}`).exists();
  });

  test('should unmount and destroy', async function (assert) {
    let unmountCalled = false;
    const viewWillUnmount = () => {
      unmountCalled = true;
    };

    await render(
      <template>
        <FullCalendar
          @options={{DEFAULT_OPTIONS}}
          @viewWillUnmount={{viewWillUnmount}}
        />
      </template>,
    );

    await clearRender();
    assert.true(unmountCalled);
  });

  test('should have updatable props', async function (assert) {
    class State {
      @tracked weekends: boolean | undefined = undefined;
    }
    const state = new State();
    await render(
      <template>
        <FullCalendar
          @options={{DEFAULT_OPTIONS}}
          @weekends={{state.weekends}}
        />
      </template>,
    );
    assert.dom(`.${TEST_WEEKEND_CLASS}`).exists();

    state.weekends = false;
    await settled();
    assert.dom(`.${TEST_WEEKEND_CLASS}`).doesNotExist();
  });

  test('should accept a callback', async function (assert) {
    let mountCalled = false;
    const viewDidMount = () => {
      mountCalled = true;
    };

    await render(
      <template>
        <FullCalendar
          @options={{DEFAULT_OPTIONS}}
          @viewDidMount={{viewDidMount}}
        />
      </template>,
    );
    assert.true(mountCalled);
  });

  test('should expose an API', async function (assert) {
    const componentRef = createRef<FullCalendarRef>();
    await render(
      <template>
        <FullCalendar @options={{DEFAULT_OPTIONS}} @ref={{componentRef.set}} />
      </template>,
    );

    const calendarApi = componentRef.current!.getApi();
    assert.ok(calendarApi);

    const newDate = new Date(Date.UTC(2000, 0, 1));
    calendarApi.gotoDate(newDate);
    await settled();

    assert.strictEqual(calendarApi.getDate().valueOf(), newDate.valueOf());
  });

  test("won't rerender toolbar if didn't change", async function (assert) {
    // works because internal VDOM reuses toolbar element
    class State {
      @tracked headerToolbar = buildToolbar();
    }
    const state = new State();
    await render(
      <template>
        <FullCalendar
          @options={{DEFAULT_OPTIONS}}
          @headerToolbar={{state.headerToolbar}}
        />
      </template>,
    );
    const headerEl = document.querySelector(`.${TEST_TOOLBAR_CLASS}`);

    state.headerToolbar = buildToolbar();
    await settled();
    assert.strictEqual(
      document.querySelector(`.${TEST_TOOLBAR_CLASS}`),
      headerEl,
    );
  });

  test("won't rerender events if nothing changed", async function (assert) {
    class State {
      @tracked options: CalendarOptions = {
        ...DEFAULT_OPTIONS,
        events: [buildEvent()],
      };
    }
    const state = new State();

    await render(
      <template><FullCalendar @options={{state.options}} /></template>,
    );
    const eventEl = document.querySelector(`.${TEST_EVENT_CLASS}`);

    state.options = { ...state.options };
    await settled();
    assert.strictEqual(document.querySelector(`.${TEST_EVENT_CLASS}`), eventEl);
  });

  // https://github.com/fullcalendar/fullcalendar-react/issues/185
  test('will not inifinitely recurse in strict mode with datesSet', async function (assert) {
    // Ember has no Strict Mode; the recursion risk this guards against (datesSet updating events,
    // which resets options) exists without it
    class TestApp {
      @tracked events = [
        { title: 'event 1', date: '2022-04-01' },
        { title: 'event 2', date: '2022-04-02' },
      ];

      dateChange = () => {
        this.events = [
          { title: 'event 10', date: '2022-04-01' },
          { title: 'event 20', date: '2022-04-02' },
        ];
      };
    }
    const app = new TestApp();
    const plugins = [dayGridPlugin];

    await render(
      <template>
        <FullCalendar
          @plugins={{plugins}}
          @events={{app.events}}
          @datesSet={{app.dateChange}}
        />
      </template>,
    );
    await wait(100);
    await settled();
    assert.ok(true);
  });

  // https://github.com/fullcalendar/fullcalendar-react/issues/13
  test('will not inifinitely recurse with datesSet and dateIncrement', async function (assert) {
    class TestApp {
      @tracked events = [
        { title: 'event 1', date: '2022-04-01' },
        { title: 'event 2', date: '2022-04-02' },
      ];

      dateChange = () => {
        this.events = [
          { title: 'event 10', date: '2022-04-01' },
          { title: 'event 20', date: '2022-04-02' },
        ];
      };
    }
    const app = new TestApp();
    const plugins = [dayGridPlugin];
    const views = {
      rollingSevenDay: {
        type: 'dayGrid',
        duration: { days: 7 },
        dateIncrement: { days: 1 },
      },
    };

    await render(
      <template>
        <FullCalendar
          @plugins={{plugins}}
          @views={{views}}
          @initialView="rollingSevenDay"
          @events={{app.events}}
          @datesSet={{app.dateChange}}
        />
      </template>,
    );
    await wait(100);
    await settled();
    assert.ok(true);
  });

  test('slot rendering inherits parent context', async function (assert) {
    // React's context becomes what Ember blocks have: the lexical scope of the parent component
    const color = modifier((el: HTMLElement, [value]: [string]) => {
      el.style.color = value;
    });
    class Calendar extends Component<{ Args: { themeColor: string } }> {
      events = [{ title: 'event 1', date: '2022-04-01' }];
      <template>
        <FullCalendar
          @options={{DEFAULT_OPTIONS}}
          @initialDate="2022-04-01"
          @events={{this.events}}
        >
          <:eventContent as |info|>
            <span {{color @themeColor}}>{{info.event.title}}</span>
          </:eventContent>
        </FullCalendar>
      </template>
    }

    await render(<template><Calendar @themeColor="red" /></template>);

    const eventEl = document.querySelector(`.${TEST_EVENT_CLASS}`)!;
    assert.strictEqual(eventEl.querySelector('span')!.style.color, 'red');
  });

  test('accepts jsx node for slot', async function (assert) {
    // a JSX node becomes a component given directly
    const EmptyMessage = <template>
      <div class="empty-message">no events</div>
    </template>;
    await render(
      <template>
        <FullCalendar
          @options={{DEFAULT_OPTIONS}}
          @initialView="listDay"
          @noEventsContent={{EmptyMessage}}
        />
      </template>,
    );

    assert.dom('.empty-message').exists({ count: 1 });
  });

  // https://github.com/fullcalendar/fullcalendar/issues/7089
  test('does not produce overlapping multiday events with custom eventContent', async function (assert) {
    const DATE = '2022-04-01';
    const EVENTS = [
      { title: 'event 1', start: '2022-04-04', end: '2022-04-09' },
      { title: 'event 2', date: '2022-04-05', end: '2022-04-08' },
    ];
    const renderEvent = () => ItalicTitle;
    const plugins = [dayGridPlugin];

    await render(
      <template>
        <FullCalendar
          @plugins={{plugins}}
          @initialView="dayGridMonth"
          @initialDate={{DATE}}
          @initialEvents={{EVENTS}}
          @eventContent={{renderEvent}}
          @eventClass={{TEST_EVENT_CLASS}}
        />
      </template>,
    );
    await wait(100);

    const eventEls = [...document.querySelectorAll(`.${TEST_EVENT_CLASS}`)];
    assert.strictEqual(eventEls.length, 2);
    assert.false(anyElsIntersect(eventEls));
  });

  // https://github.com/fullcalendar/fullcalendar/issues/7239
  test('does not produce overlapping all-day & timed events with custom eventContent', async function (assert) {
    const DATE = '2022-04-01';
    const EVENTS = [
      { title: 'event 1', start: '2022-04-04', end: '2022-04-09' },
      { title: 'event 2', date: '2022-04-05T12:00:00' },
    ];
    const renderEvent = () => ItalicTitle;
    const plugins = [dayGridPlugin];

    await render(
      <template>
        <FullCalendar
          @plugins={{plugins}}
          @initialView="dayGridMonth"
          @initialDate={{DATE}}
          @initialEvents={{EVENTS}}
          @eventContent={{renderEvent}}
          @eventClass={{TEST_EVENT_CLASS}}
        />
      </template>,
    );
    await wait(100);

    const eventEls = [...document.querySelectorAll(`.${TEST_EVENT_CLASS}`)];
    assert.strictEqual(eventEls.length, 2);
    assert.false(anyElsIntersect(eventEls));
  });

  // eventDidMount
  test(`during foreground custom event rendering, receives el`, async function (assert) {
    let didMountCalled = false;
    const plugins = [dayGridPlugin];
    const events = [{ title: 'event 1', start: '2022-04-01' }];
    const eventDidMount = (info: { el: HTMLElement }) => {
      assert.ok(info.el);
      didMountCalled = true;
    };

    await render(
      <template>
        <FullCalendar
          @plugins={{plugins}}
          @initialView="dayGridMonth"
          @initialDate="2022-04-01"
          @initialEvents={{events}}
          @eventDidMount={{eventDidMount}}
        >
          <:eventContent as |info|><i>{{info.event.title}}</i></:eventContent>
        </FullCalendar>
      </template>,
    );
    await wait(100);

    assert.true(didMountCalled);
  });

  // backgroundEventDidMount
  test(`during background custom event rendering, receives el`, async function (assert) {
    let didMountCalled = false;
    const plugins = [dayGridPlugin];
    const events = [
      { title: 'event 1', start: '2022-04-01', display: 'background' },
    ];
    const backgroundEventDidMount = (info: { el: HTMLElement }) => {
      assert.ok(info.el);
      didMountCalled = true;
    };

    await render(
      <template>
        <FullCalendar
          @plugins={{plugins}}
          @initialView="dayGridMonth"
          @initialDate="2022-04-01"
          @initialEvents={{events}}
          @backgroundEventDidMount={{backgroundEventDidMount}}
        >
          <:backgroundEventContent as |info|><i
            >{{info.event.title}}</i></:backgroundEventContent>
        </FullCalendar>
      </template>,
    );
    await wait(100);

    assert.true(didMountCalled);
  });

  // https://github.com/fullcalendar/fullcalendar/issues/7119
  test('rerenders content-injection with latest render-func closure', async function (assert) {
    const DATE = '2022-04-01';
    const EVENTS = [
      { title: 'event 1', start: '2022-04-04', end: '2022-04-09' },
    ];
    class TestApp {
      @tracked counter = 0;
      incrementCounter() {
        this.counter++;
      }
    }
    const app = new TestApp();
    const plugins = [dayGridPlugin];
    const label = (title: string, counter: number) => `${title} - ${counter}`;

    await render(
      <template>
        <FullCalendar
          @plugins={{plugins}}
          @initialView="dayGridMonth"
          @initialDate={{DATE}}
          @initialEvents={{EVENTS}}
          @eventClass={{TEST_EVENT_CLASS}}
        >
          <:eventContent as |info|><i>{{label
                info.event.title
                app.counter
              }}</i></:eventContent>
        </FullCalendar>
      </template>,
    );
    await wait(100);

    const eventEls = [...document.querySelectorAll(`.${TEST_EVENT_CLASS}`)];
    assert.strictEqual(eventEls.length, 1);
    assert.strictEqual(
      eventEls[0]!.querySelector('i')!.textContent,
      'event 1 - 0',
    );

    app.incrementCounter();
    await settled();
    await wait(100);

    const newEventEls = [...document.querySelectorAll(`.${TEST_EVENT_CLASS}`)];
    assert.strictEqual(newEventEls.length, 1);
    assert.strictEqual(newEventEls[0], eventEls[0]);
    assert.strictEqual(
      newEventEls[0]!.querySelector('i')!.textContent,
      'event 1 - 1',
    );
  });

  test('no unnecessary rerenders, using events, when parent rerenders', async function (assert) {
    const DATE = '2022-04-01';
    const EVENTS = [
      { title: 'event 1', start: '2022-04-04', end: '2022-04-09' },
    ];
    let customRenderCnt = 0;
    const renderEvent = () => {
      customRenderCnt++;
      return ItalicTitle;
    };
    class TestApp {
      @tracked counter = 0;
      // like `headerToolbar={buildToolbar()}` in a React render: a new object every parent render
      get headerToolbar() {
        void this.counter;
        return buildToolbar();
      }
      incrementCounter() {
        this.counter++;
      }
    }
    const app = new TestApp();
    const plugins = [dayGridPlugin];

    await render(
      <template>
        <span>{{app.counter}}</span>
        <FullCalendar
          @plugins={{plugins}}
          @headerToolbar={{app.headerToolbar}}
          @initialView="dayGridMonth"
          @initialDate={{DATE}}
          @events={{EVENTS}}
          @eventContent={{renderEvent}}
        />
      </template>,
    );
    assert.strictEqual(customRenderCnt, 1);

    app.incrementCounter();
    await settled();
    await wait(100);

    assert.strictEqual(customRenderCnt, 1);
  });

  test('no unnecessary rerenders, using eventSources, when parent rerenders', async function (assert) {
    const DATE = '2022-04-01';
    const EVENTS = [
      { title: 'event 1', start: '2022-04-04', end: '2022-04-09' },
    ];
    let customRenderCnt = 0;
    const renderEvent = () => {
      customRenderCnt++;
      return ItalicTitle;
    };
    class TestApp {
      @tracked counter = 0;
      get headerToolbar() {
        void this.counter;
        return buildToolbar();
      }
      get eventSources() {
        void this.counter;
        return [EVENTS]; // a new array every parent render, like the JSX `eventSources={[EVENTS]}`
      }
      incrementCounter() {
        this.counter++;
      }
    }
    const app = new TestApp();
    const plugins = [dayGridPlugin];

    await render(
      <template>
        <span>{{app.counter}}</span>
        <FullCalendar
          @plugins={{plugins}}
          @headerToolbar={{app.headerToolbar}}
          @initialView="dayGridMonth"
          @initialDate={{DATE}}
          @eventSources={{app.eventSources}}
          @eventContent={{renderEvent}}
        />
      </template>,
    );
    assert.strictEqual(customRenderCnt, 1);

    app.incrementCounter();
    await settled();
    await wait(100);

    assert.strictEqual(customRenderCnt, 1);
  });

  // https://github.com/fullcalendar/fullcalendar/issues/7107
  test('does not infinite loop on navLinks w/ dayCellTopContent', async function (assert) {
    const CustomDayCellContent = <template>
      <div>hello world</div>
    </template>;
    const dayCellTopContent = () => CustomDayCellContent;
    const plugins = [dayGridPlugin];

    await render(
      <template>
        <FullCalendar
          @plugins={{plugins}}
          @initialView="dayGridWeek"
          @navLinks={{true}}
          @dayCellTopContent={{dayCellTopContent}}
        />
      </template>,
    );
    assert.ok(true);
  });

  // https://github.com/fullcalendar/fullcalendar/issues/7116
  test('does not infinite loop on certain eventContent', async function (assert) {
    const INITIAL_DATE = '2022-12-01';
    const EVENTS = [
      {
        start: '2022-12-31T03:40:00',
        end: '2022-12-31T07:40:00',
        title: 'titme33',
      },
      {
        start: '2022-12-30T23:00:00',
        end: '2022-12-31T00:30:00',
        title: 'titme34',
      },
      {
        start: '2022-12-30T23:00:00',
        end: '2022-12-31T00:30:00',
        title: 'titme35',
      },
      {
        start: '2022-12-30T22:30:00',
        end: '2022-12-31T00:00:00',
        title: 'titme36',
      },
      {
        start: '2022-12-30T22:00:00',
        end: '2022-12-31T07:00:00',
        title: 'titme37',
      },
      {
        start: '2022-12-30T19:20:00',
        end: '2022-12-31T01:10:00',
        title: 'titme38',
      },
      {
        start: '2022-12-30T19:00:00',
        end: '2022-12-30T20:00:00',
        title: 'titme39',
      },
      {
        start: '2022-12-30T18:30:00',
        end: '2022-12-30T19:00:00',
        title: 'titme40',
      },
    ];
    const plugins = [dayGridPlugin];

    await render(
      <template>
        <FullCalendar
          @plugins={{plugins}}
          @initialDate={{INITIAL_DATE}}
          @initialView="dayGridMonth"
          @dayMaxEvents={{2}}
          @events={{EVENTS}}
        >
          <:eventContent as |info|><i>{{info.event.title}}</i></:eventContent>
        </FullCalendar>
      </template>,
    );
    assert.ok(true);
  });

  test('eventContent render can return true to use default rendering', async function (assert) {
    const INITIAL_DATE = '2022-12-01';
    const EVENTS = [
      {
        start: '2022-12-31T03:40:00',
        end: '2022-12-31T07:40:00',
        title: 'titme33',
      },
    ];
    const plugins = [dayGridPlugin];
    const eventContent = () => true as const;

    await render(
      <template>
        <FullCalendar
          @plugins={{plugins}}
          @initialDate={{INITIAL_DATE}}
          @initialView="dayGridMonth"
          @events={{EVENTS}}
          @eventContent={{eventContent}}
          @eventClass={{TEST_EVENT_CLASS}}
        />
      </template>,
    );

    const eventEls = [...document.querySelectorAll(`.${TEST_EVENT_CLASS}`)];
    assert.ok(eventEls[0]!.innerHTML.trim());
  });

  const CustomViewContent = <template>
    <div class="custom-view-content">custom view content</div>
  </template>;

  for (const settingName of [
    'content', // https://github.com/fullcalendar/fullcalendar/issues/7160
    'component', // https://github.com/fullcalendar/fullcalendar/issues/7207
  ]) {
    test(`can render custom content in a custom view (with ${settingName} setting)`, async function (assert) {
      const views = { customView: { [settingName]: CustomViewContent } };
      await render(
        <template>
          <FullCalendar @initialView="customView" @views={{views}} />
        </template>,
      );

      assert.dom('.custom-view-content').exists({ count: 1 });
    });
  }

  for (const settingName of ['content', 'component']) {
    test(`can render custom content AS FUNCTION in a custom view (with ${settingName} setting)`, async function (assert) {
      const views = {
        customView: {
          [settingName]: () => {
            return CustomViewContent;
          },
        },
      };
      await render(
        <template>
          <FullCalendar @initialView="customView" @views={{views}} />
        </template>,
      );

      assert.dom('.custom-view-content').exists({ count: 1 });
    });
  }

  // https://github.com/fullcalendar/fullcalendar/issues/7189
  test('custom view receives enough props for slicing', async function (assert) {
    class CustomView extends Component<{ Args: { arg: ViewContentInfo } }> {
      get month() {
        return String(this.args.arg.dateProfile.currentRange.start.getMonth());
      }
      get segCount() {
        return sliceEvents(this.args.arg, true).length; // allDay=true
      }
      <template>
        <div class="custom-view-title">{{this.month}}</div>
        <div class="custom-view-events">{{this.segCount}} events</div>
      </template>
    }
    const initialEvents = [{ title: 'event1', start: NOW_DATE }];
    const views = { customView: { content: CustomView } };

    await render(
      <template>
        <FullCalendar
          @initialDate={{NOW_DATE}}
          @initialView="customView"
          @initialEvents={{initialEvents}}
          @views={{views}}
        />
      </template>,
    );

    assert.dom('.custom-view-title').hasText(String(NOW_DATE.getMonth()));
    assert.dom('.custom-view-events').hasText('1 events');
  });
});

// FullCalendar data utils
// -------------------------------------------------------------------------------------------------

function buildToolbar() {
  return {
    left: 'prev,next today',
    center: 'title',
    right: 'dayGridMonth,timeGridWeek,timeGridDay,listWeek',
  };
}

function buildEvent() {
  return { title: 'event', start: new Date(NOW_DATE.valueOf()) }; // consistent datetime
}
