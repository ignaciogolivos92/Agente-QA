---
name: regresion
description: Planificar o correr la regresión de una app cuando algo cambia (deploy, cambios de código detectados por la vigilancia TCIT, fallos corregidos). Usar cuando el usuario pide regresión, re-probar, o qué probar tras un cambio.
argument-hint: <app> [cambio o módulo]
---

# Regresión

Argumentos: `$ARGUMENTS`.

1. **Qué cambió:** `conocimiento/<app>/cambios-codigo.md` (vigilancia TCIT), el último `entregables/novedades-tcit_*.md` y lo que diga el usuario.
2. **Qué re-probar:** cruza los módulos afectados con `conocimiento/<app>/casos.csv`. Prioriza: fallos que dicen estar corregidos, casos `Aprobado` de módulos tocados, flujos de punta a punta que pasan por ahí y lo que `lecciones.md` marca como frágil.
3. **Plan:** `plantillas/plan-de-regresion.md`, en orden de prioridad, separando automatizado / manual.
4. **Automatizado primero:** `npm run test:<app>` (solo lectura; los tests `@escritura` corren solo con `ESCRITURA=1` y con confirmación del usuario). Si falla en el login, pide al usuario `npm run login:<app>`. Un test con `test.fail` que sale "inesperadamente aprobado" significa que corrigieron ese fallo: verifícalo y actualiza `fallos.md` y `casos.csv`.
5. **Manual:** ejecuta el resto con `/casos` y registra resultados y evidencias.
6. **Cierre:** resumen de qué se re-probó, qué pasó, qué sigue fallando y qué casos nuevos conviene automatizar.
