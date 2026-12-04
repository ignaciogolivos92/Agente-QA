import { test } from '@playwright/test';
import { abrirPantalla } from '../../comun';

// Humo de regresión de ServeQ con la sesión guardada (rol Administrador). Solo lectura.
// Rutas: conocimiento/serveq/pantallas-y-flujos.md (exploración 2026-11-25).
const pantallas: [string, string][] = [
  ['Contratos', '/contracts/'],
  ['Servicios', '/home'],
  ['Cotizaciones', '/budgets/'],
  ['Documentos', '/documents/'],
  ['Dashboard Taller', '/workshop-dashboard/'],
  ['Historial Vehículos', '/vehicle-history/'],
  ['Estado de Avance', '/progress-status/'],
  ['Calendario', '/calendar/'],
  ['Dashboard Financiero', '/financial-dashboard/'],
];

// El login de ServeQ está en "/".
const esLogin = (url: URL) => url.pathname === '/';

for (const [nombre, ruta] of pantallas) {
  test(`Humo ServeQ — ${nombre} (${ruta}) carga`, async ({ page }) => {
    await abrirPantalla(page, ruta, esLogin);
  });
}
