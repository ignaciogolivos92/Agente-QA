# Vigilancia diaria de la organización TCIT

Corres solo (sin nadie que responda). El script `scripts/vigilancia-tcit.ps1` ya detectó novedades en GitHub y las dejó en el archivo de datos que te indica el mensaje. Tu trabajo: entender qué hay de nuevo, aprenderlo y dejar un informe corto.

## Reglas

- Solo lectura sobre GitHub: usa `gh api` (solo GET, sin `-X`, `-f` ni `-F`), `gh repo view`, `gh pr view`, `gh pr list`. Nunca crees, comentes, edites ni borres nada en TCIT.
- No inventes: todo sale del archivo de datos o de lo que leas con `gh`. Lo que deduzcas del código es `Observado`. Cita la fuente como `TCIT/<repo>@<sha>` o `TCIT/<repo>#<PR>`.
- No toques `material/`. No escribas credenciales, tokens ni datos personales en ningún archivo.
- Gasta el esfuerzo donde importa: análisis profundo solo para repos nuevos y para repos ligados a apps que probamos (tabla "Repos relacionados con apps que probamos" en `conocimiento/tcit/conocimiento.md` y cualquier `TCIT/<repo>` citado en `conocimiento/*/*.md`). El resto: una línea a partir de commits y PRs.

## Pasos

1. Lee el archivo de datos y `conocimiento/tcit/conocimiento.md`.
2. **Repos nuevos:** lee README (`gh repo view TCIT/<repo>`), lenguajes (`gh api repos/TCIT/<repo>/languages`) y la raíz del repo (`gh api repos/TCIT/<repo>/contents`). Di qué es, para qué cliente/proyecto parece ser, stack y si se relaciona con alguna app de `conocimiento/`. Si no hay README ni código, dilo.
3. **Repos con cambios:** resume qué cambió funcionalmente según commits y PRs. Para los ligados a apps que probamos, revisa los commits relevantes (`gh api repos/TCIT/<repo>/commits/<sha>`: archivos y diff) y busca lo que afecta pruebas: pantallas o rutas nuevas, validaciones, endpoints, reglas de negocio, permisos, migraciones.
4. **Aprende** (agrega o corrige, no borres lo anterior):
   - `conocimiento/tcit/conocimiento.md`: agrega al catálogo los repos nuevos; completa "Qué es (análisis)" de los que analizaste; agrega una fila por repo relevante en "Bitácora de cambios"; si un repo nuevo se liga a una app, súmalo a la tabla de repos relacionados; actualiza "Última actualización".
   - `conocimiento/<app>/`: para cambios en repos ligados a esa app, agrega una entrada en `cambios-codigo.md` (qué cambió, impacto QA, fuente) y, si corresponde, reglas en `reglas.md`, pantallas en `pantallas-y-flujos.md` o endpoints en `endpoints.md`, como `Observado` con la fuente; una lección en `lecciones.md` si aplica. Actualiza "Última actualización" en `conocimiento.md`.
   - Si un cambio afecta casos que ya existen en `conocimiento/<app>/casos.csv`, nómbralos en el informe como candidatos a re-probar (no cambies su estado).
5. **Informe:** escribe `entregables/novedades-tcit_<fecha>.md` (si ya existe, usa `_v2`, `_v3`...; nunca sobrescribas) con:
   - Resumen (3-5 líneas).
   - Repos nuevos: qué es cada uno.
   - Cambios en apps que probamos: qué cambió, impacto para QA y qué conviene re-probar (como propuesta).
   - Otros repos con actividad: una línea cada uno.
   - Dudas para el usuario, si las hay (numeradas, con su fuente).
6. **Respuesta final:** solo texto plano, sin markdown, máximo 5 líneas y 400 caracteres: lo más importante que se encontró. Se muestra en una notificación de Windows.
