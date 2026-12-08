import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { hash } from '@ember/helper';
import { registerDestructor, isDestroying } from '@ember/destroyable';
import Modifier from 'ember-modifier';
import { buildWaiter } from '@ember/test-waiters';
import type Owner from '@ember/owner';
import { Calendar } from 'fullcalendar';
import {
  CustomRenderingStore,
  type CustomRendering,
} from 'fullcalendar/protected-api';
import { OPTION_IS_DEEP } from '../-private/options.ts';
import {
  canRenderComponent,
  createContentRenderer,
  type ContentRenderer,
} from '../render-content.ts';
import { deepCopy, deepEqual } from '../-private/obj.ts';
import {
  blockMeta,
  isBlockMeta,
  prepareContentOptions,
  renderableComponent,
} from '../-private/content.ts';
import type {
  CalendarOptions,
  FullCalendarArgs,
  FullCalendarBlocks,
} from '../types.ts';

export interface FullCalendarSignature {
  Element: HTMLDivElement;
  Args: FullCalendarArgs;
  Blocks: FullCalendarBlocks;
}

type BlockPresence = Partial<Record<keyof FullCalendarBlocks, boolean>>;

interface PendingUpdate {
  element: HTMLDivElement;
  options: Record<string, unknown>;
  /** null: create the calendar */
  changedOptionNames: string[] | null;
}

/** Args of `<FullCalendar>` that are not calendar options. */
const OWN_ARGS = new Set([
  'options',
  'deepChangeDetection',
  'ref',
  'contentRenderer',
]);

const eq = (a: unknown, b: unknown) => a === b;

const waiter = buildWaiter('fullcalendar-ember:custom-rendering');

let warned = false;
function warnOnce(message: string) {
  if (!warned) {
    warned = true;
    console.warn(`fullcalendar-ember: ${message}`);
  }
}

/**
 * The calendar's root element and its lifecycle. A thin bridge: the component does the work.
 * `modify` runs on install and again whenever something it read changes (it is autotracked), and
 * what it reads is every option, deeply for the options in OPTION_IS_DEEP.
 */
class CalendarModifier extends Modifier<{
  Element: HTMLDivElement;
  Args: { Positional: [FullCalendar]; Named: { blocks: BlockPresence } };
}> {
  modify(
    element: HTMLDivElement,
    [component]: [FullCalendar],
    { blocks }: { blocks: BlockPresence },
  ) {
    component._sync(element, blocks);
  }
}

/**
 * `<FullCalendar>`: renders a FullCalendar 7 calendar.
 *
 * Options come from `@options` and from any other arg (`@initialView="dayGridMonth"`); explicit
 * args win. Content injection (`eventContent`, `dayHeaderContent`, ...) accepts named blocks,
 * components, or anything FullCalendar's vanilla API accepts. See DESIGN.md.
 */
export default class FullCalendar extends Component<FullCalendarSignature> {
  /** Bumped whenever FullCalendar adds, updates or removes a content container. */
  @tracked private renderId = 0;

  private calendar: Calendar | null = null;
  private optionSnapshot: Record<string, unknown> = {}; // for diffing
  private customRenderingMap = new Map<string, CustomRendering<unknown>>();
  private rerenderToken: unknown = null;
  private pendingUpdate: PendingUpdate | null = null;
  private contentRenderer: ContentRenderer | undefined;
  private handleCustomRendering: (
    customRendering: CustomRendering<unknown>,
  ) => void;

