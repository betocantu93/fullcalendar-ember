// Port of fullcalendar-workspace premium/packages/vanilla-scheduler/examples/virtual-resource-grouping.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import { plugins as schedulerPlugins } from 'fullcalendar-scheduler/all';
import { SCHEDULER_LICENSE_KEY } from '../lib/license.js';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './virtual-resource-grouping.css';

const options = {
  plugins: [...plugins, ...schedulerPlugins, classicThemePlugin],
  schedulerLicenseKey: SCHEDULER_LICENSE_KEY,
  initialDate: '2023-01-07',
  editable: true,
  selectable: true,
  nowIndicator: true,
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
  virtualization: true,
  resourceGroupField: 'building',
  resources: [
    { id: 'a', building: '460 Bryant', title: 'Auditorium A' },
    { id: 'b', building: '460 Bryant', title: 'Auditorium B', eventColor: 'green' },
    { id: 'c', building: '460 Bryant', title: 'Auditorium C', eventColor: 'orange' },
    { id: 'd', building: '460 Bryant', title: 'Auditorium D', children: [
      { id: 'd1', title: 'Room D1', occupancy: 10 },
      { id: 'd2', title: 'Room D2', occupancy: 10 }
    ] },
    { id: 'e', building: '460 Bryant', title: 'Auditorium E' },
    { id: 'f', building: '460 Bryant', title: 'Auditorium F', eventColor: 'red' },
    { id: 'g', building: '564 Pacific', title: 'Auditorium G' },
    { id: 'h', building: '564 Pacific', title: 'Auditorium H' },
    { id: 'i', building: '564 Pacific', title: 'Auditorium I' },
    { id: 'j', building: '564 Pacific', title: 'Auditorium J' },
    { id: 'k', building: '564 Pacific', title: 'Auditorium K' },
    { id: 'l', building: '564 Pacific', title: 'Auditorium L' },
    { id: 'm', building: '564 Pacific', title: 'Auditorium M' },
    { id: 'n', building: '564 Pacific', title: 'Auditorium N' },
    { id: 'o', building: '564 Pacific', title: 'Auditorium O' },
    { id: 'p', building: '564 Pacific', title: 'Auditorium P' },
    { id: 'q', building: '564 Pacific', title: 'Auditorium Q' },
    { id: 'r', building: '564 Pacific', title: 'Auditorium R' },
    { id: 's', building: '564 Pacific', title: 'Auditorium S' },
    { id: 't', building: '564 Pacific', title: 'Auditorium T' },
    { id: 'u', building: '564 Pacific', title: 'Auditorium U' },
    { id: 'v', building: '564 Pacific', title: 'Auditorium V' },
    { id: 'w', building: '564 Pacific', title: 'Auditorium W' },
    { id: 'x', building: '564 Pacific', title: 'Auditorium X' },
    { id: 'y', building: '564 Pacific', title: 'Auditorium Y' },
    { id: 'z', building: '564 Pacific', title: 'Auditorium Z' },
    ...buildExampleResources(),
  ],
  events: [
    { id: '1', resourceId: 'b', start: '2023-01-07T02:00:00', end: '2023-01-07T07:00:00', title: 'event 1' },
    { id: '2', resourceId: 'c', start: '2023-01-07T05:00:00', end: '2023-01-07T22:00:00', title: 'event 2' },
    { id: '3', resourceId: 'd', start: '2023-01-06', end: '2023-01-08', title: 'event 3' },
    { id: '4', resourceId: 'e', start: '2023-01-07T03:00:00', end: '2023-01-07T08:00:00', title: 'event 4' },
    { id: '5', resourceId: 'f', start: '2023-01-07T00:30:00', end: '2023-01-07T02:30:00', title: 'event 5' }
  ]
};

function buildExampleResources() {
  const resources = []

  for (let i = 0; i < 1000; i++) {
    resources.push({
      id: 'z' + i,
      building: '564 Pacific',
      title: 'Auditorium Z' + i,
    })
  }

  return resources
}

<template>
  <div class="example ex-virtual-resource-grouping">
    <FullCalendar class="calendar" @options={{options}} />
  </div>
</template>
