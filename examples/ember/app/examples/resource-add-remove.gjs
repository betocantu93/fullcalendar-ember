// Port of fullcalendar-workspace premium/packages/vanilla-scheduler/examples/resource-add-remove.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import { plugins as schedulerPlugins } from 'fullcalendar-scheduler/all';
import { SCHEDULER_LICENSE_KEY } from '../lib/license.js';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './resource-add-remove.css';

// the Calendar API, for the callbacks below (upstream keeps it in a `calendar` variable)
let calendar;
const setCalendar = (fullCalendar) => {
  calendar = fullCalendar?.getApi();
};

const options = {
  plugins: [...plugins, ...schedulerPlugins, classicThemePlugin],
  schedulerLicenseKey: SCHEDULER_LICENSE_KEY,
  now: '2023-01-07',
  editable: true,
  aspectRatio: 1.8,
  scrollTime: '00:00',
  headerToolbar: {
    left: 'promptResource today prev,next',
    center: 'title',
    right: 'resourceTimelineDay,resourceTimelineThreeDays,timeGridWeek,dayGridMonth'
  },
  buttons: {
    promptResource: {
      text: '+ room',
      click: function() {
        var title = prompt('Room name');
        if (title) {
          calendar.addResource({ title: title });
        }
      }
    },
    resourceTimelineThreeDays: {
      text: '3 days',
    }
  },
  initialView: 'resourceTimelineDay',
  views: {
    resourceTimelineThreeDays: {
      type: 'resourceTimeline',
      duration: { days: 3 },
    }
  },
  resourceColumnHeaderContent: 'Rooms',
  resourceCellDidMount: function(info) {
    var resource = info.resource;

    info.el.addEventListener('click', function() {
      if (confirm('Are you sure you want to delete ' + resource.title + '?')) {
        resource.remove();
      }
    });
  },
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
    { id: 'z', title: 'Auditorium Z' }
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
  <div class="example ex-resource-add-remove">
    <p>
      HINT: click on a resource to delete it.
    </p>

    <FullCalendar class="calendar" @options={{options}} @ref={{setCalendar}} />
  </div>
</template>
