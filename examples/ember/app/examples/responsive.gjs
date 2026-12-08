// Port of fullcalendar-workspace standard/packages/vanilla/examples/responsive.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './responsive.css';

const options = {
  plugins: [...plugins, classicThemePlugin],
  initialDate: '2023-01-12',
  initialView: 'multiMonthYear',
  nowIndicator: true,
  headerToolbar: {
    left: 'prevYear,prev,next,nextYear today',
    center: 'title',
    right: 'multiMonthYear,dayGridMonth,timeGridWeek,timeGridDay,listWeek'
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
  <div class="example ex-responsive">
    <FullCalendar class="calendar" @options={{options}} />
  </div>
</template>
