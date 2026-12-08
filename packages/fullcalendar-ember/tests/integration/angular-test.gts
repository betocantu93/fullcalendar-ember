/*
Port of fullcalendar-workspace standard/packages/angular/lib/src/full-calendar.component.spec.ts
(7.1.5), describe for describe, test for test, same names. Host components become tracked state
objects; `fixture.detectChanges()` becomes `settled()`; `<ng-template #eventContent let-arg>`
becomes `<:eventContent as |arg|>`; `@ViewChild` becomes `@ref`.

Angular compares options by identity unless `deepChangeDetection` is set, because its change
detection re-reads plain objects on every tick. Ember only re-runs what read tracked state, so the
"deep" host keeps its events in tracked collections, which is what an Ember app would do.
*/
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import { TrackedArray, TrackedObject } from 'tracked-built-ins';
import FullCalendar, {
  type CalendarOptions,
  type FullCalendarRef,
} from 'fullcalendar-ember';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import interactionPlugin from 'fullcalendar-ember/interaction';
import listPlugin from 'fullcalendar-ember/list';
import { createRef, wait } from '../helpers/index.ts';

const DEFAULT_OPTIONS: CalendarOptions = {
  plugins: [classicThemePlugin, dayGridPlugin, interactionPlugin],
  editable: true,
};

module('angular: FullCalendarComponent', function (hooks) {
  setupRenderingTest(hooks);

  const ref = createRef<FullCalendarRef>();
  const options: CalendarOptions = {
    ...DEFAULT_OPTIONS,
    headerToolbarClass: 'my-header-toolbar',
    headerToolbar: {
      start: 'prev,next today',
      end: 'title',
    },
  };

  hooks.beforeEach(async function () {
    await render(
      <template>
        <FullCalendar @options={{options}} @ref={{ref.set}} />
      </template>,
    );
  });

  test('should create', function (assert) {
    assert.ok(ref.current);
    assert.dom('.my-header-toolbar').exists();
  });

  test('should unmount and call destroy', async function (assert) {
    await clearRender();
    assert.dom('.my-header-toolbar').doesNotExist();
  });

  test('should expose an API', function (assert) {
    const calendarApi = ref.current!.getApi();
    assert.ok(calendarApi);

    const newDate = new Date(Date.UTC(2000, 0, 1));
    calendarApi.gotoDate(newDate);
    assert.strictEqual(calendarApi.getDate().valueOf(), newDate.valueOf());
  });
});

// some tests need a wrapper component

class HostComponent {
  @tracked calendarOptions: CalendarOptions = {
    ...DEFAULT_OPTIONS,
    headerToolbarClass: 'my-header-toolbar',
    dayCellClass: (info) => {
      const day = info.date.getDay();
      return day === 0 || day === 6 ? 'my-weekend' : '';
    },
    weekends: true,
    events: [buildEvent()],
    viewDidMount: this.handleViewDidMount.bind(this),
    eventDidMount: this.handleEventDidMount.bind(this),
  };
  viewSkeletonRenderCnt = 0;
  eventRenderCnt = 0;
  @tracked something = 999;

  // Angular mutates the options object and lets change detection find it; in Ember the options
  // object is replaced (or would be a TrackedObject)
  disableWeekends() {
    this.calendarOptions = { ...this.calendarOptions, weekends: false };
  }

  changeSomething() {
    this.something++;
  }

  addEventReset() {
    this.calendarOptions = {
      ...this.calendarOptions,
      events: (this.calendarOptions.events as object[]).concat([buildEvent()]),
    };
  }

  setEventFunc(timeout: number) {
    this.calendarOptions = {
      ...this.calendarOptions,
      events: function (
        _info: unknown,
        successCallback: (events: object[]) => void,
      ) {
        setTimeout(function () {
          successCallback([buildEvent()]);
        }, timeout);
      },
    };
  }

  handleViewDidMount() {
    this.viewSkeletonRenderCnt++;
  }

  handleEventDidMount() {
    this.eventRenderCnt++;
  }
}

