# Agente-QA

Agente de QA para Claude Code. Ayuda a probar software de punta a punta: entender el negocio, detectar ambigüedades en los requisitos, definir la estrategia, crear casos de prueba, guiar pruebas exploratorias, planificar la regresión y documentar fallos.

## Cómo se usa

1. Copia el material del proyecto (requisitos en PDF o Word, historias de usuario, tickets, capturas) en `material/`.
2. Abre una terminal en esta carpeta y ejecuta `claude`.
3. Pídele lo que necesites, por ejemplo: "Lee el documento de requisitos del login y dime qué ambigüedades ves".

El comportamiento del agente está definido en [`CLAUDE.md`](CLAUDE.md).

Si no hay documentación, dale la URL de la web o de la API y el ambiente: la explora, arma un mapa y crea casos de prueba con lo que observó (marcado como `Observado` hasta que lo confirmes).

### Comandos

| Comando | Para qué |
|---|---|
| `/explorar <app> [módulo]` | Recorrer la app en solo lectura y dejar el mapa en `conocimiento/<app>/`. |
| `/casos <app> <módulo>` | Crear o ejecutar casos y mantener el registro `conocimiento/<app>/casos.csv`. |
| `/fallo <app> <descripción>` | Documentar un fallo con pasos, esperado con fuente, obtenido y evidencia. |
| `/regresion <app> [cambio]` | Planificar y correr la regresión cuando algo cambia. |

Antes de entregar, el agente pasa el trabajo por el subagente `revisor-evidencias` (`.claude/agents/`), que verifica que ningún caso esté `Aprobado` sin evidencia y que cada afirmación tenga fuente.

## Requisitos para probar web y API

1. Instalar Node.js LTS:
   - **Windows:** `winget install OpenJS.NodeJS.LTS`
   - **macOS:** descargar el instalador LTS desde https://nodejs.org (o `brew install node` si usas Homebrew).
2. En esta carpeta: `npm install` y luego `npx playwright install chromium`. `npm install` también instala el servidor MCP de Playwright (versión fija en `package.json`), así que hay que correrlo antes de abrir `claude`.
3. Por cada app, copiar `.env.<app>.example` como `.env.<app>` (`agri`, `usm`, `serveq`) y completar las URL del ambiente de pruebas.
4. Al abrir `claude` aquí, aprobar el servidor MCP `playwright` (definido en `.mcp.json`), que le permite al agente usar el navegador.

### Tests automatizados

| Comando | Qué hace |
|---|---|
| `npm run login:<app>` | Abre un navegador para que inicies sesión a mano y guarda la sesión en `.auth/<app>.json`. Necesario antes de los tests web (AGRI y USM usan SSO). Repetir cuando la sesión venza. |
| `npm run test:<app>` | Corre los tests de esa app (`tests/<app>/web` y `tests/<app>/api`). |
| `npm test` | Corre todos. |
| `npm run report` | Abre el reporte HTML del último run. |

Los tests son de solo lectura. Los que crean, modifican o borran datos llevan `@escritura` y solo corren con `ESCRITURA=1`. Un fallo conocido se escribe con `test.fail(...)`: cuando lo corrigen, el test sale "inesperadamente aprobado" y avisa.

### Dominios autorizados para el navegador

El navegador del agente solo puede cargar los dominios que aparecen en `--allowed-origins` dentro de `.mcp.json` (separados por `;`). Hoy: ServeQ QA, AGRI test y USM VcM test, más los dominios de inicio de sesión que usan (SSO de AGRI y Google, Microsoft Entra ID). Para probar otra aplicación o ambiente, agrega su dominio ahí y reinicia `claude`. Si la aplicación carga recursos de otros dominios (fuentes, CDN, archivos en la nube) y algo no se ve, agrégalos también.

Es una barrera de apoyo, no una garantía: no bloquea redirecciones ni las llamadas que el agente haga desde la terminal. La regla de no salir de los ambientes autorizados sigue en `CLAUDE.md`.

### Protecciones en `.claude/settings.json`

- `material/` no se puede editar, borrar, mover ni sobrescribir desde el agente.
- El agente no puede leer `.env`, `.env.<app>` ni `.auth/` (los tests sí los leen).
- Al abrir `claude`, un hook baja lo último de GitHub (`scripts/sincronizar.ps1`).

Son reglas por patrón: cubren los comandos habituales, no todos los posibles.

## Estructura

| Carpeta | Contenido |
|---|---|
| `material/` | Tus documentos de entrada. El agente solo los lee: editarlos, borrarlos o moverlos está bloqueado en `.claude/settings.json`. |
| `entregables/<app>/` | Lo que genera el agente: Excel, Word, PDF. Los informes de la vigilancia TCIT quedan en `entregables/`. |
| `plantillas/` | Formatos base para casos, fallos, estrategia, regresión, ambigüedades y conocimiento. |
| `conocimiento/<app>/` | Lo que el agente aprende de cada aplicación, separado por tema (índice en `conocimiento.md`), más el registro de casos `casos.csv`. |
| `tests/<app>/web`, `tests/<app>/api` | Tests automatizados con Playwright. |
| `evidencias/<app>/<fecha>/` | Capturas, logs y archivos de cada ejecución. `scripts/ordenar-evidencias.ps1` ordena lo que quede suelto; `evidencias/INDICE-movidos.csv` dice dónde quedó lo que citan los documentos antiguos. |

El contenido de `material/`, `entregables/` y `evidencias/` no se sube a GitHub (ver `.gitignore`), para no publicar información del cliente.

## Dos equipos

El agente puede usarse en dos computadores con el mismo repositorio:

- Al abrir `claude`, el hook baja lo aprendido en el otro equipo.
- `scripts/respaldo-conocimiento.ps1` (tarea programada diaria, 20:00) sube `conocimiento/` combinando antes lo del otro equipo. `.gitattributes` usa `merge=union` en `conocimiento/`, así que se conservan las líneas de ambos.
- La vigilancia TCIT (`scripts/vigilancia-tcit.ps1`) corre solo en el equipo escrito en `scripts/vigilancia-equipo.txt`; en el otro se omite.
- `evidencias/`, `entregables/`, `.env.<app>` y `.auth/` son locales de cada equipo.

`conocimiento/` **sí se sube**: es el respaldo de lo que el agente aprendió. Contiene nombres de clientes, URL de ambientes y datos de prueba, así que este repositorio debe seguir siendo **privado**. Nunca guardes ahí credenciales ni datos personales.
