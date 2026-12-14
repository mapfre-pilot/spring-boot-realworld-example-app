# SCA2: traducción de estados CORE en el buscador piloto

**Appian TEST · 14/12/2026 · MCP `appian-dev-mcp-c90b`.**

El servicio `consultarSolicitudes` devuelve `codEstSolic`; su CDT `mssConsultarSolicitudesDTO` no declara una descripción. En el buscador piloto se mostraba ese código directamente en las filas CORE. En SCA, `SCA_BuscarSolicitudClientePoliza` pasa el código a `SCA_BuscadorTabla`, que lo traduce con la decisión `SCA_D_EstadosSolicitud`.

- `SCA2_BuscadorTablaPiloto` (v9 → v10) conserva la descripción si viene informada y reutiliza `SCA_D_EstadosSolicitud` para traducir el código cuando falta. Los códigos desconocidos siguen el valor del catálogo (`N/A`).
- `SCA2_Buscador` (v56 → v57) pasa las etiquetas seleccionadas en el filtro **Estado** a la tabla, que usa esas mismas etiquetas para filtrar las filas CORE. Los estados internos, sus filtros y la navegación de SCA y SCA2 no cambian.

## Verificación en TEST

Se evaluó la interfaz publicada con las ocho filas visibles de la póliza `0004339205829`: antes se mostraban códigos y después se obtuvieron estas etiquetas.

| Código | Estado | Filas |
| --- | --- | ---: |
| 3 | Finalizada positivamente | 3 |
| 14 | Cancelada | 1 |
| 18 | Finalizado autorizado (sí anulada) | 1 |
| 6 | Caducada | 3 |

Al seleccionar **Cancelada** y **Caducada**, la evaluación devolvió solo esas cuatro filas. También se comprobó la prioridad de una descripción suministrada, el código desconocido y un filtro sin coincidencias. La suite guardada de la tabla piloto dio `totalCount: 4, passCount: 4, failCount: 0`. La consulta de la póliza al servicio real devolvió `MSSConsultarSolicitudes: null` tanto en SCA como en SCA2; por eso se usaron las filas de la captura en la evaluación. No se verificó visualmente.

## Paquete y reversión

Ambas interfaces están en **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`). No se modificó **SCA2 Caducidad TM 27-11-2026** ni ningún objeto de SCA, SCAC o CORE.

[Diff SAIL](sail/106-estados-core-buscador.patch). Para revertir el cambio, recuperar primero la v56 del buscador y luego la v9 de la tabla piloto.