module('angular: HostComponent', function (hooks) {
  setupRenderingTest(hooks);

  let component: HostComponent;

  hooks.beforeEach(async function () {
    const host = (component = new HostComponent());
    await render(
      <template>
        <span>{{host.something}}</span>
        <FullCalendar @options={{host.calendarOptions}} />
      </template>,
    );
  });

  test('should handle prop changes', async function (assert) {
    assert.dom('.my-weekend').exists();
    component.disableWeekends();
    await settled();
    assert.dom('.my-weekend').doesNotExist();
  });

  test("should handle prop changes that don't rerender any DOM", async function (assert) {
    const headerEl = document.querySelector('.my-header-toolbar');
    assert.strictEqual(component.viewSkeletonRenderCnt, 1);
    component.changeSomething();
    await settled();
    assert.strictEqual(document.querySelector('.my-header-toolbar'), headerEl);
    assert.strictEqual(component.viewSkeletonRenderCnt, 1);
  });

  test('should emit an event', function (assert) {
    assert.true(component.viewSkeletonRenderCnt > 0);
  });

  test('should render new events with prop change', async function (assert) {
    assert.strictEqual(component.eventRenderCnt, 1);
    component.addEventReset();
    await settled();
    assert.strictEqual(component.eventRenderCnt, 3); // +2 (the two events were freshly rendered)
  });

  test('should handle new events async function', async function (assert) {
    assert.strictEqual(component.eventRenderCnt, 1);
    component.setEventFunc(100);
    await settled();
    await wait(200);
    assert.strictEqual(component.eventRenderCnt, 2); // +1
  });
});

// uses the separate `events` input

class HostComponentWithEventAttr {
  calendarOptions: CalendarOptions = {
    ...DEFAULT_OPTIONS,
    eventDidMount: this.handleEventDidMount.bind(this),
  };
  @tracked events = [buildEvent()];
  eventRenderCnt = 0;

  handleEventDidMount() {
    this.eventRenderCnt++;
  }

  addEventReset() {
    this.events = this.events.concat([buildEvent()]);
  }
}

module('angular: HostComponentWithEventAttr', function (hooks) {
  setupRenderingTest(hooks);

  let component: HostComponentWithEventAttr;

  hooks.beforeEach(async function () {
    const host = (component = new HostComponentWithEventAttr());
    await render(
      <template>
        <FullCalendar
          @options={{host.calendarOptions}}
          @events={{host.events}}
        />
      </template>,
    );
  });

  test('should render events', async function (assert) {
    assert.strictEqual(component.eventRenderCnt, 1);
    component.addEventReset();
    await settled();
    assert.strictEqual(component.eventRenderCnt, 3); // +2 (the two events were freshly rendered)
  });
});

// has content-injection template

class HostComponentWithTemplate {
  calendarOptions: CalendarOptions = {
    ...DEFAULT_OPTIONS,
    eventClass: 'my-event',
    listItemEventClass: 'my-list-item-event',
    events: [buildEvent()],
  };
  @tracked isBold = false;
  calendarComponent = createRef<FullCalendarRef>();

  turnBold() {
    this.isBold = true;
  }
}

