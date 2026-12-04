---
name: casos
description: Crear o ejecutar casos de prueba de un módulo y mantener el registro conocimiento/<app>/casos.csv. Usar cuando el usuario pide casos de prueba, una matriz, ejecutar casos o el estado de los casos de un módulo.
argument-hint: <app> <módulo> [crear | ejecutar | estado]
---

# Casos de prueba

Argumentos: `$ARGUMENTS`.

## Antes
- Lee `conocimiento/<app>/casos.csv` (registro único: ID, Caso, Tipo, Modulo, Estado, Detalle_estado, Ultima_ejecucion, Evidencia, Esperado, Obtenido, Documento, Automatizado) y los archivos del módulo en `conocimiento/<app>/`. No dupliques casos que ya existen: reutiliza su ID.
- Si faltan requisitos o hay ambigüedades que bloquean, pregúntalas primero (`plantillas/ambiguedades.md`).

## Crear
- Sigue `plantillas/caso-de-prueba.md`. Cubre flujo feliz, alternativos, errores, límites y roles, cuando el material los mencione.
- ID `CP-<MÓDULO>-NN`, continuando la numeración del registro. Cada caso con su fuente en "Esperado".
- Agrega cada caso nuevo al registro con Estado `Sin ejecutar`.

## Ejecutar
- Ambiente autorizado y solo lectura, salvo que el usuario confirme acciones que crean, modifican o borran datos.
- Estados: `Aprobado` solo con evidencia concreta; `Fallido` con su reporte (`/fallo`); `Bloqueado` con el motivo en Detalle_estado; `Sin evidencia` si el usuario dice que funcionó sin evidencia.
- Evidencias en `evidencias/<app>/<AAAA-MM-DD>/`. Deja un log de ejecución ahí mismo (`<app>-<MÓDULO>-log-ejecucion_<fecha>.md`).

## Registro (casos.csv)
- Separador `;`, UTF-8 con BOM (se abre directo en Excel). Edítalo con `Import-Csv`/`Export-Csv -Delimiter ';'` o con cuidado de las comillas.
- Actualiza Estado, Detalle_estado (ID del fallo o motivo), Ultima_ejecucion, Evidencia y Obtenido. Nunca borres casos.
- Si hay dos filas con el mismo ID (pasa al combinar los dos equipos), deja la de Ultima_ejecucion más reciente.

## Entrega
- Word o Excel en `entregables/<app>/` con nombre y fecha (`pruebas-<app>-<módulo>_<fecha>.docx`); nunca sobrescribas: `_v2`, `_v3`...
- Antes de entregar, pide al subagente `revisor-evidencias` que revise el documento y el registro.
- Propón qué casos `Aprobado` conviene automatizar (ver `tests/`).
