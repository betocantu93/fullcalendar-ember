# Release process

Only `packages/fullcalendar-ember` is published (npm: `fullcalendar-ember`). Every other workspace
package (`docs`, `ember-examples`, `playwright`) is private.

## How to release

1. Bump `version` in `packages/fullcalendar-ember/package.json` and push to `main`.
2. When CI passes on that commit, `.github/workflows/publish.yml` sees the version is not on npm yet,
   stages it on npm with provenance, and creates the `v<version>` tag and GitHub release (notes
   generated from the commits).
3. Approve the staged version: npmjs.com → Staged Packages → Approve, or from a terminal
   `npm stage list fullcalendar-ember` then `npm stage approve <stage-id>` (asks for 2FA). Until then
   `latest` stays on the previous version.

Pushes that don't change the version publish nothing. To retry a failed publish, run the Publish
workflow by hand (Actions → Publish → Run workflow).

## One-time setup (maintainer)

1. **npm trusted publisher.** The name `fullcalendar-ember` is free on npm (checked 2026-12-08). On
   npmjs.com add a trusted publisher for `fullcalendar-ember` → GitHub Actions: repository
   `betocantu93/fullcalendar-ember`, workflow `publish.yml`, environment `release`, permission: stage
   publish (same setup as ember-xyflow). If npm won't configure one before the package exists, publish
   0.1.0 once by hand (`cd packages/fullcalendar-ember && pnpm build && npm publish --access public`,
   with 2FA) and add the trusted publisher after.
2. **GitHub environment.** Settings → Environments → New environment `release` (optionally require
   your approval). The job declares `environment: release`; it must match the trusted publisher.
3. **GitHub Pages (docs).** Settings → Pages → Source: GitHub Actions. The `Docs` workflow deploys
   `docs/.vitepress/dist` on every push to `main`, at https://betocantu93.github.io/fullcalendar-ember/.

## Keeping up with FullCalendar

- The addon depends on `fullcalendar ~7.1.5` (it uses `CustomRenderingStore` from
  `fullcalendar/protected-api`, which can change in a minor). For a new FullCalendar minor: bump the
  range in `packages/fullcalendar-ember/package.json` (and `fullcalendar-scheduler` in the peer and dev
  dependencies), run the tests, then re-check parity against the new upstream:
  - update `commit`/`version` in `tests/UPSTREAM.json`, diff upstream's adapter tests
    (`standard/packages/{react,vue3,angular}`, `premium/packages/*-scheduler`) and examples, port what
    changed, `node scripts/parity.mjs`;
  - `node scripts/port-examples.mjs <fullcalendar-workspace checkout> --force` regenerates the
    mechanically ported examples (hand-ported ones are listed as "manual" and left alone).

## Checks

```sh
pnpm --filter fullcalendar-ember lint            # eslint, prettier, ember-tsc, publint
pnpm --filter fullcalendar-ember lint:treeshake  # unused plugins stay out of a consumer bundle
pnpm test                                        # QUnit (ported adapter tests)
pnpm dlx @embroider/try apply ember-lts-6.12 --cwd packages/fullcalendar-ember   # one Ember version locally
pnpm test:e2e                                    # Playwright on the examples app
node scripts/parity.mjs --check
```
