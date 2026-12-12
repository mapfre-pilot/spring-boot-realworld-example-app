# 91 · Regresión Playwright de SCA2

La [guía de QA](../../qa/sca2-regresion-playwright/README.md) explica cómo instalar y ejecutar la suite contra Appian TEST después de cada despliegue, autenticar cuentas básicas o SSO, elegir etiquetas y publicar resultados JUnit en Octane.

El **Bloque 1** consulta el buscador, la bandeja de errores, el cuadro de mando, variables, permisos y Reportes ANL sin tramitar pólizas. Con un launcher MCP TEST de solo lectura, comprueba si se crearon nuevos registros en `SCA2 Error` durante cada caso.

El **Bloque 2** registra flujos completos asistidos, uno por póliza reservada, con precontroles de reglas, clientes y CORE. El operador hace el recorrido en Chrome de escritorio y contrasta el resultado de CORE con `SCA2 Solicitud` y los nuevos registros de `SCA2 Error`. No se activa en una ejecución normal. La guía recoge la cobertura parcial del Excel de calidad, la preparación de evidencias y qué pasos no están automatizados.

## Seguimiento TEST — 12/12/2026

- **CFERNA7, Bloque 1:** pasaron paginación, permisos de operador y TASK-95 en Chrome de escritorio reutilizado por CDP. CORE devolvió 55 solicitudes para su NUUMA; las 47 del ámbito activo/histórico de SCA2 coincidieron exactamente con el listado paginado. Los tres casos tienen vídeo, captura final y controles de consola, red y `SCA2 Error`.
- **TASK-102, Bloque 1:** pasó con la sesión de SISANS ya autenticada en Chrome de escritorio. SISANS no pertenece a `SCA2 Piloto` ni a `SCA2 Supervisores`; abrió el buscador clásico sin parámetros, sin **Refrescar** ni enlaces de administración SCA2. Se conservaron el vídeo, la captura final y los controles de consola, red y `SCA2 Error`. No se cerró la sesión. El secreto de JJGONZ2 está caducado y no se reintentó.
- **Bloque 2:** detenido antes del alta. La póliza de prueba de Verti del plan de calidad pasó la consulta de CORE (HTTP 200); la API de clientes devolvió HTTP 500 `UNKNOWN_ERROR` al interpretar el JSON. No se llamó a reglas para esa póliza ni se siguió con otras. Autorización fuera de norma se excluyó porque CFERNA7 no puede **Aceptar**. Cero pólizas gastadas y cero solicitudes nuevas.
