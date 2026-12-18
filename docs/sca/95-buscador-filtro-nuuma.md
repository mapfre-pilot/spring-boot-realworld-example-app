# SCA2: listado inicial acotado por NUUMA

**Appian TEST · 11/12/2026 · MCP `appian-dev-mcp-c90b`.** Único objeto modificado: `SCA2_Buscador` (v49 → v50). No se crearon ni modificaron solicitudes.

## Comportamiento

SCA obtiene las últimas solicitudes gestionadas con `SCA_consultarUltimaGestionREST(nuuma)`. No filtra por la oficina ni por el creador en Appian. Antes, SCA2 consultaba las solicitudes activas e históricas sin limitar el listado inicial a los IDs que devolvía CORE.

En v50, `SCA2_Buscador` reutiliza `SCA2_obtenerInformacionUsuario` y `SCA2_consultarUltimaGestionREST`. Cruza `idSolicitud` de los records activo e histórico con los `numSolicitud` devueltos para el NUUMA de la sesión. El filtro se aplica antes del recuento, la paginación y la unión de fuentes en la tabla piloto. Sin NUUMA o sin IDs válidos, devuelve cero filas. No hay excepción por perfil.

Estado y línea de negocio refinan el listado ya acotado. Una póliza inválida conserva el listado inicial acotado. Las búsquedas explícitas y el acceso al detalle no cambian: este filtro no sustituye los permisos de acceso a los registros.

## Verificación de solo lectura

Se evaluó en TEST la consulta de la expresión publicada con los NUUMA de las dos cuentas de prueba, verificados mediante `CMP_obtenerNuuma`. Se contrastaron todos los IDs devueltos con los de CORE; no se inició sesión con esas cuentas en la UI.

| Caso | Resultado |
| --- | --- |
| Inicial, JJGONZ2 | 1.460 IDs de CORE; 342 resultados: 289 activos y 53 históricos, 0 fuera de CORE. |
| Inicial, SISANS | 157 IDs de CORE; 54 resultados: 53 activos y 1 histórico, 0 fuera de CORE. |
| Estado Pendiente, JJGONZ2 | 1 resultado, 0 fuera de CORE. |
| Primera línea de negocio | 255 resultados para JJGONZ2 y 42 para SISANS, 0 fuera de CORE y 0 fuera de la línea. |
| Rama mixta inicial del piloto, con SISANS en la evaluación | 54 filas SCA2, 0 fuera de CORE; las filas CORE remitidas a la tabla también estaban dentro del alcance. |
| Póliza válida e inválida | La válida devolvió 1 resultado tanto en v49 como en v50, sin activar el filtro inicial. La inválida conservó los 54 resultados acotados de SISANS. |
| NUUMA vacío / no reconocido por CORE | 0 filas en ambos casos; `testRule` confirmó respuesta vacía para el NUUMA no reconocido. No se provocó una caída del servicio. |

`testInterface` sobre v50 devolvió `error: null` y `timedOut: false` tanto para la entrada directa al buscador como para la entrada desde Decidir Acción.

## Paquete y reversión

El paquete parcial **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`, 121 objetos) ya incluía `SCA2_Buscador`; se comprobó que conserva la referencia al mismo UUID y que v50 es la publicación vigente en TEST. No fue necesario volver a añadirlo.

[Diff SAIL v49 → v50](sail/95-buscador-filtro-nuuma.patch). La versión v49 queda disponible en el historial de Appian y respaldada como texto para reversión.
