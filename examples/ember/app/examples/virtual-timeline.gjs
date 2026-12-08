// Port of fullcalendar-workspace premium/packages/vanilla-scheduler/examples/virtual-timeline.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import { plugins as schedulerPlugins } from 'fullcalendar-scheduler/all';
import { SCHEDULER_LICENSE_KEY } from '../lib/license.js';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './virtual-timeline.css';

const options = {
  plugins: [...plugins, ...schedulerPlugins, classicThemePlugin],
  schedulerLicenseKey: SCHEDULER_LICENSE_KEY,
  height: 'auto',
  initialDate: '2023-01-07',
  editable: true, // enable draggable events
  selectable: true,
  aspectRatio: 1.8,
  headerToolbar: {
    left: 'today prev,next',
    center: 'title',
    right: 'resourceTimelineDay,resourceTimelineThreeDays,timeGridWeek,dayGridMonth,listWeek'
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
  virtualization: true,
  resourceColumnHeaderContent: 'Rooms',
  resources: [
    { id: 'a', title: 'Auditorium A' },
    { id: 'b', title: 'Auditorium B', eventColor: 'green' },
    { id: 'c', title: 'Auditorium C', eventColor: 'orange' },
    { id: 'd', title: 'Auditorium D', children: [
      { id: 'd1', title: 'Room D1' },
      { id: 'd2', title: 'Room D2' }
    ] },
    { id: 'e', title: 'Auditorium E' },
    { id: 'f', title: 'Auditorium F', eventColor: 'red' },
    { id: 'g', title: 'Auditorium G' },
    { id: 'h', title: 'Auditorium H' },
    { id: 'i', title: 'Auditorium I' },
    { id: 'j', title: 'Auditorium J' },
    { id: 'k', title: 'Auditorium K' },
    { id: 'l', title: 'Auditorium L' },
    { id: 'm', title: 'Auditorium M' },
    { id: 'n', title: 'Auditorium N' },
    { id: 'o', title: 'Auditorium O' },
    { id: 'p', title: 'Auditorium P' },
    { id: 'q', title: 'Auditorium Q' },
    { id: 'r', title: 'Auditorium R' },
    { id: 's', title: 'Auditorium S' },
    { id: 't', title: 'Auditorium T' },
    { id: 'u', title: 'Auditorium U' },
    { id: 'v', title: 'Auditorium V' },
    { id: 'w', title: 'Auditorium W' },
    { id: 'x', title: 'Auditorium X' },
    { id: 'y', title: 'Auditorium Y' },
    { id: 'z', title: 'Auditorium Z' },
    ...buildExampleResources(),
  ],
  events: [
    { id: '1', resourceId: 'b', start: '2023-01-07T08:00:00', end: '2023-01-07T15:00:00', title: 'event 1' },
    { id: '2', resourceId: 'c', start: '2023-01-07T11:00:00', end: '2023-01-08T06:00:00', title: 'event 2' },
    { id: '3', resourceId: 'd', start: '2023-01-06', end: '2023-01-08', title: 'event 3' },
    { id: '4', resourceId: 'e', start: '2023-01-07T09:00:00', end: '2023-01-07T14:00:00', title: 'event 4' },
    { id: '5', resourceId: 'f', start: '2023-01-07T06:30:00', end: '2023-01-07T08:30:00', title: 'event 5' },
    { id: '6', resourceId: 'f', start: '2023-01-07T06:30:00', end: '2023-01-07T08:30:00', title: 'event 6' }
  ]
};

function buildExampleResources() {
  const resources = []

  for (let i = 0; i < 1000; i++) {
    resources.push({
      id: 'z' + i,
      title: 'Auditorium Z' + i,
    })
  }

  return resources
}

<template>
  <div class="example ex-virtual-timeline">
    <FullCalendar class="calendar" @options={{options}} />
  </div>
</template>
