# AGRI (Farm Manager) — Datos de prueba

Datos de prueba que funcionaron. Sin credenciales: esas van en .env.<app>. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Datos de prueba útiles
- Proveedores sin correo (seguros para SC/OC): "Test" 77.685.803-K (id 48626) y "QA-20261119-ProvA" 99.827.889-9 (id 48628).
- Empleados de prueba en la tarja: "Prueba", "prueba", "Prueba 1..4", "test".
- Pendiente de limpieza (no se pueden borrar desde la interfaz por E4): egreso 900001 (id 12910, 10 kg UREA GRANULADA en la bodega Test) y egreso 900002 (id 12912, 2 kg UREA PERLADA en la bodega Test2, emisión 23-11, vencimiento 20-11).
- Antes de crear egresos de prueba, considerar que hoy no se pueden borrar. Crear solo los mínimos necesarios.
- Pendiente de limpieza (2026-11-27): OC 17 (id 26), proveedor Test, emisión 20-11-2026 (antes del cierre), 1 línea UREA PERLADA. No se puede editar ni eliminar desde la app; anularla envía notificación. Esperando la decisión del usuario.
- OC 20 (id 29, 27-11): creada, aprobada 2 veces (2 correos al aprobador del cliente) y eliminada por API en CP-OC-22. No queda en el ambiente. Bodega útil para OC: "Bodega costea a la salida" (id 2).
- OC de prueba: proveedor Test + UREA GRANULADA/PERLADA + bodega Test2 funciona sin imputación. Último número usado: 17.
