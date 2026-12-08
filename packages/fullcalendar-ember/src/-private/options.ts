/**
 * Options whose values are compared deeply (arrays and objects), so that changing an event in a
 * tracked array, or pushing one, reaches the calendar. Same list as `OPTION_IS_DEEP` in
 * `@fullcalendar/angular` and `OPTION_IS_COMPLEX` in `@fullcalendar/vue3`.
 */
export const OPTION_IS_DEEP: Record<string, boolean> = {
  headerToolbar: true,
  footerToolbar: true,
  events: true,
  eventSources: true,
  resources: true,
};

/**
 * Every content-injection option of FullCalendar 7 (standard and premium). Each one can be given as
 * a named block (`<:eventContent as |arg|>`), as a component, or as a function returning a
 * component (or any vanilla content: a string, `{ html }`, `{ domNodes }`, `true`).
 *
 * Upstream's Angular adapter keeps the same list as `@ContentChild` templates.
 */
export const CONTENT_OPTION_NAMES = [
  'allDayHeaderContent',
  'backgroundEventContent',
  'dayCellTopContent',
  'dayHeaderContent',
  'eventContent',
  'inlineWeekNumberContent',
  'listDayHeaderContent',
  'moreLinkContent',
  'noEventsContent',
  'nowIndicatorHeaderContent',
  'nowIndicatorLineContent',
  'popoverCloseContent',
  'resourceCellContent',
  'resourceColumnHeaderContent',
  'resourceDayHeaderContent',
  'resourceExpanderContent',
  'resourceGroupHeaderContent',
  'resourceGroupLaneContent',
  'resourceLaneBottomContent',
  'resourceLaneTopContent',
  'rowEventAfterContent',
  'rowEventBeforeContent',
  'slotHeaderContent',
  'weekNumberHeaderContent',
] as const;

export type ContentOptionName = (typeof CONTENT_OPTION_NAMES)[number];
