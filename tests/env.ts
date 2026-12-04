import fs from 'node:fs';
import path from 'node:path';
import dotenv from 'dotenv';

/** Aplicaciones que probamos. Cada una tiene su .env.<app> (ver .env.<app>.example). */
export const APPS = ['agri', 'usm', 'serveq'] as const;
export type App = (typeof APPS)[number];

export interface EnvApp {
  WEB_URL?: string;
  API_URL?: string;
  QA_USER?: string;
  QA_PASSWORD?: string;
  [clave: string]: string | undefined;
}

const raiz = path.resolve(__dirname, '..');

/**
 * Lee .env.<app>. Si no existe, usa .env (configuración antigua, una sola app).
 * No escribe nada en process.env: cada app queda con sus propias URL y credenciales.
 */
export function envDe(app: App): EnvApp {
  for (const archivo of [`.env.${app}`, '.env']) {
    const ruta = path.join(raiz, archivo);
    if (fs.existsSync(ruta)) return dotenv.parse(fs.readFileSync(ruta));
  }
  return {};
}

/** Archivo con la sesión guardada de la app (lo crea `npm run login:<app>`). No se sube a GitHub. */
export function sesionDe(app: App): string {
  return path.join(raiz, '.auth', `${app}.json`);
}
