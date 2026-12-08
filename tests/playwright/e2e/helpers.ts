import type { Page } from '@playwright/test';

/** Page errors and console errors, minus Chrome's benign ResizeObserver loop notice. */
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

