// Port of fullcalendar-workspace standard/packages/vanilla/examples/external-dragging-2cals.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './external-dragging-2cals.css';

const srcOptions = {
  plugins: [...plugins, classicThemePlugin],
  headerToolbar: {
    start: 'title',
    end: 'today prev,next',
  },
  editable: true,
  initialDate: '2023-01-12',
  events: [
    {
      title: 'event1',
      start: '2023-01-11T10:00:00',
      end: '2023-01-11T16:00:00'
    },
    {
      title: 'event2',
      start: '2023-01-13T10:00:00',
      end: '2023-01-13T16:00:00'
    }
  ],
  eventLeave: function(info) {
    console.log('event left!', info.event);
  }
};

const destOptions = {
  plugins: [...plugins, classicThemePlugin],
  headerToolbar: {
    start: 'title',
    end: 'today prev,next',
  },
  initialDate: '2023-01-12',
  editable: true,
  droppable: true, // will let it receive events!
  eventReceive: function(info) {
    console.log('event received!', info.event);
  }
};

<template>
  <div class="example ex-external-dragging-2cals">
    <FullCalendar id="source-calendar" data-calendar @options={{srcOptions}} />
    <FullCalendar id="destination-calendar" data-calendar @options={{destOptions}} />
  </div>
</template>
