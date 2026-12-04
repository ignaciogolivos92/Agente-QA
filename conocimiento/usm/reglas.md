# USM: Plataforma de Vinculación con el Medio (VcM) — Reglas de negocio

Reglas de negocio y hallazgos del código, cada una con su estado (Confirmado / Observado) y fuente. Índice y contexto general en [conocimiento.md](conocimiento.md).

## Reglas de negocio
| # | Regla | Estado | Fuente |
|---|---|---|---|
| U1 | Máquina de estados fija: Borrador → (enviar a revisión) En revisión → Aprobado / Observado / Rechazado. Observado → (reenviar) En revisión. Rechazado es final. Aprobado → (reapertura Super Admin, con motivo y respaldo) Edición → (reenviar) En revisión. | Documentado | LEV func. 10; diagrama de estados (LEV imagen 4); FLU |
| U2 | Solo se puede eliminar un registro en Borrador. Editar solo en Borrador o Edición (V-03); en Observado vuelve al Registrador para corregir. | Documentado | LEV V-03, proceso |
| U3 | Historial completo de estados y trazabilidad, visible en el detalle. | Documentado | LEV func. 10, V-09 |
| U4 | Correo en cada evento: envío a revisión, observación, aprobación, rechazo y reapertura. El correo lleva el nombre de la actividad (dinámico), el estado y el remitente reporte.vcm@usm.cl (por confirmar por DTI). Asunto y contenido los entrega el área funcional. | Documentado | LEV func. 12, MAIL §3-6 |
| U5 | Datos Generales: responsables por correo institucional; autocompletado del nombre con Banner (get_id + get_namesplit) y de sedes con get_sede_fisica; lugar de ejecución USM/Externo/Remoto/Híbrido; guardado en borrador. | Documentado | LEV func. 2, V-06 |
| U6 | Total de participantes internos se calcula automáticamente. | Documentado | LEV func. 5 |
| U7 | Financiamiento: fuentes internas/externas con fondo de origen; "mixto" derivado de la selección del usuario. | Documentado | LEV func. 6 |
| U8 | Ámbito/entorno/contribución/ODS y estrategias regionales (Biobío, Metropolitana, Valparaíso; CTCI Biobío) desde catálogos con ayudas contextuales (popup/modal). Instrumentos de medición opcionales (declarativos). | Documentado | LEV func. 7-8 |
| U9 | Evidencias en MinIO: archivos y enlaces externos + carta de apoyo (del Director/a de la unidad, FLU), clasificados por tipo/categoría/fecha; validar tipo, tamaño, extensión y archivos maliciosos; acceso por RBAC. | Documentado | LEV func. 9, RT §9, FLU |
| U10 | Búsqueda por texto libre con "coincidencia por palabra" y filtros según rol. | Documentado | LEV func. 11, V-12 |
| U11 | Catálogos, unidades, carreras, asignaturas, entidades y colaboradores se cargan desde CSV/Excel (sin UI). | Documentado | LEV §2, §3 |
