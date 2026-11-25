# Agente-QA

Agente de QA para Claude Code. Ayuda a probar software de punta a punta: entender el negocio, detectar ambigüedades en los requisitos, definir la estrategia, crear casos de prueba, guiar pruebas exploratorias, planificar la regresión y documentar fallos.

## Cómo se usa

1. Copia el material del proyecto (requisitos en PDF o Word, historias de usuario, tickets, capturas) en `material/`.
2. Abre una terminal en esta carpeta y ejecuta `claude`.
3. Pídele lo que necesites, por ejemplo: "Lee el documento de requisitos del login y dime qué ambigüedades ves".

El comportamiento del agente está definido en [`CLAUDE.md`](CLAUDE.md).

## Estructura

| Carpeta | Contenido |
|---|---|
| `material/` | Tus documentos de entrada. El agente solo los lee: la edición está bloqueada en `.claude/settings.json`. |
| `entregables/` | Lo que genera el agente: Excel, Word, PDF. |
| `plantillas/` | Formatos base para casos, fallos, estrategia, regresión y ambigüedades. |

El contenido de `material/` y `entregables/` no se sube a GitHub (ver `.gitignore`), para no publicar documentos del cliente.
