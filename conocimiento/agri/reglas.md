# AGRI (Farm Manager) — Reglas de negocio

Reglas de negocio y hallazgos del código, cada una con su estado (Confirmado / Observado) y fuente. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Reglas de negocio — Compras y tesorería
| # | Regla | Estado | Fuente |
|---|---|---|---|
| C1 | Estados de la OC: UNAPPROVED (pendiente o "Esperando N aprobaciones restantes"), APPROVED, REJECTED y CANCELED (anulada, `voided_in`). | Observado (código) | models/purchase_order.rb:47-67, 130-150 |
| C2 | Cantidad de aprobaciones = `quantity_authorization` del rango de monto (`MultipleApprovalSetting` amount_from..amount_to, entre 1 y 10). Si ningún rango aplica, basta 1. | Observado (código) | purchase_order.rb:134-135 |
| C3 | Con un solo rechazo, la OC queda REJECTED. | Observado (código) | purchase_order.rb:136 |
| C4 | Un usuario no puede autorizar la misma OC dos veces. Tampoco puede autorizar si el total de la OC supera su `max_po_approval_amount`. | Observado (código) | purchase_order_authorization.rb:6; purchase_order_authorizations_controller.rb:68-69 |
| C5 | "Desaprobar" borra **todas** las autorizaciones de la OC, incluidos los rechazos. | Observado (código) | purchase_order_authorizations_controller.rb:208-236 |
| C6 | Al completarse las aprobaciones se envía un correo de OC aprobada (y se dispara la integración ERP si está activa). Si faltan aprobaciones, se envía un recordatorio. | Observado (código) | purchase_order_authorizations_controller.rb:93-101 |
| C7 | El número de OC es obligatorio y único en todo el tenant, no por proveedor. | Observado (código) | purchase_order.rb:17-18 |
| C8 | Si la OC viene de una solicitud de cotización: no se crea si la solicitud está cerrada ni si la cotización del proveedor no tiene las aprobaciones requeridas. | Observado (código) | purchase_orders_controller.rb:813-826 |
| C9 | Solicitud de cotización: estados pendiente/aprobada/rechazada (cancelada)/cerrada. Etiqueta: "Adjudicada" si tiene OC. No se edita si está cerrada. Solo un admin la cierra o reabre. No se cancela si ya tiene OC. | Observado (código) | quotations_request.rb; quotations_request_controller.rb:206-360 |
| C10 | Adjudicación con aprobación (si `quotation_award_approval` está activo): requiere `quotation_award_approvals_required` aprobaciones por proveedor. Cada aprobador tiene "slots" = ceil(requeridas / n° de aprobadores). El correo `asistencia@agri.so` es un **súper aprobador** que puede aprobar todo. | Observado (código) | quotations_request.rb:39-67; quotations_request_authorization.rb:4 |
| C11 | Egreso: el número es obligatorio (o debe venir un documento tributario) y único por proveedor. La fecha no puede ser anterior a la **fecha de cierre** (`Account.deadline`). | Observado (código) | invoices_controller.rb:271-291; api_response.rb:59-72 |
| C12 | Nota de crédito o ajuste (`to_discount_invoice_id`): las líneas deben venir editadas por cantidad o precio, la fecha debe ser ≥ a la de la factura asociada y el monto no puede exceder el del egreso asociado. | Observado (código) | invoices_controller.rb:302-340 |
| C13 | Recepción de OC en un egreso: se registra con un % (100 por defecto). La suma de los % de una OC se limita a 100. | Observado (código) | invoices_controller.rb:400-415 |
| C14 | Un egreso con notas de crédito asociadas no se puede modificar, y una recepción con pagos asociados no se puede eliminar. | Observado (código) | invoices_controller.rb:705, 733 |
| C15 | Egreso con `no_stock`: la mercadería queda "en tránsito o comprometida" y no entra al inventario hasta que llega (`stock_moved_at`). | Observado (código) | invoice.rb:330-337; warehouse_management.rb:440-470 |
| C16 | Pago: se rechaza si la fecha es anterior al cierre. **El servidor no valida** que el monto sea > 0 ni que no supere el saldo pendiente (el modelo Payment no tiene validaciones). | Observado (código) | payments_controller.rb:153-176; models/payment.rb |
| C17 | Pago masivo: paga el saldo pendiente de cada egreso (facturado + adiciones − descuentos − pagado − descuento de línea). | Observado (código) | payments_controller.rb:178-213 |
| C18 | "Pago total" de una OC: paga, por cada egreso recibido, Σ(cantidad × precio) + IVA − pagado, **sin descuentos ni impuestos adicionales**. Es una fórmula distinta a la de C17. | Observado (código) | purchase_order_authorizations_controller.rb:273-327 |

