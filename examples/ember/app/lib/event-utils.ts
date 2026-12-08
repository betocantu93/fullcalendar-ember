// Port of fullcalendar-workspace examples/vue3/src/event-utils.ts (and vue3-scheduler's, which adds resourceId)
import type { EventInput } from 'fullcalendar-ember';

let eventGuid = 0;
const todayStr = new Date().toISOString().replace(/T.*$/, ''); // YYYY-MM-DD of today

export const INITIAL_EVENTS: EventInput[] = [
  {
    id: createEventId(),
    title: 'All-day event',
    start: todayStr,
  },
  {
    id: createEventId(),
    title: 'Timed event',
    start: todayStr + 'T12:00:00',
  },
];

export const INITIAL_EVENTS_WITH_RESOURCES: EventInput[] = [
  { ...INITIAL_EVENTS[0], resourceId: 'a' },
  { ...INITIAL_EVENTS[1], resourceId: 'b' },
];

export function createEventId() {
  return String(eventGuid++);
}

export const RESOURCES = [
  { id: 'a', title: 'Auditorium A' },
  { id: 'b', title: 'Auditorium B', eventColor: 'green' },
  { id: 'c', title: 'Auditorium C', eventColor: 'orange' },
];
