/*
JS-only content injection with Ember's renderComponent (render-content.ts): the standalone
`createContentRenderer` for calendars you create yourself, and `<FullCalendar
@contentRenderer>` (render-component by default, in-element on request), in both modes.
*/
import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { clearRender, render, settled } from '@ember/test-helpers';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { registerDestructor } from '@ember/destroyable';
import { getOwner } from '@ember/owner';
import type Owner from '@ember/owner';
import type { TOC } from '@ember/component/template-only';
import { modifier } from 'ember-modifier';
import { Calendar } from 'fullcalendar';
import { TrackedArray, TrackedObject } from 'tracked-built-ins';
import FullCalendar, {
  createContentRenderer,
  type CalendarOptions,
  type ContentRenderer,
  type EventDisplayInfo,
  type FullCalendarRef,
  type ViewContentInfo,
} from 'fullcalendar-ember';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import listPlugin from 'fullcalendar-ember/list';
import { createRef } from '../helpers/index.ts';

const t = test;

const INITIAL_DATE = '2019-05-15';
const OPTIONS: CalendarOptions = {
  plugins: [dayGridPlugin, listPlugin],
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

/** A calendar built by hand in a modifier: no <FullCalendar>, only the standalone helper. */
function handRolled(
  owner: Owner,
  components: Parameters<typeof createContentRenderer>[1],
  onCreate?: (c: Calendar, r: ContentRenderer) => void,
) {
  return modifier((element: HTMLElement, [options]: [CalendarOptions]) => {
    const content = createContentRenderer(owner, components);
    const calendar = new Calendar(element, {
      ...(options as object),
      ...content.options,
    });
    calendar.render();
    onCreate?.(calendar, content);
    return () => {
      calendar.destroy();
      content.destroy();
    };
  });
}

module('render-content: createContentRenderer (standalone)', function (hooks) {
  setupRenderingTest(hooks);

  hooks.beforeEach(() => {
    live = 0;
    created = 0;
  });

  t(
    'renders components into a hand-made calendar, with services from the owner',
    async function (assert) {
      const events = [{ title: 'event0', start: INITIAL_DATE }];
      const calendar = handRolled(getOwner(this) as Owner, {
        eventContent: Chip,
      });
      const options = { ...OPTIONS, events };
      await render(
        <template>
          <div {{calendar options}}></div>
        </template>,
      );
      assert.dom('.my-event .chip').hasText('event0');
    },
  );

  t(
    "inside a modifier (during Ember's render), content arrives with the next render",
    async function (assert) {
      let chipsRightAfterRender = -1;
      const events = [
        { title: 'a', start: INITIAL_DATE },
        { title: 'b', start: '2019-05-16' },
      ];
      const calendar = handRolled(
        getOwner(this) as Owner,
        { eventContent: Chip },
        (c) => {
          chipsRightAfterRender = c.el.querySelectorAll('.chip').length;
        },
      );
      const options = { ...OPTIONS, events };
      await render(
        <template>
          <div {{calendar options}}></div>
        </template>,
      );
      // whether renderComponent fills during a modifier install varies by Ember version (7.x defers
      // to the next render); either way it is there by settled()
      assert.true(chipsRightAfterRender === 0 || chipsRightAfterRender === 2);
      assert.dom('.chip').exists({ count: 2 }, 'and renders before settled()');
    },
  );

  t(
    'with { sync: true }, outside a render, content is in the DOM synchronously',
    async function (assert) {
      const element = document.createElement('div');
      document.querySelector('#ember-testing')!.append(element);
      const content = createContentRenderer(
        getOwner(this) as Owner,
        {
          eventContent: Chip,
        },
        { sync: true },
      );
      const calendar = new Calendar(element, {
        ...(OPTIONS as object),
        events: [{ title: 'a', start: INITIAL_DATE }],
        ...content.options,
      });
      calendar.render();
      const sync = element.querySelectorAll('.chip').length;
      await settled();
      const settledCount = element.querySelectorAll('.chip').length;
      assert.strictEqual(
        sync,
        1,
        'synchronous: FullCalendar measures real content on its first pass',
      );
      assert.strictEqual(settledCount, 1);
      calendar.destroy();
      content.destroy();
      element.remove();
      await settled();
      assert.strictEqual(live, 0);
    },
  );

  t(
    'updates in place when FullCalendar re-renders a container, and destroys removed ones',
    async function (assert) {
      let api: Calendar | undefined;
      const calendar = handRolled(
        getOwner(this) as Owner,
        { eventContent: Chip },
        (c) => (api = c),
      );
      const options = {
        ...OPTIONS,
        events: [
          { id: '1', title: 'one', start: INITIAL_DATE },
          { id: '2', title: 'two', start: INITIAL_DATE },
        ],
      };
      await render(
        <template>
          <div {{calendar options}}></div>
        </template>,
      );
      assert.strictEqual(live, 2);

      const chipEl = document.querySelector('.chip');
      api!.getEventById('1')!.setProp('title', 'renamed');
      await settled();
      assert.dom('.my-event .chip').hasText('renamed');
      assert.strictEqual(
        document.querySelector('.chip'),
        chipEl,
        'same element',
      );
      assert.strictEqual(created, 2, 'no component re-created');

      api!.getEventById('2')!.remove();
      await settled();
      assert.strictEqual(live, 1);
    },
  );

  t(
    'navigating away and back, then tearing down, leaves nothing behind',
    async function (assert) {
      let api: Calendar | undefined;
      let renderer: ContentRenderer | undefined;
      const calendar = handRolled(
        getOwner(this) as Owner,
        { eventContent: Chip },
        (c, r) => {
          api = c;
          renderer = r;
        },
      );
      const options = {
        ...OPTIONS,
        events: [{ title: 'a', start: INITIAL_DATE }],
      };
      await render(
        <template>
          <div {{calendar options}}></div>
        </template>,
      );
      for (let i = 0; i < 5; i++) {
        api!.next();
        api!.prev();
      }
      await settled();
      assert.strictEqual(live, 1);
      assert.strictEqual(renderer!.size, 1);

      await clearRender();
      assert.strictEqual(live, 0);
    },
  );

  t(
    'a content option function may return a component per event',
    async function (assert) {
      const AllDay: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
        <b class="all-day">{{@arg.event.title}}</b>
      </template>;
      const Timed: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
        <i class="timed">{{@arg.event.title}}</i>
      </template>;
      const calendar = handRolled(getOwner(this) as Owner, {});
      const options = {
        ...OPTIONS,
        eventContent: (arg: EventDisplayInfo) =>
          arg.event.allDay ? AllDay : Timed,
        events: [
          { title: 'a', start: INITIAL_DATE },
          { title: 't', start: `${INITIAL_DATE}T10:00:00` },
        ],
      } as CalendarOptions;
      await render(
        <template>
          <div {{calendar options}}></div>
        </template>,
      );
      assert.dom('.all-day').hasText('a');
      assert.dom('.timed').hasText('t');
    },
  );
});

// both modes for component-valued options: the default (renderComponent) and in-element
const MODES = [
  { label: 'default (render-component)', value: undefined },
  { label: 'in-element', value: 'in-element' as const },
];

for (const mode of MODES) {
  module(
    `render-content: <FullCalendar> component content, ${mode.label}`,
    function (hooks) {
      setupRenderingTest(hooks);

      hooks.beforeEach(() => {
        live = 0;
        created = 0;
      });

      t(
        'component options render, named blocks still work',
        async function (assert) {
          const events = [{ title: 'event0', start: INITIAL_DATE }];
          await render(
            <template>
              <FullCalendar
                @options={{OPTIONS}}
                @events={{events}}
                @eventContent={{Chip}}
                @contentRenderer={{mode.value}}
              >
                <:dayHeaderContent as |arg|><span
                    class="block-header"
                  >{{arg.text}}</span></:dayHeaderContent>
              </FullCalendar>
            </template>,
          );
          assert.dom('.my-event .chip').hasText('event0');
          assert.dom('.block-header').exists({ count: 7 });
        },
      );

      t(
        'when the calendar is created, content is there (render-component) or follows a microtask later (in-element)',
        async function (assert) {
          let chipsAtCreate = -1;
          const setRef = (ref: FullCalendarRef | null) => {
            if (ref)
              chipsAtCreate = ref.getApi().el.querySelectorAll('.chip').length;
          };
          const events = [
            { title: 'a', start: INITIAL_DATE },
            { title: 'b', start: '2019-05-16' },
          ];
          await render(
            <template>
              <FullCalendar
                @options={{OPTIONS}}
                @events={{events}}
                @eventContent={{Chip}}
                @contentRenderer={{mode.value}}
                @ref={{setRef}}
              />
            </template>,
          );
          // @ref runs right after calendar.render()
          assert.strictEqual(
            chipsAtCreate,
            mode.value === 'in-element' ? 0 : 2,
            mode.value === 'in-element'
              ? 'filled by the next render'
              : 'filled synchronously',
          );
          assert.dom('.chip').exists({ count: 2 });
        },
      );

      t(
        'tracked events update in place and removed events destroy their components',
        async function (assert) {
          const events = new TrackedArray([
            new TrackedObject({ id: '1', title: 'one', start: INITIAL_DATE }),
            new TrackedObject({ id: '2', title: 'two', start: '2019-05-20' }),
          ]);
          await render(
            <template>
              <FullCalendar
                @options={{OPTIONS}}
                @events={{events}}
                @eventContent={{Chip}}
                @contentRenderer={{mode.value}}
              />
            </template>,
          );
          assert.strictEqual(live, 2);

          events[0]!.title = 'renamed';
          await settled();
          assert.dom('.chip').hasText('renamed');

          events.splice(1, 1);
          await settled();
          assert.strictEqual(live, 1);

          await clearRender();
          assert.strictEqual(live, 0);
        },
      );

      t(
        'custom view content and noEventsContent as components',
        async function (assert) {
          const CustomView: TOC<{ Args: { arg: ViewContentInfo } }> = <template>
            <div class="custom-view-content">{{@arg.view.type}}</div>
          </template>;
          const Empty = <template>
            <div class="empty-message">no events</div>
          </template>;
          const views = { customView: { content: CustomView } };
          const ref = createRef<FullCalendarRef>();
          await render(
            <template>
              <FullCalendar
                @initialView="customView"
                @views={{views}}
                @plugins={{OPTIONS.plugins}}
                @noEventsContent={{Empty}}
                @contentRenderer={{mode.value}}
                @ref={{ref.set}}
              />
            </template>,
          );
          assert.dom('.custom-view-content').hasText('customView');

          ref.current!.getApi().changeView('listDay');
          await settled();
          assert.dom('.empty-message').exists({ count: 1 });
        },
      );

      t('reacts to tracked state the component reads', async function (assert) {
        class State {
          @tracked suffix = '';
        }
        const state = new State();
        const Suffixed: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
          <span class="suffixed">{{@arg.event.title}}{{state.suffix}}</span>
        </template>;
        const events = [{ title: 'a', start: INITIAL_DATE }];
        await render(
          <template>
            <FullCalendar
              @options={{OPTIONS}}
              @events={{events}}
              @eventContent={{Suffixed}}
              @contentRenderer={{mode.value}}
            />
          </template>,
        );
        state.suffix = '!';
        await settled();
        assert.dom('.suffixed').hasText('a!');
      });
    },
  );
}

module(
  'render-content: performance, month view with 300 events',
  function (hooks) {
    setupRenderingTest(hooks);

    const events = Array.from({ length: 300 }, (_, i) => ({
      id: String(i),
      title: `Event ${i}`,
      start: `2019-05-${String(1 + (i % 31)).padStart(2, '0')}T${String(8 + (i % 10)).padStart(2, '0')}:00:00`,
    }));
    const options: CalendarOptions = {
      ...OPTIONS,
      dayMaxEvents: false,
      events,
    };

    class State {
      @tracked suffix = '';
    }

    async function measure(
      assert: Assert,
      label: string,
      renderIt: (state: State) => Promise<void>,
    ) {
      live = 0;
      const state = new State();
      let t0 = performance.now();
      await renderIt(state);
      const initial = performance.now() - t0;
      assert.dom('.perf-chip').exists({ count: 300 }, `${label}: 300 rendered`);

      t0 = performance.now();
      state.suffix = '*';
      await settled();
      const update = performance.now() - t0;
      assert.dom('.perf-chip').hasText(/\*$/, `${label}: updated`);

      t0 = performance.now();
      await clearRender();
      const teardown = performance.now() - t0;
      assert.strictEqual(live, 0, `${label}: all destroyed`);

      return { initial, update, teardown };
    }

    t(
      'in-element vs render-component vs standalone helper (median of 5)',
      async function (assert) {
        const owner = getOwner(this) as Owner;
        let current: State;
        class PerfChip extends Component<{ Args: { arg: EventDisplayInfo } }> {
          constructor(o: Owner, a: { arg: EventDisplayInfo }) {
            super(o, a);
            live++;
            registerDestructor(this, () => live--);
          }
          get suffix() {
            return current.suffix;
          }
          <template>
            <span class="perf-chip">{{@arg.event.title}}{{this.suffix}}</span>
          </template>
        }

        // warm up (first render compiles templates)
        current = new State();
        await render(
          <template>
            <FullCalendar @options={{options}} @eventContent={{PerfChip}} />
          </template>,
        );
        await clearRender();

        type Timing = { initial: number; update: number; teardown: number };
        const strategies: [string, (state: State) => Promise<void>][] = [
          [
            'in-element, component option',
            async (state) => {
              current = state;
              await render(
                <template>
                  <FullCalendar
                    @options={{options}}
                    @eventContent={{PerfChip}}
                    @contentRenderer="in-element"
                  />
                </template>,
              );
            },
          ],
          [
            'in-element, named block',
            async (state) => {
              current = state;
              await render(
                <template>
                  <FullCalendar @options={{options}}>
                    <:eventContent as |arg|><PerfChip
                        @arg={{arg}}
                      /></:eventContent>
                  </FullCalendar>
                </template>,
              );
            },
          ],
          [
            'render-component (default), component option',
            async (state) => {
              current = state;
              await render(
                <template>
                  <FullCalendar
                    @options={{options}}
                    @eventContent={{PerfChip}}
                    @contentRenderer="render-component"
                  />
                </template>,
              );
            },
          ],
          [
            'standalone helper in a modifier',
            async (state) => {
              current = state;
              const calendar = handRolled(owner, { eventContent: PerfChip });
              await render(
                <template>
                  <div {{calendar options}}></div>
                </template>,
              );
            },
          ],
        ];

        const ROUNDS = 5;
        const runs: Record<string, Timing[]> = {};
        for (let round = 0; round < ROUNDS; round++) {
          // rotate the order each round so no strategy always runs first
          for (let i = 0; i < strategies.length; i++) {
            const [label, renderIt] =
              strategies[(i + round) % strategies.length]!;
            (runs[label] ??= []).push(await measure(assert, label, renderIt));
          }
        }
        const median = (xs: number[]) =>
          [...xs].sort((a, b) => a - b)[Math.floor(xs.length / 2)]!;
        const results: Record<string, Timing> = {};
        for (const [label, timings] of Object.entries(runs)) {
          results[label] = {
            initial: Math.round(median(timings.map((x) => x.initial))),
            update: Math.round(median(timings.map((x) => x.update))),
            teardown: Math.round(median(timings.map((x) => x.teardown))),
          };
        }
        console.log(`PERF_JSON ${JSON.stringify(results)}`);
        assert.true(
          Object.values(results).every((r) => r.initial < 5000),
          'none is pathological',
        );
      },
    );
  },
);
