import type { TOC } from '@ember/component/template-only';

// Port of vue3/tests/DynamicEvent.vue
const DynamicEvent: TOC<{ Args: { event: { title: string } } }> = <template>
  <div class="dynamic-event">
    <strong>Event:</strong>
    {{@event.title}}
  </div>
</template>;

export default DynamicEvent;