  constructor(owner: Owner, args: FullCalendarArgs) {
    super(owner, args);

    const customRenderingStore = new CustomRenderingStore<unknown>();
    customRenderingStore.subscribe((customRenderingMap) => {
      if (isDestroying(this)) {
        return;
      }
      this.customRenderingMap = customRenderingMap; // the same Map, mutated: renderId invalidates
      this.scheduleRerender();
    });
    const storeHandle = customRenderingStore.handle.bind(customRenderingStore);

    // `@contentRenderer="render-component"`: components given as content options render with
    // Ember's renderComponent, straight into each container (see render-content.ts). Named blocks
    // only exist in this template, so they always go through the store and `in-element`.
    if (args.contentRenderer === 'render-component' && !canRenderComponent()) {
      warnOnce(
        '@contentRenderer="render-component" needs renderComponent from @ember/renderer (ember-source 6.8+): falling back to "in-element".',
      );
    }
    if (args.contentRenderer === 'render-component' && canRenderComponent()) {
      const contentRenderer = (this.contentRenderer =
        createContentRenderer(owner));
      this.handleCustomRendering = (customRendering) => {
        if (isBlockMeta(customRendering.generatorMeta)) {
          storeHandle(customRendering);
        } else {
          contentRenderer.handle(customRendering);
        }
      };
    } else {
      this.handleCustomRendering = storeHandle;
    }

    registerDestructor(this, () => {
      this.pendingUpdate = null;
      const { calendar } = this;
      if (calendar) {
        this.calendar = null;
        calendar.destroy();
        this.args.ref?.(null);
      }
      this.contentRenderer?.destroy();
    });
  }

  /** The `Calendar` instance, for the imperative API (`gotoDate`, `addEvent`, `getEvents`, ...). */
  getApi(): Calendar {
    return this.calendar!;
  }

  // eslint-disable-next-line @typescript-eslint/no-explicit-any -- render props differ per slot
  get customRenderings(): CustomRendering<any>[] {
    void this.renderId; // establish reactive dependence
    return [...this.customRenderingMap.values()];
  }

  /*
  FullCalendar reports containers while Preact renders, which happens synchronously inside our
  modifier (during Glimmer's commit phase) or inside a FullCalendar event handler. State written
  during commit doesn't schedule a re-render (the renderer records the revision after commit), so
  the update is applied in a microtask: before the browser paints, once per batch of containers.
  */
  private scheduleRerender() {
    if (this.rerenderToken) {
      return;
    }
    const token = (this.rerenderToken = waiter.beginAsync());
    queueMicrotask(() => {
      this.rerenderToken = null;
      waiter.endAsync(token);
      if (!isDestroying(this)) {
        this.renderId++;
      }
    });
  }

  /**
   * @internal called by the modifier on install and whenever something it read changes.
   *
   * Only reads and diffs here. Creating the calendar and resetting options call user callbacks
   * synchronously (`datesSet`, `eventsSet`, `viewDidMount`...), and a callback that sets tracked
   * state read during this render (`@events`, say) would trip Ember's "updated a value after using
   * it in the same computation" assertion. So the calendar work runs in a microtask, outside the
   * render: still before the browser paints, and awaited by `settled()`.
   */
  _sync(element: HTMLDivElement, blocks: BlockPresence) {
    const extraOptions = this.buildExtraOptions(blocks);
    const options = this.buildOptions();

    if (!this.calendar && !this.pendingUpdate) {
      // initialize snapshot
      for (const optionName in options) {
        this.optionSnapshot[optionName] = this.snapshotValue(
          optionName,
          options[optionName],
        );
      }
      this.schedule({
        element,
        options: { ...options, ...extraOptions },
        changedOptionNames: null,
      });
      return;
    }

    const { optionSnapshot } = this;
    const changedOptionNames: string[] = [];

    // detect adds and updates (and update snapshot)
    for (const optionName in options) {
      const optionVal = options[optionName];
      if (this.isDeep(optionName, optionVal)) {
        if (!deepEqual(optionSnapshot[optionName], optionVal)) {
          optionSnapshot[optionName] = deepCopy(optionVal);
          changedOptionNames.push(optionName);
        }
      } else if (optionSnapshot[optionName] !== optionVal) {
        optionSnapshot[optionName] = optionVal;
        changedOptionNames.push(optionName);
      }
    }

    // detect removals (and update snapshot)
    for (const optionName of Object.keys(optionSnapshot)) {
      if (!(optionName in options)) {
        delete optionSnapshot[optionName];
        changedOptionNames.push(optionName);
      }
    }

    if (this.pendingUpdate) {
      // not applied yet: apply the latest options, with every name changed since
      const pending = this.pendingUpdate;
      pending.options = { ...options, ...extraOptions };
      if (pending.changedOptionNames) {
        for (const name of changedOptionNames) {
          if (!pending.changedOptionNames.includes(name)) {
            pending.changedOptionNames.push(name);
          }
        }
      }
    } else if (changedOptionNames.length) {
      this.schedule({
        element,
        options: { ...options, ...extraOptions },
        changedOptionNames,
      });
    }
  }

