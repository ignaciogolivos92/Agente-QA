# Conocimiento — AGRI (Farm Manager)

Última actualización: 2026-12-03

ERP agrícola multi-tenant de TCIT. Desde el login se accede también a GRABIT, PAKIT, LIKIT y FREIT. Este documento cubre los módulos **Compras y tesorería**, **Bodegaje** y **Control de faenas**.

> **Estado de este conocimiento:** todo sale de leer el **código fuente** (`TCIT/farm-manager`, rama `master`, commit `6ad6a3b` del 25-11-2026). No hay requisitos ni manuales. Describe cómo está programado el sistema, no cómo *debería* comportarse, por lo que todo está en estado `Observado (código)` hasta verificarlo en la app y que el usuario lo confirme. Las referencias `archivo:línea` apuntan a ese commit.

## Repositorios
| Repo | Qué es | Uso para QA |
|---|---|---|
| `TCIT/farm-manager` | La app AGRI: backend Rails (`app/`, API en `app/controllers/api/v1` y `v2`), frontend React (`web_client/app`), Postgres multi-tenant (Apartment) y Sidekiq. | Fuente principal de reglas y flujos. |
| `TCIT/agri-mcp-server` | Servidor MCP con 65 de los ~669 endpoints de la colección de Postman "AGRI / Farm Manager". Login: `POST /login` con email/password o devise_token_auth. | Referencia de endpoints. |
| `TCIT/agri-automation-test` | Cypress (2023). Solo cubre login y mantenedores. | **No hay tests e2e de compras, bodegaje ni faenas.** |
| `TCIT/agrit-knowledgebase-scraper` | Cloud Function en Python (1 commit, 02-11-2023) que extrae el texto de un sitio hasta 4 niveles. Su ejemplo apunta al **centro de ayuda de AGRI: https://ayuda.agri.so/hc/es-419** (Zendesk). | Sin código de AGRI. El centro de ayuda es la posible documentación funcional (manual de usuario): revisarlo antes de marcar algo como "por confirmar". |
| `TCIT/agri-harvest-app`, `agri-expo` | Apps móviles (cosecha / Expo). | Fuera de alcance por ahora. |

Acceso: la cuenta de `gh` `IgnacioGOlivos` es miembro de la organización TCIT. No se usan credenciales en texto plano.

## Ambientes
| Ambiente | URL web | URL API | Notas |
|---|---|---|---|
| Test (a confirmar) | https://as-admin-test.agri.cl/ | mismo host, `/api/v1/...` (según código) | El login redirige al SSO `accounts.agri.cl/users/sign_in` (correo corporativo o Google). |

## Mapa de pantallas (menú real del ambiente, leído el 2026-12-01; detalle en entregables/mapa-modulos-agri_2026-12-01.xlsx)
Fuente: recorrido de solo lectura de las 96 pantallas (0 peticiones de escritura). El menú del ambiente difiere de master (`web_client/app/containers/App/menuGroups.js`).

| Grupo | Pantallas (ruta) |
|---|---|
| Compras y tesorería | Egresos y recepciones (/invoices), Ingresos (/incomes), Órdenes de compra (/purchase_orders), Reporte de pagos (/payments), Reporte de aprobación OC (/purchase_orders_report), Reporte de flujo de caja (/cash_flow_report), Solicitudes de cotización (/quotations_request) |
| Bodegaje | Guía de entrada (/goods_receipts), Guía de consumo (/goods_issues), Reporte de inventario (/inventory_report), Traspaso entre bodegas (/warehouse_transfers; según configuración warehouseTransfers), Reporte de consumo de productos (/product_consumption_report) |
| Control de faenas | Faenas (/tasks), Tarja diaria (/tasks_creation), Tarja diaria móvil (/tasks_creation_mobile), Reporte de sueldos (/salary_report), Reporte de tratos (/additional_salary_report) |
| Maquinaria | Faenas de maquinaria (/machine_tasks), Salidas de productos de maquinaria (/oil_receipts) |
| Órdenes de aplicación | Reporte fitosanitario (/phytosanitary), Reporte de ingredientes activos (/active_components_report). **La lista /application_orders no está en el menú** (se abre por URL; avisa "No hay ítems de gasto marcados como Ítem de aplicación"). |
| Control de cosechas | Registro de cosechas (/harvest_tags_list), Impresión de etiquetas QR (/printing_label), Asignación de jefes cosecha (/harvest_allowance), Reporte de rendimiento de cuarteles (/paddock_performance), Reporte de costo por kilo (/cost_per_kilo) |
| Ganadería | Peso (/livestock_weights), Cabezas (/livestocks), Dashboard (/livestock_dashboard) |
| Control de riego | Calicata (/pits), Evapotranspiración (/etos), Riego (/watering_control), Sondas de humedad (/moisture_probes). Sin sectores de riego cargados. /watering_dashboard existe fuera del menú. |
| Cuaderno de campo | /field_notebook (calendario mes/semana/día) |
| Pres y centros de costos | Resumen desviaciones de presupuestos (/budget_report: **página en blanco**), Desembolso mensual (/general_budget_report), Control de presupuesto (/budget_execution_report; carga con POST de consulta) |
| Reportes | Dashboards (/dashboards) |
| Mantenedores (38) | Actividades (/task_types), Bodegas (/warehouses), Categorías/Calibres (/categories), Clasificación agroquímicos (/agrochemical_product_categories), Categoría de CC (/cost_center_categories), Centros de costo (/cost_centers, 521), Contenedores de cosecha (/harvest_containers), Cuarteles (/paddocks), Clientes (/clients), Direcciones de envío (/shipping_addresses), Distribuciones (/cost_distributions), Empleados (/employees), Estimación de cosecha (/harvest_forecasts), Feriados (/holidays), Implementos de seguridad (/implement_items), Ingredientes activos (/active_components), Ítems de gasto (/expense_items, 241), Jornadas (/working_times), Métodos de pago (/payment_methods), Nebulizadoras (/machines), Notas (/notes), Lotes ganaderos (/livestock_batches), Organizaciones (/organizations), Presupuestos (/budgets), Productos (/products), Proveedores (/providers), Clasificación de proveedores (/provider_classifiers), Sectores de riego (/irrigation_areas), Tasa de interés (/vat_rates), Tipo de documentos (/taxable_types), Tipos de impuestos (/invoice_tax_types), Tractores (/tractors, título "Maquinaria"), Tratos (/extra_payment_types), Temporada Agrícola (/agricultural_seasons), Unidades (/units), Usuarios (/users), Firmas (/signatures), Configuración de Aprobación (/multiple_approval_setting) |
| Historial de cambios | /versions (auditoría: tipo, usuario, acción, fecha, detalle) |
| Cuenta | Configuraciones (/configs: horas mensuales por mes, horas extras, fecha de cierre, clima, decimales, límite de contenedores), Corrección de datos (/data_correction), Activar módulos (/activate_modules), Anuncios y notificaciones (/announcements) |

