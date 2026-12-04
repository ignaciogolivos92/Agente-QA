# ServeQ (Servicio de equipo) — Endpoints y detalles técnicos

Endpoints de API y detalles técnicos útiles para probar. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Endpoints de API
| Método | Endpoint | Qué hace | Parámetros clave | Respuestas vistas | Estado | Fuente |
|---|---|---|---|---|---|---|
| POST | /login | Autenticación | correo, contraseña | 200 | Observado | red |
| GET | /api/v1/users/user | Usuario conectado | — | 401 sin sesión, 200 con sesión (incluye hash de password: ver lecciones) | Observado | red |
| GET | /api/v1/contracts | Contratos con montos | — | 200; message "Creación de contrato exitosa!" | Observado | evidencias/serveq/2026-11-25/serveq-api-contracts.json |
| GET | /api/v1/contracts/budget-summary | Resumen presupuesto | — | 200 | Observado | red |
| GET | /api/v1/services, /services/field/filters | Servicios y filtros | query | 200 | Observado | red |
| GET | /api/v1/budgets | Cotizaciones | query | 200 | Observado | red |
| GET | /api/v1/work-shops(/model-env), /vehicles(/model-env), /vehicle-types, /status-logs, /event-types/model-env, /maintenance-templates(/vehicle-types), /spare-parts?vehicleTypeId=, /users, /roles | Catálogos y mantenedores | — | 200 | Observado | red |

## Detalles técnicos útiles (Observado 2026-11-25)
- La API guarda las fechas a las 00:00Z del día siguiente (ej. `date: 2026-10-14T00:00Z` = 13-10 en Chile). No es un fallo: al comparar con la API, resta un día.
- `GET /api/v1/services/?` devuelve todos los servicios del contrato elegido (391 en Nissan), con budgets (`date_added` = Fecha ingreso, `date` = Fecha cotización, `repairment_days`) y events.
- Contrato activo: se elige con "Ver más" en /contracts/ (1.º Renault, 2.º Nissan, 3.º Armor) y queda para el resto de las pantallas.
- Calendario: las marcas son `div.cal-ev` con `title` = texto ("↓ AP-2858 · Por aprobar"); clases `cal-por-aprobar`, `cal-agendado`, `cal-ingreso`, `cal-excedido`. El detalle es un modal propio (`.cal-modal-ov.cal-active`) que NO se cierra con Escape: hay que usar el botón "Cerrar". El enlace es `a.cal-modal-service-link`.
- Estado de Avance y Dashboard Taller usan grillas con `[role=row]` (no `<table>`), sin buscador por patente: hay que paginar con "Siguiente página". Estado de Avance lista también servicios finalizados (382 filas en Nissan).
- Detalle de la cotización: `/budget/<budget.id>` (id interno, no el N° de cotización).
