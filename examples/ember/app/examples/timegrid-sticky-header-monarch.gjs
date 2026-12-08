// Port of fullcalendar-workspace premium/packages/vanilla-scheduler/examples/timegrid-sticky-header-monarch.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import monarchThemePlugin from 'fullcalendar-ember/themes/monarch';
import { plugins as schedulerPlugins } from 'fullcalendar-scheduler/all';
import { SCHEDULER_LICENSE_KEY } from '../lib/license.js';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/monarch/theme.css';
import 'fullcalendar-ember/themes/monarch/palettes/purple.css';
import './timegrid-sticky-header-monarch.css';

const options = {
  plugins: [...plugins, ...schedulerPlugins, monarchThemePlugin],
  schedulerLicenseKey: SCHEDULER_LICENSE_KEY,
  height: 'auto', // enough to active sticky headers
  dayMinWidth: 200,

  slotDuration: '00:05:00',
  initialDate: '2023-01-12',
  initialView: 'timeGridWeek',
  nowIndicator: true,
  headerToolbar: {
    left: 'prev,next today',
    center: 'title',
    right: 'dayGridMonth,timeGridWeek,timeGridDay,listWeek'
  },
  navLinks: true, // can click day/week names to navigate views
  editable: true,
  selectable: true,
  selectMirror: true,
  dayMaxEvents: true, // allow "more" link when too many events
  events: [
    {
      title: 'All Day Event',
      start: '2023-01-01',
    },
    {
      title: 'Long Event',
      start: '2023-01-07',
      end: '2023-01-10'
    },
    {
      groupId: 999,
      title: 'Repeating Event',
      start: '2023-01-09T16:00:00'
    },
    {
      groupId: 999,
      title: 'Repeating Event',
      start: '2023-01-16T16:00:00'
    },
    {
      title: 'Conference',
      start: '2023-01-11',
      end: '2023-01-13'
    },
    {
      title: 'Meeting',
      start: '2023-01-12T10:30:00',
      end: '2023-01-12T12:30:00'
    },
    {
      title: 'Lunch',
      start: '2023-01-12T12:00:00'
    },
    {
      title: 'Meeting',
      start: '2023-01-12T14:30:00'
    },
    {
      title: 'Happy Hour',
      start: '2023-01-12T17:30:00'
    },
    {
      title: 'Dinner',
      start: '2023-01-12T20:00:00'
    },
    {
      title: 'Birthday Party',
      start: '2023-01-13T07:00:00'
    },
    {
      title: 'Click for Google',
      url: 'http://google.com/',
      start: '2023-01-28'
    }
  ]
};

<template>
  <div class="example ex-timegrid-sticky-header-monarch">
    <p style='margin-bottom: 5em'>
      Demo for sticky header. Also, the bottom scrollbars stick.
    </p>

    <FullCalendar class="calendar" @options={{options}} />

    <p style='margin-top: 5em'>
      Cool, right?
    </p>
  </div>
</template>
