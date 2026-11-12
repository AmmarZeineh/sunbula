import { defineConfig } from '@playwright/test';

/**
 * The dashboard's end-to-end run against the local Docker API (tool/run_e2e.sh starts it and
 * creates the throwaway owner admin). Uses the installed Google Chrome, so no browser download.
 */
export default defineConfig({
  testDir: 'e2e',
  timeout: 120_000,
  expect: { timeout: 10_000 },
  workers: 1,
  reporter: [['list']],
  use: {
    baseURL: 'http://localhost:5173',
    channel: 'chrome',
    locale: 'ar',
    timezoneId: 'Asia/Damascus',
    viewport: { width: 1280, height: 800 },
    trace: 'retain-on-failure',
  },
  webServer: {
    command: 'pnpm exec vite --port 5173 --strictPort',
    url: 'http://localhost:5173',
    reuseExistingServer: true,
  },
});
