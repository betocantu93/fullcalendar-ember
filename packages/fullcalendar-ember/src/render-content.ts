/*
Component content injection: render Glimmer components into FullCalendar's content containers with
Ember's public `renderComponent` (`@ember/renderer`, RFC 1099; reliable from ember-source 6.12.1,
the package's floor). Two uses:

- inside `<FullCalendar>`, for content options given as components (the default; named blocks
  render with `in-element` from the component's template, since blocks only exist in templates);
- standalone, for a calendar you create yourself (`new Calendar(el, { ...content.options })` in your
  own modifier): `createContentRenderer(owner, { eventContent: EventCard })`.

How it works: FullCalendar draws an empty container per content slot and reports it to
`handleCustomRendering` as `{ id, isActive, containerEl, generatorMeta, renderProps }`. A new id gets
`renderComponent(component, { into: containerEl, owner, args })`; the same id with new render props
updates a tracked `@arg`; `isActive: false` destroys it.
*/
import { renderComponent } from '@ember/renderer';
import { buildWaiter } from '@ember/test-waiters';
import { tracked } from '@glimmer/tracking';
import type Owner from '@ember/owner';
import type { CustomRendering } from 'fullcalendar/protected-api';
import { isComponent } from './-private/content.ts';
import type { ContentComponent, ContentOptionName } from './types.ts';

const waiter = buildWaiter('fullcalendar-ember:content-renderer');

/** The reactive args of one rendered container: `@arg` updates in place. */
class ContentArgs {
  @tracked arg: unknown;
  constructor(arg: unknown) {
    this.arg = arg;
  }
}

interface Rendered {
  component: object;
  containerEl: HTMLElement;
  args: ContentArgs;
  result: { destroy(): void };
}

export type ContentComponents = Partial<{
  // eslint-disable-next-line @typescript-eslint/no-explicit-any -- render props differ per slot
  [Name in ContentOptionName]: ContentComponent<any>;
}>;

export interface ContentRenderer {
  /** Spread into the calendar's options. */
  options: {
    handleCustomRendering: (customRendering: CustomRendering<unknown>) => void;
    customRenderingMetaMap: Record<string, unknown>;
  };
  /** Handles one container report; `options.handleCustomRendering` calls this. */
  handle(customRendering: CustomRendering<unknown>): void;
  /** Destroys every rendered component. Call after `calendar.destroy()`. */
  destroy(): void;
  /** How many containers are rendered right now. */
  readonly size: number;
}

/**
 * Renders components into FullCalendar's content containers with `renderComponent`.
 *
 * `components` maps content options to components (each gets FullCalendar's render props as
 * `@arg`). Content options that are functions returning a component work too: FullCalendar hands
 * the returned component over, and it is rendered the same way.
 *
 * ```js
 * const content = createContentRenderer(getOwner(this), { eventContent: EventCard });
 * const calendar = new Calendar(element, { ...options, ...content.options });
 * calendar.render();
 * // teardown:
 * calendar.destroy();
 * content.destroy();
 * ```
 */
export interface ContentRendererOptions {
  /**
   * Render new containers synchronously, while FullCalendar draws them (so it measures the real
   * content). Only safe outside autotracking: inside a modifier's install, a synchronous render
   * would record the components' tracked reads on the modifier, and the next content update would
   * re-run the modifier (re-creating the calendar). Default `false`: new containers render one
   * microtask later (before paint; `settled()` waits for it). `<FullCalendar>` creates its calendar
   * outside autotracking and passes `true`.
   */
  sync?: boolean;
}

export function createContentRenderer(
  owner: Owner | object,
  components: ContentComponents = {},
  { sync = false }: ContentRendererOptions = {},
): ContentRenderer {
  const live = new Map<string, Rendered>();
  const pending = new Map<string, CustomRendering<unknown>>(); // new containers awaiting render
  let flushToken: unknown = null;
  let destroyed = false;

  function flush() {
    if (flushToken) {
      waiter.endAsync(flushToken);
      flushToken = null;
    }
    if (destroyed) {
      pending.clear();
      return;
    }
    for (const customRendering of pending.values()) {
      live.set(
        customRendering.id,
        render(customRendering, customRendering.generatorMeta as object),
      );
    }
    pending.clear();
  }

  function schedule(customRendering: CustomRendering<unknown>) {
    pending.set(customRendering.id, customRendering);
    if (!flushToken) {
      flushToken = waiter.beginAsync();
      queueMicrotask(flush);
    }
  }

  const customRenderingMetaMap: Record<string, unknown> = {};
  for (const [name, component] of Object.entries(components)) {
    if (component) {
      customRenderingMetaMap[name] = component; // the meta is the component itself
    }
  }

  function render(
    customRendering: CustomRendering<unknown>,
    component: object,
  ): Rendered {
    const args = new ContentArgs(customRendering.renderProps);
    // renderComponent makes one arg per own key (Object.keys), and a @tracked field lives on the
    // prototype: expose it through an own getter, which stays reactive
    const argsRecord = {
      get arg() {
        return args.arg;
      },
    };
    const result = renderComponent(component, {
      into: customRendering.containerEl,
      owner,
      args: argsRecord,
    });
    return {
      component,
      containerEl: customRendering.containerEl,
      args,
      result,
    };
  }

  function handle(customRendering: CustomRendering<unknown>) {
    const existing = live.get(customRendering.id);
    const meta: unknown = customRendering.generatorMeta;

    if (!customRendering.isActive || !isComponent(meta)) {
      pending.delete(customRendering.id);
      if (existing) {
        existing.result.destroy();
        live.delete(customRendering.id);
      }
      return;
    }

    if (
      existing &&
      existing.component === meta &&
      existing.containerEl === customRendering.containerEl
    ) {
      existing.args.arg = customRendering.renderProps; // same container, new render props
      return;
    }

    existing?.result.destroy(); // another component, or FullCalendar moved the container
    live.delete(customRendering.id);
    if (sync) {
      live.set(customRendering.id, render(customRendering, meta));
    } else {
      schedule(customRendering); // a later report for the same id replaces this one
    }
  }

  return {
    options: { handleCustomRendering: handle, customRenderingMetaMap },
    handle,
    destroy() {
      destroyed = true;
      pending.clear();
      for (const { result } of live.values()) {
        result.destroy();
      }
      live.clear();
    },
    get size() {
      return live.size + pending.size;
    },
  };
}
