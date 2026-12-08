import type { ComponentLike } from '@glint/template';
import type {
  Calendar,
  CalendarOptions as VanillaCalendarOptions,
  ContentGenerator,
} from 'fullcalendar';
import type { ContentOptionName } from './-private/options.ts';

export type { ContentOptionName };

type FirstParam<Func> = Func extends (...args: infer P) => unknown
  ? P[0]
  : never;

/**
 * The argument FullCalendar passes to a content option: `EventDisplayInfo` for `eventContent`,
 * `DayCellInfo` for `dayCellTopContent`, and so on. Premium options (`resourceCellContent`, ...) are
 * typed once `fullcalendar-scheduler` is imported somewhere in the program (it augments the
 * options); until then their argument is `any`.
 */
export type ContentArg<Name extends string> =
  Name extends keyof VanillaCalendarOptions
    ? FirstParam<
        Extract<
          NonNullable<VanillaCalendarOptions[Name]>,
          (...args: never[]) => unknown
        >
      >
    : // eslint-disable-next-line @typescript-eslint/no-explicit-any
      any;

/** A component that renders a content slot. It receives FullCalendar's render props as `@arg`. */
export type ContentComponent<Arg> = ComponentLike<{ Args: { arg: Arg } }>;

/**
 * What a content option accepts in Ember: everything vanilla FullCalendar accepts (a string,
 * `{ html }`, `{ domNodes }`, a function returning one of those or `true` for the default content),
 * plus a component, or a function returning a component.
 */
export type EmberContentGenerator<Arg> =
  | ContentGenerator<Arg>
  | ContentComponent<Arg>
  | ((
      arg: Arg,
    ) =>
      | ContentComponent<Arg>
      | ReturnType<Extract<ContentGenerator<Arg>, (arg: Arg) => unknown>>);

/** FullCalendar's options, with content options that also accept components. */
export type CalendarOptions = Omit<
  VanillaCalendarOptions,
  ContentOptionName
> & {
  [Name in ContentOptionName]?: EmberContentGenerator<ContentArg<Name>>;
};

/** What `@ref` receives: the `<FullCalendar>` component, with the same `getApi()` as upstream. */
export interface FullCalendarRef {
  getApi(): Calendar;
}

export type FullCalendarArgs = CalendarOptions & {
  /** Calendar options. Any other arg is an option too, and wins over the same key in `@options`. */
  options?: CalendarOptions;
  /**
   * Compare `events`, `eventSources`, `resources`, `headerToolbar` and `footerToolbar` deeply
   * (default), so changes inside tracked arrays and objects reach the calendar. `false` compares
   * them by identity only, like `@fullcalendar/angular` without `deepChangeDetection`.
   */
  deepChangeDetection?: boolean;
  /**
   * How components given as content options are rendered. `"render-component"` (default): with
   * Ember's `renderComponent`, straight into each container, so FullCalendar measures the real
   * content on its first pass. `"in-element"`: from this component's template, like named blocks.
   * Named blocks always use `in-element`. Read once, when the component is created.
   */
  contentRenderer?: 'in-element' | 'render-component';
  /** Called with the component once the calendar exists, and with `null` when it is destroyed. */
  ref?: (calendar: FullCalendarRef | null) => void;
};

/** Named blocks: one per content option, yielding the same argument the option function gets. */
export type FullCalendarBlocks = {
  [Name in ContentOptionName]: [arg: ContentArg<Name>];
};
