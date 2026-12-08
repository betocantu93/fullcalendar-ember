/*
The eight demos of fullcalendar.io/demos (FullCalendar 7.1.5 site), as specs for <FcioDemo>: same
ids, titles, blurbs, plugins, options, views and initial view as the site's `ne` list.
*/
import type { CalendarOptions } from 'fullcalendar-ember';
import { plugins as standardPlugins } from 'fullcalendar-ember/all';
import { plugins as schedulerPlugins } from 'fullcalendar-scheduler/all';
import { SCHEDULER_LICENSE_KEY } from '../license.ts';
import { COLUMN_RESOURCES, TIMELINE_RESOURCES, TODAY, calendarEvents, columnEvents, timelineEvents } from './data.ts';
import type { DemoSpec } from './demo.gts';

// scroll so the current hour is near the top, like the site (`scrollTime`)
const nowMinutes = Math.floor((Date.now() % 86_400_000) / 60_000);
const scrollMinutes = Math.max(0, Math.floor(nowMinutes / 60) * 60 - 180);
const scrollTime = `${String(Math.floor(scrollMinutes / 60)).padStart(2, '0')}:${String(scrollMinutes % 60).padStart(2, '0')}:00`;

// the site's base options (`oo`)
const base: CalendarOptions = {
  schedulerLicenseKey: SCHEDULER_LICENSE_KEY,
  timeZone: 'UTC',
  weekNumbers: true,
  navLinks: true,
  nowIndicator: true,
  nowIndicatorSnap: false,
  editable: true,
  selectable: true,
  eventStartEditable: true,
  eventResizableFromStart: true,
  eventInteractive: true,
  eventMaxStack: 2,
  scrollTime,
} as CalendarOptions;

// a calendar quarter (`ui` / `wr`)
const quarter = {
  visibleRange: (date: Date) => {
    const y = date.getUTCFullYear();
    const m = Math.floor(date.getUTCMonth() / 3) * 3;
    return { start: new Date(Date.UTC(y, m, 1)), end: new Date(Date.UTC(y, m + 3, 1)) };
  },
  dateIncrement: { months: 3 },
};

// event-calendar options (`Ce`)
const eventCalendar: CalendarOptions = {
  ...base,
  buttons: { multiMonthQuarter: { text: 'Quarter' }, dayGridQuarter: { text: 'Quarter' } },
  views: {
    timeGridFourDay: { type: 'timeGrid', duration: { days: 4 } },
    multiMonthQuarter: { type: 'multiMonth', ...quarter },
    dayGridQuarter: { type: 'dayGrid', ...quarter },
  },
  navLinkDayClick: 'timeGridDay',
  navLinkWeekClick: 'timeGridWeek',
  selectMirror: false,
  dayMaxEvents: true,
  events: calendarEvents(),
} as CalendarOptions;

const allDayOnly = (calendarEvents(5, [-200, 200]) as { allDay?: boolean }[]).filter((e) => e.allDay);

// year views: fewer, all-day events (`Be`)
const year: CalendarOptions = { ...eventCalendar, events: [...(eventCalendar.events as object[]), ...allDayOnly] } as CalendarOptions;

// scheduler options (`to`)
const scheduler: CalendarOptions = {
  ...base,
  navLinkDayClick: 'resourceTimelineDay',
  navLinkWeekClick: 'resourceTimelineWeek',
  dayMinWidth: 200,
  aspectRatio: 1.6,
} as CalendarOptions;

// list: scroll today's header into view (`bi`)
function scrollToToday({ el, isToday }: { el: HTMLElement; isToday: boolean }) {
  if (!isToday) return;
  requestAnimationFrame(() => {
    let parent = el.parentElement;
    while (parent && !/auto|scroll/.test(getComputedStyle(parent).overflowY)) parent = parent.parentElement;
    if (parent) parent.scrollTop += el.getBoundingClientRect().top - parent.getBoundingClientRect().top;
  });
}

const timelineAllEvents = timelineEvents();

