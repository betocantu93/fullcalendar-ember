---
layout: home
title: fullcalendar-ember
description: "FullCalendar 7 for Ember. The <FullCalendar> component with named-block content injection, option diffing and tracked data, ported from the official React, Vue and Angular adapters."

hero:
  name: fullcalendar-ember
  text: FullCalendar for Ember
  tagline: The &lt;FullCalendar&gt; component for FullCalendar 7. Options as args, content as named blocks or components, tracked data that just updates.
  image:
    src: /hero.webp
    alt: A FullCalendar week view rendered by fullcalendar-ember, with colorful events drawn by a named block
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
    details: 81 of the React, Vue and Angular adapters' tests are ported with the same names; all 43 upstream examples and the 8 fullcalendar.io demos run in Ember.
---

<EmberDemo name="custom-rendering" />
