/*
JS-only content injection: render Glimmer components into FullCalendar's content containers with
Ember's public `renderComponent` (`@ember/renderer`, RFC 1099, ember-source 6.8+). Two uses:

- standalone, for a calendar you create yourself (`new Calendar(el, { ...content.options })` in your
  own modifier): `createContentRenderer(owner, { eventContent: EventCard })`;
- inside `<FullCalendar @contentRenderer="render-component">`, for content options given as
  components (named blocks always render with `in-element`; they only exist in templates).

How it works: FullCalendar draws an empty container per content slot and reports it to
`handleCustomRendering` as `{ id, isActive, containerEl, generatorMeta, renderProps }`. A new id gets
`renderComponent(component, { into: containerEl, owner, args })`; the same id with new render props
updates a tracked `@arg`; `isActive: false` destroys it.
*/
import * as renderer from '@ember/renderer';
import { tracked } from '@glimmer/tracking';
import type Owner from '@ember/owner';
import type { CustomRendering } from 'fullcalendar/protected-api';
import { isComponent } from './-private/content.ts';
import type { ContentComponent, ContentOptionName } from './types.ts';

type RenderComponent = (
  component: object,
  options: { into: Element; owner?: object; args?: object },
) => { destroy(): void };

/** `renderComponent`, or undefined before ember-source 6.8. */
function getRenderComponent(): RenderComponent | undefined {
  return (renderer as unknown as { renderComponent?: RenderComponent })
    .renderComponent;
}

/** Whether this Ember version has the public `renderComponent` (6.8+). */
export function canRenderComponent(): boolean {
  return typeof getRenderComponent() === 'function';
}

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
export function createContentRenderer(
  owner: Owner | object,
  components: ContentComponents = {},
): ContentRenderer {
  const renderComponent = getRenderComponent();
  if (!renderComponent) {
    throw new Error(
      'fullcalendar-ember: createContentRenderer needs renderComponent from @ember/renderer (ember-source 6.8 or newer). Use <FullCalendar> with named blocks or components instead.',
    );
  }

  const live = new Map<string, Rendered>();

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
    const result = renderComponent!(component, {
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
    live.set(customRendering.id, render(customRendering, meta));
  }

  return {
    options: { handleCustomRendering: handle, customRenderingMetaMap },
    handle,
    destroy() {
      for (const { result } of live.values()) {
        result.destroy();
      }
      live.clear();
    },
    get size() {
      return live.size;
    },
  };
}