- Módulos apagados en Activar módulos (01-12): Documentos, IoT, Informe a la medida, Datawarehouse.
- Fuera del menú: /accumulations (Acopio, funciona), /application_orders, /watering_dashboard, /custom_bi (vacío), /datawarehouse (pide URL). Responden 302 (no disponibles): /machine_report, /iot_meteorology, /iot_humidity, /paddock_georeferences, /erp_control_area, /livestock_categories, /gps_devices, /farm_documents, /custom_report, /tasks_performance (Rendimiento por faenas, antes listado aquí).
- No guardar ni ejecutar sin autorización: Cuenta > Configuraciones, Corrección de datos y Activar módulos afectan a todo el tenant.

Tabla anterior (código master, 2026-11-25), conservada:
| Módulo | Pantalla | Ruta | Permiso (grupo) |
|---|---|---|---|
| Compras y tesorería | Egresos y recepciones | `/invoices` | Compras y tesorería |
| | Ingresos | `/incomes` | |
| | Órdenes de compra | `/purchase_orders` | |
| | Reporte de pagos | `/payments` | |
| | Reporte de aprobación OC | `/purchase_orders_report` | |
| | Reporte de flujo de caja | `/cash_flow_report` | |
| | Solicitudes de cotización (Nuevo) | `/quotations_request` | |
| Bodegaje | Guía de entrada | `/goods_receipts` | Bodegaje |
| | Guía de consumo | `/goods_issues` | |
| | Reporte de inventario | `/inventory_report` | |
| | Traspaso entre bodegas | `/warehouse_transfers` | Deshabilitado si la configuración `warehouseTransfers` está apagada. |
| | Reporte de consumo de productos | `/product_consumption_report` | |
| | Acopio | `/accumulations` | |
| Control de faenas | Faenas | `/tasks` | Control de faenas |
| | Tarja diaria | `/tasks_creation` | |
| | Tarja diaria móvil | `/tasks_creation_mobile` | |
| | Reporte de sueldos | `/salary_report` | |
| | Reporte de tratos | `/additional_salary_report` | |
| | Rendimiento por faenas | `/tasks_performance` | |

Mantenedores relacionados: Bodegas, Productos, Proveedores, Clasificación de proveedores, Métodos de pago, Tipo de documentos, Tipos de impuestos, Centros de costo, Ítems de gasto, Actividades (task_types), Empleados, Jornadas, Tratos, Feriados, Configuración de aprobación (multiple_approval_setting), Usuarios y Firmas.

## Flujo de punta a punta (Observado, código)
```
Solicitud de cotización ──(aprobación/adjudicación)──▶ Orden de compra ──(N autorizaciones según monto)──▶ OC aprobada
        │                                                                                                    │
        └─ invitación a proveedores → respuesta del proveedor o respuesta manual                            ▼
                                                    Egreso/recepción (factura, guía) ──▶ movimiento de bodega (entrada de stock)
                                                       │  └─ recepción parcial de OC por % (máx. 100%)        │
                                                       ▼                                                       ▼
                                                    Pago (individual / masivo / pago total de OC)          Guía de consumo / OA / traspaso
Faenas (tarja) ──▶ costo = sueldo × horas / horas mensuales ──▶ faenas de contratista → se facturan en un Egreso (contractor_distribution)
```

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

## Observado en la app (as-admin-test, 2026-11-26)
- Tenant: Agricola Sutil S.A. (organización activa id 79). Usuario de pruebas: `asistencia@agri.so` (Administrador; es el súper aprobador de cotizaciones).
- Configuración (GET /api/v1/settings): inventory_restrictions=true, stock_in_transit=true, quotation_award_approval=true (3 aprobaciones), deadline=23-11-2026, working_days/monthly_hours_cost=189, warehouseTransfers=true, more_tax=true, recoverable_non_recoverable_tax=true, factura exige OC (createInvoiceWithPurchaseOrder).
- Flujo SC observado: crear → queda "Pendiente 0/3" (internamente status `approved` y envía correo a los proveedores con email) → respuesta del proveedor o "Responder manual" → elegir el proveedor en la vista `/quotation_request_view/:id` → "Aprobar Cotización" x3 → "Generar Orden de compra" (`/purchase_orders/new?qr=ID&qr_provider_id=ID`) → SC "Adjudicada". "Cancelar Solicitud" solo aparece con el proveedor ya respondido.
- OC: acciones de fila con title (Editar, Eliminar, Aprobar, Rechazar, Ver, Replicar; Desaprobar/Anular cuando hay autorización). Crear OC notifica por correo a admins/secretarias. El diálogo de aprobación lista como destinatario a un aprobador real (no aprobar sin confirmar el despacho de correos).
- Egresos: el listado devuelve 0 para cualquier rango (E4). La "recepción interna" (tipo 0) no exige OC; la "Factura electrónica" sí.
- Egresos (pruebas del 2026-11-26): **la exportación "Planilla Excel" sí trae los egresos** (16 en el período), así que el problema está en el listado (GET /api/v1/invoices), no en los datos. Sirve como alternativa para verificar qué se creó. La exportación no descarga directo: muestra un aviso "Puede descargar el archivo" con un ícono que hay que pulsar.
- Egresos: no se puede agregar una línea de servicio (Aceptar deshabilitado con todo completo). Al elegir "Servicios" se activa solo "Distribuir costos por hectáreas", con el centro de costo 0/0.
- Egresos: el vencimiento puede quedar antes que la emisión (no hay validación). La emisión tiene min = fecha de cierre y se reemplaza en silencio.
- Egresos: validaciones que funcionan: número duplicado por proveedor ("Número de egreso ya ingresado", en el campo); número no numérico (400 del servidor); cantidad y precio ≤ 0 o texto (el campo se vacía sin mensaje).
- Bodegas de prueba: "Test" (exige imputación: centro de costo, ítem y actividad) y "Test2" (no la exige). **Desde el 27-11 13:19 se llaman "Bodega costea a la entrada" (id 1, antes Test) y "Bodega costea a la salida" (id 2, antes Test2)**; son las únicas bodegas del tenant. Producto de prueba usado: (12) UREA GRANULADA / UREA PERLADA (kg).
- El campo de fecha de las guías tiene min = fecha de cierre y reemplaza en silencio las fechas anteriores (E5).
- La pantalla de Traspaso (asistente de 3 pasos) no está en master: QA corre una rama más nueva.