module('angular: HostComponentWithTemplate', function (hooks) {
  setupRenderingTest(hooks);

  let component: HostComponentWithTemplate;

  hooks.beforeEach(async function () {
    const host = (component = new HostComponentWithTemplate());
    await render(
      <template>
        <FullCalendar
          @options={{host.calendarOptions}}
          @ref={{host.calendarComponent.set}}
        >
          <:eventContent as |arg|>
            {{#if host.isBold}}<b>{{arg.event.title}}</b>{{/if}}
            {{#unless host.isBold}}<i>{{arg.event.title}}</i>{{/unless}}
          </:eventContent>
        </FullCalendar>
      </template>,
    );
  });

  test('should render event with custom template', async function (assert) {
    const eventEl = document.querySelector('.my-event')!;
    assert.dom('i', eventEl).exists({ count: 1 });
    assert.dom('b', eventEl).doesNotExist();

    component.turnBold();
    await settled();

    assert.strictEqual(document.querySelector('.my-event'), eventEl);
    assert.dom('i', eventEl).doesNotExist();
    assert.dom('b', eventEl).exists({ count: 1 });
  });

  test('should custom-render going forward-back', async function (assert) {
    const calendar = component.calendarComponent.current!.getApi();

    let eventEl = document.querySelector('.my-event')!;
    assert.dom('i', eventEl).exists({ count: 1 });
    assert.dom('b', eventEl).doesNotExist();

    calendar.next();
    calendar.prev();
    await settled();

    eventEl = document.querySelector('.my-event')!;
    assert.dom('i', eventEl).exists({ count: 1 });
    assert.dom('b', eventEl).doesNotExist();
  });

  test('should custom-render DnD-able daygrid list-like event', function (assert) {
    assert.dom('.my-event').hasClass('my-list-item-event');
  });
});

// Regression test for an Angular-rendered event spanning adjacent view ranges.
// https://github.com/fullcalendar/fullcalendar/issues/8085

module(
  'angular: with dayGridWeek event spanning adjacent view ranges',
  function (hooks) {
    setupRenderingTest(hooks);

    const calendarComponent = createRef<FullCalendarRef>();
    const calendarOptions: CalendarOptions = {
      plugins: [classicThemePlugin, dayGridPlugin],
      initialView: 'dayGridWeek',
      initialDate: '2024-06-10',
      firstDay: 1,
      events: [
        {
          id: 'before',
          title: 'Starts before visible range',
          start: '2024-06-09T20:00:00',
          end: '2024-06-10T05:00:00',
        },
      ],
      eventClass: 'cross-range-event',
    };

    hooks.beforeEach(async function () {
      await render(
        <template>
          <FullCalendar
            @options={{calendarOptions}}
            @ref={{calendarComponent.set}}
          >
            <:eventContent as |arg|><b>{{arg.timeText}}</b><i
              >{{arg.event.title}}</i></:eventContent>
          </FullCalendar>
        </template>,
      );
    });

    test('custom-renders after navigating to the previous range and back', async function (assert) {
      const calendar = calendarComponent.current!.getApi();

      assert.dom('.cross-range-event b').exists();
      assert.dom('.cross-range-event i').hasText('Starts before visible range');

      calendar.prev();
      await settled();
      assert.dom('.cross-range-event i').exists();

      calendar.next();
      await settled();
      assert.dom('.cross-range-event b').exists();
      assert.dom('.cross-range-event i').hasText('Starts before visible range');
    });
  },
);

// some tests need a wrapper component with DEEP COMPARISON

class DeepHostComponent {
  events = new TrackedArray<ReturnType<typeof buildEvent>>([
    new TrackedObject(buildEvent()),
  ]);
  calendarOptions = new TrackedObject<CalendarOptions>({
    ...DEFAULT_OPTIONS,
    events: this.events,
    eventTitleClass: 'my-event-title',
    eventDidMount: this.handleEventDidMount.bind(this),
  });
  eventRenderCnt = 0;

  addEventAppend() {
    this.events.push(new TrackedObject(buildEvent()));
  }

  updateEventTitle(title: string) {
    this.events[0]!.title = title;
  }

  setEventFunc(timeout: number) {
    this.calendarOptions.events = function (
      _info: unknown,
      successCallback: (events: object[]) => void,
    ) {
      setTimeout(function () {
        successCallback([buildEvent()]);
      }, timeout);
    };
  }

  handleEventDidMount() {
    this.eventRenderCnt++;
  }
}

module('angular: DeepHostComponent', function (hooks) {
  setupRenderingTest(hooks);

  let component: DeepHostComponent;

  hooks.beforeEach(async function () {
    const host = (component = new DeepHostComponent());
    await render(
      <template>
        <FullCalendar
          @deepChangeDetection={{true}}
          @options={{host.calendarOptions}}
        />
      </template>,
    );
  });

  test('should render new appended event', async function (assert) {
    assert.strictEqual(component.eventRenderCnt, 1);
    component.addEventAppend();
    await settled();
    assert.strictEqual(component.eventRenderCnt, 3); // +2 (the two events were freshly rendered)
  });

  test('should render event mutation', async function (assert) {
    assert.strictEqual(component.eventRenderCnt, 1);

    component.updateEventTitle('another title');
    await settled();

    await wait(100); // wait for event positioning
    assert.strictEqual(
      (document.querySelector('.my-event-title') as HTMLElement).innerText,
      'another title',
    );
    assert.strictEqual(component.eventRenderCnt, 2); // +1

    component.updateEventTitle('another title');
    await settled();

    await wait(100); // wait for event positioning
    assert.strictEqual(
      (document.querySelector('.my-event-title') as HTMLElement).innerText,
      'another title',
    );
    assert.strictEqual(component.eventRenderCnt, 2); // +0 (didn't rerender anything)
  });

  test('should handle new events async function', async function (assert) {
    assert.strictEqual(component.eventRenderCnt, 1);
    component.setEventFunc(100);
    await settled();
    await wait(200);
    assert.strictEqual(component.eventRenderCnt, 2); // +1
  });
});

// Integration test
// https://github.com/fullcalendar/fullcalendar/issues/7058

module(
  'angular: with list-view, customContent, and state mutation in datesSet',
  function (hooks) {
    setupRenderingTest(hooks);

    hooks.beforeEach(async function () {
      // CrapComponent
      const defaultHeaderToolbar = {
        left: '',
        center: 'title',
        right: '',
      };
      const calendarComponent = createRef<FullCalendarRef>();
      const calendarOptions: CalendarOptions = {
        plugins: [classicThemePlugin, listPlugin],
        headerToolbar: defaultHeaderToolbar,
        initialView: 'listWeek',
        events: [buildEvent()],
        datesSet: () => {
          calendarComponent.current
            ?.getApi()
            .setOption('headerToolbar', defaultHeaderToolbar);
        },
      };

      await render(
        <template>
          <FullCalendar
            @options={{calendarOptions}}
            @ref={{calendarComponent.set}}
          >
            <:eventContent as |arg|><b>{{arg.event.title}}</b></:eventContent>
          </FullCalendar>
        </template>,
      );
    });

    test("doesn't throw any errors", function (assert) {
      assert.true(Boolean(document.querySelector('#ember-testing')));
    });
  },
);

// Supplying content-injection as a function for dayCellTopContent
// https://github.com/fullcalendar/fullcalendar/issues/7187

module(
  'angular: with month view and dayCellTopContent as a function',
  function (hooks) {
    setupRenderingTest(hooks);

    hooks.beforeEach(async function () {
      // MonthComponent
      const calendarOptions: CalendarOptions = {
        plugins: [classicThemePlugin, dayGridPlugin],
        initialView: 'dayGridMonth',
        dayCellTopClass: 'my-day-cell-top',
        dayCellTopContent(info) {
          return { html: `<b>${info.text}</b>` };
        },
      };
      await render(
        <template><FullCalendar @options={{calendarOptions}} /></template>,
      );
    });

    test('should render custom content', function (assert) {
      const dayCellTop = document.querySelector('.my-day-cell-top')!;
      assert.dom('b', dayCellTop).exists({ count: 1 });
    });
  },
);

// https://github.com/fullcalendar/fullcalendar/issues/7191
module(
  'angular: dayGridMonth view dot-event elements, custom content, and eventDidMount',
  function (hooks) {
    setupRenderingTest(hooks);

    let eventDidMountCnt: number;
    let dotEventEl: HTMLElement | undefined;

    hooks.beforeEach(async function () {
      eventDidMountCnt = 0;
      dotEventEl = undefined;

      // MonthComponent2
      const calendarOptions: CalendarOptions = {
        plugins: [classicThemePlugin, dayGridPlugin],
        initialDate: '2023-03-20',
        events: [{ start: '2023-03-20T00:12:00', allDay: false }],
        initialView: 'dayGridMonth',
        eventDidMount(info) {
          dotEventEl = info.el;
          eventDidMountCnt++;
        },
      };
      await render(
        <template>
          <FullCalendar @options={{calendarOptions}}>
            <:eventContent as |arg|><b>{{arg.timeText}}</b><i
              >{{arg.event.title}}</i></:eventContent>
          </FullCalendar>
        </template>,
      );
    });

    test('has elements visible in DOM', async function (assert) {
      await wait(100);
      assert.strictEqual(eventDidMountCnt, 1);
      assert.ok(dotEventEl);
      assert.true(dotEventEl!.offsetWidth > 0);
      assert.true(dotEventEl!.offsetHeight > 0);
    });
  },
);

module('angular: during foreground custom event rendering', function (hooks) {
  setupRenderingTest(hooks);

  let didMountCalled: boolean;

  hooks.beforeEach(async function (assert) {
    didMountCalled = false;

    // MonthComponent3
    const calendarOptions: CalendarOptions = {
      plugins: [classicThemePlugin, dayGridPlugin],
      initialDate: '2023-03-20',
      events: [{ start: '2023-03-20' }],
      initialView: 'dayGridMonth',
      eventDidMount(eventInfo) {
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
  });

  test('receives el', async function (assert) {
    await wait(100);
    assert.true(didMountCalled);
  });
});

module('angular: during background custom event rendering', function (hooks) {
  setupRenderingTest(hooks);

  let didMountCalled: boolean;

  hooks.beforeEach(async function (assert) {
    didMountCalled = false;

    // MonthComponent3
    const calendarOptions: CalendarOptions = {
      plugins: [classicThemePlugin, dayGridPlugin],
      initialDate: '2023-03-20',
      events: [{ start: '2023-03-20', display: 'background' }],
      initialView: 'dayGridMonth',
      backgroundEventDidMount(eventInfo) {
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
  });

  test('receives el', async function (assert) {
    await wait(100);
    assert.true(didMountCalled);
  });
});

// FullCalendar data utils

function buildEvent() {
  return {
    title: 'event',
    start: new Date(),
    end: new Date(Date.now() + 1), // guarantee only within single day
  };
}
