// Ember addition: every way to inject content, side by side.
// - named blocks (`<:eventContent as |arg|>`), the Ember counterpart of Vue slots / Angular templates
// - a component given as an option (`@dayHeaderContent={{DayHeader}}`), receiving `@arg` (rendered
//   with Ember's renderComponent; see the component-content example for more)
// - a function returning a component per call (`@moreLinkContent`)
// - vanilla content (`{ html }`), which FullCalendar renders itself
// Block content reads tracked state from the surrounding component, so toggling "compact" re-renders
// every event in place without touching the calendar.
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { on } from '@ember/modifier';
import type { TOC } from '@ember/component/template-only';
import FullCalendar, {
  type CalendarOptions,
  type DayHeaderInfo,
  type MoreLinkInfo,
} from 'fullcalendar-ember';
import { plugins } from 'fullcalendar-ember/all';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';
import 'fullcalendar-ember/skeleton.css';
import 'fullcalendar-ember/themes/classic/theme.css';
import 'fullcalendar-ember/themes/classic/palette.css';
import './custom-rendering.css';

const DayHeader: TOC<{ Args: { arg: DayHeaderInfo } }> = <template>
  <span class="cr-day-header">{{@arg.text}}</span>
</template>;

const MoreLink: TOC<{ Args: { arg: MoreLinkInfo } }> = <template>
  <span class="cr-more">+{{@arg.num}} more…</span>
</template>;

const ManyMore: TOC<{ Args: { arg: MoreLinkInfo } }> = <template>
  <strong class="cr-more cr-more-many">{{@arg.num}} hidden!</strong>
</template>;

export default class CustomRendering extends Component {
  @tracked compact = false;

  options: CalendarOptions = {
    plugins: [...plugins, classicThemePlugin],
    initialDate: '2023-01-12',
    headerToolbar: {
      left: 'prev,next today',
      center: 'title',
      right: 'dayGridMonth,timeGridWeek,listWeek',
    },
    dayMaxEvents: 2,
    nowIndicator: true,
    dayCellTopContent: (arg) => ({ html: `<em class="cr-day-number">${arg.text}</em>` }),
    events: [
      { title: 'All Day Event', start: '2023-01-01', extendedProps: { emoji: '📅' } },
      { title: 'Long Event', start: '2023-01-07', end: '2023-01-10', extendedProps: { emoji: '🏕️' } },
      { title: 'Conference', start: '2023-01-11', end: '2023-01-13', extendedProps: { emoji: '🎤' } },
      { title: 'Meeting', start: '2023-01-12T10:30:00', end: '2023-01-12T12:30:00', extendedProps: { emoji: '🤝' } },
      { title: 'Lunch', start: '2023-01-12T12:00:00', extendedProps: { emoji: '🥪' } },
      { title: 'Happy Hour', start: '2023-01-12T17:30:00', extendedProps: { emoji: '🍻' } },
      { title: 'Dinner', start: '2023-01-12T20:00:00', extendedProps: { emoji: '🍝' } },
      { title: 'Birthday Party', start: '2023-01-13T07:00:00', extendedProps: { emoji: '🎂' } },
    ],
  };

  dayHeaderContent = DayHeader;
  moreLinkContent = (arg: MoreLinkInfo) => (arg.num > 2 ? ManyMore : MoreLink);

  toggleCompact = () => {
    this.compact = !this.compact;
  };

  <template>
    <div class="example ex-custom-rendering">
      <div class="toolbar">
        <label>
          <input type="checkbox" checked={{this.compact}} {{on "change" this.toggleCompact}} />
          compact events (re-renders every event block in place)
        </label>
      </div>
      <FullCalendar
        class="calendar"
        @options={{this.options}}
        @dayHeaderContent={{this.dayHeaderContent}}
        @moreLinkContent={{this.moreLinkContent}}
      >
        <:eventContent as |arg|>
          <div class="cr-event">
            <span class="cr-emoji">{{arg.event.extendedProps.emoji}}</span>
            {{#unless this.compact}}
              {{#if arg.timeText}}<b>{{arg.timeText}}</b>{{/if}}
              <i>{{arg.event.title}}</i>
            {{/unless}}
          </div>
        </:eventContent>
        <:noEventsContent>
          <p class="cr-empty">Nothing planned. Enjoy the quiet.</p>
        </:noEventsContent>
      </FullCalendar>
    </div>
  </template>
}