## Órdenes de compra: crear, editar y eliminar (observado en la app, 2026-11-27, código `73f53bd`)
- Formulario: organización, emisión (min = cierre), despacho (min = emisión), proveedor, otros correos (validados), número (sugiere máx + 1), condición de pago, observaciones, SC, condiciones comerciales, área ERP; líneas de producto o servicio. Sin líneas no se puede guardar.
- Proveedor sin correo: aviso "Sin correos seleccionados: la orden no se enviará al proveedor".
- La bodega Test2 **sí exige imputación en la OC** hasta elegir la bodega; luego se ocultan ítem, actividad y centro de costo (no es `atEntrance`).
- Toda línea se guarda con `code_alt_price: USD` y `alt_price = precio / dólar del día`, porque la cuenta tiene `currency_countable = USD`. El listado y el total del formulario muestran USD ($4.82 para CLP 5.000). La UREA se envía con `tax_free = true` (IVA 0).
- Validaciones que funcionan: número duplicado al crear y editar (400 "El número de orden ya fue utilizado", sin tocar líneas); correo inválido; cantidad negativa; precio ≤ 0; OC sin líneas; editar o eliminar una OC con fecha anterior al cierre (400 "No puede ser editado/eliminado el registro…").
- Editar y Eliminar solo aparecen en OC sin autorizaciones (aprobada: ver, detalles, documento, replicar, reenviar, desaprobar, anular). El servidor no lo valida: **probado** el 27-11 con la OC 20; PUT y DELETE sobre una OC aprobada responden 200 (E14).
- "Aprobar" y "Rechazar" solo aparecen si el total de la OC (en la moneda contable, USD en este tenant) cae en algún rango de `multiple_approval_settings`. Con el rango 1 a 999.999.999, una OC de CLP 1.000 (USD 0,96) no se puede aprobar (PurchaseOrderListItem.js:91-104). Observado.
- El diálogo de aprobación muestra el total en CLP ("$5.000") y como destinatario un aprobador real del cliente, que no se puede quitar. Aprobar envía el correo.
- Bodega "costea a la entrada": la línea exige centro de costo, ítem de gasto y actividad. "Costea a la salida": solo bodega, producto, cantidad y precio. Cambiar de bodega sin recargar deja "Aceptar" deshabilitado.
- Eliminar: diálogo "¿Estás seguro…? Cancelar / Sí, eliminar". No hay mensaje de éxito al crear, editar ni eliminar.
- Para filtrar una OC directo: `/purchase_orders?number=N&providerId=ID`.

## Reporte de pagos (observado en la app, 2026-11-27, código `73f53bd`)
- Ruta `/payments`. No se crean pagos aquí (sin botón +); se crean desde Egresos e Ingresos. Por defecto filtra el día actual.
- Filtros: Desde/Hasta, Nº de folio (coincidencia exacta), Beneficiario, Tipo de movimiento (Egreso/Ingreso), Nº, Razón social, Método de pago. "Limpiar búsqueda" no recarga: hay que pulsar Buscar. Cada búsqueda tarda unos 25 s.
- Tarjetas: Diferencia = Total ingresos − Total egresos (de los pagos listados).
- Acciones por fila (⋮): Ver comprobante (`/payment_view/:id`), Editar, Eliminar (diálogo "Atención … Cancelar / Sí, eliminar"). El rol restricted_secretary no ve el ⋮ (código).
- Formulario Editar pago: Folio (pasa a "Nº de cheque" con Cheque), Monto (tope = saldo pendiente + monto actual; descarta el "-"), Fecha (min = cierre), Método de pago (`<select>` nativo: Sin método, Transferencia, Cheque, Deposito, Efectivo, Cuotas, Crédito, Cargo Bancario), Fecha de vencimiento de cheque (solo Cheque), Descripción.
- Al 27-11 el tenant tenía solo 3 pagos (todos del 27-11): 332211 (egreso FE 4455, $7.140), 7444 y 7448 (ingreso FE 7788). El 7448 se eliminó en la prueba.

## Guía de entrada (observado en la app, 2026-11-27, código `73f53bd`)
- Ruta `/goods_receipts` (formulario en `/goods_receipts/new` y `/goods_receipts/:n`). Listado: solo Número, Fecha y Acciones (Editar, Eliminar; "Ver" solo en traspasos). Filtra por defecto el día actual y vuelve a "hoy" al recargar.
- Formulario: número (sugiere máx + 1; duplicado → ícono ⊗ sin texto y Aceptar deshabilitado; acepta 0 y negativos), fecha (min = cierre, **sin max**), descripción (no obligatoria aunque el aviso la pide), líneas de producto/servicio con el mismo formulario de línea que OC (WarehouseMovementGuideForm).
- Restricción de inventario verificada: crear con fecha anterior a un movimiento posterior → 400 "Existen movimientos posteriores a la fecha de este documento, el último es un(a) Guía de Entrada tiene el número N" (toast con enlace "Ver"). También bloquea editar solo la descripción.
- Cancelar en la edición sí descarta las líneas marcadas para borrar (BUG-OC-02 no ocurre aquí).
- Al 27-11 solo existía la guía 2 (20-11-2026, de otra persona, ABAMAX en bodega 1). Al editarla, el formulario muestra 23-11 (E5).
- Al 30-11 hay además una guía 3 (27-11) **de otra persona**: KEYLATE MAGNESIO 0 L y UREA GRANULADA 6 kg en bodega 2. No tocarla. Para pruebas usar UREA PERLADA en bodega 2 (stock base 2, del egreso 900002) y evitar UREA GRANULADA para no bloquear esa guía por la restricción de inventario.

