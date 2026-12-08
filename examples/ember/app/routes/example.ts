import Route from '@ember/routing/route';
import { EXAMPLES } from '#app/catalog.ts';

export default class ExampleRoute extends Route {
  async model({ name }: { name: string }) {
    const load = EXAMPLES[name];
    if (!load) {
      throw new Error(`No example named "${name}"`);
    }
    return { name, component: (await load()).default };
  }
}
