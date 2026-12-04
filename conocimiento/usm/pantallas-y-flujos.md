# USM: Plataforma de Vinculación con el Medio (VcM) — Pantallas y flujos

Mapa de pantallas, flujos y lo observado recorriendo la app. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Vistas (LEV §3)
V-01 Login SSO · V-02 Dashboard/Inicio · V-03 Mis Registros · V-04 Mis Actividades · V-05 Bandeja de Revisión · V-06 Datos Generales · V-07 Formulario Bidireccional · V-08 Formulario Unidireccional · V-09 Detalle de Actividad (con historial) · V-10 Evidencias y Carta de Apoyo · V-12 Consulta y Búsqueda. Fuera de etapa: V-11, V-13 a V-16.

## Observado en el ambiente de test (2026-12-01, cuenta desarrollovcm.dsi, rol Registrador)
Evidencias: evidencias/usm-EXP-01 a 11. Ninguna escritura: el único PUT (al pulsar Siguiente) se bloqueó en el navegador.

| Pantalla | Ruta | Qué muestra / permite | Estado |
|---|---|---|---|
| Login | /auth/login | "Iniciar sesión con cuenta USM" (Entra ID). Sin sesión, GET /auth/me 401. | Observado |
| Inicio | / | Bienvenida, 3 tarjetas informativas y "Resumen de tus actividades": enviadas 9, aprobadas 4, pendientes 1 (GET /vcm/dashboard-stats; también trae rechazadas y relevantes, no mostradas). | Observado |
| Mis actividades en curso | /registros | Tabla Actividad, Tipo, Estado, Fecha de creación, Aprobador, Acciones; filtros: nombre, estado, tipo, creación desde/hasta, Limpiar; paginación de 6. Botón Nueva actividad. Acciones por estado: Borrador → Editar/Eliminar; En revisión → Ver; Observado → Corregir/Ver. | Observado |
| Detalle | (modal) | Observaciones de revisión (texto, autor, fecha), datos generales, datos del formulario, evidencias (enlaces); botones Cerrar e Imprimir. **No muestra historial de estados** (LEV V-09 lo pide). | Observado |
| Nueva actividad / Editar | /actividades/nueva[?activityId=N] | Asistente de 2 pasos. Paso 1 Datos generales: correo del responsable del registro (autocompleta nombre desde Banner), unidades (multiselección, 123), nombre, tipo (Unidireccional/Bidireccional), fechas inicio/fin, campus o sede (5), lugar de ejecución (Interno, Externo, Remoto, Híbrido) + descripción del lugar si no es interno, objetivo. Botones Guardar borrador y Siguiente (Siguiente hace PUT/guarda). Al abrir el formulario se precarga el correo del usuario y se consulta GET /vcm/personnel?email=…; para la cuenta desarrollovcm.dsi@externos.usm.cl responde **404**, por eso aparece "No se encontraron datos para ese correo" (corregido 01-12: no es con el campo vacío). | Observado |
| Paso 2 Formulario de actividad | (mismo) | No se abrió para no guardar. Según el código: participantes académicos (correos), entidades externas, financiamiento, ámbito y contribución externa, contribución interna, planes de gestión institucional, alcance + país, ODS, estrategias regionales, instrumentos, comunidades escolares (si sí, adjuntar convenio en Evidencias), evidencias (archivo PDF/JPG/PNG o enlace), botón Enviar a revisión. | Observado (código) |
| Historial de revisiones | /historial-revisiones | Actividades finalizadas: Código, Actividad, Registrador, Estado (Aprobado/Rechazado), Fecha de resolución, Revisado por; buscador. | Observado |
| Mis Actividades | /actividades-responsable | Solo lectura de actividades donde el usuario es responsable; filtro por estado. Vacío para esta cuenta. | Observado |
| Buscar | /buscar | Solo el título "Buscar", sin campos (V-12 no implementada o no disponible para el rol). | Observado |
| Bandeja de revisión | (sin ruta en el menú del Registrador) | Existe en el código ("Registros enviados a revisión. Aprueba, observa o rechaza", confirmación "¿Confirmas que deseas aprobar…?"); requiere rol revisor. | Observado (código) |
| Menú de usuario | encabezado | Nombre, correo, "Rol activo" (selector; esta cuenta solo tiene Registrador), Cerrar sesión. "Notificaciones por correo" es solo un texto. /auth/me indica role_simulation_enabled: true. | Observado |
| Rutas desconocidas | p. ej. /revision, /bandeja-revision | El servidor responde 200, pero la app muestra la pantalla técnica de React Router **"Unexpected Application Error! 404 Not Found"**, sin menú ni forma de volver (corregido 01-12; antes se anotó como pantalla vacía). Reproducido 2 de 2 (evidencias usm-EXP-13). | Observado |

