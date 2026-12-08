import { tracked } from '@glimmer/tracking';
import { CalendarController } from 'fullcalendar';

class Revision {
  @tracked value = 0;
}

/**
 * A `CalendarController` whose reads are tracked, for building your own toolbar outside the
 * calendar: pass it as the `controller` option, then read `controller.view?.title` or
 * `controller.getButtonState().prev.isDisabled` in a template and call `controller.next()`.
 *
 * Port of `useCalendarController()` from `@fullcalendar/vue3`: every read consumes a revision that
 * FullCalendar bumps when the date or view changes.
 */
export function useCalendarController(): CalendarController {
  const revision = new Revision();
  const calendarController = new CalendarController(() => {
    revision.value++;
  });

  return new Proxy(calendarController, {
    get(target, prop, receiver) {
      void revision.value; // any tracked consumer that touches the controller depends on it

      let value = Reflect.get(target, prop, receiver) as unknown;

      // Bind methods so `this` stays correct
      if (typeof value === 'function') {
        value = (value as (...args: unknown[]) => unknown).bind(target);
      }

      if (prop === 'getButtonState') {
        const getButtonState = value as () => object;
        return () =>
          new Proxy(
            {},
            {
              get(_target, buttonProp, buttonReceiver) {
                void revision.value; // see above technique
                return Reflect.get(
                  getButtonState(),
                  buttonProp,
                  buttonReceiver,
                ) as unknown;
              },
            },
          );
      }

      return value;
    },
  });
}
