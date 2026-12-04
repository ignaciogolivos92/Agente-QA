import { test, expect } from '@playwright/test';

// Endpoints públicos de salud del backend VcM (conocimiento/usm/conocimiento.md, Ambientes:
// "/healthz y /readyz 200 (versión 1.0.0)", observado 2026-12-01). No necesitan sesión.
for (const ruta of ['/healthz', '/readyz']) {
  test(`Salud USM — GET ${ruta} responde 200`, async ({ request }) => {
    const r = await request.get(ruta);
    expect(r.status()).toBe(200);
  });
}
