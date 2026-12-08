import { modifier } from 'ember-modifier';
import { Draggable } from 'fullcalendar-ember/interaction';

/**
 * `<div {{draggable itemSelector=".fc-event" eventData=this.eventData}}>`: makes the element (or its
 * matching children) draggable onto a calendar, with FullCalendar's `Draggable`. Upstream's
 * examples do `new FullCalendar.Draggable(containerEl, settings)` once on DOMContentLoaded; a
 * modifier does the same when the element is inserted, and `destroy()`s it when it is removed.
 */
export const draggable = modifier((element, _positional, settings) => {
  const instance = new Draggable(element, settings);
  return () => instance.destroy();
});
