/*
Demo data for the ports of fullcalendar.io/demos (FullCalendar 7.1.5 site).

The resources, title pools and the resource bookings below are copied from the site's demo bundle.
The site generates its timed events with a seeded generator that isn't published as source; this
file generates the same kind of data (same title pools, durations, opening hours, the same ±2-3
weeks around today) with its own seeded generator, so the demos look and behave like the site's.
*/
import type { EventInput } from 'fullcalendar-ember';

const DAY = 86_400_000;

/** Today at 00:00 UTC (the demos run in timeZone: 'UTC', like the site's). */
export const TODAY = new Date(Math.floor(Date.now() / DAY) * DAY);

function mulberry32(seed: number) {
  let a = seed;
  return () => {
    a |= 0;
    a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const pick = <T>(rand: () => number, list: readonly T[]) => list[Math.floor(rand() * list.length)]!;
const iso = (ms: number) => new Date(ms).toISOString().replace('.000Z', 'Z');
const isoDate = (ms: number) => new Date(ms).toISOString().slice(0, 10);
const isWeekend = (offset: number) => [0, 6].includes(new Date(TODAY.getTime() + offset * DAY).getUTCDay());

// title pools by minimum duration in minutes (site: `ao`, `io`)
const WORK_TITLES: [number, string[]][] = [
  [240, ['Customer workshop', 'Design sprint', 'Sales kickoff', 'Onboarding day', 'Keynote rehearsal', 'Hackathon', 'Strategy offsite', 'Training day', 'Partner summit']],
  [150, ['Board meeting', 'Training', 'Product demo', 'Panel', 'Town hall', 'Workshop', 'Hiring loop', 'All-hands', 'Masterclass']],
  [90, ['Design review', 'Planning', 'Lunch & learn', 'Interviews', 'Webinar', 'Roadmap', 'Retro', 'Budget review', 'Kickoff']],
  [0, ['Standup', 'Sync', 'Q&A', '1:1s', 'Huddle', 'Check-in', 'Demo', 'Briefing']],
];
const WEEKEND_TITLES = ['Open house', 'Rehearsal', 'Meetup', 'Recital', 'Wedding', 'Yoga', 'Film night'];
const ALL_DAY_TITLES = ['Conference', 'Offsite', 'Trade show', 'Hackathon', 'Team retreat', 'Holiday', 'Release week', 'Summit'];

function titleFor(rand: () => number, minutes: number, weekend: boolean) {
  if (weekend) return pick(rand, WEEKEND_TITLES);
  return pick(rand, WORK_TITLES.find(([min]) => minutes >= min)![1]);
}

interface Profile {
  open: [number, number]; // minutes after midnight
  close: [number, number];
  durations: number[];
  gaps: number[];
  busy: [number, number]; // chance a lane-day has events
}

// opening hours and durations (site: `vi`/`lo` for the timeline, `wi`/`ki` for resource columns)
const WEEKDAY: Profile = { open: [420, 570], close: [960, 1170], durations: [60, 60, 90, 90, 120, 120, 150, 180, 180, 240, 300], gaps: [30, 30, 60, 60, 90, 120], busy: [0.35, 0.55] };
const WEEKEND: Profile = { open: [540, 780], close: [840, 1200], durations: [120, 180, 240], gaps: [60, 120, 180], busy: [0, 0.25] };
const COLUMNS_WEEKDAY: Profile = { open: [480, 570], close: [990, 1110], durations: [60, 60, 90, 90, 120, 150, 180], gaps: [0, 30, 30, 60, 90], busy: [0.5, 0.75] };
const COLUMNS_WEEKEND: Profile = { ...WEEKEND, busy: [0.1, 0.3] };

function dayEvents(rand: () => number, offset: number, profile: Profile, idPrefix: string, resourceId?: string): EventInput[] {
  const busy = profile.busy[0] + rand() * (profile.busy[1] - profile.busy[0]);
  if (rand() > busy * 1.6) return [];
  const out: EventInput[] = [];
  const snap = (m: number) => Math.round(m / 30) * 30;
  let t = snap(profile.open[0] + rand() * (profile.open[1] - profile.open[0]));
  const close = snap(profile.close[0] + rand() * (profile.close[1] - profile.close[0]));
  let i = 0;
  while (t < close) {
    const minutes = pick(rand, profile.durations);
    if (t + minutes > close) break;
    const start = TODAY.getTime() + offset * DAY + t * 60_000;
    out.push({
      id: `${idPrefix}-${offset}-${i++}`,
      ...(resourceId ? { resourceId } : {}),
      title: titleFor(rand, minutes, isWeekend(offset)),
      start: iso(start),
      end: iso(start + minutes * 60_000),
    });
    t += minutes + pick(rand, profile.gaps);
  }
  return out;
}

/** Events for the event-calendar demos (month, week, year, list). */
export function calendarEvents(seed = 3, days: [number, number] = [-45, 75]): EventInput[] {
  const rand = mulberry32(seed);
  const events: EventInput[] = [];
  for (let offset = days[0]; offset <= days[1]; offset++) {
    const weekend = isWeekend(offset);
    events.push(...dayEvents(rand, offset, weekend ? WEEKEND : { ...WEEKDAY, busy: [0.4, 0.6], durations: [30, 60, 60, 90, 120, 240] }, 'ev').slice(0, weekend ? 1 : 3));
    if (rand() < 0.08) {
      const length = 1 + Math.floor(rand() * 4);
      events.push({
        id: `all-day-${offset}`,
        title: pick(rand, ALL_DAY_TITLES),
        start: isoDate(TODAY.getTime() + offset * DAY),
        end: isoDate(TODAY.getTime() + (offset + length) * DAY),
        allDay: true,
      });
    }
  }
  return events;
}

/** The site's resources (`gi`): two buildings, Auditorium D with two rooms. */
export const TIMELINE_RESOURCES = [
  { id: 'a', building: '460 Bryant', title: 'Auditorium A', occupancy: 40 },
  { id: 'b', building: '460 Bryant', title: 'Auditorium B', occupancy: 40 },
  { id: 'c', building: '460 Bryant', title: 'Auditorium C', occupancy: 40 },
  {
    id: 'd',
    building: '460 Bryant',
    title: 'Auditorium D',
    occupancy: 40,
    children: [
      { id: 'd1', title: 'Room D1', occupancy: 10 },
      { id: 'd2', title: 'Room D2', occupancy: 10 },
    ],
  },
  { id: 'e', building: '460 Bryant', title: 'Auditorium E', occupancy: 40 },
  { id: 'f', building: '460 Bryant', title: 'Auditorium F', occupancy: 40 },
  ...'ghijklmnopqrstuvwxyz'.split('').map((id) => ({ id, building: '564 Pacific', title: `Auditorium ${id.toUpperCase()}`, occupancy: 40 })),
];

/** The resource-columns demo's resources (`we`). */
export const COLUMN_RESOURCES = TIMELINE_RESOURCES.slice(0, 3);

const LANES = ['a', 'b', 'c', 'd', 'd1', 'd2', 'e', 'f', ...'ghijklmnopqrstuvwxyz'.split('')];

// multi-day bookings, verbatim from the site (`co`): [resource, day offset, days, title]
const BOOKINGS: [string, number, number, string][] = [
  ['d', -1, 4, 'Split into D1 + D2'], ['j', 0, 3, 'Film shoot'], ['q', -2, 5, 'Renovation'], ['a', 3, 3, 'Trade show'],
  ['g', -9, 6, 'Language school'], ['e', 6, 3, 'Film shoot'], ['b', 10, 5, 'Renovation'], ['t', -6, 3, 'Hackathon'],
  ['w', 8, 2, 'Conference'], ['m', 13, 4, 'Exhibition'], ['c', -13, 3, 'Workshop series'], ['x', 15, 3, 'Offsite'],
  ['h', 18, 2, 'Hackathon'], ['u', -16, 4, 'Exhibition'], ['y', 4, 2, 'Board retreat'], ['f', 20, 3, 'Trade show'],
  ['n', -4, 2, 'Recording'], ['k', 11, 3, 'Summit'], ['s', 1, 2, 'Graduation'], ['b', -11, 2, 'Conference'],
  ['e', -8, 1, 'Photo shoot'], ['f', 5, 1, 'Blood drive'], ['g', 7, 4, 'Bootcamp'], ['i', -3, 2, 'Summit'],
  ['i', 9, 1, 'Recording'], ['l', 2, 3, 'Exhibition'], ['l', -12, 4, 'Bootcamp'], ['o', 6, 2, 'Workshop series'],
  ['p', -7, 5, 'Renovation'], ['p', 14, 2, 'Conference'], ['r', 3, 1, 'Recital'], ['r', -15, 3, 'Film shoot'],
  ['v', -5, 3, 'Trade show'], ['v', 12, 2, 'Offsite'], ['z', 1, 4, 'Bootcamp'], ['z', -10, 2, 'Graduation'],
  ['d1', 9, 2, 'Recording'], ['a', -6, 2, 'Board retreat'], ['j', 16, 3, 'Hackathon'],
];

const booked = (lane: string, offset: number) => BOOKINGS.some(([r, o, n]) => r === lane && offset >= o && offset < o + n);

/** Timeline events: the bookings as all-day events, and meetings in the free rooms (site: `yi`). */
export function timelineEvents(): EventInput[] {
  const rand = mulberry32(7);
  const meetings: EventInput[] = [];
  for (let offset = -14; offset <= 20; offset++) {
    for (const lane of LANES) {
      if (!booked(lane, offset)) {
        meetings.push(...dayEvents(rand, offset, isWeekend(offset) ? WEEKEND : WEEKDAY, `room-${lane}`, lane));
      }
    }
  }
  return [
    ...BOOKINGS.map(([resourceId, offset, days, title]) => ({
      id: `booking-${resourceId}-${offset}`,
      resourceId,
      title,
      start: isoDate(TODAY.getTime() + offset * DAY),
      end: isoDate(TODAY.getTime() + (offset + days) * DAY),
      allDay: true,
    })),
    ...meetings,
  ];
}

/** Resource-columns events (site: `Ni`). */
export function columnEvents(): EventInput[] {
  const rand = mulberry32(11);
  const out: EventInput[] = [];
  for (let offset = -14; offset <= 20; offset++) {
    for (const { id } of COLUMN_RESOURCES) {
      out.push(...dayEvents(rand, offset, isWeekend(offset) ? COLUMNS_WEEKEND : COLUMNS_WEEKDAY, `col-${id}`, id));
    }
  }
  return out;
}
