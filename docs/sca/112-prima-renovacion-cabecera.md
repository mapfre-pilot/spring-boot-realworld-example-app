# SCA2: Prima de Renovación en la cabecera

**Appian TEST · 17/12/2026 · MCP `appian-dev-mcp-c90b`.** Único objeto modificado: `SCA2_obtenerDatosCabeceraLive` (v6 → v7). Aprobado por ggalv10 («Activar en SCA2», manteniendo el texto «NO DISPONIBLE»). No se crearon ni modificaron solicitudes ni datos.

## Problema heredado de SCA

La cabecera muestra `Prima actual / Prima renovación`. La parte de renovación se lee de `cargaCabecera.respuestaImportes.respuestaImportes.dtrenovacion.importe` y, si viene vacía, se pinta «NO DISPONIBLE».

SCA (`SCA_obtenerDatosCabecera`) y SCA2 llamaban a `cargaCabecera` solo con `invocarCarterizacion` e `invocarEstruage`. Como no pedían `invocarImportes`, el servicio respondía `Importes: -1 No ejecutado` y `respuestaImportes: null`, así que la renovación salía «NO DISPONIBLE» con cualquier póliza.

La consulta SOAP antigua `IConsultarPolizaPreRenovacion.obtenerPolizaPrerenovada` está comentada en las dos cabeceras. Solo sigue activa en el alta de SCA (`SCA_AltaSolicitudAnulacion`).

## Cambio

En `SCA2_obtenerDatosCabeceraLive` se añade `invocarImportes:"true"` al body de `cargaCabecera`. Es la misma petición, sin llamadas nuevas; el resto del cálculo y el texto «NO DISPONIBLE» no cambian. [Diff SAIL v6 → v7](sail/112-prima-renovacion-cabecera.patch).

**Caché de cabecera:** sin ajustes. Las filas de `SCA2 Datos Cabecera` se construyen con la regla en vivo (alta, Web API de refresco y PM diario de las 07:05), así que recogen el importe cuando exista. Una fila vigente conserva el valor anterior hasta su caducidad (05:00 del día siguiente). El detalle de solicitudes finalizadas sigue mostrando lo guardado, como hasta ahora.

## Verificación en TEST

| Prueba | Resultado |
| --- | --- |
| `cargaCabecera` como antes (0001421707002) | `Importes: -1 No ejecutado`, `respuestaImportes: null` |
| `cargaCabecera` con `invocarImportes` (22 pólizas) | `Importes: 00 Operación correcta` en todas; `dtrenovacion` vacío en todas |
| SOAP pre-renovación (cia 1), mismas pólizas | «LA POLIZA NO SE ENCUENTRA EN SITUACION DE PRE-RENOVACION» o «LA POLIZA NO EXISTE» |
| `testRule` de v7 (0001421707002, 0005657301230, 0731580567045, 0732600004696) | Sin errores; carterización y tipo de productor iguales; renovación «NO DISPONIBLE»; 2,1–5,4 s (v6: 4,0 s para 0001421707002) |

Entre las pólizas de TEST con vencimiento hasta marzo de 2027 no apareció ninguna en pre-renovación, por lo que **queda pendiente validar con una póliza pre-renovada** que el importe se pinta (formato `544.41€ / 600.12€`).

## Paquete y reversión

Añadido al paquete parcial **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`): `success: true, added: 1`. Para revertir, quitar la línea `invocarImportes:"true",` o restaurar la v6 desde el historial de Appian.
