// Port of fullcalendar-workspace standard/packages/vanilla/examples/list-sticky-header.html
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './list-sticky-header.css';

const options = {
  plugins: [...plugins, classicThemePlugin],
  height: 'auto',
  headerToolbar: {
    left: 'prev,next today',
    center: 'title',
    right: 'listMonth,listYear'
  },
  listText: false, // don't show "List" for each button, show the view duration
  initialView: 'listYear',
  initialDate: '2023-01-12',
  navLinks: true, // can click day/week names to navigate views
  editable: true,
  events: [
    {
      title: 'repeating event 1',
      daysOfWeek: [ 1, 2, 3 ],
      duration: '00:30'
    },
    {
      title: 'repeating event 2',
      daysOfWeek: [ 1, 2, 3 ],
      duration: '00:30'
    },
    {
      title: 'repeating event 3',
      daysOfWeek: [ 1, 2, 3 ],
      duration: '00:30'
    }
  ]
};

<template>
  <div class="example ex-list-sticky-header">
    <FullCalendar class="calendar" @options={{options}} />
  </div>
</template>