Endpoints (del código del frontend; prefijo https://backend-plataformavcmtest.usm.cl): /auth/login, /auth/logout, /auth/me, /auth/active-role; /vcm/dashboard-stats; /vcm/activities (lista con page, page_size, search, scope=active), /vcm/activities/{id} (GET/PUT/DELETE), …/form-data, …/submit, …/review, …/reopen, …/reopens/{id}/support, …/evidence, …/evidence/{id}, …/evidence-links; /vcm/responsible-activities…; /vcm/review-queue; /vcm/review-history[/{id}]; /vcm/personnel; /vcm/sites; /vcm/catalogs/{academic-units, activity-types (2), activity-categories (24), activity-scopes (4), contribution-ambits (4), external-contributions (18), internal-contributions (5), instruments (5), ods (17), regional-strategies (27), relevant-environments (6), countries (249), external-entities (1119), agreements, courses, degree-programs}. Sin sesión todos responden 401 {"error":"not authenticated"}.

Diferencias con la documentación (Observado, por confirmar):
- Evidencias: el front acepta PDF, JPG o PNG; LEV pide PDF, JPG/JPEG, DOC/DOCX, XLS/XLSX; RT pide .pdf, .docx, .xlsx, .jpeg.
- Detalle sin historial de estados (LEV V-09, func. 10).
- Búsqueda (/buscar, V-12) vacía.
- Errores 404 vistos (01-12): raíz del backend (https://backend-plataformavcmtest.usm.cl/ responde texto "404 page not found"; el navegador llegó ahí durante el login, después de 5 respuestas 400 de /auth/callback); /vcm/personnel con el correo de la cuenta de pruebas (404 = persona no encontrada en Banner); favicon.ico del backend y de Microsoft (sin impacto). /actividades es la bandeja de revisión: con rol Registrador muestra "No tienes permiso para acceder a la bandeja de revisión".
- Lugar de ejecución "Interno" (LEV dice "USM").
- Datos del ambiente: actividades de QA previas (QA-Borrador-02…10, Test3, asd asd, actividad 22222222, cam, test2, qwe); revisores vistos: Karla Maltes, Carolina Andaur Marín, Desarrollo VCM DSI.

## Comparación por rol (observado 2026-12-01; cambio de rol autorizado por el usuario)
El selector "Rol activo" (menú del usuario, PrimeReact `.backoffice-role-dropdown`) ofrece Registrador/a, Aprobador/a, Administrador/a y Super Administrador/a; cambia con PUT /auth/active-role {"role":"…"}. /auth/me sigue diciendo roles ["Registrador"] (simulación de roles: role_simulation_enabled true). Corrige la nota anterior: el `select` oculto solo contiene la opción elegida; hay que abrir el desplegable.

| Pantalla | Registrador | Aprobador | Administrador | Super Administrador |
|---|---|---|---|---|
| Menú | Inicio, Mis actividades en curso, Historial, Mis Actividades | + Bandeja de revisión | + Bandeja de revisión | + Bandeja de revisión |
| Bandeja de revisión (/actividades) | "No tienes permiso…" | 4 pendientes con Aprobar / Observar / Rechazar, **incluida Test3, creada por el mismo usuario** | "En tu área · Solo lectura", sin acciones; 0 pendientes | 3 pendientes con Aprobar / Observar / Rechazar (no aparece Test3) |
| Historial de revisiones | Solo las propias (6) | Todas (4 páginas) | Solo las propias | Todas, con botón **Reabrir** en algunas aprobadas (p. ej. "Prueba AD - Uni", "Prueba SA - BI - 2"; según can_reopen / reopen_deadline_at) |
| Mis actividades en curso / Mis Actividades | Igual en los 4 roles | | | |

Observado, por confirmar:
- El Aprobador ve y puede aprobar su propia actividad (Test3); el Super Administrador no la ve. ¿Debe impedirse la autoaprobación?
- La simulación de roles permite a una cuenta con solo Registrador actuar como Aprobador/Super Admin: aceptable en test, **debe estar desactivada en producción**.
- Super Administrador también aprueba/observa/rechaza (coincide con el flujo DGVM, distinto del levantamiento).
- Evidencias: usm-ROL-*.png. El rol se dejó en Administrador/a (estado al inicio de la prueba).

## Flujo completo probado (2026-12-01; entregables/usm/pruebas-usm-vcm-flujo-completo_2026-12-01.docx, log evidencias/usm/2026-12-01/usm-FLU-log-ejecucion_2026-12-01.md)
- Endpoints de escritura vistos: POST /vcm/activities (201 {activity:{id,status:"borrador"}}), PUT /vcm/activities/{id}, PUT …/form-data, POST …/evidence (multipart; 400 "invalid evidence file"), POST …/evidence-links, POST …/submit (204), POST …/review {decision: observe|reject|approve, comment} (204), POST …/reopen (multipart motivo + respaldo; 200 {status:"edicion", reopen_deadline_at}) — plazo de reapertura 10 días.
- GET /vcm/activities/{id} trae review_history y reopens (la pantalla no los muestra).
- Paso 1: "Tipo de actividad" = categoría (24: 14 "U - …", 10 "B - …"); fechas solo con el calendario; Interno exige "Sede a ejecutar"; Externo exige "Descripción del lugar".
- Paso 2: 5 etapas (Identificación, Participantes, Financiamiento, Ámbito y contribución, Evidencias). Bidireccional agrega Carrera, Asignatura y Medición aplicada. Evidencias: .pdf .jpg .jpeg .png .xls .xlsx, 25 MB, + enlaces OneDrive; reapertura: PDF/XLS/XLSX.
- Datos QA que quedan: actividad 38 "QA-Flujo-A Unidireccional 01-12" (Aprobado), 39 "QA-Flujo-B Bidireccional 01-12" (Rechazado); responsable karla.maltes@usm.cl. Archivos en evidencias/usm/datos/.
- Fallos BUG-VCM-01 a 08 (carta de apoyo no exigida — Alta; autoaprobación con simulación de roles — Alta por confirmar; historial no visible; tipos de archivo; fechas por teclado; mensajes; 404 técnico).
- 2026-12-01 — Lección: al cambiar de rol y navegar enseguida, el cambio puede no aplicarse; verificar /auth/me (active_role) antes de actuar. Los combos de PrimeReact se abren con click forzado en el contenedor; el calendario requiere clic en el día.
