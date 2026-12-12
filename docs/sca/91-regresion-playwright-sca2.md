# 91 · Regresión Playwright de SCA2

La [guía de QA](../../qa/sca2-regresion-playwright/README.md) explica cómo instalar y ejecutar la suite contra Appian TEST después de cada despliegue, autenticar cuentas básicas o SSO, elegir etiquetas y publicar resultados JUnit en Octane.

El **Bloque 1** consulta el buscador, la bandeja de errores, el cuadro de mando, variables, permisos y Reportes ANL sin tramitar pólizas. Con un launcher MCP TEST de solo lectura, comprueba si se crearon nuevos registros en `SCA2 Error` durante cada caso.

El **Bloque 2** registra flujos completos asistidos, uno por póliza reservada, con precontroles de reglas, clientes y CORE. El operador hace el recorrido en Chrome de escritorio y contrasta el resultado de CORE con `SCA2 Solicitud` y los nuevos registros de `SCA2 Error`. No se activa en una ejecución normal. La guía recoge la cobertura parcial del Excel de calidad, la preparación de evidencias y qué pasos no están automatizados.
