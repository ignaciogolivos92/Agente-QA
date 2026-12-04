import { test, expect } from '@playwright/test';
import { abrirPantalla } from '../../comun';

// Humo de regresión de la plataforma VcM con la sesión guardada (cuenta de pruebas, rol Registrador). Solo lectura.
// Fuente: conocimiento/usm/pantallas-y-flujos.md y endpoints.md (observado 2026-12-01).

// El login es con cuenta USM (Entra ID): si la sesión venció, termina en login.microsoftonline.com.
const esLogin = (url: URL) => url.host === 'login.microsoftonline.com' || url.pathname.startsWith('/auth/login');

test('Humo USM — inicio carga con sesión', async ({ page }) => {
  await abrirPantalla(page, '/', esLogin);
});

test('Humo USM — /backend/auth/me responde con el usuario conectado', async ({ page }) => {
  await page.goto('/');
  const r = await page.request.get('/backend/auth/me');
  expect(r.status(), 'Sin sesión válida: corre npm run login:usm').toBe(200);
});
