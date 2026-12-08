// Port of fullcalendar-workspace standard/packages/vanilla/examples/month-view-monarch.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import monarchThemePlugin from 'fullcalendar-ember/themes/monarch';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/monarch/theme.css';
import 'fullcalendar-ember/themes/monarch/palettes/purple.css';
import './month-view-monarch.css';

const options = {
  plugins: [...plugins, monarchThemePlugin],
  initialDate: '2023-01-12',
  editable: true,
  selectable: true,
  businessHours: true,
  dayMaxEvents: true, // allow "more" link when too many events
  headerToolbar: {
    start: 'title',
    end: 'today prev,next',
  },
  events: [
    {
      title: 'All Day Event',
      start: '2023-01-01'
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
  <div class="example ex-month-view-monarch">
    <FullCalendar class="calendar" @options={{options}} />
  </div>
</template>
