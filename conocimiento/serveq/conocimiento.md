# Conocimiento — ServeQ (Servicio de equipo)

Última actualización: 2026-11-25

Portal de gestión de contratos de mantención y reparación de la flota de vehículos de Carabineros de Chile (proveedor: Salfa; desarrollo: TCIT). Todo lo de este archivo es `Observado` en la exploración del 2026-11-25 salvo que diga `Confirmado`.

## Ambientes
| Ambiente | URL web | URL API | Notas |
|---|---|---|---|
| QA | https://serveq-qa.tcit.cl | https://serveq-qa.tcit.cl/api/v1/ | Autorizado por el usuario (2026-11-25). Login en `/`, credenciales en `.env`. Usa Socket.IO (`/socket.io/`). |

## Mapa de pantallas y flujos
| Pantalla / flujo | Ruta | Qué hace | Roles | Estado | Fuente |
|---|---|---|---|---|---|
| Login | `/` | Correo y contraseña. Enlace a `/reset-password` | Todos | Observado | evidencias/serveq-01-inicio.png |
| Contratos | `/contracts/` | Tarjetas por contrato (Renault Trucks Defense, Nissan Navara, Armor International): presupuesto, facturado, proceso, saldo, contadores. "Ver más" entra al contrato → `/home` | Administrador | Observado | serveq-02-contratos.png |
| Servicios | `/home` | Lista de servicios del contrato elegido, KPI de presupuesto, filtros, Documentos, Exportar, ACCIÓN | Administrador | Observado | serveq-ruta-home.png |
| Cotizaciones | `/budgets/` | Cotizaciones (Borrador/Confirmado), filtros | Administrador | Observado | serveq-ruta-budgets.png |
| Documentos | `/documents/` | PDF del contrato (listas de precios, IPC) | Administrador | Observado | serveq-ruta-documents.png |
| Dashboard Taller | `/workshop-dashboard/` | KPI operativos y vehículos en taller | Administrador | Observado | serveq-ruta-workshop-dashboard.png |
| Historial Vehículos | `/vehicle-history/` | Búsqueda por patente | Administrador | Observado | serveq-ruta-vehicle-history.png |
| Estado de Avance | `/progress-status/` | Estado y motivo de demora; ACTUALIZAR / LOG | Administrador | Observado | serveq-ruta-progress-status.png |
| Calendario | `/calendar/` | Agendamiento, ingreso, entrega estimada, alertas de plazo | Administrador | Observado | serveq-ruta-calendar.png |
| Dashboard Financiero | `/financial-dashboard/` | Ejecución presupuestaria, facturación mensual, detalle con IVA; Descargar | Administrador | Observado | serveq-ruta-financial-dashboard.png |
| Mantenedores | `/mantainer/users/`, `workshops/`, `vehicles/`, `eventtypes/`, `preventivemaintenances/`, `prices` | Usuarios, talleres (capacidad), vehículos, tipos de evento, plantillas de mantención preventiva, edición masiva de precios | Administrador | Observado | serveq-ruta-mantainer_*.png |
| No recorridas | `/service/:id/`, `/service/:id/createbudget/`, `/budget/:id`, `/budget/:id/edit`, `/update-password`, `/mantainer/preventivemaintenances/new`, `.../:id/edit`, `.../simulation` | Detalle/creación/edición | ? | Observado (en el bundle JS) | assets/index-*.js |

Flujo: agendar servicio → ingreso a taller (diagnóstico) → cotización (Borrador/Confirmado) → aprobación/rechazo → reparación (plazo, motivo de demora) → entrega → facturación (descuenta saldo del contrato).

## Endpoints de API
| Método | Endpoint | Qué hace | Parámetros clave | Respuestas vistas | Estado | Fuente |
|---|---|---|---|---|---|---|
| POST | /login | Autenticación | correo, contraseña | 200 | Observado | red |
| GET | /api/v1/users/user | Usuario conectado | — | 401 sin sesión, 200 con sesión (incluye hash de password: ver lecciones) | Observado | red |
| GET | /api/v1/contracts | Contratos con montos | — | 200; message "Creación de contrato exitosa!" | Observado | evidencias/serveq-api-contracts.json |
| GET | /api/v1/contracts/budget-summary | Resumen presupuesto | — | 200 | Observado | red |
| GET | /api/v1/services, /services/field/filters | Servicios y filtros | query | 200 | Observado | red |
| GET | /api/v1/budgets | Cotizaciones | query | 200 | Observado | red |
| GET | /api/v1/work-shops(/model-env), /vehicles(/model-env), /vehicle-types, /status-logs, /event-types/model-env, /maintenance-templates(/vehicle-types), /spare-parts?vehicleTypeId=, /users, /roles | Catálogos y mantenedores | — | 200 | Observado | red |

