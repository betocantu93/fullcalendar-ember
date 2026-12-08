import { expect, test } from '@playwright/test';
import { collectErrors } from './helpers.ts';

// Interactions on the ported examples: what each upstream page lets you do still works in Ember.

test('selectable: selecting days prompts for a title and adds the event', async ({ page }) => {
  const errors = collectErrors(page);
  await page.goto('/examples/selectable');
  page.on('dialog', (dialog) => dialog.accept('Ember event'));
  const from = page.locator('.ex-selectable [data-date="2023-01-17"]').first();
  const to = page.locator('.ex-selectable [data-date="2023-01-19"]').first();
  await from.hover();
  await page.mouse.down();
  await to.hover();
  await page.mouse.up();
  await expect(page.locator('.ex-selectable').getByText('Ember event')).toBeVisible();
  expect(errors).toEqual([]);
});

test('external-dragging-builtin: dropping an external event adds it and can remove the source', async ({ page }) => {
  const errors = collectErrors(page);
  await page.goto('/examples/external-dragging-builtin');
  await page.locator('#drop-remove').check();
  const source = page.locator('#external-events-list .fc-event').first();
  const target = page.locator('.ex-external-dragging-builtin .calendar [data-date]').nth(10);
  await source.hover();
  await page.mouse.down();
  await target.hover({ position: { x: 20, y: 40 } });
  await target.hover({ position: { x: 25, y: 45 } });
  await page.mouse.up();
  await expect(page.locator('.ex-external-dragging-builtin .calendar').getByText('My Event 1')).toBeVisible();
  await expect(page.locator('#external-events-list .fc-event')).toHaveCount(4);
  expect(errors).toEqual([]);
});

test('locales: the selector lists every locale and switching it relabels the calendar', async ({ page }) => {
  const errors = collectErrors(page);
  await page.goto('/examples/locales');
  const select = page.locator('#locale-selector');
  await expect(select.locator('option')).not.toHaveCount(0);
  expect(await select.locator('option').count()).toBeGreaterThan(50);
  await select.selectOption('es');
  await expect(page.locator('.ex-locales .calendar')).toContainText('septiembre');
  expect(errors).toEqual([]);
});

test('theming: switching themes swaps the theme classes', async ({ page }) => {
  const errors = collectErrors(page);
  await page.goto('/examples/theming');
  await expect(page.locator('.ex-theming [class*="fc-monarch-"]').first()).toBeVisible();
  await page.locator('.ex-theming select').selectOption('pulse');
  await expect(page.locator('.ex-theming [class*="fc-pulse-"]').first()).toBeVisible();
  await expect(page.locator('.ex-theming [class*="fc-monarch-"]')).toHaveCount(0);
  expect(errors).toEqual([]);
});

test('time-zones: changing the zone moves timed events', async ({ page }) => {
  const errors = collectErrors(page);
  await page.goto('/examples/time-zones');
  const select = page.locator('.ex-time-zones select');
  await select.selectOption('UTC');
  await expect(page.locator('.ex-time-zones').getByText('Standup (09:00 UTC)').locator('..')).toContainText('9');
  await select.selectOption('Asia/Tokyo');
  await expect(page.locator('.ex-time-zones').getByText('Standup (09:00 UTC)').locator('..')).toContainText('6');
  expect(errors).toEqual([]);
});

test('custom-rendering: blocks, components and functions render, and blocks react to state', async ({ page }) => {
  const errors = collectErrors(page);
  await page.goto('/examples/custom-rendering');
  const root = page.locator('.ex-custom-rendering');
  await expect(root.locator('.cr-day-header').first()).toBeVisible();
  await expect(root.locator('.cr-day-number').first()).toBeVisible();
  await expect(root.locator('.cr-more').first()).toBeVisible();
  await expect(root.locator('.cr-event i').first()).toBeVisible();
  await root.locator('input[type=checkbox]').check();
  await expect(root.locator('.cr-event i')).toHaveCount(0);
  await expect(root.locator('.cr-event .cr-emoji').first()).toBeVisible();
  expect(errors).toEqual([]);
});

test('demo-app: toggling weekends and the event list sidebar', async ({ page }) => {
  const errors = collectErrors(page);
  await page.goto('/examples/demo-app');
  await expect(page.locator('.demo-app-sidebar h2', { hasText: 'All Events (2)' })).toBeVisible();
  const headers = page.locator('.demo-app-calendar [role="columnheader"]');
  await expect(headers).toHaveCount(7);
  await page.locator('.demo-app-sidebar input[type=checkbox]').uncheck();
  await expect(headers).toHaveCount(5);
  expect(errors).toEqual([]);
});

test('timeline-selectable: the buttons select through the Calendar API', async ({ page }) => {
  const errors = collectErrors(page);
  const logs: string[] = [];
  page.on('console', (m) => logs.push(m.text()));
  await page.goto('/examples/timeline-selectable');
  await page.locator('#select-G').click();
  await expect.poll(() => logs.some((l) => l.startsWith('select callback') && l.endsWith(' g'))).toBe(true);
  expect(errors).toEqual([]);
});

test('component-content: components keep their own state and render per event type', async ({ page }) => {
  const errors = collectErrors(page);
  await page.goto('/examples/component-content');
  const root = page.locator('.ex-component-content');
  await expect(root.locator('.cc-all-day').first()).toContainText('Conference');
  await expect(root.locator('.cc-day-header').first()).toBeVisible();
  const meeting = root.locator('.cc-timed', { hasText: 'Meeting' });
  await meeting.locator('.cc-star').click();
  await expect(meeting).toHaveClass(/cc-starred/);
  await expect(meeting.locator('.cc-star')).toHaveText('★');
  expect(errors).toEqual([]);
});

test('hand-built-calendar: createContentRenderer components update through the Calendar API', async ({ page }) => {
  const errors = collectErrors(page);
  await page.goto('/examples/hand-built-calendar');
  const root = page.locator('.ex-hand-built-calendar');
  await expect(root.locator('.hb-event', { hasText: 'Conference' })).toBeVisible();
  await root.getByRole('button', { name: /Rename/ }).click();
  await expect(root.locator('.hb-event', { hasText: 'Meeting (moved online)' })).toBeVisible();
  expect(errors).toEqual([]);
});