## Centro de ayuda (ayuda.agri.so, revisado 2026-11-30)
Zendesk público, 65 artículos (API: `/api/v2/help_center/es-419/articles.json`), casi todos de 2023-2024. No hay artículos de Guía de entrada ni de editar/eliminar OC o pagos. Estado: "Documentado", por confirmar con el usuario.
- Restricción de inventario: intencional, evita registrar documentos con movimientos posteriores; sin restricción se puede crear/editar/eliminar sin considerar la fecha de cierre (art. 14842130147859).
- Pagos de facturas de venta (ingresos): totales o parciales (anticipos); se ven en Reporte de pagos, que permite exportar (art. 33745969246611). Respalda el resultado esperado de BUG-PAG-05.
- OC: al aprobar se envía correo a los proveedores; botón Reenviar (art. 16317324434707). Correo a usuarios según "monto mínimo (recepción email)" configurado en Mantenedores › Usuarios (art. 21239115548819).
- Guías de despacho: se registran desde Egresos (tipo "Guía de despacho", "No costea") (art. 18887686022803).
- Divisas visibles en la tabla de Egresos (art. 27122209530259). Nada sobre el total de OC en USD.

## Faenas (observado en la app, 2026-11-30; manual: ayuda.agri.so art. 14490443819667)
- `/tasks`: listado con tarjetas (Faenas, Jornadas, Sin jornada, Horas, Total costos). Hasta la fecha de cierre: solo "Visualizar Faena"; después: Editar y Eliminar (títulos en Tooltip: usar `getByTitle`).
- Botón + es un speed dial: Tarja diaria móvil, Tarja diaria (múltiples) y Nueva faena (`.MuiFab-root` nth(2) tras hover en el último).
- Nueva faena: Tipo de faena depende del ítem de gasto. Viene activado "Método de distribución: Distribuir costos por hectáreas"; para un centro de costo, desactivarlo y marcar la casilla del CC (clic en el `li`, no en el texto). Al elegir empleado se agrega su bono automático (Prueba: Bono Diario $20.000).
- Tope diario verificado (F2): 400 "Se superan las horas de trabajo diarias para el trabajador 'X'" (toast ~3,5 s). -2 h bloquea Guardar; **0 h se acepta**.
- Confirmar/Desconfirmar: en la mañana del 30-11 no aparecían en la pantalla (rol admin). En la reejecución de las 14:15 sí aparecen en todas las filas, también en periodo cerrado; master los oculta con `!closedPeriod`. Llevan diálogo "¿Estás seguro de confirmar/desconfirmar N faena(s)?" y llaman a POST /api/v1/tasks/confirm_tasks o desconfirm_tasks {payload:[ids]}. Confirmada → Visualizar + Desconfirmar. El servidor igual deja PUT/DELETE (E28). Speed dial: "Crear labor" (antes "Nueva faena") y botón nuevo "Crear múltiples faenas".
- Eliminación individual (diálogo con faena, empleado y fecha) y masiva (casilla + "Eliminar" → POST massive_delete_tasks). La masiva bloquea faenas con egreso; la individual no (riesgo, código).
- Empleados de prueba: 182117439 Prueba (id 2752), 99999991-4 Prueba 1..4 (Prueba 1 id 2767, Prueba 2 id 2768). CC (100) Administracion id 6276; ítem AA Recup Gastos id 3472; tipo Responsabilidad - Administrativos id 3963.
- Dato raro ajeno: faena 20-11 del empleado "test" con 256 h y $10.000.000.000.

## Guía de consumo (observado en la app, 2026-11-30, código `73f53bd`; sin artículo en el centro de ayuda)
- Ruta /goods_issues; editar /goods_issues/{número}; ver /goods_issue_view/{id} (pestaña nueva). API: GET/POST /api/v1/goods_issues, PUT/DELETE /api/v1/goods_issues/{id}. Aprobar = PUT con goods_issue.approved_at.
- Acciones: sin aprobar → Editar, Eliminar, Ver, Aprobar (requiere approveConsumerGuide); aprobada → Editar (solo admin) y Ver. No hay Desaprobar. Acciones → Exportar (Excel, Softland).
- Formulario: número = máx + 1, fecha min = cierre y sin max; precio deshabilitado (costo de bodega). El ítem de gasto se filtra por la familia del producto y la actividad filtra los CC; al cambiar la actividad se limpia el CC.
- Al crear, la cantidad queda limitada al stock (0, negativa y > stock bloquean Aceptar). Al editar no (E30). Restricción de inventario: 400 "Existen movimientos posteriores…" con el aviso duplicado.
- Datos: UREA PERLADA (product_id 11170) en bodega 2, stock 2; ítem (510108-1409) Fertilizantes id 3548; actividad Aplicaciones - Azufre id 3977; CC (55-C03) Nogales Chandler C03 id 6624. Guías ajenas: 2 (20-11, aprobada) y 3 (23-11).

