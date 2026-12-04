# AGRI (Farm Manager) — Pantallas y flujos

Mapa de pantallas, flujos y lo observado recorriendo la app. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Mapa de pantallas (menú real del ambiente, leído el 2026-12-01; detalle en entregables/agri/mapa-modulos-agri_2026-12-01.xlsx)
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
