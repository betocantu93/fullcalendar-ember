/*
Ports of the scheduler adapters' tests (fullcalendar-workspace 7.1.5):
- premium/packages/angular-scheduler/src/full-calendar-scheduler.spec.ts
- premium/packages/react-scheduler/tests/index.tsx

Premium plugins come from `fullcalendar-scheduler` (a dev dependency here, an optional peer of the
addon). The license key is FullCalendar's public evaluation key, as in upstream's Angular spec.
*/
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import type { TOC } from '@ember/component/template-only';
import FullCalendar, {
  type CalendarOptions,
  type EventApi,
  type FullCalendarRef,
} from 'fullcalendar-ember';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import timeGridPlugin from 'fullcalendar-ember/timegrid';
import adaptivePlugin from 'fullcalendar-scheduler/adaptive';
import resourceTimeGridPlugin from 'fullcalendar-scheduler/resource-timegrid';
import resourceTimelinePlugin from 'fullcalendar-scheduler/resource-timeline';
import { createRef, wait } from '../helpers/index.ts';

const DEFAULT_OPTIONS = {
  schedulerLicenseKey: 'CC-Attribution-NonCommercial-NoDerivatives',
} as CalendarOptions;

module('angular-scheduler: with resource-timeline view', function (hooks) {
  setupRenderingTest(hooks);

  // Integration test: resource-timeline
  // https://github.com/fullcalendar/fullcalendar/issues/7105
  const calendarComponent = createRef<FullCalendarRef>();

  hooks.beforeEach(async function () {
    const calendarOptions = {
      ...DEFAULT_OPTIONS,
      plugins: [classicThemePlugin, resourceTimelinePlugin],
      initialView: 'resourceTimelineWeek',
      resources: [{ id: 'a', title: 'a' }],
    } as CalendarOptions;
    await render(
      <template>
        <FullCalendar
          @options={{calendarOptions}}
          @ref={{calendarComponent.set}}
        >
          <:resourceCellContent as |arg|><b
            >{{arg.resource.title}}</b></:resourceCellContent>
        </FullCalendar>
      </template>,
    );
  });

  test('does not throw any errors when removing a resource', async function (assert) {
    const api = calendarComponent.current!.getApi() as unknown as {
      getResourceById(id: string): { remove(): void } | null;
    };
    api.getResourceById('a')!.remove();
    await settled();
    assert.true(Boolean(document.querySelector('#ember-testing')));
  });
});

