// Abre un navegador visible para que inicies sesión a mano en la app y guarda la sesión
// en .auth/<app>.json, que después usan los tests. Necesario en AGRI y USM (SSO).
// Uso: npm run login:agri   (o login:usm, login:serveq). Cierra la ventana del navegador al terminar.
import fs from 'node:fs';
import path from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import dotenv from 'dotenv';

const raiz = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const apps = ['agri', 'usm', 'serveq'];
const app = process.argv[2];
if (!apps.includes(app)) {
  console.error(`Indica la app: ${apps.join(', ')}`);
  process.exit(1);
}

const archivoEnv = [`.env.${app}`, '.env'].map((f) => path.join(raiz, f)).find((f) => fs.existsSync(f));
const url = archivoEnv ? dotenv.parse(fs.readFileSync(archivoEnv)).WEB_URL : undefined;
if (!url) {
  console.error(`Falta WEB_URL en .env.${app}`);
  process.exit(1);
}

const destino = path.join(raiz, '.auth', `${app}.json`);
fs.mkdirSync(path.dirname(destino), { recursive: true });
console.log(`Inicia sesión en ${url}. Cuando veas la pantalla principal, cierra la ventana del navegador.`);
const r = spawnSync('npx', ['playwright', 'codegen', `--save-storage=${destino}`, url], {
  cwd: raiz,
  stdio: 'inherit',
  shell: true,
});
if (r.status === 0 && fs.existsSync(destino)) {
  console.log(`Sesión guardada en .auth/${app}.json. Si los tests empiezan a caer en el login, vuelve a correr esto.`);
} else {
  console.error('No se guardó la sesión.');
  process.exit(1);
}
