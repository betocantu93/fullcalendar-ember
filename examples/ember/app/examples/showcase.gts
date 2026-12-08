// Ember addition: a colorful week, rendered with a named block per event. The docs' home page hero
// image is a screenshot of this example (tests/playwright/hero.mjs).
import type { TOC } from '@ember/component/template-only';
import FullCalendar, { type CalendarOptions, type EventDisplayInfo } from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import breezyThemePlugin from 'fullcalendar-ember/themes/breezy';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/breezy/theme.css';
import 'fullcalendar-ember/themes/breezy/palettes/indigo.css';
import './showcase.css';

const COLORS = {
  team: '#6366f1',
  focus: '#0ea5e9',
  customer: '#f59e0b',
  social: '#ec4899',
  ops: '#10b981',
};

const ev = (title: string, day: number, start: string, end: string, kind: keyof typeof COLORS, emoji: string) => ({
  title,
  start: `2026-03-${String(day).padStart(2, '0')}T${start}:00`,
  end: `2026-03-${String(day).padStart(2, '0')}T${end}:00`,
  color: COLORS[kind],
  extendedProps: { emoji },
});

const options: CalendarOptions = {
  plugins: [...plugins, breezyThemePlugin],
  initialView: 'timeGridWeek',
  initialDate: '2026-03-11',
  now: '2026-03-11T10:30:00',
  headerToolbar: { left: 'prev,today,next', center: 'title', right: 'dayGridMonth,timeGridWeek,listWeek' },
  slotMinTime: '08:00:00',
  slotMaxTime: '18:00:00',
  allDaySlot: true,
  nowIndicator: true,
  editable: true,
  selectable: true,
  expandRows: true,
  height: 'auto',
  events: [
    { title: 'Spring launch week', start: '2026-03-09', end: '2026-03-14', color: '#8b5cf6', extendedProps: { emoji: '🚀' } },
    ev('Standup', 9, '09:00', '09:30', 'team', '☕'),
    ev('Design review', 9, '11:00', '12:30', 'focus', '🎨'),
    ev('Customer call', 9, '14:00', '15:00', 'customer', '📞'),
    ev('Standup', 10, '09:00', '09:30', 'team', '☕'),
    ev('Deep work', 10, '10:00', '12:00', 'focus', '🎧'),
    ev('Lunch & learn', 10, '12:30', '13:30', 'social', '🥗'),
    ev('Release prep', 10, '15:00', '17:00', 'ops', '🛠️'),
    ev('Standup', 11, '09:00', '09:30', 'team', '☕'),
    ev('Roadmap', 11, '10:30', '12:00', 'team', '🗺️'),
    ev('Demo day', 11, '13:30', '15:30', 'customer', '🎤'),
    ev('Standup', 12, '09:00', '09:30', 'team', '☕'),
    ev('Interviews', 12, '11:00', '13:00', 'social', '🤝'),
    ev('On-call handoff', 12, '15:30', '16:30', 'ops', '📟'),
    ev('Retro', 13, '10:00', '11:00', 'team', '🔁'),
    ev('Customer workshop', 13, '13:00', '16:00', 'customer', '🧑‍🏫'),
    ev('Team drinks', 13, '16:30', '18:00', 'social', '🍻'),
  ],
};

const EventChip: TOC<{ Args: { arg: EventDisplayInfo } }> = <template>
  <div class="showcase-event">
    <span class="showcase-emoji">{{@arg.event.extendedProps.emoji}}</span>
    <span class="showcase-title">{{@arg.event.title}}</span>
    {{#if @arg.timeText}}<span class="showcase-time">{{@arg.timeText}}</span>{{/if}}
  </div>
</template>;

<template>
  <div class="example ex-showcase">
    <FullCalendar class="calendar" @options={{options}}>
      <:eventContent as |arg|><EventChip @arg={{arg}} /></:eventContent>
    </FullCalendar>
  </div>
</template>
