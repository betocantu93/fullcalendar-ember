import { getComponentTemplate } from '@ember/component';
import { CONTENT_OPTION_NAMES } from './options.ts';
import type { ContentComponent } from '../types.ts';

/*
Content injection.

FullCalendar renders its own DOM with Preact. For every content slot (an event's inner content, a
day cell's top, a resource label...) it renders a container element and then decides what goes in:

- vanilla content (a string, `{ html }`, `{ domNodes }`, or `true` for the default) it renders itself;
- anything else (an "exotic" value) it hands to `handleCustomRendering` as a CustomRendering:
  `{ id, isActive, containerEl, generatorMeta, renderProps }`. So does a slot whose option is unset
  when `customRenderingMetaMap[optionName]` is set.

`<FullCalendar>` renders each active CustomRendering with `{{#in-element containerEl}}`: a named
block (`customRenderingMetaMap` entries made by `blockMeta`) or a component (`generatorMeta` is the
component). That is how `@fullcalendar/vue3` renders slots (`<Teleport to={containerEl}>`) and how
`@fullcalendar/angular` renders templates (a transport container moved into containerEl).
*/

export interface BlockMeta {
  readonly block: string;
  readonly name: string;
}

const BLOCK_META = new Map<string, BlockMeta>();

/** The (stable) generatorMeta that stands for the named block `name`. */
export function blockMeta(name: string): BlockMeta {
  let meta = BLOCK_META.get(name);
  if (!meta) {
    meta = Object.freeze({ block: name, name });
    BLOCK_META.set(name, meta);
  }
  return meta;
}

export function isBlockMeta(value: unknown): value is BlockMeta {
  return (
    typeof value === 'object' &&
    value !== null &&
    BLOCK_META.get((value as BlockMeta).name) === value
  );
}

/** Is `value` something Glimmer can render as a component (a class or template-only component)? */
export function isComponent(value: unknown): value is object {
  if (
    (typeof value !== 'function' && typeof value !== 'object') ||
    value === null
  ) {
    return false;
  }
  try {
    return Boolean(getComponentTemplate(value));
  } catch {
    return false;
  }
}

// eslint-disable-next-line @typescript-eslint/no-explicit-any -- render props differ per slot
type AnyContentComponent = ContentComponent<any>;

/** For the template: the component to render for a CustomRendering, or undefined. */
export function renderableComponent(
  generatorMeta: unknown,
): AnyContentComponent | undefined {
  return isComponent(generatorMeta)
    ? (generatorMeta as AnyContentComponent)
    : undefined;
}

/*
FullCalendar calls a function-valued content option with the render props, and would call a
component class too (and fail: classes can't be called). So a component given directly
(`eventContent: EventContent`) is wrapped in a function that returns it. FullCalendar then treats
the returned component as exotic and hands it over, exactly as when a function returns a component.
The wrapper is cached so that option diffing sees the same value every time.
*/
const WRAPPERS = new WeakMap<object, () => object>();

function wrapComponent(component: object): () => object {
  let wrapper = WRAPPERS.get(component);
  if (!wrapper) {
    wrapper = () => component;
    WRAPPERS.set(component, wrapper);
  }
  return wrapper;
}

const CONTENT_OPTIONS = new Set<string>(CONTENT_OPTION_NAMES);

function isContentOption(name: string): boolean {
  return CONTENT_OPTIONS.has(name) || /Content$/.test(name);
}

function prepareViewOptions(
  viewOptions: Record<string, unknown>,
): Record<string, unknown> {
  let out: Record<string, unknown> | undefined;
  for (const name in viewOptions) {
    const value = viewOptions[name];
    if (
      (name === 'content' || name === 'component' || isContentOption(name)) &&
      isComponent(value)
    ) {
      out ??= { ...viewOptions };
      out[name] = wrapComponent(value);
    }
  }
  return out ?? viewOptions;
}

