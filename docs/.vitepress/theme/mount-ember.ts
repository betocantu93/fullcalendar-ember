/**
 * The bridge between VitePress (Vue) and Ember: everything that touches Ember at runtime lives here
 * and in the example components, and is only ever loaded in the browser (see EmberMount.vue).
 *
 * `renderComponent` (public in `@ember/renderer`) renders a component into an element with no
 * Application, router or resolver: `renderComponent(component, { into, owner? })`. Its default
 * owner is a fresh `{}`; ember-source keeps one renderer per owner, so all demos share one
 * plain-object owner. fullcalendar-ember looks up nothing from the owner, so that is enough.
 */
import { renderComponent } from '@ember/renderer';

const owner = {};

export function mount(component: object, into: Element): { destroy(): void } {
  return renderComponent(component, { into, owner });
}
