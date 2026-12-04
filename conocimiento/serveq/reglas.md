# ServeQ (Servicio de equipo) — Reglas de negocio

Reglas de negocio y hallazgos del código, cada una con su estado (Confirmado / Observado) y fuente. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Reglas de negocio
| # | Regla | Estado | Fuente |
|---|---|---|---|
| 1 | Tarjeta Contratos: Saldo disponible = Presupuesto − Facturado − Proceso | Observado (cuadra en los 3) | serveq-02-contratos.png |
| 2 | Los módulos trabajan sobre el contrato elegido en "Ver más" | Observado | serveq-07-ver-mas-*.png |
| 3 | Rol Administrador: "posee todos los permisos del sistema" | Observado | /api/v1/users/user |
| 4 | Estados servicio: En espera, En diagnóstico, Esperando aprobación presupuesto, Aprobado, Rechazado. Presupuesto: Sin presupuesto, En espera. Facturación: No facturado, Facturado. Cotización: Borrador, Confirmado | Observado | serveq-ruta-home.png, budgets |

## Reglas del Calendario (Confirmado — fuente: Jira EXQ-544, sección 3, PR #339 / 5c9389f)
- Sin Fecha de Ingreso → el camión va en su Fecha de Agendamiento: "Por aprobar" (borde punteado) si la solicitud está En espera, "Agendado" si está aprobada. Sin fecha de entrega.
- Con Fecha de Ingreso (cotización) → "Ingreso" en esa fecha; entrega = ingreso + días de reparación (días corridos).
- Cotización rechazada → se respeta su Fecha de Ingreso, sin entrega; días en gris "(sin cotización vigente)" y no cuenta en Plazo excedido.
- No aparecen: servicios facturados, solicitudes rechazadas, "Entrega de repuestos".
- Problemas conocidos que NO se reportan con este cambio: ver EXQ-544 sección 7 (días corridos vs "hábiles", borradores fijan plazo, conteo desde las 21:00, "En diagnóstico" por defecto, zona horaria).
