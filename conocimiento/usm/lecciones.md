# USM: Plataforma de Vinculación con el Medio (VcM) — Lecciones aprendidas

Dónde suelen aparecer fallos, pasos inestables y qué revisar primero. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Lecciones aprendidas
- 2026-12-01 — Los PDF con tildes en el nombre no se abren con Read desde la ruta original: copiarlos al scratchpad con nombre simple. El .docx se lee descomprimiendo `word/document.xml`; sus diagramas están en `word/media`.
- 2026-12-01 — En VcM, "Siguiente" del asistente guarda (PUT /vcm/activities/{id}). Para explorar sin escribir, bloquear con page.route todo método distinto de GET hacia backend-plataformavcmtest. Los combos son PrimeReact: abrir con click forzado en el contenedor p-multiselect/p-dropdown y leer li del panel.
- 2026-12-01 — Cobertura por rol: solo se exploró con **Registrador/a** (la cuenta desarrollovcm.dsi tiene roles ["Registrador"]; el selector "Rol activo" ofrece solo esa opción aunque /auth/me indica role_simulation_enabled: true). El frontend conoce además Aprobador/a, Administrador/a y Super Administrador/a. Sin explorar: bandeja de revisión (/actividades), aprobar/observar/rechazar, reapertura del Super Admin, vistas de Administrador. No se probó POST /auth/active-role (cambio de rol por API) sin autorización.
