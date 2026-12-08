// Port of fullcalendar-workspace standard/packages/vanilla/examples/selectable.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './selectable.css';

// the Calendar API, for the callbacks below (upstream keeps it in a `calendar` variable)
let calendar;
const setCalendar = (fullCalendar) => {
  calendar = fullCalendar?.getApi();
};

const options = {
  plugins: [...plugins, classicThemePlugin],
  headerToolbar: {
    left: 'prev,next today',
    center: 'title',
    right: 'dayGridMonth,timeGridWeek,timeGridDay'
  },
  initialDate: '2023-01-12',
  navLinks: true, // can click day/week names to navigate views
  selectable: true,
  selectMirror: true,
  select: function(info) {
    var title = prompt('Event Title:');
    if (title) {
      calendar.addEvent({
        title: title,
        start: info.start,
        end: info.end,
        allDay: info.allDay
      })
    }
    calendar.unselect()
  },
  eventClick: function(info) {
    if (confirm('Are you sure you want to delete this event?')) {
      info.event.remove()
    }
  },
  editable: true,
  dayMaxEvents: true, // allow "more" link when too many events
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
  <div class="example ex-selectable">
    <FullCalendar class="calendar" @options={{options}} @ref={{setCalendar}} />
  </div>
</template>
