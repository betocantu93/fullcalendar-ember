// Ember versions fullcalendar-ember is tested against (DESIGN.md, section 4). The floor is 6.12.1:
// components render with Ember's renderComponent (@ember/renderer), public since 6.8 but only
// reliable from 6.12.1 (6.8-6.11 crash destroying a rendered root; 6.12.0 misses some updates).
const scenario = (name, version, extra = {}) => ({
  name,
  npm: {
    devDependencies: {
      'ember-source': `npm:ember-source@${version}`,
      ...extra,
    },
  },
});

export default {
  scenarios: [
    scenario('ember-lts-6.12', '~6.12.1'),
    scenario('ember-latest', 'latest'),
    scenario('ember-beta', 'beta'),
  ],
};
