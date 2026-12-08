import { module, test } from 'qunit';
import { setupRenderingTest } from 'ember-qunit';
import { render, settled } from '@ember/test-helpers';
import { tracked } from '@glimmer/tracking';
import FullCalendar from 'fullcalendar-ember';
import dayGridPlugin from 'fullcalendar-ember/daygrid';
import classicThemePlugin from 'fullcalendar-ember/themes/classic';

module('smoke', function (hooks) {
  setupRenderingTest(hooks);

  test('named block content', async function (assert) {
    class State {
      @tracked bold = false;
    }
    const state = new State();
    const options = {
      plugins: [classicThemePlugin, dayGridPlugin],
      initialDate: '2019-05-15',
      timeZone: 'UTC',
      eventClass: 'my-event',
      events: [{ title: 'event0', start: '2019-05-15' }],
    };
    await render(
      <template>
        <FullCalendar @options={{options}}>
          <:eventContent as |arg|>
            {{#if state.bold}}<b>{{arg.event.title}}</b>{{else}}<i>{{arg.event.title}}</i>{{/if}}
          </:eventContent>
        </FullCalendar>
      </template>,
    );
    console.log('HTML', document.querySelector('.my-event')?.outerHTML);
    assert.dom('.my-event i').hasText('event0');
    state.bold = true;
    await settled();
    assert.dom('.my-event b').hasText('event0');
  });
});
