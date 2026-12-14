# SCA2: listado inicial sin filtro por NUUMA para supervisores

**Appian TEST · 14/12/2026 · MCP `appian-dev-mcp-c90b`.** Único objeto de diseño modificado: `SCA2_Buscador` (v55 → v56).

El [listado inicial acotado por NUUMA](95-buscador-filtro-nuuma.md) se mantiene para los usuarios que no pertenecen a **SCA2 Supervisores** (ID 1608). La excepción comprueba la pertenencia de la cuenta logueada con `cons!SCA2_GRP_SUPERVISORES`; no se basa en el perfil CORE ni en la pertenencia a Administradores.

Para los supervisores no se aplica el filtro por ID de solicitud a los records activo e histórico. Siguen vigentes los demás filtros (incluidos estado y línea), la paginación, la exclusión de solicitudes provisionales y la deduplicación entre activo e histórico. En la tabla mixta, la consulta por NUUMA que aporta información de CORE se conserva, pero no restringe las filas SCA2 de los supervisores. Las búsquedas explícitas no cambian.

## Verificación de solo lectura

Se comprobó la pertenencia real al grupo. Se evaluó el listado con la sesión supervisora del MCP y, para la cuenta no supervisora, con su pertenencia y NUUMA como entradas de la evaluación. No se probaron las sesiones en la UI.

| Caso | v55 | v56 |
| --- | --- | --- |
| Supervisor (`devin`) | 11 activas, 0 históricas | 386 activas, 87 históricas; sin filtro por NUUMA |
| No supervisor (SISANS) | 44 activas, 4 históricas | 44 activas, 4 históricas; 0 IDs fuera de CORE en la primera página |
| Supervisor, primera línea de negocio | — | 284 activas, 72 históricas; el filtro de línea se mantiene |
| No supervisor, sin NUUMA | — | 0 resultados |
| Búsqueda explícita por una póliza válida | 1 resultado | 1 resultado |

`testInterface` de la versión publicada en la sesión supervisora: `error: null`, `timedOut: false`, `truncated: false`. No se cambiaron grupos ni se crearon o modificaron solicitudes.

## Paquete y reversión

`SCA2_Buscador` v56 quedó incluido en **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`). El MCP confirmó 1 objeto añadido, 0 fallos y la presencia del buscador en el paquete. No se actualizó el paquete de noviembre.

[Diff SAIL v55 → v56](sail/105-buscador-supervisores.patch). Para revertir la excepción, recuperar v55 del historial de la interfaz.
