---
name: explorar
description: Explorar una aplicación web o API sin documentación (o completar lo que falta) y dejar el mapa en conocimiento/<app>/. Usar cuando el usuario pide explorar, recorrer o mapear una app, un módulo o una pantalla.
argument-hint: <app> [módulo o pantalla]
---

# Explorar una aplicación

Argumentos: `$ARGUMENTS` (app y, opcionalmente, módulo).

1. **Lee lo que ya sabes:** `conocimiento/<app>/conocimiento.md` (índice y ambientes) y, del módulo, `pantallas-y-flujos.md`, `endpoints.md`, `dudas.md` y `lecciones.md`. No vuelvas a explorar lo que ya está `Confirmado`.
2. **Confirma el ambiente:** usa solo la URL de la tabla Ambientes que diga "autorizado". Si no hay, pregunta. Nunca producción.
3. **Recorre en solo lectura** con el navegador (Playwright MCP): pantallas, menús, formularios, campos (obligatorios, formatos, límites), mensajes de error, roles y flujos. Mira la red para anotar los endpoints que usa la web. No guardes, envíes ni borres nada sin pedirme confirmación.
4. **Evidencias:** guarda cada captura como `evidencias/<app>/<AAAA-MM-DD>/<app>-<MÓDULO>-NN-<qué-muestra>.png`. Si algo quedó suelto en `evidencias/`, ordénalo al final con `powershell -ExecutionPolicy Bypass -File scripts\ordenar-evidencias.ps1`.
5. **Aprende:** agrega lo nuevo al archivo del tema en `conocimiento/<app>/` (pantallas → `pantallas-y-flujos.md`, endpoints → `endpoints.md`, reglas → `reglas.md`, dudas → `dudas.md`, lecciones → `lecciones.md`), todo como `Observado` con su fuente. Actualiza "Última actualización" en `conocimiento.md`.
6. **Entrega:** lista "Vi que X hace Y. ¿Es lo esperado?" para que confirme, más las dudas numeradas con su fuente. Cierra con una o dos líneas de qué aprendiste y dónde quedó.