/**
 * Replaces components given as content options (top-level, and inside `views`, including a custom
 * view's `content`/`component`) with cached wrapper functions. Returns the same object when there is
 * nothing to replace, so unchanged options keep their identity.
 */
export function prepareContentOptions(
  options: Record<string, unknown>,
): Record<string, unknown> {
  for (const name in options) {
    const value = options[name];
    if (isContentOption(name) && isComponent(value)) {
      options[name] = wrapComponent(value);
    }
  }

  // resource-timeline column specs: `resourceColumns: [{ headerContent, cellContent }]`
  const columns = options['resourceColumns'];
  if (Array.isArray(columns)) {
    options['resourceColumns'] = memoizeColumns(columns);
  }

  const views = options['views'];
  if (views && typeof views === 'object') {
    let newViews: Record<string, unknown> | undefined;
    for (const viewName in views as Record<string, unknown>) {
      const viewOptions = (views as Record<string, unknown>)[viewName];
      let prepared = viewOptions;
      if (isComponent(viewOptions)) {
        prepared = wrapComponent(viewOptions); // `views: { custom: SomeComponent }`
      } else if (viewOptions && typeof viewOptions === 'object') {
        prepared = prepareViewOptions(viewOptions as Record<string, unknown>);
      }
      if (prepared !== viewOptions) {
        newViews ??= { ...(views as Record<string, unknown>) };
        newViews[viewName] = prepared;
      }
    }
    if (newViews) {
      options['views'] = memoizeViews(views, newViews);
    }
  }

  return options;
}

/* A new `views` object would look like a change on every diff: keep one per source object. */
const PREPARED_VIEWS = new WeakMap<
  object,
  { source: string; prepared: Record<string, unknown> }
>();

function memoizeViews(
  source: object,
  prepared: Record<string, unknown>,
): Record<string, unknown> {
  const key = Object.keys(prepared)
    .map((k) => k)
    .join(',');
  const cached = PREPARED_VIEWS.get(source);
  if (
    cached &&
    cached.source === key &&
    shallowSame(cached.prepared, prepared)
  ) {
    return cached.prepared;
  }
  PREPARED_VIEWS.set(source, { source: key, prepared });
  return prepared;
}

function shallowSame(
  a: Record<string, unknown>,
  b: Record<string, unknown>,
): boolean {
  const aKeys = Object.keys(a);
  if (aKeys.length !== Object.keys(b).length) {
    return false;
  }
  return aKeys.every((k) => {
    const av = a[k];
    const bv = b[k];
    if (av === bv) {
      return true;
    }
    // view option objects are rebuilt by prepareViewOptions: compare their entries
    return (
      av !== null &&
      bv !== null &&
      typeof av === 'object' &&
      typeof bv === 'object' &&
      shallowSame(av as Record<string, unknown>, bv as Record<string, unknown>)
    );
  });
}

/* Column specs with component-valued `headerContent`/`cellContent`, wrapped; one result per array. */
const PREPARED_COLUMNS = new WeakMap<
  unknown[],
  { length: number; prepared: unknown[] }
>();

function memoizeColumns(columns: unknown[]): unknown[] {
  if (
    !columns.some(
      (col) =>
        col && typeof col === 'object' && Object.values(col).some(isComponent),
    )
  ) {
    return columns;
  }
  const cached = PREPARED_COLUMNS.get(columns);
  const prepared = columns.map((col) =>
    col && typeof col === 'object'
      ? prepareViewOptions(col as Record<string, unknown>)
      : col,
  );
  if (
    cached &&
    cached.length === prepared.length &&
    cached.prepared.every((c, i) =>
      shallowSame(
        c as Record<string, unknown>,
        prepared[i] as Record<string, unknown>,
      ),
    )
  ) {
    return cached.prepared;
  }
  PREPARED_COLUMNS.set(columns, { length: prepared.length, prepared });
  return prepared;
}
