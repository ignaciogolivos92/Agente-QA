import { defineConfig, devices } from '@playwright/test';
import 'dotenv/config';

// Las URL y credenciales vienen de .env (ver .env.example).
export default defineConfig({
  reporter: [['html', { open: 'never' }], ['list']],
  use: {
    screenshot: 'on',
    trace: 'retain-on-failure',
    video: 'retain-on-failure',
  },
  projects: [
    {
      name: 'web',
      testDir: './tests/web',
      use: { ...devices['Desktop Chrome'], baseURL: process.env.WEB_URL },
    },
    {
      name: 'api',
      testDir: './tests/api',
      use: { baseURL: process.env.API_URL },
    },
  ],
});
