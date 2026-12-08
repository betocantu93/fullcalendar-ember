import type { PluginInput } from 'fullcalendar';
import interactionPlugin from 'fullcalendar/interaction';
import dayGridPlugin from 'fullcalendar/daygrid';
import timeGridPlugin from 'fullcalendar/timegrid';
import listPlugin from 'fullcalendar/list';
import multiMonthPlugin from 'fullcalendar/multimonth';

/**
 * Every standard plugin, like `plugins` from `@fullcalendar/vue3/all`. Spread it into the `plugins`
 * option: `plugins: [...plugins, classicThemePlugin]`.
 */
export const plugins: PluginInput[] = [
  interactionPlugin,
  dayGridPlugin,
  timeGridPlugin,
  listPlugin,
  multiMonthPlugin,
];
export default plugins;