export const DEMOS: Record<string, DemoSpec> = {
  month: {
    id: 'month',
    title: 'Month',
    blurb: 'The month grid, plus a simple week view (no time axis) and a list.',
    premium: false,
    plugins: standardPlugins,
    options: { ...eventCalendar, navLinkDayClick: 'dayGridDay', navLinkWeekClick: 'dayGridWeek' } as CalendarOptions,
    availableViews: ['dayGridMonth', 'dayGridWeek', 'listWeek'],
    initialView: 'dayGridMonth',
  },
  week: {
    id: 'week',
    title: 'Week',
    blurb: 'The time grid: events placed by hour, for a week or a single day, with all-day events along the top.',
    premium: false,
    plugins: standardPlugins,
    options: eventCalendar,
    availableViews: ['timeGridWeek', 'timeGridDay', 'listWeek'],
    initialView: 'timeGridWeek',
  },
  'year-grid': {
    id: 'year-grid',
    title: 'Year grid',
    blurb: 'Twelve mini-months side by side, arranged in rows.',
    premium: false,
    plugins: standardPlugins,
    options: year,
    availableViews: ['multiMonthYear', 'multiMonthQuarter'],
    initialView: 'multiMonthYear',
  },
  'year-stacked': {
    id: 'year-stacked',
    title: 'Year stacked',
    blurb: 'The same twelve months stacked one above the other, each at full size.',
    premium: false,
    plugins: standardPlugins,
    options: { ...year, multiMonthMaxColumns: 1 } as CalendarOptions,
    availableViews: ['multiMonthYear', 'multiMonthQuarter'],
    initialView: 'multiMonthYear',
  },
  'year-continuous': {
    id: 'year-continuous',
    title: 'Year continuous',
    blurb: 'The whole year as one unbroken run of weeks, with no breaks between months.',
    premium: false,
    plugins: standardPlugins,
    options: year,
    availableViews: ['dayGridYear', 'dayGridQuarter'],
    initialView: 'dayGridYear',
  },
  list: {
    id: 'list',
    title: 'List',
    blurb: 'Events as an agenda, by year, month or week.',
    premium: false,
    plugins: standardPlugins,
    options: {
      ...eventCalendar,
      events: [...calendarEvents(13, [-200, 200]).filter((e) => !(e as { allDay?: boolean }).allDay)],
      listDayHeaderDidMount: scrollToToday,
      listText: '',
    } as unknown as CalendarOptions,
    availableViews: ['listYear', 'listMonth', 'listWeek'],
    initialView: 'listMonth',
  },
  timeline: {
    id: 'timeline',
    title: 'Resource timeline',
    blurb: 'Rooms down the side, time across, grouped by building.',
    premium: true,
    plugins: [...standardPlugins, ...schedulerPlugins],
    options: {
      ...scheduler,
      resources: TIMELINE_RESOURCES,
      // week and month views show only the bookings (the site's `xi` event function)
      events: async ({ start, end }: { start: Date; end: Date }) =>
        (end.getTime() - start.getTime()) / 864e5 > 8
          ? timelineAllEvents.filter((e) => (e as { allDay?: boolean }).allDay)
          : timelineAllEvents,
      resourceColumnHeaderContent: 'Rooms',
      resourceColumnsWidth: '40%',
      resourceGroupField: 'building',
      resourceColumns: [
        { headerContent: 'Building', field: 'building' },
        { headerContent: 'Room', field: 'title' },
        { headerContent: 'Occupancy', field: 'occupancy' },
      ],
      views: {
        resourceTimelineDay: { slotDuration: '01:00', snapDuration: '00:30' },
        resourceTimelineWeek: {
          slotDuration: '01:00',
          snapDuration: '00:30',
          slotHeaderInterval: { hours: 3 },
          scrollTime: { days: TODAY.getUTCDay(), minutes: scrollMinutes },
        },
        resourceTimelineMonth: { scrollTime: { days: Math.max(0, TODAY.getUTCDate() - 3) } },
      },
    } as unknown as CalendarOptions,
    availableViews: ['resourceTimelineDay', 'resourceTimelineWeek', 'resourceTimelineMonth'],
    initialView: 'resourceTimelineDay',
  },
  'resource-columns': {
    id: 'resource-columns',
    title: 'Resource columns',
    blurb: 'A column per room per day, time running down.',
    premium: true,
    plugins: [...standardPlugins, ...schedulerPlugins],
    options: {
      ...scheduler,
      resources: COLUMN_RESOURCES,
      events: columnEvents(),
      buttons: { resourceTimeGridTwoDay: { text: '2-Day' } },
      views: { resourceTimeGridTwoDay: { type: 'resourceTimeGrid', duration: { days: 2 } } },
    } as unknown as CalendarOptions,
    availableViews: ['resourceTimeGridDay', 'resourceTimeGridTwoDay', 'resourceTimeGridWeek'],
    initialView: 'resourceTimeGridTwoDay',
  },
};
