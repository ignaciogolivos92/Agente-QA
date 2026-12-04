# Plantilla — conocimiento de una aplicación

Cada app tiene su carpeta `conocimiento/<app>/` con estos archivos. Para una app nueva, crea la carpeta y copia cada bloque en su archivo.

## conocimiento.md (índice)

```markdown
# Conocimiento — <aplicación>

Última actualización: <fecha>

<Qué es la app, para quién, quién la desarrolla. Estado general del conocimiento.>

## Archivos de este conocimiento
| Archivo | Qué contiene |
|---|---|
| [pantallas-y-flujos.md](pantallas-y-flujos.md) | Mapa de pantallas, flujos y lo observado recorriendo la app. |
| [reglas.md](reglas.md) | Reglas de negocio y hallazgos del código, con estado y fuente. |
| [endpoints.md](endpoints.md) | Endpoints de API y detalles técnicos útiles para probar. |
| [cambios-codigo.md](cambios-codigo.md) | Cambios detectados en los repos y su impacto para QA. |
| [fallos.md](fallos.md) | Fallos encontrados y su estado. |
| [dudas.md](dudas.md) | Dudas abiertas y resueltas. |
| [datos-prueba.md](datos-prueba.md) | Datos de prueba que funcionaron. |
| [lecciones.md](lecciones.md) | Dónde suelen aparecer fallos y qué revisar primero. |
| [casos.csv](casos.csv) | Registro único de casos de prueba. |

## Ambientes
| Ambiente | URL web | URL API | Notas (autorizado por el usuario: fecha) |
|---|---|---|---|

## Sin clasificar
Si aparece algo aquí, muévelo al archivo del tema que corresponda.
```

## pantallas-y-flujos.md
```markdown
| Pantalla / flujo | Ruta | Qué hace | Roles | Estado (Confirmado / Observado) | Fuente |
|---|---|---|---|---|---|
```

## endpoints.md
```markdown
| Método | Endpoint | Qué hace | Parámetros clave | Respuestas vistas | Estado | Fuente |
|---|---|---|---|---|---|---|
```

## reglas.md
```markdown
| # | Regla | Estado (Confirmado / Observado) | Fuente |
|---|---|---|---|
```

## cambios-codigo.md
```markdown
| Fecha | Repo / commit o PR | Qué cambió | Impacto QA | Fuente |
|---|---|---|---|---|
```

## fallos.md
```markdown
| ID | Título | Severidad | Estado (Reportado / Corregido / Descartado) | Caso | Fuente |
|---|---|---|---|---|---|
```

## dudas.md
```markdown
## Dudas abiertas
| # | Duda | Fuente | Fecha |
|---|---|---|---|

## Dudas resueltas
| Fecha | Pregunta | Respuesta |
|---|---|---|
```

## datos-prueba.md
Sin credenciales: esas van en `.env.<app>`.

## lecciones.md
```markdown
- <fecha> — <qué pasó y qué hacer distinto la próxima vez>
```

## casos.csv
Separador `;`, UTF-8 con BOM. Encabezado:

```
"ID";"Accion";"Datos";"Resultado_esperado";"Pasos";"Tipo";"Modulo";"Estado";"Detalle_estado";"Ultima_ejecucion";"Evidencia";"Obtenido";"Documento";"Automatizado"
```

`Accion`, `Datos`, `Resultado_esperado` y `Pasos` siguen el formato de `plantillas/caso-de-prueba.md`. En `Pasos`, los pasos van separados por ` | `.
