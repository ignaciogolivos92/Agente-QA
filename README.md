# Agente-QA

Agente de QA para Claude Code. Ayuda a probar software de punta a punta: entender el negocio, detectar ambigüedades en los requisitos, definir la estrategia, crear casos de prueba, guiar pruebas exploratorias, planificar la regresión y documentar fallos.

## Cómo se usa

1. Copia el material del proyecto (requisitos en PDF o Word, historias de usuario, tickets, capturas) en `material/`.
2. Abre una terminal en esta carpeta y ejecuta `claude`.
3. Pídele lo que necesites, por ejemplo: "Lee el documento de requisitos del login y dime qué ambigüedades ves".

El comportamiento del agente está definido en [`CLAUDE.md`](CLAUDE.md).

Si no hay documentación, dale la URL de la web o de la API y el ambiente: la explora, arma un mapa y crea casos de prueba con lo que observó (marcado como `Observado` hasta que lo confirmes).

## Requisitos para probar web y API

1. Instalar Node.js LTS: `winget install OpenJS.NodeJS.LTS`
2. En esta carpeta: `npm install` y luego `npx playwright install chromium`
3. Copiar `.env.example` como `.env` y completar las URL y credenciales del ambiente de pruebas.
4. Al abrir `claude` aquí, aprobar el servidor MCP `playwright` (definido en `.mcp.json`), que le permite al agente usar el navegador.

Ejecutar los tests: `npm test`, `npm run test:web` o `npm run test:api`. Ver el reporte: `npm run report`.

## Estructura

| Carpeta | Contenido |
|---|---|
| `material/` | Tus documentos de entrada. El agente solo los lee: la edición está bloqueada en `.claude/settings.json`. |
| `entregables/` | Lo que genera el agente: Excel, Word, PDF. |
| `plantillas/` | Formatos base para casos, fallos, estrategia, regresión, ambigüedades y conocimiento. |
| `conocimiento/` | Lo que el agente aprende de cada aplicación, una carpeta por app. Se actualiza después de cada flujo. |
| `tests/web/`, `tests/api/` | Tests automatizados con Playwright. |
| `evidencias/` | Capturas y archivos de la exploración. |

El contenido de `material/`, `entregables/`, `evidencias/` y `conocimiento/` no se sube a GitHub (ver `.gitignore`), para no publicar información del cliente.