## Reglas de negocio — Bodegaje
| # | Regla | Estado | Fuente |
|---|---|---|---|
| B1 | El stock se calcula a partir de los movimientos de bodega. Entradas: egresos (sin `no_stock`), guías de entrada e ingresos. Salidas: guías de consumo, órdenes de aplicación y salidas de maquinaria. Las bodegas `not_stockeable` se excluyen. | Observado (código) | warehouse_management.rb:390-440 |
| B2 | Costo unitario = promedio ponderado: Σ(cantidad × precio ± signo) / Σ(cantidad ± signo). | Observado (código) | warehouse_management.rb:4-17 |
| B3 | **Restricción de inventario** (solo si `Account.inventory_restrictions`): no se puede crear, editar ni eliminar un movimiento con fecha D si el mismo producto y bodega tienen movimientos posteriores a D. El mensaje es "Existen movimientos posteriores a la fecha de este documento…". | Observado (código) | warehouse_management.rb:89-192 |
| B4 | Los números de la guía de entrada y de la guía de consumo son únicos en todo el tenant. Al crear se sugiere el máximo + 1. | Observado (código) | goods_receipt.rb, goods_issue.rb |
| B5 | Guía de consumo: no se permite fecha futura. **El stock disponible solo lo controla el frontend** (campo cantidad con máximo = stock actual); el backend no lo valida. | Observado (código) | goods_issues_controller.rb:141; components/GoodsIssues/WarehouseMovementGuideForm.js:162-172, 526-530 |
| B6 | Traspaso: crea una guía de consumo en la bodega de origen y una guía de entrada en la de destino, con la misma fecha y descripciones cruzadas. No permite fecha futura. El número del traspaso es único. | Observado (código) | warehouse_transfers_controller.rb:59-133 |
| B7 | La bodega "Bodega Productos Vencidos" (nombre fijo en el código) se excluye del traspaso. | Observado (código) | containers/WarehouseTransfers/index.js:225-250 |
| B8 | Acopio = líneas de la guía de entrada que tienen cuartel (paddock). Se pueden editar o eliminar desde Acopio. | Observado (código) | accumulations_controller.rb |
| B9 | Ajuste de inventario masivo por planilla: genera una guía de entrada o de consumo con la descripción "Ajuste de inventario". | Observado (código) | inventory_controller.rb:243-480 |
| B10 | Stock en tránsito (si `stock_in_transit` está activo): lo pedido en una OC vigente que aún no se factura queda "en tránsito"; lo facturado con `no_stock` queda "comprometido". | Observado (código) | warehouse_management.rb:440-470; inventory_controller.rb:481-600 |

## Reglas de negocio — Control de faenas
| # | Regla | Estado | Fuente |
|---|---|---|---|
| F1 | Costo de la faena = sueldo (líquido si `salary_liquid`, si no bruto) × horas / `monthly_hours_cost` de la cuenta. Una actividad `not_worked` cuesta 0. | Observado (código) | tasks_controller.rb:176-184 |
| F2 | Tope diario: las horas del día del trabajador no pueden superar las horas de la jornada "Completa" ni 24. Tope mensual: no pueden superar `account.working_days` (son horas, aunque el campo se llame "days"). **Los contratistas no tienen tope.** | Observado (código) | services/tasks_services.rb (validate_hours) |
| F3 | No se puede crear, editar ni eliminar una faena con fecha anterior al cierre. | Observado (código) | api_response.rb:74-82; tasks_controller.rb |
| F4 | La creación por rango de fechas exige elegir sábado, domingo y/o feriados según corresponda. | Observado (código) | tasks_controller.rb:267 |
| F5 | Tratos (extra payments): `by_amount` (monto por unidad u hora) o distribuidos. El nombre del trato es único sin importar mayúsculas ni espacios. | Observado (código) | extra_payment_type.rb; tasks_controller.rb:542-660 |
| F6 | Faenas de contratista o cuadrilla: se facturan en un Egreso (`contractor_distribution`) o mediante una OC. Una faena ya facturada no puede volver a facturarse. | Observado (código) | invoices_controller.rb:362-385 |
| F7 | Hay procesos masivos: sábados, semana completa (bono), integración de liquidaciones (payroll), costo empresa y corrección de costos. | Observado (código) | tasks_controller.rb:664-1450 |