module(
  'angular-scheduler: with resource-timeline event spanning adjacent view ranges',
  function (hooks) {
    setupRenderingTest(hooks);

    // Regression test for an Angular-rendered event spanning adjacent view ranges.
    // https://github.com/fullcalendar/fullcalendar/issues/8085
    const calendarComponent = createRef<FullCalendarRef>();

    hooks.beforeEach(async function () {
      const calendarOptions = {
        ...DEFAULT_OPTIONS,
        plugins: [classicThemePlugin, resourceTimelinePlugin],
        initialView: 'resourceTimelineDay',
        initialDate: '2024-06-10',
        resources: [{ id: 'r1', title: 'Resource A' }],
        events: [
          {
            id: 'before',
            resourceId: 'r1',
            title: 'Starts before visible range',
            start: '2024-06-09T20:00:00',
            end: '2024-06-10T05:00:00',
          },
        ],
        eventClass: 'cross-range-event',
      } as CalendarOptions;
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

module('angular-scheduler: with resource-timegrid view', function (hooks) {
  setupRenderingTest(hooks);

  // Integration test: resource-timegrid
  // https://github.com/fullcalendar/fullcalendar/issues/7182
  hooks.beforeEach(async function () {
    const calendarOptions = {
      ...DEFAULT_OPTIONS,
      plugins: [classicThemePlugin, resourceTimeGridPlugin],
      initialView: 'resourceTimeGridDay',
      resources: [{ id: 'a', title: 'a' }],
    } as CalendarOptions;
    await render(
      <template>
        <FullCalendar @options={{calendarOptions}}>
          <:resourceDayHeaderContent as |arg|><b
            >{{arg.resource.title}}</b></:resourceDayHeaderContent>
        </FullCalendar>
      </template>,
    );
  });

  test('renders custom label', function (assert) {
    assert.dom('#ember-testing b').exists({ count: 1 });
  });
});

const NOW_DATE = new Date();
const PRINT_EVENT_CLASS = 'print-test-event';

const ItalicTitle: TOC<{ Args: { arg: { event: EventApi } } }> = <template>
  <i>{{@arg.event.title}}</i>
</template>;

module('react-scheduler: index.tsx', function (hooks) {
  setupRenderingTest(hooks);

  // https://github.com/fullcalendar/fullcalendar/issues/7419
  test('render custom event JSX during print-mode', async function (assert) {
    const calendarRef = createRef<FullCalendarRef>();
    const plugins = [timeGridPlugin, adaptivePlugin];
    const initialEvents = [{ title: 'event1', start: NOW_DATE }];
    const eventContent = () => ItalicTitle;

    await render(
      <template>
        <FullCalendar
          @ref={{calendarRef.set}}
          @options={{DEFAULT_OPTIONS}}
          @initialDate={{NOW_DATE}}
          @plugins={{plugins}}
          @initialView="timeGridWeek"
          @initialEvents={{initialEvents}}
          @eventContent={{eventContent}}
          @eventClass={{PRINT_EVENT_CLASS}}
        />
      </template>,
    );
    await wait(100);

    const api = calendarRef.current!.getApi() as unknown as {
      trigger(name: string): void;
    };
    api.trigger('_beforeprint');

    // HACK: this timeout is not accurate. printing should not rely on timeout.
    // However, the feature ultimately works in live testing when triggering browser printing.
    await wait(100);
    await settled();

    const eventEls = [...document.querySelectorAll(`.${PRINT_EVENT_CLASS}`)];
    assert.ok(eventEls[0]!.querySelector('i'));
  });

  // https://github.com/fullcalendar/fullcalendar/issues/7153
  test('renders resourceColumnHeaderContent jsx', async function (assert) {
    const Header = <template>
      <div class="test-header">Resource Area Header</div>
    </template>;
    const Col0 = <template>
      <div class="test-col0">Num</div>
    </template>;
    const Col1 = <template>
      <div class="test-col1">Name</div>
    </template>;
    const plugins = [resourceTimelinePlugin];
    const resources = [
      { num: '22', name: 'John' },
      { num: '66', name: 'Glen' },
    ];
    const resourceColumns = [
      { field: 'num', headerContent: Col0 },
      { field: 'name', headerContent: Col1 },
    ];

    await render(
      <template>
        <FullCalendar
          @options={{DEFAULT_OPTIONS}}
          @plugins={{plugins}}
          @initialView="resourceTimelineDay"
          @resources={{resources}}
          @resourceColumnHeaderContent={{Header}}
          @resourceColumns={{resourceColumns}}
        />
      </template>,
    );

    assert.dom('.test-header').exists({ count: 1 });
    assert.dom('.test-col0').exists({ count: 1 });
    assert.dom('.test-col1').exists({ count: 1 });
  });

  // https://github.com/fullcalendar/fullcalendar/issues/7203
  test('renders resourceGroupLaneContent function', async function (assert) {
    const GroupLane = <template>
      <span class="test-group-lane"></span>
    </template>;
    const plugins = [resourceTimelinePlugin];
    const resources = [
      { num: '22', name: 'John' },
      { num: '66', name: 'Glen' },
    ];
    const resourceColumns = [{ field: 'num' }, { field: 'name' }];
    const resourceGroupLaneContent = () => GroupLane;

    await render(
      <template>
        <FullCalendar
          @options={{DEFAULT_OPTIONS}}
          @plugins={{plugins}}
          @initialView="resourceTimelineDay"
          @resources={{resources}}
          @resourceColumns={{resourceColumns}}
          @resourceGroupField="num"
          @resourceGroupLaneContent={{resourceGroupLaneContent}}
        />
      </template>,
    );

    assert.dom('.test-group-lane').exists({ count: 2 });
  });
});
