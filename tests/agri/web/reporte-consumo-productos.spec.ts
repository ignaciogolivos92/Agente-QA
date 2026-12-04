import { test, expect } from '@playwright/test';

// Reporte de consumo de productos (/product_consumption_report). Solo lectura.
// Casos: conocimiento/agri/casos.csv (CP-RCP-*), log evidencias/agri/2026-12-01/agri-RCP-log-ejecucion_2026-12-01.md.
const ruta = '/product_consumption_report';
const esRespuestaReporte = (url: string) => new URL(url).pathname.includes('product_consumption_report');

test('CP-RCP-01 Carga inicial del reporte', async ({ page }) => {
  const respuesta = page.waitForResponse((r) => esRespuestaReporte(r.url()) && r.request().method() === 'GET');
  await page.goto(ruta);
  expect((await respuesta).status(), 'La carga inicial del reporte respondió con error').toBe(200);

  // Columnas observadas el 2026-12-01 (captura agri-RCP-01).
  for (const columna of ['Producto', 'Centro de costo', 'Ítem de gasto', 'Actividad', 'Cantidad', 'Precio U.', 'Total']) {
    await expect(page.getByRole('columnheader', { name: columna, exact: true })).toBeVisible();
  }
});

test('CP-RCP-02 Buscar con todos los centros de costo (opción por defecto)', async ({ page }) => {
  // Fallo conocido BUG-RCP-01: con los 521 CC seleccionados la URL supera ~14.700 caracteres y el
  // servidor responde 400; la tabla muestra "Total 0" sin aviso. Este test pasa a "inesperadamente
  // aprobado" cuando lo corrijan: entonces quitar test.fail y marcar el caso en casos.csv.
  test.fail(true, 'BUG-RCP-01: buscar con todos los CC responde 400 sin aviso');

  await page.goto(ruta);
  await page.waitForLoadState('networkidle');
  const respuesta = page.waitForResponse((r) => esRespuestaReporte(r.url()) && r.request().method() === 'GET');
  await page.getByRole('button', { name: 'Buscar', exact: true }).click();
  expect((await respuesta).status(), 'Buscar con todos los CC').toBeLessThan(400);
});
