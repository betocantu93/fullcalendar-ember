// Ember versions fullcalendar-ember is tested against (DESIGN.md, section 4). The floor is 6.4 LTS.
// The addon itself uses nothing newer than 5.x APIs (no 7.1 template keywords, no reactive
// collections), but before 6.x `@glimmer/tracking` is a separate package that the tests' tracked
// collections (tracked-built-ins) can't resolve under Embroider, so 5.x is not tested.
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
    scenario('ember-lts-6.4', '~6.4.0'),
    scenario('ember-lts-6.8', '~6.8.0'),
    scenario('ember-lts-6.12', '~6.12.0'),
    scenario('ember-latest', 'latest'),
    scenario('ember-beta', 'beta'),
  ],
};
