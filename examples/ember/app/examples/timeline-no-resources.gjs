// Port of fullcalendar-workspace premium/packages/vanilla-scheduler/examples/timeline-no-resources.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import { plugins as schedulerPlugins } from 'fullcalendar-scheduler/all';
import { SCHEDULER_LICENSE_KEY } from '../lib/license.ts';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './timeline-no-resources.css';

const options = {
  plugins: [...plugins, ...schedulerPlugins, classicThemePlugin],
  schedulerLicenseKey: SCHEDULER_LICENSE_KEY,
  selectable: true,
  now: '2023-01-07',
  editable: true, // enable draggable events
  aspectRatio: 1.8,
  scrollTime: '00:00', // undo default 6am scrollTime
  headerToolbar: {
    left: 'today prev,next',
    center: 'title',
    right: 'timelineDay,timelineThreeDays,timeGridWeek,dayGridMonth'
  },
  initialView: 'timelineDay',
  views: {
    timelineThreeDays: {
      type: 'timeline',
      duration: { days: 3 },
    }
  },
  buttons: {
    timelineThreeDays: {
      text: '3 days',
    }
  },
  events: [
    { id: '1', start: '2023-01-07T02:00:00', end: '2023-01-07T07:00:00', title: 'event 1' },
    { id: '2', start: '2023-01-07T05:00:00', end: '2023-01-07T22:00:00', title: 'event 2' },
    { id: '3', start: '2023-01-06', end: '2023-01-08', title: 'event 3' },
    { id: '4', start: '2023-01-07T03:00:00', end: '2023-01-07T08:00:00', title: 'event 4' },
    { id: '5', start: '2023-01-07T00:30:00', end: '2023-01-07T02:30:00', title: 'event 5' }
  ]
};

<template>
  <div class="example ex-timeline-no-resources">
    <FullCalendar class="calendar" @options={{options}} />
  </div>
</template>
