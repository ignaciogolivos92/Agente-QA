# Agente-QA

Agente de QA para Claude Code. Ayuda a probar software de punta a punta: entender el negocio, detectar ambigüedades en los requisitos, definir la estrategia, crear casos de prueba, guiar pruebas exploratorias, planificar la regresión y documentar fallos.

## Cómo se usa

1. Copia el material del proyecto (requisitos en PDF o Word, historias de usuario, tickets, capturas) en `material/`.
2. Abre una terminal en esta carpeta y ejecuta `claude`.
3. Pídele lo que necesites, por ejemplo: "Lee el documento de requisitos del login y dime qué ambigüedades ves".

El comportamiento del agente está definido en [`CLAUDE.md`](CLAUDE.md).

Si no hay documentación, dale la URL de la web o de la API y el ambiente: la explora, arma un mapa y crea casos de prueba con lo que observó (marcado como `Observado` hasta que lo confirmes).

## Requisitos para probar web y API

1. Instalar Node.js LTS:
   - **Windows:** `winget install OpenJS.NodeJS.LTS`
   - **macOS:** descargar el instalador LTS desde https://nodejs.org (o `brew install node` si usas Homebrew).
2. En esta carpeta: `npm install` y luego `npx playwright install chromium`. `npm install` también instala el servidor MCP de Playwright (versión fija en `package.json`), así que hay que correrlo antes de abrir `claude`.
3. Copiar `.env.example` como `.env` y completar las URL y credenciales del ambiente de pruebas.
4. Al abrir `claude` aquí, aprobar el servidor MCP `playwright` (definido en `.mcp.json`), que le permite al agente usar el navegador.

Ejecutar los tests: `npm test`, `npm run test:web` o `npm run test:api`. Ver el reporte: `npm run report`.

### Dominios autorizados para el navegador

El navegador del agente solo puede cargar los dominios que aparecen en `--allowed-origins` dentro de `.mcp.json` (separados por `;`). Hoy: `https://serveq-qa.tcit.cl`. Para probar otra aplicación o ambiente, agrega su dominio ahí y reinicia `claude`. Si la aplicación carga recursos de otros dominios (fuentes, CDN, archivos en la nube) y algo no se ve, agrégalos también.

Es una barrera de apoyo, no una garantía: no bloquea redirecciones ni las llamadas que el agente haga desde la terminal. La regla de no salir de los ambientes autorizados sigue en `CLAUDE.md`.

### Protecciones en `.claude/settings.json`

- `material/` no se puede editar, borrar, mover ni sobrescribir desde el agente.
- El agente no puede leer `.env` (los tests sí lo leen, a través de `dotenv`).

Son reglas por patrón: cubren los comandos habituales, no todos los posibles.

## Estructura

| Carpeta | Contenido |
|---|---|
| `material/` | Tus documentos de entrada. El agente solo los lee: editarlos, borrarlos o moverlos está bloqueado en `.claude/settings.json`. |
| `entregables/` | Lo que genera el agente: Excel, Word, PDF. |
| `plantillas/` | Formatos base para casos, fallos, estrategia, regresión, ambigüedades y conocimiento. |
| `conocimiento/` | Lo que el agente aprende de cada aplicación, una carpeta por app. Se actualiza después de cada flujo. |
| `tests/web/`, `tests/api/` | Tests automatizados con Playwright. |
| `evidencias/` | Capturas y archivos de la exploración. |

El contenido de `material/`, `entregables/` y `evidencias/` no se sube a GitHub (ver `.gitignore`), para no publicar información del cliente.

`conocimiento/` **sí se sube**: es el respaldo de lo que el agente aprendió, y se sube automáticamente cada 4 días con `scripts/respaldo-conocimiento.ps1` (por ahora solo en Windows). Contiene nombres de clientes, URL de ambientes y datos de prueba, así que este repositorio debe seguir siendo **privado**. Nunca guardes ahí credenciales ni datos personales.
