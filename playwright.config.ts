import fs from 'node:fs';
import { defineConfig, devices, type Project } from '@playwright/test';
import { APPS, envDe, sesionDe } from './tests/env';

// Un proyecto web y uno API por aplicación: agri-web, agri-api, usm-web, ...
// Las URL y credenciales salen de .env.<app> (ver .env.<app>.example).
// La sesión sale de .auth/<app>.json, que crea `npm run login:<app>` (login manual: AGRI y USM usan SSO).
//
// Los tests que crean, modifican o borran datos llevan la etiqueta @escritura y NO corren
// salvo que se pida con ESCRITURA=1 (regla de CLAUDE.md: confirmar antes de tocar datos).
const conEscritura = process.env.ESCRITURA === '1';

const proyectos: Project[] = APPS.flatMap((app) => {
  const env = envDe(app);
  const sesion = sesionDe(app);
  const storageState = fs.existsSync(sesion) ? sesion : undefined;
  return [
    {
      name: `${app}-web`,
      testDir: `./tests/${app}/web`,
      use: { ...devices['Desktop Chrome'], baseURL: env.WEB_URL, storageState },
    },
    {
      name: `${app}-api`,
      testDir: `./tests/${app}/api`,
      use: { baseURL: env.API_URL ?? env.WEB_URL, storageState },
    },
  ];
});

export default defineConfig({
  reporter: [['html', { open: 'never' }], ['list']],
  grepInvert: conEscritura ? undefined : /@escritura/,
  use: {
    screenshot: 'on',
    trace: 'retain-on-failure',
    video: 'retain-on-failure',
  },
  projects: proyectos,
});
