---
description: "Use FullCalendar Premium (scheduler) plugins with fullcalendar-ember, and how license keys work in these docs."
---

# Premium plugins

FullCalendar Premium (resource timeline, resource time grid/day grid, timeline, adaptive, scrollgrid)
is **commercial software**, separate from FullCalendar's MIT-licensed standard plugins and from this
package. It is tri-licensed: a commercial license, Creative Commons Non-Commercial No-Derivatives, or
AGPLv3. Read [fullcalendar.io/license](https://fullcalendar.io/license) before using it.

fullcalendar-ember does not include it. Install it yourself, at the same version as `fullcalendar`:

```sh
pnpm add fullcalendar-scheduler
```

and import plugins from it directly (the Vue and Angular "scheduler" packages are only re-exports of
these modules):

```gts
import FullCalendar from 'fullcalendar-ember';
import resourceTimelinePlugin from 'fullcalendar-scheduler/resource-timeline';

const options = {
  plugins: [resourceTimelinePlugin],
  schedulerLicenseKey: 'YOUR-LICENSE-KEY',
  initialView: 'resourceTimelineDay',
  resources: [{ id: 'a', title: 'Room A' }],
};

<template>
  <FullCalendar @options={{options}}>
    <:resourceCellContent as |arg|><b>{{arg.resource.title}}</b></:resourceCellContent>
  </FullCalendar>
</template>
```

## License key used in these docs

No license key is stored in this repository. The premium examples on this site, the examples app and
the tests use FullCalendar's **public evaluation key**, `CC-Attribution-NonCommercial-NoDerivatives`,
the same one FullCalendar's own adapter tests use. That key means "I use FullCalendar Premium under the
Creative Commons Non-Commercial No-Derivatives license"; it is not valid for commercial use. For
production, buy a license and pass your own key in
[`schedulerLicenseKey`](https://fullcalendar.io/docs/schedulerLicenseKey). (Open-source projects
under AGPL can use `AGPL-My-Frontend-And-Backend-Are-Open-Source`.)
