import { expect, test, type Page, type Response } from '@playwright/test';

/**
 * Abre una ruta y comprueba que la app la muestra:
 * - no termina en la pantalla de login (sesión vencida: correr `npm run login:<app>`),
 * - ninguna respuesta del propio sitio durante la carga es un error 5xx.
 */
export async function abrirPantalla(page: Page, ruta: string, esLogin: (url: URL) => boolean) {
  const host = new URL(ruta, test.info().project.use.baseURL).host;
  const errores: string[] = [];
  const registrar = (r: Response) => {
    const url = new URL(r.url());
    if (r.status() >= 500 && url.host === host) errores.push(`${r.status()} ${r.request().method()} ${url.pathname}`);
  };
  page.on('response', registrar);
  await page.goto(ruta);
  await page.waitForLoadState('networkidle');
  page.off('response', registrar);

  expect(esLogin(new URL(page.url())), `Terminó en el login (${page.url()}): la sesión venció, corre npm run login:<app>`).toBe(false);
  expect(errores, 'Respuestas 5xx del sitio durante la carga').toEqual([]);
}
