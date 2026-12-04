# ServeQ (Servicio de equipo) — Pantallas y flujos

Mapa de pantallas, flujos y lo observado recorriendo la app. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Mapa de pantallas y flujos
| Pantalla / flujo | Ruta | Qué hace | Roles | Estado | Fuente |
|---|---|---|---|---|---|
| Login | `/` | Correo y contraseña. Enlace a `/reset-password` | Todos | Observado | evidencias/serveq/2026-11-25/serveq-01-inicio.png |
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

## Flujos de escritura (Observado 2026-11-25, ejecutando EXQ-544 con autorización del usuario)
- Agendar: Servicios → botón "+" (aria-label `add`) → diálogo "Agendar servicio" (DOE, Taller, Fecha solicitada, Tipo: Mantención/Reparación/Entrega de repuestos, Vehículo, Km, Horómetro, plantilla de mantención solo si es Mantención, Detalles). Responde POST /api/v1/services/ y el servicio queda "En espera".
- ACCIÓN sobre un servicio sin cotización: Ver detalle, Actualizar servicio, Aprobar servicio, Rechazar servicio. El diálogo de "Actualizar servicio" se titula "Agendar servicio".
- Aprobar un servicio de **Mantención con plantilla** genera una cotización automática ("APROBAR Y GENERAR COTIZACIÓN", pide N° de cotización) con **Fecha Ingreso = fecha aprobada**, sin días de reparación. Desde ese momento el calendario lo muestra como Ingreso + Entrega en la fecha aprobada, y ya no como Agendado en la Fecha de Agendamiento.
- Aprobar un servicio de **Reparación** solo pide la fecha y no genera cotización: el servicio queda "Agendado" en la Fecha de Agendamiento.
- Las cotizaciones que salen de una plantilla no se pueden editar. Una cotización manual se crea en el detalle del servicio con el botón flotante "$" → /service/:id/createbudget. Su edición (ACCIÓN → Editar) es un diálogo con Fecha, N°, total y comentario.
- Cuando un servicio ya tiene cotización, ACCIÓN solo ofrece Ver detalle / Aprobar presupuesto / Rechazar presupuesto: ya no se puede rechazar el servicio.
- Datos de prueba creados el 2026-11-25: #10685 (AP-2880, Mantención, cotización 544001) y #10686 (AP-2879, Reparación, cotización 544002). Ambas cotizaciones se rechazaron ese día ("Limpieza de datos de prueba QA EXQ-544"), pero siguen visibles como "Ingreso" en gris. Para quitarlas del todo hay que pedírselo a desarrollo.
- Rechazar presupuesto: ACCIÓN → "Rechazar presupuesto" → diálogo con observación (`#budgetObservation`) → PATCH /api/v1/services/:id/budget/:budgetId/reject.
