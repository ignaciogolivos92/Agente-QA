# Conocimiento — USM: Plataforma de Vinculación con el Medio (VcM)

Última actualización: 2026-12-01 (documentación + exploración de solo lectura del ambiente de test con rol Registrador).

> Fuente: carpeta `C:\Users\Ignacio Gonzalez\Desktop\Nueva carpeta\documentacion USM` (solo lectura), 7 archivos:
> - **LEV**: `v2_Levantamiento-USM-VcM (1).docx` (TCIT, v2.0, 03-08-2026, MVP ajustado a presupuesto).
> - **RT**: `02-Requerimientos Técnicos VcM (1).pdf` (USM, Dirección General de Tecnologías).
> - **FLU**: `04 Flujo Plataforma Reportabilidad VcM.png` (proceso DGVM).
> - **ARQ**: `05 Diagrama de Arquitectura VcM.png` (igual al de RT p. 3).
> - **MAIL**: `Instructivo de Integración Servicio de envío de correos.pdf` (USM).
> - **OCP**: `guia-openshift-2026-10-21.md` (propuesta técnica TCIT, no validada en clúster).
> - **VPN**: `MANUAL_WATCHGUARD_VPN.pdf` (VPN institucional).
> Todo lo de este archivo es `Documentado` (sale de los documentos), no `Observado` ni `Confirmado` por el usuario.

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

## Qué es
Plataforma web que reemplaza el Google Forms con que la USM registra las actividades de **Vinculación con el Medio (VcM)**. Sirve para la **acreditación institucional (CNA)**: cada actividad se registra, se revisa y queda aprobada con trazabilidad. MVP (etapa 1): registro y aprobación de actividades **unidireccionales** (charlas, seminarios, exposiciones) y **bidireccionales** (con interacción y valor mutuo con actores externos, con componente de investigación). Fuera de esta etapa: reportería, indicadores, análisis de impacto, mantenedores con UI, notificaciones internas (campana) e integración con SIGA/DWI (LEV §2, §3).

## Ambientes
| Ambiente | URL web | URL API | Notas |
|---|---|---|---|
| Test (autorizado por el usuario 01-12) | https://plataformavcmtest.usm.cl | https://backend-plataformavcmtest.usm.cl | Login solo con cuenta USM (Entra ID); el usuario inicia sesión manualmente. Sin Swagger público. /healthz y /readyz 200 (versión 1.0.0). |
| Desarrollo / Producción | Pendiente | Pendiente | OpenShift institucional, ambientes separados (RT §6). Según OCP (21-10-2026) aún no había despliegue. |
| Prototipo | https://prototipo-usm-2.netlify.app/ | — | Anexo 2 de LEV. No explorado. |
| API correo (TEST) | — | https://api-emails-general-test.apps.oc.usm.cl | GET /authorization/get_token; POST /project/custom-send (JSON); POST /project/custom-send-attach (multipart) (MAIL §1). Secreto en variable OpenShift PROJECT_KEY. |
| API Banner | — | IP interna 10.30.17.137:8444 (LEV §6 preg. 2) | Requiere red USM (VPN WatchGuard, servidor accede.usm.cl, SAML con Office 365 + MFA) (VPN). |

## Stack (RT §2-9, LEV §4)
- Front React + Vite + TypeScript; back Go (REST, OpenAPI/Swagger); batch Python; PostgreSQL; MinIO (S3) para evidencias; Microsoft Entra ID (OAuth2/OIDC) + JWT con expiración y refresh; RBAC; OpenShift (Podman/Docker); GitLab (Git Flow simplificado, SemVer, Merge Requests).
- Seguridad obligatoria: HTTPS, consultas parametrizadas (SQLi), XSS, CSRF, no datos sensibles en errores/logs/localStorage/sessionStorage/cookies inseguras, Ley 21.719 (datos personales), informe OWASP Top 10 y análisis estático al cierre.
- Logs centralizados con niveles INFO/ERROR/DEBUG/ALERTAS y request/correlation ID; readiness y liveness probes.

## Roles (RBAC)
| Rol | Qué hace | Fuente |
|---|---|---|
| Registrador | Crea/edita registros (Borrador, Observado, Edición), elimina Borrador, envía a revisión; vista Mis Registros | LEV V-03, FLU (Administrador/Registrador) |
| Responsable | Ve en solo lectura las actividades donde figura como responsable (Mis Actividades) | LEV V-04 |
| Revisor/Aprobador | Bandeja de revisión: aprueba, observa, rechaza | LEV func. 1, V-05 |
| Administrador | Sin funciones descritas en el MVP | LEV, RT §5 |
| Super Administrador | Reabre un registro Aprobado a Edición con motivo y respaldo. En FLU es quien revisa y valida (DGVM) | LEV func. 10, FLU |
Asignación de roles por scripts de BD (sin UI) en etapa 1 (LEV §2).

## Estado técnico informado (OCP, 21-10-2026; no verificado por QA)
- Frontend: 88/110 pruebas aprobadas (22 fallos preexistentes) y typecheck con errores.
- Esquema: el SQL de Compose crea `usm_vcm`, pero el backend consulta `usm_pvcm`.
- Sesiones en memoria (`MemorySessionStore`): se pierden al reiniciar; una sola réplica.
- `/readyz` no revisa dependencias; sin credenciales Entra el backend arranca sin rutas de VcM (health 200 engañoso).
- `.dockerignore` no excluía `.env` (bloqueo de seguridad pendiente). Sin Dockerfile de producción para el frontend.
- Ruta de autenticación: `/backend/auth/login` → Entra → `/backend/auth/callback` → SPA `/auth/callback` → `/backend/auth/me` (200). Sin sesión, `/backend/auth/me` debe dar 401. Cookies Secure, HttpOnly, SameSite=Lax.
- OCP §11 trae una lista de pruebas de aceptación de despliegue reutilizable como casos.


## Sin clasificar

Si aparece algo aquí (por ejemplo, agregado desde el otro equipo antes de separar los archivos), muévelo al archivo del tema que corresponda.
