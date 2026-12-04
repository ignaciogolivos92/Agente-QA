import { test } from '@playwright/test';
import { abrirPantalla } from '../../comun';

// Humo de regresión: las pantallas de los módulos que ya probamos cargan con la sesión guardada.
// Rutas: conocimiento/agri/pantallas-y-flujos.md (menú real del ambiente, 2026-12-01). Solo lectura.
const pantallas: [string, string][] = [
  ['Egresos y recepciones', '/invoices'],
  ['Órdenes de compra', '/purchase_orders'],
  ['Reporte de pagos', '/payments'],
  ['Solicitudes de cotización', '/quotations_request'],
  ['Guía de entrada', '/goods_receipts'],
  ['Guía de consumo', '/goods_issues'],
  ['Reporte de consumo de productos', '/product_consumption_report'],
  ['Faenas', '/tasks'],
  ['Tarja diaria', '/tasks_creation'],
];

// El login de AGRI redirige al SSO accounts.agri.cl (conocimiento/agri/conocimiento.md, Ambientes).
const esLogin = (url: URL) => url.host === 'accounts.agri.cl' || url.pathname.includes('sign_in');

for (const [nombre, ruta] of pantallas) {
  test(`Humo AGRI — ${nombre} (${ruta}) carga`, async ({ page }) => {
    await abrirPantalla(page, ruta, esLogin);
  });
}
