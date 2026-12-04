---
name: fallo
description: Documentar un fallo encontrado en una app con pasos, esperado con fuente, obtenido y evidencia. Usar cuando aparece un fallo, el usuario pide reportar un bug o un caso queda Fallido.
argument-hint: <app> <descripción breve>
---

# Reporte de fallo

Argumentos: `$ARGUMENTS`.

1. Revisa `conocimiento/<app>/fallos.md`: si ya está reportado, no lo dupliques; agrega la nueva ocurrencia o el caso relacionado.
2. Reprodúcelo (en solo lectura, salvo que el usuario autorice escribir) y guarda la evidencia en `evidencias/<app>/<AAAA-MM-DD>/`. Si la evidencia incluye datos sensibles (hash de contraseñas, tokens, datos personales), no la guardes: describe solo los nombres de los campos.
3. Completa `plantillas/reporte-de-fallo.md`: ID `BUG-<MÓDULO>-NN` (siguiente libre en `fallos.md`), título, severidad sugerida, pasos exactos, resultado esperado **con fuente**, resultado obtenido, evidencia y caso relacionado (`CP-...`). Si el esperado no tiene fuente, márcalo como duda, no como fallo.
4. Registra:
   - `conocimiento/<app>/fallos.md`: una fila con ID, título, severidad, estado (Reportado) y fuente.
   - `conocimiento/<app>/casos.csv`: el caso relacionado pasa a `Fallido` con el ID del fallo en Detalle_estado.
   - Si es un fallo de regresión, propón un test con `test.fail(true, 'BUG-...')` que avise cuando lo corrijan.
5. Entrega el reporte en `entregables/<app>/reporte-fallo-<BUG-ID>_<fecha>.docx` (o en el chat si el usuario lo prefiere).
