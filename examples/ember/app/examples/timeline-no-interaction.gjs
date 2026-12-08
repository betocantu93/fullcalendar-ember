// Port of fullcalendar-workspace premium/packages/vanilla-scheduler/examples/timeline-no-interaction.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import { plugins as schedulerPlugins } from 'fullcalendar-scheduler/all';
import { SCHEDULER_LICENSE_KEY } from '../lib/license.ts';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './timeline-no-interaction.css';

const options = {
  plugins: [...plugins, ...schedulerPlugins, classicThemePlugin],
  schedulerLicenseKey: SCHEDULER_LICENSE_KEY,
  now: '2023-01-07',
  aspectRatio: 1.8,
  scrollTime: '00:00',
  headerToolbar: {
    left: 'today prev,next',
    center: 'title',
    right: 'resourceTimelineDay,resourceTimelineThreeDays,timeGridWeek,dayGridMonth'
  },
  initialView: 'resourceTimelineDay',
  views: {
    resourceTimelineThreeDays: {
      type: 'resourceTimeline',
      duration: { days: 3 },
    }
  },
  buttons: {
    resourceTimelineThreeDays: {
      text: '3 days',
    }
  },
  resourceColumnsWidth: '30%',
  resourceColumns: [
    {
      headerContent: 'Room',
      field: 'title'
    },
    {
      headerContent: 'Occupancy',
      field: 'occupancy'
    }
  ],
  resources: [
    { id: 'a', title: 'Auditorium A', occupancy: 40 },
    { id: 'b', title: 'Auditorium B', occupancy: 40, eventColor: 'green' },
    { id: 'c', title: 'Auditorium C', occupancy: 40, eventColor: 'orange' },
    { id: 'd', title: 'Auditorium D', occupancy: 40, children: [
      { id: 'd1', title: 'Room D1', occupancy: 10 },
      { id: 'd2', title: 'Room D2', occupancy: 10 }
    ] },
    { id: 'e', title: 'Auditorium E', occupancy: 40 },
    { id: 'f', title: 'Auditorium F', occupancy: 40, eventColor: 'red' },
    { id: 'g', title: 'Auditorium G', occupancy: 40 },
    { id: 'h', title: 'Auditorium H', occupancy: 40 },
    { id: 'i', title: 'Auditorium I', occupancy: 40 },
    { id: 'j', title: 'Auditorium J', occupancy: 40 },
    { id: 'k', title: 'Auditorium K', occupancy: 40 },
    { id: 'l', title: 'Auditorium L', occupancy: 40 },
    { id: 'm', title: 'Auditorium M', occupancy: 40 },
    { id: 'n', title: 'Auditorium N', occupancy: 40 },
    { id: 'o', title: 'Auditorium O', occupancy: 40 },
    { id: 'p', title: 'Auditorium P', occupancy: 40 },
    { id: 'q', title: 'Auditorium Q', occupancy: 40 },
    { id: 'r', title: 'Auditorium R', occupancy: 40 },
    { id: 's', title: 'Auditorium S', occupancy: 40 },
    { id: 't', title: 'Auditorium T', occupancy: 40 },
    { id: 'u', title: 'Auditorium U', occupancy: 40 },
    { id: 'v', title: 'Auditorium V', occupancy: 40 },
    { id: 'w', title: 'Auditorium W', occupancy: 40 },
    { id: 'x', title: 'Auditorium X', occupancy: 40 },
    { id: 'y', title: 'Auditorium Y', occupancy: 40 },
    { id: 'z', title: 'Auditorium Z', occupancy: 40 }
  ],
  events: [
    { id: '1', resourceId: 'b', start: '2023-01-07T02:00:00', end: '2023-01-07T07:00:00', title: 'event 1' },
    { id: '2', resourceId: 'c', start: '2023-01-07T05:00:00', end: '2023-01-07T22:00:00', title: 'event 2' },
    { id: '3', resourceId: 'd', start: '2023-01-06', end: '2023-01-08', title: 'event 3' },
    { id: '4', resourceId: 'e', start: '2023-01-07T03:00:00', end: '2023-01-07T08:00:00', title: 'event 4' },
    { id: '5', resourceId: 'f', start: '2023-01-07T00:30:00', end: '2023-01-07T02:30:00', title: 'event 5' }
  ]
};

<template>
  <div class="example ex-timeline-no-interaction">
    <FullCalendar class="calendar" @options={{options}} />
  </div>
</template>
