// Port of fullcalendar-workspace standard/packages/vanilla/examples/locales-es.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import esLocale from 'fullcalendar-ember/locales/es';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './locales-es.css';

const options = {
  plugins: [...plugins, classicThemePlugin],
  locales: [esLocale],
  headerToolbar: {
    left: 'prev,next today',
    center: 'title',
    right: 'dayGridMonth,timeGridWeek,timeGridDay'
  },
  initialDate: '2020-09-12',
  locale: 'es',
  buttons: {
    prev: { icon: false },
    next: { icon: false },
  },
  weekNumbers: true,
  navLinks: true, // can click day/week names to navigate views
  editable: true,
  dayMaxEvents: true, // allow "more" link when too many events
  events: [
    {
      title: 'All Day Event',
      start: '2020-09-01'
    },
    {
      title: 'Long Event',
      start: '2020-09-07',
      end: '2020-09-10'
    },
    {
      groupId: 999,
      title: 'Repeating Event',
      start: '2020-09-09T16:00:00'
    },
    {
      groupId: 999,
      title: 'Repeating Event',
      start: '2020-09-16T16:00:00'
    },
    {
      title: 'Conference',
      start: '2020-09-11',
      end: '2020-09-13'
    },
    {
      title: 'Meeting',
      start: '2020-09-12T10:30:00',
      end: '2020-09-12T12:30:00'
    },
    {
      title: 'Lunch',
      start: '2020-09-12T12:00:00'
    },
    {
      title: 'Meeting',
      start: '2020-09-12T14:30:00'
    },
    {
      title: 'Happy Hour',
      start: '2020-09-12T17:30:00'
    },
    {
      title: 'Dinner',
      start: '2020-09-12T20:00:00'
    },
    {
      title: 'Birthday Party',
      start: '2020-09-13T07:00:00'
    },
    {
      title: 'Click for Google',
      url: 'http://google.com/',
      start: '2020-09-28'
    }
  ]
};

<template>
  <div class="example ex-locales-es">
    <FullCalendar class="calendar" @options={{options}} />
  </div>
</template>