  private schedule(update: PendingUpdate) {
    this.pendingUpdate = update;
    const token = waiter.beginAsync();
    queueMicrotask(() => {
      waiter.endAsync(token);
      const pending = this.pendingUpdate;
      this.pendingUpdate = null;
      if (!pending || isDestroying(this)) {
        return;
      }
      if (!pending.changedOptionNames) {
        const calendar = (this.calendar = new Calendar(
          pending.element,
          pending.options,
        ));
        calendar.render();
        this.args.ref?.(this);
      } else if (this.calendar && pending.changedOptionNames.length) {
        this.calendar.resetOptions(pending.options, pending.changedOptionNames);
      }
    });
  }

  /** `@options` merged with every other arg that is an option (explicit args win). */
  private buildOptions(): Record<string, unknown> {
    const { args } = this;
    const options: Record<string, unknown> = {
      ...(args.options as Record<string, unknown>),
    };

    for (const name of Object.keys(args)) {
      if (!OWN_ARGS.has(name)) {
        const value = (args as Record<string, unknown>)[name];
        if (value !== undefined) {
          options[name] = value;
        }
      }
    }

    for (const name of Object.keys(options)) {
      if (options[name] === undefined) {
        delete options[name];
      }
    }

    return prepareContentOptions(options);
  }

  private buildExtraOptions(blocks: BlockPresence): CalendarOptions {
    const customRenderingMetaMap: Record<string, unknown> = {};
    for (const name in blocks) {
      if (blocks[name as keyof BlockPresence]) {
        customRenderingMetaMap[name] = blockMeta(name);
      }
    }
    return {
      handleCustomRendering: this.handleCustomRendering,
      customRenderingMetaMap,
    };
  }

  private isDeep(optionName: string, value: unknown): boolean {
    return (
      this.args.deepChangeDetection !== false &&
      OPTION_IS_DEEP[optionName] === true &&
      value !== null &&
      typeof value === 'object'
    );
  }

  private snapshotValue(optionName: string, value: unknown): unknown {
    if (this.isDeep(optionName, value)) {
      return deepCopy(value); // reads it all, so in-place changes rerun the modifier
    }
    return value;
  }