## Tarja diaria (observado en la app, 2026-11-30, código `73f53bd`; ayuda: art. 15765070547475 y 33746259990931, casi solo imágenes)
- Ruta /tasks_creation. GET /api/v1/multiple_tasks?task_date=… (tasks#prepare: empleados activos, faenas del día y última faena de cada uno); POST /api/v1/multiple_tasks (tasks#multiple_create, sin transacción).
- Una fila por empleado activo: ítem, tipo de faena, cuartel, CC (filtrado por cuartel), jornada, descripción (input name="descriptions", sin id), pago total (costo estimado), + pago extra, Última Faena. "Distribuir por hectárea" activado por defecto.
- Las filas con "*" se precargan con la faena del día. El envío incluye todas las filas con jornada y tipo. Aceptar exige que todas las filas visibles estén completas o vacías (TasksCreation/index.js:112-119).
- Valida horas diarias (400 "Se superan las horas…"). Fecha min = cierre (reemplaza en silencio); sin max.
- Datos de QA que quedan por pedido del usuario: faenas 114 (Prueba 3, 9 h) y 115 (Prueba 4, 4,5 h) del 30-11, "QA tarja …". Prueba 3 id 2769, Prueba 4 id 2770; CC SJ Ciruelos D Agen 2021 C09 id 6492; tipo Agrupador id 4595.

## Reporte de consumo de productos (observado en la app, 2026-12-01, código `73f53bd`; sin artículo de ayuda)
- Ruta /product_consumption_report. GET /api/v1/product_consumption_report (start_date, end_date, type_filter 0-3, warehouse_id, cost_center_selected[]); GET …/export (job + aviso "Puede descargar el archivo" con ícono que baja un .xlsx desde S3); GET …/softland; POST …/countable_tango.
- Suma órdenes de aplicación (por end_time y paddock.cost_center), guías de consumo (sin traspasos), faenas de maquinaria y salidas de petróleo. Si van todos los CC, el servidor no filtra las guías (entran las sin CC).
- Para que la búsqueda funcione en este ambiente hay que elegir pocos CC (≤ ~260). Datos de noviembre para cuadrar: OA ABAMAX 10 L $527.520 (CC 6492), guía 2 ABAMAX 2 L $20.000 (sin CC), guía 3 KASUMIN 20 L $39.800 (CC 6276).

## Cambios en el código 02-03/12/2026 (Observado, código; vigilancia TCIT)
Fuente: `TCIT/farm-manager` master hasta `e95c410532` (prod v1918 según #3620) y PRs abiertos. Informe: entregables/novedades-tcit_2026-12-03.md.
| # | Cambio | Estado | Fuente |
|---|---|---|---|
| CH1 | Nuevo switch de cuenta "Distribución por hectárea por defecto en faenas, tarja diaria y salidas de petróleo" (`accounts.cost_distribution_by_ha`, Configuración › Funcionalidades). Si está apagado, Nueva faena, Crear múltiples, Tarja y Salida de petróleo ya **no** vienen con "Distribuir por hectárea" activado. Migración lo enciende solo en 20 tenants, entre ellos `as-admin` (no dice nada de `as-admin-test`). Responde en parte la duda "¿Distribuir por hectárea por defecto?" de faenas y tarja: es configurable por cuenta. | Observado (código) | #3612 (`d6a843c713`), #3619 (`6c988691fd`) |
| CH2 | Faena por hectárea con CC sin potreros activos con área: ahora 400 "Los centros de costo seleccionados no tienen potreros activos con área; no se puede distribuir por hectárea" (antes ZeroDivisionError/500). | Observado (código) | #3611 |
| CH3 | OC: el rango de aprobación (cuántas autorizaciones y si aparecen Aprobar/Rechazar) usa el total en moneda contable solo si la cuenta tiene `currencyCountable`; si no, el total en moneda local. Total del formulario y listado ajustados a la misma lógica. Toca la duda del 27-11 (rangos en USD o CLP) y E2. | Observado (código) | #3601 (`64841f19d5`), #3608 (`0bc8f6ec15`) |
| CH4 | OC: al elegir el proveedor se carga su condición de pago; antes un `useEffect` la pisaba al abrir una OC existente (27 OC en 17 tenants quedaron sin condición de pago en prod). | Observado (código + PR) | #3619, cuerpo de #3620 |
| CH5 | Egreso: si el IVA fue editado (`ivaEditedAt`), la vista muestra el IVA guardado y "-" en el IVA por línea, en vez del desglose calculado. | Observado (código) | #3619 |
| CH6 | Egresos: el tipo de impuesto por defecto (si no hay uno configurado) pasa a ser el primero **recuperable**. Toggle NC/ND depende solo de crear/editar y del filtro SUTIL. | Observado (código) | #3606, #3602 |
| CH7 | **PR abierto #3620 (no en master):** Configuración guardaba días trabajados vacíos y costo/horas extra 0 cuando el mes no tiene `monthly_hours_config`, pisando la cuenta; con `working_days` NULL `TaskCreateService` rechaza todas las faenas (pasó en terraida el 02-12). Arreglo: no enviar horas vacías y backend ignora valores vacíos o costo ≤ 0. Relación posible con E36 ("No se encuentran configuradas las horas mensuales…") y con F1/F2 (divisor de costo y tope mensual). | Observado (PR) | #3620 |
| CH8 | **PR abierto #3620:** traspasos entre ambientes (`warehouse_transfers#another_tenant`, `#warehouse_transfer`) cambiaban al schema de los params sin validar; ahora origen = tenant del request y destino del mismo holding, si no 403. Proveedores (índice) serializaba la cuenta con secretos (tokens SII, Nubox, Buk, Likit, ERP, clave LEM); ahora sin secretos. Mismo patrón que E1. | Observado (PR) | #3620 |
| CH9 | **PR abierto #3618:** Egreso: guardar antes de que cargue la cuenta muestra "La configuración de la cuenta aún no se carga…" (antes TypeError). Carga masiva de egresos con archivo ilegible: 400 visible (antes spinner eterno). Sync offline de cosecha con identificador repetido: importa el resto e informa la copia. | Observado (PR) | #3618 |

## Dudas abiertas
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

## Datos de prueba útiles
- Proveedores sin correo (seguros para SC/OC): "Test" 77.685.803-K (id 48626) y "QA-20261119-ProvA" 99.827.889-9 (id 48628).
- Empleados de prueba en la tarja: "Prueba", "prueba", "Prueba 1..4", "test".
- Pendiente de limpieza (no se pueden borrar desde la interfaz por E4): egreso 900001 (id 12910, 10 kg UREA GRANULADA en la bodega Test) y egreso 900002 (id 12912, 2 kg UREA PERLADA en la bodega Test2, emisión 23-11, vencimiento 20-11).
- Antes de crear egresos de prueba, considerar que hoy no se pueden borrar. Crear solo los mínimos necesarios.
- Pendiente de limpieza (2026-11-27): OC 17 (id 26), proveedor Test, emisión 20-11-2026 (antes del cierre), 1 línea UREA PERLADA. No se puede editar ni eliminar desde la app; anularla envía notificación. Esperando la decisión del usuario.
- OC 20 (id 29, 27-11): creada, aprobada 2 veces (2 correos al aprobador del cliente) y eliminada por API en CP-OC-22. No queda en el ambiente. Bodega útil para OC: "Bodega costea a la salida" (id 2).
- OC de prueba: proveedor Test + UREA GRANULADA/PERLADA + bodega Test2 funciona sin imputación. Último número usado: 17.

## Fallos reportados
| ID | Resumen | Severidad | Entregable |
|---|---|---|---|
| E1 | GET /quotations_request expone password_sii, password_nubox, token_nubox y mipyme_password de las organizaciones | Alta (seguridad) | entregables/informe-pruebas-agri-compras-bodegaje-faenas_2026-11-26.docx |
| E2 | Una OC desde SC marca el precio CLP como USD; el total del listado mezcla monedas | Alta | idem |
| E3 | Editar una OC desde SC multiplica el precio por el tipo de cambio ($187.934.400) | Crítica | idem |
| E4 | El listado de egresos devuelve 0 registros | Alta | idem |
| E5 | Una fecha anterior al cierre se reemplaza en silencio por la fecha de cierre | Media | idem |
| E6 | Traspaso: el destino no ofrece opciones | Media | idem |
| E7 | Tarja diaria: tipo de faena sin opciones. **Confirmado 30-11 (BUG-TAR-01)**: la tarja filtra solo por taskType.expenseItemId; Nueva faena también usa taskTypeExpenseItemIds | Media | entregables/pruebas-agri-tarja-diaria_2026-11-30.docx |
| E8 | Montos en CLP mal mostrados en las líneas de guías | Baja | idem |
| E9 (BUG-OC-01) | OC: se agrega y guarda una línea con cantidad 0 (WarehouseMovementGuideForm.js:237 pisa la validación de la 207) | Alta | entregables/pruebas-agri-ordenes-de-compra_2026-11-27.docx |
| E10 (BUG-OC-02) | OC: Cancelar la edición no descarta las líneas marcadas para borrar; se borran al guardar después | Alta | idem |
| E11 (BUG-OC-03) | OC: update valida el cierre con la fecha antigua; por API se guarda una emisión anterior al cierre | Alta | idem |
| E12 (BUG-OC-04) | OC: editar una línea recalcula el precio desde USD (700 → 699,9665) | Media | idem |
| E13 (BUG-OC-05) | OC: emisión anterior al cierre reemplazada en silencio (= E5) | Media | idem |
| E15 (BUG-PAG-01) | Pagos: Editar muestra vacíos el folio y la descripción guardados | Media | entregables/pruebas-agri-reporte-de-pagos_2026-11-27.docx |
| E16 (BUG-PAG-02) | Pagos: monto vacío o 0 deja Aceptar activo; al pulsar se bloquea sin mensaje | Media | idem |
| E17 (BUG-PAG-03) | Pagos: fecha anterior al cierre reemplazada en silencio (= E5) | Media | idem |
| E18 (BUG-PAG-04) | Pagos: cambiar el método de pago descarta la fecha editada | Media | idem |
| E19 (BUG-PAG-05) | Pagos: el pago de un ingreso no se puede subir hasta el saldo pendiente (PaymentForm.js:284-285) | Media | idem |
| E20 (BUG-PAG-06) | Pagos: el menú de acciones queda abierto tras editar o cancelar | Baja | idem |
| E21 (BUG-GEN-01) | Guía de entrada: se guarda una línea con cantidad 0 (= E9) | Media | entregables/pruebas-agri-guia-de-entrada_2026-11-27.docx |
| E22 (BUG-GEN-02) | Guía de entrada: cambiar la cantidad altera el precio (1000 → 1000,0263; = E12) y el PUT deja price_change_day en 0 | Media | idem |
| E23 (BUG-GEN-03) | Guía de entrada: acepta fecha futura y bloquea los movimientos de hoy por la restricción de inventario | Media | idem |

| E24 (BUG-FAE-01) | Faenas: Confirmar/Desconfirmar no aparecían en la pantalla (manual 2.2-2.8). **No se reproduce en la reejecución del 30-11 14:15**: botones presentes y funcionando (log FAE, captura agri-FAE01R-*). Propuesta: cerrar. | Media | entregables/pruebas-agri-faenas_2026-11-30.docx |
| E25 (BUG-FAE-02) | Faenas: Editar muestra vacío el Tipo de faena | Media | idem |
| E26 (BUG-FAE-03) | Faenas: faena de 0 h se guarda con bono diario completo. **Reproducido 30-11 14:20** con un empleado con bono automático (Prueba, faena 107). Causa en master TaskFormContratis.js:157-184: monto fijo si el tipo de pago no depende de la jornada, y `taskHours || horas de jornada` trata 0 como vacío. | Media (por confirmar) | idem |
| E29 (nuevo) | Faenas: al cambiar de empleado en Nueva faena, el bono automático del empleado anterior queda en la tabla a nombre del nuevo (Prueba → Prueba 1). El efecto solo actúa si el empleado nuevo tiene bono. Origen del $20.000 de la faena 100 del 30-11. | Media | evidencias/agri-FAE-log-ejecucion_2026-11-30.md, agri-FAE03R-05 |
| E27 (BUG-FAE-04) | Faenas: Escape cierra el formulario y pierde datos | Baja | idem |
| E28 (BUG-FAE-05) | Faenas: el servidor deja editar y eliminar una faena confirmada (manual 2.2). Reproducido 2 de 2 (30-11; incluso cambiando horas 9→5) | Alta | idem |
| E30 (BUG-GCO-03) | Guía de consumo: al editar se acepta una cantidad mayor que el stock y el stock queda negativo (al crear sí se controla) | Alta | entregables/pruebas-agri-guia-de-consumo_2026-11-30.docx |
| E31 (BUG-GCO-05) | Guía de consumo: el servidor deja eliminar (DELETE 200) una guía aprobada; la pantalla oculta Eliminar | Alta (por confirmar) | idem |
| E32 (BUG-GCO-01) | Guía de consumo: fecha futura reemplazada por hoy sin aviso (el campo no tiene max) | Media | idem |
| E33 (BUG-GCO-02) | Guía de consumo: al editar la línea, la Actividad aparece vacía (se envía igual) | Media | idem |
| E34 (BUG-GCO-04) | Guía de consumo: diálogo de aprobación con la clave sin traducir "seguro-que-desea-aprobar N?" | Baja | idem |
| E35 (BUG-TAR-02) | Tarja diaria: las filas prellenadas de otros empleados (faenas del día incompletas) bloquean Aceptar; solo sirve Limpiar tabla, que borra todo. Si se completan, se reenvían las faenas ajenas | Media (por confirmar) | entregables/pruebas-agri-tarja-diaria_2026-11-30.docx |
| E36 (BUG-TAR-03) | Tarja diaria: con fecha futura (01-12, 15-12) responde 400 "No se encuentran configuradas las horas mensuales…" | Media (por confirmar) | idem |
| E37 (BUG-RCP-01) | Reporte de consumo: con todos los CC (por defecto), Buscar manda 521 IDs en la URL (~14.700 car.) → 400; la tabla queda en $0 sin aviso. Con 260 CC funciona | Alta | entregables/pruebas-agri-reporte-consumo-productos_2026-12-01.docx |
| E38 (BUG-RCP-02) | Reporte de consumo: Exportar Excel con todos los CC → 400, pero el aviso "Puede descargar el archivo" entrega el archivo de la exportación anterior | Alta | idem |
| E39 (BUG-RCP-03) | Reporte de consumo: la API devuelve el precio unitario de OA invertido (consumed/cost_product; controller:42 y :439). La pantalla y el Excel lo recalculan | Baja | idem |
| E40 | Resumen desviaciones de presupuestos (/budget_report): página en blanco | Media (por confirmar) | entregables/mapa-modulos-agri_2026-12-01.xlsx |
| E41 | /signatures: recargar la página o abrirla por URL responde 404 (desde el menú funciona) | Baja | idem |
| E42 | Después de abrir Mantenedores > Notas, el botón de menú quedó inaccesible (no se pudo abrir el menú hasta navegar por URL) | Baja (por reproducir) | idem |

Regresión 2026-11-30 (evidencias/agri-GENR-log-regresion_2026-11-30.md): **siguen** E5, E8, E21, E22 (el campo ya no cambia a la vista, pero se envía 1000.0273; tras editar, price_change_day = 0) y E23.
| E14 (BUG-OC-06) | OC: el servidor acepta PUT (monto de $5.000 a $49.996, sigue "Aprobada") y DELETE sobre una OC aprobada | Alta | entregables/pruebas-agri-ordenes-de-compra_2026-11-27_v2.docx |

## Lecciones aprendidas
- 2026-11-26 — La lógica de AGRI está en controladores grandes (`tasks` 2.500 líneas, `invoices` 2.200), no en los modelos. Para encontrar una regla, busca `error:` en el controlador.
- 2026-11-26 — Varias reglas dependen de la configuración de la cuenta (Account/Setting). Antes de probar, anota qué opciones tiene activas el tenant.
- 2026-11-26 — Antes de crear o aprobar OC en AGRI, confirmar si el ambiente despacha correos: crear una OC notifica a admins/secretarias y aprobar notifica al aprobador, y hay usuarios reales del cliente.
- 2026-11-26 — Automatización: los botones de fila del listado de SC no tienen aria-label (usar el índice: 0 Ver, 1 Editar, 2 Eliminar, 3 More). Los de OC sí tienen title. Los formularios son a pantalla completa y Escape cierra el formulario completo.
- 2026-11-26 — Al hacer clic en un selector antes de que carguen los datos aparece "No options" (no es fallo): esperar o escribir para filtrar.
- 2026-11-26 — Los toasts de error duran menos de 1 s: capturarlos con un ciclo de espera corta inmediatamente después del clic.
- 2026-11-27 — Formularios OC: `fill()` no dispara el onChange de cantidad y precio (el botón Aceptar de la línea sigue deshabilitado). Hay que hacer clic y teclear (`keyboard.type`). Los selects de react-select se abren con focus + tecleo, porque el label intercepta el clic.
- 2026-11-27 — Hay dos botones "Aceptar": el primero agrega la línea y `[data-cy="accept-button"]` guarda la OC. Cancelar es `[data-cy="cancel-button"]`. En la fila del listado, el botón 0 es Editar y el 1 es Eliminar (si la OC no tiene autorizaciones).
- 2026-11-27 — El estado de redux del formulario de OC sobrevive a Cancelar: antes de cada caso de edición, recargar la página.
- 2026-11-27 — La API usa devise_token_auth con tokens que rotan: capturar los headers de una petición de la app (page.on('request')) justo antes de usarlos; tras una recarga caducan (401).
- 2026-11-27 — Para probar reglas del servidor sin tocar datos ajenos, interceptar el PUT de una OC propia con `page.route` y modificar el cuerpo.
- 2026-11-27 — Login al SSO desde Playwright: `require` e `import` no funcionan en run_code. Leer `.env` abriendo `file:///…/.env` en otra pestaña; las credenciales nunca pasan por el chat. Después de 2 intentos fallidos, parar y pedir al usuario que inicie sesión (para no bloquear la cuenta).
- 2026-11-27 — Los botones con Tooltip de MUI pierden el atributo `title` después del primer hover. Hay que ubicarlos por índice de fila (Aprobar = botón 2 en una OC pendiente) y comprobar el texto del diálogo antes de confirmar.
- 2026-11-27 — El ambiente test es compartido: otros usuarios crean y modifican OC mientras se prueba. Conviene hacer la prueba destructiva (aprobar → DELETE) en una sola ejecución, sin pausas, y verificar el estado por API justo antes.
- 2026-11-27 — El listado filtra con `start_date` igual a la hora actual. Para consultar una OC por API, usar un rango de fechas propio.
- 2026-11-26 — Los tests automáticos existentes (Cypress 2023) solo cubren mantenedores, así que estos tres módulos no tienen cobertura e2e.
- 2026-11-27 — Reporte de pagos: el menú ⋮ queda abierto e intercepta clics; pulsar Escape antes de abrir otra fila. El método de pago es un `<select>` nativo: usar `selectOption`, no clic. Las capturas de elemento con `[role="dialog"]` pueden recortar otra zona: preferir captura de página y leer `disabled` del botón.
- 2026-11-27 — No confiar en `isEnabled()` justo después de teclear: confirmar con captura. En pagos, Aceptar se ve habilitado pero bloquea al pulsar.
- 2026-11-27 — Fallos de fecha de cierre reemplazada en silencio (E5) aparecen en guías, OC y pagos: revisar en cada formulario con fecha.
- 2026-11-27 — **Nunca usar `nth(findIndex(...))` sin comprobar que el índice sea ≥ 0**: `nth(-1)` apunta a la última fila. Así se eliminó por error la guía 3 (propia) en vez de abrir la guía 2. Verificar además el número en el formulario antes de guardar o eliminar.
- 2026-11-27 — Solo actuar sobre registros propios salvo autorización explícita: el clasificador bloquea guardar o eliminar registros ajenos (guía 2).
- 2026-11-27 — Formulario de línea: el input de precio comparte contenedor con "Exento de IVA"; ubicarlo con `[role="dialog"] input[type="number"]:not(#qty-input):not([name="number"])`. Tras elegir un producto, el label "Producto" deja de coincidir con `^Producto$`: cancelar y reabrir para otra consulta.
- 2026-11-27 — Para revisar stock sin escribir: abrir "Nueva guía", elegir producto y bodega, leer "Stock: N" y cancelar; o mirar GET /api/v1/inventory/index en el Reporte de inventario.
- 2026-11-30 — Antes de marcar algo "por confirmar", buscar en el centro de ayuda (API de Zendesk, JSON, sin login). Cubre poco de compras y bodegaje, pero sirve como fuente para reglas de inventario, pagos y correos de OC.
- 2026-11-30 — Antes de una regresión, comparar el commit analizado con origin/master (`git diff --stat`), pero recordar que QA corre otra rama: la verdad es la app. La sesión de AGRI dura menos de 3 días; pedir al usuario que inicie sesión.
- 2026-11-30 — En un ambiente compartido, elegir para las pruebas un producto y bodega que nadie esté usando, para que la restricción de inventario no bloquee documentos ajenos.
- 2026-11-30 — Patrón repetido en AGRI: la pantalla oculta Editar/Eliminar según el estado (OC aprobada, faena confirmada), pero el servidor no lo valida. Probarlo por API en cada módulo con estados.
- 2026-11-30 — Patrón repetido: el formulario de edición muestra vacíos campos que sí están guardados (folio de pago, tipo de faena). Revisar siempre que al abrir Editar se vean todos los valores.
- 2026-11-30 — En Faenas, Escape cierra el formulario completo; para cerrar listas usar Tab. Los campos con valor ya no coinciden con `^Etiqueta$`: ubicar inputs por id (employeeId, workingTimeId, expenseItemId, taskTypeId, costDistributionId) o por valor.
- 2026-11-30 — El ambiente de test cambia durante el día sin aviso (BUG-FAE-01 desapareció entre la mañana y la tarde). Al iniciar cada sesión, anotar el hash de `main.*.js` y su last-modified para poder probar un despliegue. Las opciones de react-select se ubican con `[id*="-option-"]`, no con role=option.
- 2026-11-30 — Al reutilizar un formulario para varios casos, los datos arrastrados contaminan el resultado (bono de Prueba en la faena de Prueba 1). Para cada caso, abrir un formulario nuevo; si se cambia un campo con efectos (empleado), revisar la tabla de pagos extra antes de guardar.

- 2026-11-30 — En los botones de las filas de guías, el title se pierde después del hover (MUI Tooltip): usar el índice (Editar 0, Eliminar 1, Ver 2, Aprobar último) y comprobar el texto del diálogo. En la fecha del formulario `fill` no siempre aplica: teclear dígitos (ddmmaaaa) y leer el valor del POST. Para evaluar Aceptar, leer `button.disabled` después de quitar el foco, no `isEnabled()`.
- 2026-11-30 — En pantallas que envían varios registros a la vez (tarja), proteger los datos ajenos con page.route sobre el POST: dejarlo pasar solo si trae los IDs autorizados y, si no, abortarlo y guardar el cuerpo como evidencia. Quitarlo al final con page.unroute.
- 2026-11-30 — El usuario pidió no borrar los registros de la tarja (114, 115). Antes de limpiar al final de una prueba, revisar si el usuario pidió conservar los datos.
- 2026-12-01 — En reportes con selector de CC, probar siempre con "todos" (por defecto) y medir el largo de la URL: con muchos IDs en GET el servidor responde 400 sin cuerpo. Para cuadrar un reporte, llamar a la API sin filtro de CC y comparar con los documentos de origen.
- 2026-12-01 — Las descargas de Playwright quedan en evidencias/ con nombre automático: renombrarlas con el prefijo del flujo. Sin Python en el equipo, un .xlsx se lee descomprimiéndolo (unzip) y leyendo sheet1.xml y sharedStrings.xml con node.
- 2026-12-03 — Antes de probar Faenas o Tarja, revisar el switch "Distribución por hectárea por defecto" en Configuración: desde #3612 cambia el estado inicial del formulario y explica diferencias entre tenants. Ojo: mientras #3620 no esté desplegado, **guardar Configuración puede borrar las horas de la cuenta** y dejar el tenant sin poder crear faenas: no guardar Configuración en el ambiente de test sin confirmarlo.
- 2026-12-01 — Para recorrer muchas pantallas sin escribir: abrir cada una desde el menú (algunas rutas no cargan por URL directa) y registrar con page.on("request") toda petición que no sea GET. Las listas de mantenedores no usan <th>: leer el texto del main. Lotes de ~15 pantallas por llamada (cada una tarda ~6 s).
