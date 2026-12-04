# ServeQ (Servicio de equipo) — Lecciones aprendidas

Dónde suelen aparecer fallos, pasos inestables y qué revisar primero. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Lecciones aprendidas
- 2026-11-25 — El menú ☰ no funciona en `/contracts/`: hay que entrar a un contrato con "Ver más" para que aparezca. Para recorrer rápido conviene navegar directo por ruta.
- 2026-11-25 — Hay que esperar a que la página cargue antes de hacer clic en "Ver más": un clic temprano no hizo nada.
- 2026-11-25 — El Dashboard Financiero tarda más de 3,5 s en cargar los KPI; hay que esperar por texto y no por tiempo.
- 2026-11-25 — Ojo con los montos y contadores entre pantallas: no coinciden (H2, H3 del informe). Es la primera zona a revisar.
- 2026-11-25 — /api/v1/users/user expone el hash de la contraseña: no guardar esa respuesta en evidencias ni en el repositorio.
- 2026-11-25 — Antes de agendar y aprobar para probar el calendario, decide el tipo de servicio: con Mantención + plantilla, el servicio pasa directo a "Ingreso" (ver Flujos de escritura). Para probar "Agendado" sin cotización, usa Reparación.
- 2026-11-25 — En formularios de ServeQ, varios campos tienen `id` pero no `name` (ej. `#scheduler_name`, `#cotizationNumber`, `#approvedDate`). Usa `#id`. Las fechas se escriben con pressSequentially('ddmmaaaa').
- 2026-11-25 — Los datos de QA se mueven: otras personas crean y cotizan servicios el mismo día (#10682, #10683, #10684 creados el 25-11). Antes de ejecutar casos con datos fijos, revisa en la API si los servicios de referencia siguen en el estado esperado.
- 2026-11-25 — Los datos de QA están sucios (marcas "TRABAJANDI…", tipos de servicio "test") y aparentemente incluyen correos personales reales: no copiarlos a los entregables.
