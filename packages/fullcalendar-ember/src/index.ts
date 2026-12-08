import FullCalendar from './components/full-calendar.gts';

export * from 'fullcalendar/public-api';
export { FullCalendar };
export default FullCalendar;
export { useCalendarController } from './hooks.ts';
export type { FullCalendarSignature } from './components/full-calendar.gts';
export type {
  CalendarOptions,
  ContentArg,
  ContentComponent,
  ContentOptionName,
  EmberContentGenerator,
  FullCalendarArgs,
  FullCalendarBlocks,
  FullCalendarRef,
} from './types.ts';
export {
  createContentRenderer,
  type ContentRenderer,
  type ContentComponents,
  type ContentRendererOptions,
} from './render-content.ts';