  <template>
    <div
      ...attributes
      {{CalendarModifier
        this
        blocks=(hash
          allDayHeaderContent=(has-block "allDayHeaderContent")
          backgroundEventContent=(has-block "backgroundEventContent")
          dayCellTopContent=(has-block "dayCellTopContent")
          dayHeaderContent=(has-block "dayHeaderContent")
          eventContent=(has-block "eventContent")
          inlineWeekNumberContent=(has-block "inlineWeekNumberContent")
          listDayHeaderContent=(has-block "listDayHeaderContent")
          moreLinkContent=(has-block "moreLinkContent")
          noEventsContent=(has-block "noEventsContent")
          nowIndicatorHeaderContent=(has-block "nowIndicatorHeaderContent")
          nowIndicatorLineContent=(has-block "nowIndicatorLineContent")
          popoverCloseContent=(has-block "popoverCloseContent")
          resourceCellContent=(has-block "resourceCellContent")
          resourceColumnHeaderContent=(has-block "resourceColumnHeaderContent")
          resourceDayHeaderContent=(has-block "resourceDayHeaderContent")
          resourceExpanderContent=(has-block "resourceExpanderContent")
          resourceGroupHeaderContent=(has-block "resourceGroupHeaderContent")
          resourceGroupLaneContent=(has-block "resourceGroupLaneContent")
          resourceLaneBottomContent=(has-block "resourceLaneBottomContent")
          resourceLaneTopContent=(has-block "resourceLaneTopContent")
          rowEventAfterContent=(has-block "rowEventAfterContent")
          rowEventBeforeContent=(has-block "rowEventBeforeContent")
          slotHeaderContent=(has-block "slotHeaderContent")
          weekNumberHeaderContent=(has-block "weekNumberHeaderContent")
        )
      }}
    ></div>
    {{#each this.customRenderings key="id" as |cr|}}
      {{#in-element cr.containerEl insertBefore=null}}
        {{#if (isBlockMeta cr.generatorMeta)}}
          {{#let cr.generatorMeta.name cr.renderProps as |name arg|}}
            {{#if (eq name "eventContent")}}
              {{yield arg to="eventContent"}}
            {{else if (eq name "dayCellTopContent")}}
              {{yield arg to="dayCellTopContent"}}
            {{else if (eq name "dayHeaderContent")}}
              {{yield arg to="dayHeaderContent"}}
            {{else if (eq name "slotHeaderContent")}}
              {{yield arg to="slotHeaderContent"}}
            {{else if (eq name "moreLinkContent")}}
              {{yield arg to="moreLinkContent"}}
            {{else if (eq name "backgroundEventContent")}}
              {{yield arg to="backgroundEventContent"}}
            {{else if (eq name "noEventsContent")}}
              {{yield arg to="noEventsContent"}}
            {{else if (eq name "listDayHeaderContent")}}
              {{yield arg to="listDayHeaderContent"}}
            {{else if (eq name "allDayHeaderContent")}}
              {{yield arg to="allDayHeaderContent"}}
            {{else if (eq name "weekNumberHeaderContent")}}
              {{yield arg to="weekNumberHeaderContent"}}
            {{else if (eq name "inlineWeekNumberContent")}}
              {{yield arg to="inlineWeekNumberContent"}}
            {{else if (eq name "nowIndicatorHeaderContent")}}
              {{yield arg to="nowIndicatorHeaderContent"}}
            {{else if (eq name "nowIndicatorLineContent")}}
              {{yield arg to="nowIndicatorLineContent"}}
            {{else if (eq name "popoverCloseContent")}}
              {{yield arg to="popoverCloseContent"}}
            {{else if (eq name "rowEventBeforeContent")}}
              {{yield arg to="rowEventBeforeContent"}}
            {{else if (eq name "rowEventAfterContent")}}
              {{yield arg to="rowEventAfterContent"}}
            {{else if (eq name "resourceCellContent")}}
              {{yield arg to="resourceCellContent"}}
            {{else if (eq name "resourceColumnHeaderContent")}}
              {{yield arg to="resourceColumnHeaderContent"}}
            {{else if (eq name "resourceDayHeaderContent")}}
              {{yield arg to="resourceDayHeaderContent"}}
            {{else if (eq name "resourceExpanderContent")}}
              {{yield arg to="resourceExpanderContent"}}
            {{else if (eq name "resourceGroupHeaderContent")}}
              {{yield arg to="resourceGroupHeaderContent"}}
            {{else if (eq name "resourceGroupLaneContent")}}
              {{yield arg to="resourceGroupLaneContent"}}
            {{else if (eq name "resourceLaneTopContent")}}
              {{yield arg to="resourceLaneTopContent"}}
            {{else if (eq name "resourceLaneBottomContent")}}
              {{yield arg to="resourceLaneBottomContent"}}
            {{/if}}
          {{/let}}
        {{else}}
          {{#let (renderableComponent cr.generatorMeta) as |ContentComponent|}}
            {{#if ContentComponent}}
              <ContentComponent @arg={{cr.renderProps}} />
            {{/if}}
          {{/let}}
        {{/if}}
      {{/in-element}}
    {{/each}}
  </template>
}
