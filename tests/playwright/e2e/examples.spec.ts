import { expect, test, type Page } from '@playwright/test';
import { readdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

// Every example in examples/ember/app/examples loads, renders a calendar, and logs no errors.
const examplesDir = fileURLToPath(new URL('../../../examples/ember/app/examples', import.meta.url));
const names = readdirSync(examplesDir)
  .filter((f) => /\.g[jt]s$/.test(f))
  .map((f) => f.replace(/\.g[jt]s$/, ''))
  .sort();

export function collectErrors(page: Page): string[] {
  const errors: string[] = [];
  page.on('pageerror', (e) => {
    if (!e.message.startsWith('ResizeObserver loop')) errors.push(e.message);
  });
  page.on('console', (m) => {
    if (m.type() === 'error' && !m.text().startsWith('ResizeObserver loop')) errors.push(m.text());
  });
  return errors;
}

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
