// Port of fullcalendar-workspace premium/packages/vanilla-scheduler/examples/responsive.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import { plugins as schedulerPlugins } from 'fullcalendar-scheduler/all';
import { SCHEDULER_LICENSE_KEY } from '../lib/license.ts';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './scheduler-responsive.css';

const options = {
  plugins: [...plugins, ...schedulerPlugins, classicThemePlugin],
  schedulerLicenseKey: SCHEDULER_LICENSE_KEY,
  dayMinWidth: 100,
  initialDate: '2023-01-07',
  editable: true,
  selectable: true,
  nowIndicator: true,
  aspectRatio: 1.8,
  scrollTime: '00:00',
  headerToolbar: {
    left: 'prevYear,prev,next,nextYear today',
    center: 'title',
    right: 'resourceTimelineThreeDays,resourceDayGridWeek,resourceTimeGridWeek,listWeek'
  },
  initialView: 'resourceTimelineThreeDays',
  views: {
    resourceTimelineThreeDays: {
      type: 'resourceTimeline',
      duration: { days: 3 },
    }
  },
  buttons: {
    resourceTimelineThreeDays: {
      text: '3 days',
    },
  },
  resourceColumnsWidth: '40%',
  resourceColumns: [
    {
      group: true,
      headerContent: 'Building',
      field: 'building'
    },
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
    { id: 'a', building: '460 Bryant', title: 'Auditorium A', occupancy: 40 },
    { id: 'b', building: '460 Bryant', title: 'Auditorium B', occupancy: 40, eventColor: 'green' },
    { id: 'c', building: '564 Pacific', title: 'Auditorium C', occupancy: 40, eventColor: 'orange' },
    { id: 'd', building: '460 Bryant', title: 'Auditorium D', occupancy: 40 },
  ],
  events: [
    { id: '1', resourceId: 'b', start: '2023-01-07T02:00:00', end: '2023-01-07T07:00:00', title: 'event 1' },
    { id: '2', resourceId: 'c', start: '2023-01-07T05:00:00', end: '2023-01-07T22:00:00', title: 'event 2' },
    { id: '3', resourceId: 'd', start: '2023-01-06', end: '2023-01-08', title: 'event 3' },
    { id: '4', resourceId: 'a', start: '2023-01-07T03:00:00', end: '2023-01-07T08:00:00', title: 'event 4' },
    { id: '5', resourceId: 'a', start: '2023-01-07T00:30:00', end: '2023-01-07T02:30:00', title: 'event 5' }
  ]
};

<template>
  <div class="example ex-scheduler-responsive">
    <FullCalendar class="calendar" @options={{options}} />
  </div>
</template>
