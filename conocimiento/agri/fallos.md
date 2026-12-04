# AGRI (Farm Manager) — Fallos reportados

Fallos encontrados y su estado. Índice y contexto general en [conocimiento.md](conocimiento.md).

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
| E29 (nuevo) | Faenas: al cambiar de empleado en Nueva faena, el bono automático del empleado anterior queda en la tabla a nombre del nuevo (Prueba → Prueba 1). El efecto solo actúa si el empleado nuevo tiene bono. Origen del $20.000 de la faena 100 del 30-11. | Media | evidencias/agri/2026-11-30/agri-FAE-log-ejecucion_2026-11-30.md, agri-FAE03R-05 |
| E27 (BUG-FAE-04) | Faenas: Escape cierra el formulario y pierde datos | Baja | idem |
| E28 (BUG-FAE-05) | Faenas: el servidor deja editar y eliminar una faena confirmada (manual 2.2). Reproducido 2 de 2 (30-11; incluso cambiando horas 9→5) | Alta | idem |
| E30 (BUG-GCO-03) | Guía de consumo: al editar se acepta una cantidad mayor que el stock y el stock queda negativo (al crear sí se controla) | Alta | entregables/pruebas-agri-guia-de-consumo_2026-11-30.docx |
| E31 (BUG-GCO-05) | Guía de consumo: el servidor deja eliminar (DELETE 200) una guía aprobada; la pantalla oculta Eliminar | Alta (por confirmar) | idem |
| E32 (BUG-GCO-01) | Guía de consumo: fecha futura reemplazada por hoy sin aviso (el campo no tiene max) | Media | idem |
| E33 (BUG-GCO-02) | Guía de consumo: al editar la línea, la Actividad aparece vacía (se envía igual) | Media | idem |
| E34 (BUG-GCO-04) | Guía de consumo: diálogo de aprobación con la clave sin traducir "seguro-que-desea-aprobar N?" | Baja | idem |
| E35 (BUG-TAR-02) | Tarja diaria: las filas prellenadas de otros empleados (faenas del día incompletas) bloquean Aceptar; solo sirve Limpiar tabla, que borra todo. Si se completan, se reenvían las faenas ajenas | Media (por confirmar) | entregables/pruebas-agri-tarja-diaria_2026-11-30.docx |
| E36 (BUG-TAR-03) | Tarja diaria: con fecha futura (01-12, 15-12) responde 400 "No se encuentran configuradas las horas mensuales…" | Media (por confirmar) | idem |
| E37 (BUG-RCP-01) | Reporte de consumo: con todos los CC (por defecto), Buscar manda 521 IDs en la URL (~14.700 car.) → 400; la tabla queda en $0 sin aviso. Con 260 CC funciona | Alta | entregables/agri/pruebas-agri-reporte-consumo-productos_2026-12-01.docx |
| E38 (BUG-RCP-02) | Reporte de consumo: Exportar Excel con todos los CC → 400, pero el aviso "Puede descargar el archivo" entrega el archivo de la exportación anterior | Alta | idem |
| E39 (BUG-RCP-03) | Reporte de consumo: la API devuelve el precio unitario de OA invertido (consumed/cost_product; controller:42 y :439). La pantalla y el Excel lo recalculan | Baja | idem |
| E40 | Resumen desviaciones de presupuestos (/budget_report): página en blanco | Media (por confirmar) | entregables/agri/mapa-modulos-agri_2026-12-01.xlsx |
| E41 | /signatures: recargar la página o abrirla por URL responde 404 (desde el menú funciona) | Baja | idem |
| E42 | Después de abrir Mantenedores > Notas, el botón de menú quedó inaccesible (no se pudo abrir el menú hasta navegar por URL) | Baja (por reproducir) | idem |

Regresión 2026-11-30 (evidencias/agri/2026-11-30/agri-GENR-log-regresion_2026-11-30.md): **siguen** E5, E8, E21, E22 (el campo ya no cambia a la vista, pero se envía 1000.0273; tras editar, price_change_day = 0) y E23.
| E14 (BUG-OC-06) | OC: el servidor acepta PUT (monto de $5.000 a $49.996, sigue "Aprobada") y DELETE sobre una OC aprobada | Alta | entregables/pruebas-agri-ordenes-de-compra_2026-11-27_v2.docx |
