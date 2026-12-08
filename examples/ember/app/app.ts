import EmberApp from 'ember-strict-application-resolver';
import EmberRouter from '@ember/routing/router';

class Router extends EmberRouter {
  location = 'history';
  rootURL = import.meta.env.BASE_URL;
}

Router.map(function () {
  this.route('example', { path: '/examples/:name' });
});

export class App extends EmberApp {
  modules = {
    './router': Router,
    ...import.meta.glob('./routes/**/*', { eager: true }),
    ...import.meta.glob('./templates/**/*', { eager: true }),
  };
}
