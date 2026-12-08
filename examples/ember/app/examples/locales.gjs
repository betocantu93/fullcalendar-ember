// Port of fullcalendar-workspace standard/packages/vanilla/examples/locales.html
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import FullCalendar from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import allLocales from 'fullcalendar-ember/locales-all';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './locales.css';

const initialLocaleCode = 'en';

export default class Locales extends Component {
  @tracked locale = initialLocaleCode;
  @tracked localeCodes = [];

  // build the locale selector's options once the calendar exists
  setCalendar = (fullCalendar) => {
    this.localeCodes = fullCalendar ? fullCalendar.getApi().getAvailableLocaleCodes() : [];
  };

  // when the selected option changes, dynamically change the calendar option
  changeLocale = (event) => {
    if (event.target.value) {
      this.locale = event.target.value;
    }
  };

  options = {
    plugins: [...plugins, classicThemePlugin],
    locales: allLocales,
    headerToolbar: {
      left: 'prev,next today',
      center: 'title',
      right: 'dayGridMonth,timeGridWeek,timeGridDay,listMonth,multiMonthYear'
    },
    buttons: {
      prev: { icon: false },
      next: { icon: false },
    },
    initialDate: '2020-09-12',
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
    <div class="example ex-locales">
      <div id="top">
        Locales:
        <select id="locale-selector" {{on "change" this.changeLocale}}>
          {{#each this.localeCodes as |localeCode|}}
            <option value={{localeCode}} selected={{if (eq localeCode this.locale) true false}}>{{localeCode}}</option>
          {{/each}}
        </select>
      </div>

      <FullCalendar class="calendar" @options={{this.options}} @locale={{this.locale}} @ref={{this.setCalendar}} />
    </div>
  </template>
}

function eq(a, b) {
  return a === b;
}
