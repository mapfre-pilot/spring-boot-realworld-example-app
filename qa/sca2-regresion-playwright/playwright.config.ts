import { defineConfig } from '@playwright/test';
import { authMode, baseURL } from './settings.ts';

export default defineConfig({
  testMatch: '*.spec.ts',
  workers: 1,
  forbidOnly: !!process.env.CI,
  timeout: 45_000,
  expect: { timeout: 15_000 },
  reporter: [
    ['list'],
    ['html', { open: 'never' }],
    ['junit', { outputFile: 'test-results/junit.xml' }],
  ],
  use: {
    baseURL,
    ...(authMode === 'sso' ? {
      channel: 'chrome',
      headless: false,
      ...(process.env.CHROME_EXECUTABLE ? { launchOptions: { executablePath: process.env.CHROME_EXECUTABLE } } : {}),
    } : {}),
    locale: 'es-ES',
    serviceWorkers: 'block',
    video: 'on',
  },
});
