import { expect, test } from '@playwright/test';
import { collectErrors } from './helpers.ts';
import { readdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

// Every example in examples/ember/app/examples loads, renders a calendar, and logs no errors.
const examplesDir = fileURLToPath(new URL('../../../examples/ember/app/examples', import.meta.url));
const names = readdirSync(examplesDir)
  .filter((f) => /\.g[jt]s$/.test(f))
  .map((f) => f.replace(/\.g[jt]s$/, ''))
  .sort();

for (const name of names) {
  test(`example ${name} renders`, async ({ page }) => {
    const errors = collectErrors(page);
    await page.goto(`/examples/${name}`);
    const calendars = page.locator(`.ex-${name} .calendar, .ex-${name} [data-calendar]`);
    await expect(calendars.first()).toBeVisible();
    // a rendered calendar has a toolbar or a grid of cells
    await expect(calendars.first().locator('[role="grid"], [role="table"], [role="toolbar"], [role="list"]').first()).toBeVisible();
    expect(errors).toEqual([]);
  });
}