## Reglas de negocio
| # | Regla | Estado | Fuente |
|---|---|---|---|
| 1 | Tarjeta Contratos: Saldo disponible = Presupuesto − Facturado − Proceso | Observado (cuadra en los 3) | serveq-02-contratos.png |
| 2 | Los módulos trabajan sobre el contrato elegido en "Ver más" | Observado | serveq-07-ver-mas-*.png |
| 3 | Rol Administrador: "posee todos los permisos del sistema" | Observado | /api/v1/users/user |
| 4 | Estados servicio: En espera, En diagnóstico, Esperando aprobación presupuesto, Aprobado, Rechazado. Presupuesto: Sin presupuesto, En espera. Facturación: No facturado, Facturado. Cotización: Borrador, Confirmado | Observado | serveq-ruta-home.png, budgets |

## Dudas resueltas
| Fecha | Pregunta | Respuesta |
|---|---|---|
| 2026-11-25 | ¿Puedo crear datos para CP-03/09/10 de EXQ-544? | Sí, autorizado. Y rechazar las cotizaciones de prueba al terminar. |
| 2026-11-25 | ¿Dónde están los casos del Calendario? | Jira EXQ-544 (tcit-team.atlassian.net), CP-01 a CP-12. Copia en evidencias/EXQ-544_ticket_2026-11-25.txt |
| 2026-11-25 | ¿URL y ambiente? | QA: https://serveq-qa.tcit.cl/contracts/ (dado por el usuario) |

Pendientes: ver sección 7 de entregables/informe-exploracion-serveq_2026-11-25.docx.

## Reglas del Calendario (Confirmado — fuente: Jira EXQ-544, sección 3, PR #339 / 5c9389f)
- Sin Fecha de Ingreso → el camión va en su Fecha de Agendamiento: "Por aprobar" (borde punteado) si la solicitud está En espera, "Agendado" si está aprobada. Sin fecha de entrega.
- Con Fecha de Ingreso (cotización) → "Ingreso" en esa fecha; entrega = ingreso + días de reparación (días corridos).
- Cotización rechazada → se respeta su Fecha de Ingreso, sin entrega; días en gris "(sin cotización vigente)" y no cuenta en Plazo excedido.
- No aparecen: servicios facturados, solicitudes rechazadas, "Entrega de repuestos".
- Problemas conocidos que NO se reportan con este cambio: ver EXQ-544 sección 7 (días corridos vs "hábiles", borradores fijan plazo, conteo desde las 21:00, "En diagnóstico" por defecto, zona horaria).

## Detalles técnicos útiles (Observado 2026-11-25)
- La API guarda las fechas a las 00:00Z del día siguiente (ej. `date: 2026-10-14T00:00Z` = 13-10 en Chile). No es un fallo: al comparar con la API, resta un día.
- `GET /api/v1/services/?` devuelve todos los servicios del contrato elegido (391 en Nissan), con budgets (`date_added` = Fecha ingreso, `date` = Fecha cotización, `repairment_days`) y events.
- Contrato activo: se elige con "Ver más" en /contracts/ (1.º Renault, 2.º Nissan, 3.º Armor) y queda para el resto de las pantallas.
- Calendario: las marcas son `div.cal-ev` con `title` = texto ("↓ AP-2858 · Por aprobar"); clases `cal-por-aprobar`, `cal-agendado`, `cal-ingreso`, `cal-excedido`. El detalle es un modal propio (`.cal-modal-ov.cal-active`) que NO se cierra con Escape: hay que usar el botón "Cerrar". El enlace es `a.cal-modal-service-link`.
- Estado de Avance y Dashboard Taller usan grillas con `[role=row]` (no `<table>`), sin buscador por patente: hay que paginar con "Siguiente página". Estado de Avance lista también servicios finalizados (382 filas en Nissan).
- Detalle de la cotización: `/budget/<budget.id>` (id interno, no el N° de cotización).

