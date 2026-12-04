# AGRI (Farm Manager) — Dudas

Dudas abiertas y resueltas, para no volver a preguntarlas. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Dudas abiertas
- (2026-12-04, vigilancia) ¿`as-admin-test` ya tiene #3620 y #3618? Hasta saberlo, no guardar Configuración. ¿Control de cosechas (Registro de cosechas, acopio) entra en el alcance? (#3625)
- (2026-12-01, mapa) ¿La lista de Órdenes de aplicación (/application_orders) se sacó del menú a propósito? ¿"Resumen desviaciones de presupuestos" en blanco es conocido? ¿Acopio debe estar en el menú?
- (2026-12-01, reporte de consumo) ¿Se pueden probar Softland, Inet Centralización y Tango (efectos contables)? ¿Las guías sin CC deben salir en el reporte? ¿Total de cantidad con unidades mezcladas?
- (2026-11-30, tarja) ¿La tarja debe precargar las faenas del día y cómo se guarda una fila nueva sin reenviarlas? ¿Tarja con fecha futura y horas mensuales por mes? ¿Distribuir por hectárea activo por defecto? ¿Limpiar tabla sin confirmación?
- (2026-11-30, guía de consumo) ¿Una guía aprobada se puede editar o eliminar? ¿Debe existir Desaprobar? ¿Número 0 permitido? ¿Fecha futura: avisar o bloquear?
- (2026-11-30, faenas) ¿Se quitó a propósito Confirmar/Desconfirmar de la pantalla? ¿Faena de 0 h permitida y con bono? ¿Origen de la faena de 256 h? ¿Distribución por hectáreas por defecto?
- (2026-11-27, guía de entrada) ¿Descripción obligatoria? ¿Números 0/negativos? ¿Fecha futura permitida? ¿La restricción debe bloquear cambios que no tocan stock? ¿Quién renombró las bodegas Test/Test2?
- (2026-11-27, pagos) ¿Debe avisar si Desde > Hasta? ¿Limpiar búsqueda debería recargar? ¿El comprobante de FE 4455 debe repetir "(10) MANZATE WG"? ¿El filtro de folio debería ser parcial?
- (2026-11-27) ¿El total de la OC debe mostrarse en USD (currency_countable) o en CLP? ¿La UREA es exenta de IVA? ¿El despacho puede ser anterior a la emisión? (Respondida 27-11: sí se autorizó aprobar una OC de prueba.)
- (2026-11-27) ¿Los rangos de aprobación múltiple están pensados en USD o en CLP? Se comparan con el total en USD. ¿Quién desaprobó y dejó en cantidad 0 la OC 20 a las 14:58:56? El ambiente lo usan otras personas: aparecieron OC 18 y 19 que no creó QA.
- ¿`as-admin-test` es ambiente de pruebas? ¿Qué tenant es "as" y qué configuraciones tiene activas (inventory_restrictions, stock_in_transit, quotation_award_approval, warehouseTransfers, more_tax, recoverable_non_recoverable_tax)?
- ¿Qué rol tendrá el usuario de QA y si incluye `max_po_approval_amount` y `show_sensible_cost`?
- ¿Hay requisitos o historias en Jira para estos módulos?
