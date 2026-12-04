# Conocimiento — ServeQ (Servicio de equipo)

Última actualización: 2026-11-25

Portal de gestión de contratos de mantención y reparación de la flota de vehículos de Carabineros de Chile (proveedor: Salfa; desarrollo: TCIT). Todo lo de este archivo es `Observado` en la exploración del 2026-11-25 salvo que diga `Confirmado`.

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

## Ambientes
| Ambiente | URL web | URL API | Notas |
|---|---|---|---|
| QA | https://serveq-qa.tcit.cl | https://serveq-qa.tcit.cl/api/v1/ | Autorizado por el usuario (2026-11-25). Login en `/`, credenciales en `.env`. Usa Socket.IO (`/socket.io/`). |


## Sin clasificar

Si aparece algo aquí (por ejemplo, agregado desde el otro equipo antes de separar los archivos), muévelo al archivo del tema que corresponda.