## Flujos de escritura (Observado 2026-11-25, ejecutando EXQ-544 con autorización del usuario)
- Agendar: Servicios → botón "+" (aria-label `add`) → diálogo "Agendar servicio" (DOE, Taller, Fecha solicitada, Tipo: Mantención/Reparación/Entrega de repuestos, Vehículo, Km, Horómetro, plantilla de mantención solo si es Mantención, Detalles). Responde POST /api/v1/services/ y el servicio queda "En espera".
- ACCIÓN sobre un servicio sin cotización: Ver detalle, Actualizar servicio, Aprobar servicio, Rechazar servicio. El diálogo de "Actualizar servicio" se titula "Agendar servicio".
- Aprobar un servicio de **Mantención con plantilla** genera una cotización automática ("APROBAR Y GENERAR COTIZACIÓN", pide N° de cotización) con **Fecha Ingreso = fecha aprobada**, sin días de reparación. Desde ese momento el calendario lo muestra como Ingreso + Entrega en la fecha aprobada, y ya no como Agendado en la Fecha de Agendamiento.
- Aprobar un servicio de **Reparación** solo pide la fecha y no genera cotización: el servicio queda "Agendado" en la Fecha de Agendamiento.
- Las cotizaciones que salen de una plantilla no se pueden editar. Una cotización manual se crea en el detalle del servicio con el botón flotante "$" → /service/:id/createbudget. Su edición (ACCIÓN → Editar) es un diálogo con Fecha, N°, total y comentario.
- Cuando un servicio ya tiene cotización, ACCIÓN solo ofrece Ver detalle / Aprobar presupuesto / Rechazar presupuesto: ya no se puede rechazar el servicio.
- Datos de prueba creados el 2026-11-25: #10685 (AP-2880, Mantención, cotización 544001) y #10686 (AP-2879, Reparación, cotización 544002). Ambas cotizaciones se rechazaron ese día ("Limpieza de datos de prueba QA EXQ-544"), pero siguen visibles como "Ingreso" en gris. Para quitarlas del todo hay que pedírselo a desarrollo.
- Rechazar presupuesto: ACCIÓN → "Rechazar presupuesto" → diálogo con observación (`#budgetObservation`) → PATCH /api/v1/services/:id/budget/:budgetId/reject.

## Fallos reportados
| ID | Resumen | Caso | Estado | Entregable |
|---|---|---|---|---|
| BUG-001 | Aprobar una Mantención con plantilla genera una cotización con Fecha Ingreso = fecha aprobada, así que el calendario muestra "Ingreso/Entrega" y no "Agendado" en la Fecha de Agendamiento | EXQ-544 CP-03 | Reportado 2026-11-25. Pendiente: confirmar si es fallo o error en el diseño del caso | entregables/reporte-fallo-CP-03-EXQ-544_2026-11-25.docx |

## Datos de prueba útiles
- Contrato con más datos: Renault Trucks Defense (124 servicios, 532 cotizaciones en total). Armor International está vacío (sirve para probar estados sin datos).
- Patentes con servicios activos: J-1219 (Santiago), J-1232 (Pailahueque).
- Talleres: Pailahueque y Santiago.
- EXQ-544 (al 25-11-2026): siguen sirviendo #10584 AP-2858 y #10550 TGXF-60 (Por aprobar 13-10), #10583 AP-2855 (Agendado 14-10), #10288 J-059 y #10616 TPB 374 (Renault, Por aprobar 13-10 y 19-10), #10320 AP-2856 (cotización 43263789, budget id 13783), #7481 SZYX-48 (rechazada). YA NO sirven como "agendados": #10518 AP-2861 (cotizado, ingreso 09-11) y #10585 AP-2877 (cotizado, ingreso 10-11).
- No regresión del calendario (Nissan): facturado #8999 AP-2852 (27-07), rechazado #8207 TGXF-62 (15-06), entrega de repuestos #10683 (20-11).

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
