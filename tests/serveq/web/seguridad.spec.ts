import { test, expect } from '@playwright/test';

// Hallazgo H1 (entregables/serveq/informe-exploracion-serveq_2026-11-25.docx; conocimiento/serveq/endpoints.md):
// GET /api/v1/users/user devuelve el hash de la contraseña del usuario conectado.
// El test revisa solo los NOMBRES de los campos: nunca imprime ni guarda sus valores.
test('H1 /api/v1/users/user no expone la contraseña', async ({ page }) => {
  test.fail(true, 'H1: la respuesta incluye el campo password (hash). Quitar test.fail cuando lo corrijan.');

  const respuesta = page.waitForResponse((r) => new URL(r.url()).pathname.endsWith('/api/v1/users/user'));
  await page.goto('/home');
  const r = await respuesta;
  expect(r.status()).toBe(200);

  const cuerpo = await r.json();
  const campos = (o: unknown, prefijo = ''): string[] =>
    o && typeof o === 'object'
      ? Object.entries(o as Record<string, unknown>).flatMap(([k, v]) => [prefijo + k, ...campos(v, `${prefijo}${k}.`)])
      : [];
  const sensibles = campos(cuerpo).filter((c) => /pass(word)?|hash|secret|token/i.test(c));
  expect(sensibles, 'Campos sensibles en la respuesta (solo nombres)').toEqual([]);
});
