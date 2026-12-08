import { LinkTo } from '@ember/routing';
import { EXAMPLE_NAMES } from '#app/catalog.ts';

<template>
  <nav class="examples-nav">
    <strong>fullcalendar-ember examples</strong>
    {{#each EXAMPLE_NAMES as |name|}}
      <LinkTo @route="example" @model={{name}}>{{name}}</LinkTo>
    {{/each}}
  </nav>
  <main class="examples-main">{{outlet}}</main>
</template>