## Hallazgos del código para verificar en la app (posibles fallos)
| # | Posible fallo | Cómo probarlo | Fuente |
|---|---|---|---|
| HC1 | **Error 500 al crear una nota de crédito o ajuste de cantidad sobre productos de bodega**: `verify_stock_reduction` usa la variable `appi`, que no existe (debería ser `aapi`). Afecta a Egresos y a Ingresos. | Nota de crédito por cantidad sobre un egreso con productos en bodega, sin movimientos posteriores. | warehouse_management.rb:49 |
| HC2 | Los filtros por estado de la OC no coinciden con el estado que se muestra. "Aprobada" incluye OC con 1 aprobación de N, o con un rechazo; "Pendiente" excluye las que esperan más aprobaciones. | Configurar 2 aprobaciones para un rango, aprobar 1 vez y filtrar. | purchase_order.rb:224-240 vs 130-150 |
| HC3 | Se puede autorizar una OC **anulada** o ya rechazada: no hay validación de `voided_in` ni de un rechazo previo. | Anular una OC y autorizarla desde otra sesión o por API. | purchase_order_authorizations_controller.rb:57-124 |
| HC4 | El tope de monto del usuario también **impide rechazar** OC que superan ese tope. | Usuario con `max_po_approval_amount` bajo que rechaza una OC grande. | purchase_order_authorizations_controller.rb:68 |
| HC5 | Pago: el servidor no valida monto ≤ saldo ni monto > 0, así que se puede sobrepagar o pagar negativo si el frontend lo permite. | Pago mayor al saldo; monto 0 o negativo. | payments_controller.rb:153 |
| HC6 | Pago masivo con fecha anterior al cierre: se salta los egresos y aun así **responde éxito** (`invoicesPaid: 0`). | Pago masivo con fecha anterior al cierre. | payments_controller.rb:190-201 |
| HC7 | El "pago total de OC" ignora descuentos e impuestos adicionales, lo que puede dejar saldos mal pagados. | OC con descuento → recepción → pago total → revisar el saldo. | purchase_order_authorizations_controller.rb:273-327 |
| HC8 | Guía de consumo con fecha futura: el backend no responde nada (cuerpo vacío / error), en lugar de un mensaje. | Fecha de mañana (si el frontend la permite) o por API. | goods_issues_controller.rb:141-171 |
| HC9 | Consumo o traspaso **sin control de stock en el servidor**: el stock puede quedar negativo (por API, por concurrencia o con fecha retroactiva, porque el frontend usa el stock actual y no el de esa fecha). | Consumir con fecha pasada un stock que llegó después. | goods_issues_controller.rb; warehouse_transfers_controller.rb |
| HC10 | Traspaso sin transacción: si falla la guía de entrada, la de consumo queda huérfana. Además, no se valida que origen ≠ destino. | Traspaso con la misma bodega de origen y destino. | warehouse_transfers_controller.rb:83-110 |
| HC11 | Faenas por rango: el tope **mensual** no suma las faenas del mismo lote (`current_validation_hours` se envía pero no se usa). | Crear por rango un mes completo × 9 h para un trabajador cerca del tope. | tasks_controller.rb:214-231; tasks_services.rb |
| HC12 | Si no existe una jornada con "Completa" en el nombre, la validación de horas compara con nil, lo que podría dar error 500. | Revisar el mantenedor Jornadas. | tasks_services.rb |
| HC13 | Horas negativas en una faena: no se validan en el backend. | Faena con −2 h (si el formulario lo permite). | tasks_services.rb |
| HC14 | Ingresos: si falla el guardado, el código usa `invoice.errors`, una variable que no existe en ese controlador, y respondería 500 en vez del mensaje. Impacto bajo. | Difícil de provocar. | incomes_controller.rb:213, 354 |
| HC15 | El egreso se guarda y luego se borra si un documento ya estaba asociado, sin transacción. Hay riesgo de dejar registros parciales. | Doble envío del mismo documento. | invoices_controller.rb:347-357 |
