# 91 · Regresión Playwright de SCA2

La [guía de QA](../../qa/sca2-regresion-playwright/README.md) explica cómo instalar y ejecutar la suite contra Appian TEST después de cada despliegue, autenticar cuentas básicas o SSO, elegir etiquetas y publicar resultados JUnit en Octane.

El **Bloque 1** consulta el buscador, la bandeja de errores, el cuadro de mando, variables, permisos y Reportes ANL sin tramitar pólizas. Con un launcher MCP TEST de solo lectura, comprueba si se crearon nuevos registros en `SCA2 Error` durante cada caso.

El **Bloque 2** registra flujos completos asistidos, uno por póliza reservada, con precontroles de reglas, clientes y CORE. El operador hace el recorrido en Chrome de escritorio y contrasta el resultado de CORE con `SCA2 Solicitud` y los nuevos registros de `SCA2 Error`. No se activa en una ejecución normal. La guía recoge la cobertura parcial del Excel de calidad, la preparación de evidencias y qué pasos no están automatizados.

## Seguimiento TEST — 12/12/2026

- **CFERNA7, Bloque 1:** pasaron paginación, permisos de operador y TASK-95 en Chrome de escritorio reutilizado por CDP. CORE devolvió 55 solicitudes para su NUUMA; las 47 del ámbito activo/histórico de SCA2 coincidieron exactamente con el listado paginado. Los tres casos tienen vídeo, captura final y controles de consola, red y `SCA2 Error`.
- **TASK-102, Bloque 1:** pasó con la sesión de SISANS ya autenticada en Chrome de escritorio. SISANS no pertenece a `SCA2 Piloto` ni a `SCA2 Supervisores`; abrió el buscador clásico sin parámetros, sin **Refrescar** ni enlaces de administración SCA2. Se conservaron el vídeo, la captura final y los controles de consola, red y `SCA2 Error`. No se cerró la sesión. El secreto de JJGONZ2 está caducado y no se reintentó.
- **Bloque 2:** alta y cancelación de la solicitud `15789730` con CFERNA7 (póliza gastada: `0000253500300`). CORE devolvió estado 14 y gestión `FINALIZADA CANCELADA`, nivel 1; `SCA2 Solicitud` confirmó `CANCELADA`, tarea `COMPLETADA`, nivel 1. Sin excepciones JavaScript ni registros nuevos de `SCA2 Error`, pero Playwright falló por 1 error de consola y un `HTTP 404 (image)`. Se conservaron vídeo, captura e informe.
- **Precontroles y pendientes:** la API de clientes respondió HTTP 200 al enviar el criterio JSON serializado. Las otras dos pólizas autorizadas, `0001047017003` y `0732600004696`, devolvieron solicitudes en estado 2 en CORE; no se usaron. No se ejecutó la autorización fuera de norma (CFERNA7 no puede **Aceptar** y la contraseña de JJGONZ2 ha caducado), ni los demás flujos sin una póliza apta. El recorrido clásico completo no equivale al pase de entrada de SISANS. Total: 14 pases, 1 fallo, 9 no ejecutados.
