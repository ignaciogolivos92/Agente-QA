# Conocimiento — AGRI (Farm Manager)

Última actualización: 2026-12-04

ERP agrícola multi-tenant de TCIT. Desde el login se accede también a GRABIT, PAKIT, LIKIT y FREIT. Este documento cubre los módulos **Compras y tesorería**, **Bodegaje** y **Control de faenas**.

> **Estado de este conocimiento:** todo sale de leer el **código fuente** (`TCIT/farm-manager`, rama `master`, commit `6ad6a3b` del 25-11-2026). No hay requisitos ni manuales. Describe cómo está programado el sistema, no cómo *debería* comportarse, por lo que todo está en estado `Observado (código)` hasta verificarlo en la app y que el usuario lo confirme. Las referencias `archivo:línea` apuntan a ese commit.

## Archivos de este conocimiento

| Archivo | Qué contiene |
|---|---|
| [pantallas-y-flujos.md](pantallas-y-flujos.md) | Mapa de pantallas, flujos y lo observado recorriendo la app. |
| [reglas.md](reglas.md) | Reglas de negocio y hallazgos del código, cada una con su estado (Confirmado / Observado) y fuente. |
| [endpoints.md](endpoints.md) | Endpoints de API y detalles técnicos útiles para probar. |
| [cambios-codigo.md](cambios-codigo.md) | Cambios detectados en los repos (vigilancia TCIT) y su impacto para QA. |
| [fallos.md](fallos.md) | Fallos encontrados y su estado. |
| [dudas.md](dudas.md) | Dudas abiertas y resueltas, para no volver a preguntarlas. |
| [datos-prueba.md](datos-prueba.md) | Datos de prueba que funcionaron. Sin credenciales: esas van en .env.<app>. |
| [lecciones.md](lecciones.md) | Dónde suelen aparecer fallos, pasos inestables y qué revisar primero. |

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

## Centro de ayuda (ayuda.agri.so, revisado 2026-11-30)
Zendesk público, 65 artículos (API: `/api/v2/help_center/es-419/articles.json`), casi todos de 2023-2024. No hay artículos de Guía de entrada ni de editar/eliminar OC o pagos. Estado: "Documentado", por confirmar con el usuario.
- Restricción de inventario: intencional, evita registrar documentos con movimientos posteriores; sin restricción se puede crear/editar/eliminar sin considerar la fecha de cierre (art. 14842130147859).
- Pagos de facturas de venta (ingresos): totales o parciales (anticipos); se ven en Reporte de pagos, que permite exportar (art. 33745969246611). Respalda el resultado esperado de BUG-PAG-05.
- OC: al aprobar se envía correo a los proveedores; botón Reenviar (art. 16317324434707). Correo a usuarios según "monto mínimo (recepción email)" configurado en Mantenedores › Usuarios (art. 21239115548819).
- Guías de despacho: se registran desde Egresos (tipo "Guía de despacho", "No costea") (art. 18887686022803).
- Divisas visibles en la tabla de Egresos (art. 27122209530259). Nada sobre el total de OC en USD.


## Sin clasificar

Si aparece algo aquí (por ejemplo, agregado desde el otro equipo antes de separar los archivos), muévelo al archivo del tema que corresponda.
