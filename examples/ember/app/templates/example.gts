import type { TOC } from '@ember/component/template-only';

const Example: TOC<{ Args: { model: { name: string; component: object } } }> = <template>
  {{#let @model.component as |ExampleComponent|}}
    {{! @glint-expect-error: the catalog holds components of every shape }}
    <ExampleComponent />
  {{/let}}
</template>;

export default Example;
