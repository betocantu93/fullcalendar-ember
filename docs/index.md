---
layout: home

hero:
  name: fullcalendar-ember
  text: FullCalendar for Ember
  tagline: The <FullCalendar> component for FullCalendar 7. Options as args, content as named blocks or components, tracked data that just updates.
  actions:
    - theme: brand
      text: Get started
      link: /guide/getting-started
    - theme: alt
      text: Examples
      link: /examples/

features:
  - title: Named blocks for every slot
    details: eventContent, dayHeaderContent, slotHeaderContent, resourceCellContent and the other 20 content options render Glimmer blocks or components into FullCalendar's own DOM, with teardown.
  - title: Tracked data in, minimal updates out
    details: Options are diffed like the Angular adapter does; events in tracked arrays update in place, and only changed options reach resetOptions.
  - title: Parity with the official adapters
    details: 81 of the React, Vue and Angular adapters' tests are ported with the same names, and all 43 upstream examples run in Ember.
---

<EmberDemo name="custom-rendering" />
