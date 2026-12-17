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

Entre las pólizas de TEST con vencimiento hasta marzo de 2027 no apareció ninguna en pre-renovación, por lo que quedaba pendiente validar con una póliza pre-renovada (ver fase 2).

## Paquete y reversión

Añadido al paquete parcial **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`): `success: true, added: 1`. Para revertir, quitar la línea `invocarImportes:"true",` o restaurar la v6 desde el historial de Appian.

## Fase 2: origen SOAP de pre-renovación (17/12/2026)

Con las pólizas pre-renovadas que facilitó ggalv10, `cargaCabecera` con `invocarImportes` seguía devolviendo `dtrenovacion` vacío. El importe sí lo devuelve el SOAP `IConsultarPolizaPreRenovacion.obtenerPolizaPrerenovada` (compañía 41), el mismo que usa el alta de SCA. ggalv10 aprobó usarlo en la cabecera de SCA2 («aplicalo»).

**Cambios en TEST:**

- Nueva `SCA2_obtenerPolizaPrerenovada` v1 (`_a-0000f0e0-3395-8000-9d5b-011c48011c48_5927110`), basada en `SCA_obtenerPolizaPrerenovada` v2 con entradas `numPoliza` y `codCia`; reutiliza `SCAC_obtenerPolizaPrerenovadaIntegracion` sin modificarla. [SAIL](sail/112-SCA2_obtenerPolizaPrerenovada.sail).
- `SCA2_obtenerDatosCabeceraLive` v7 → v8: llama al SOAP solo para pólizas NSE (no Autemis ni Vida), muestra `planespago[1].impprimatotal` (o `impprimatotalperiodo`) y quita `invocarImportes`, que no traía el dato. «NO DISPONIBLE» se mantiene si no hay renovación. [Diff v7 → v8](sail/112-prima-renovacion-cabecera-v8.patch).
- Las dos en **SCA2 Mejoras 14-12-2026** (`added: 2`).

**Caché:** sin cambios. El SOAP se ejecuta solo al construir la cabecera en vivo (fallo de caché, alta, Web API de refresco y refresco diario); después la prima sale de la fila cacheada hasta las 05:00 del día siguiente.

**`testRule` de v8** (sin errores ni timeouts, 2,2–3,6 s):

| Póliza | Prima actual / renovación |
| --- | --- |
| 0732600000527 | 314.27€ / 330.95€ |
| 0732600003262 | 190.8€ / 214.37€ |
| 0732600005628 | 275.56€ / 297.59€ |
| 0732200129769 | 383.16€ / 433.37€ |
| 0731580195719 | 255.6€ / 285.02€ |
| 0732600002676 | 333.06€ / 352.67€ |
| 0732600005634 | 243.1€ / 258.39€ |
| 0732600002478, 0732600005100, 0732600003416, 0732600004522, 0732600005097, 0732600004521, 0732600000513, 0731480115289 | prima actual / NO DISPONIBLE (el SOAP dice «no se encuentra en situación de pre-renovación») |
| 0739388003864 | NO DISPONIBLE / NO DISPONIBLE («la póliza no existe» con compañía 41) |

**Reversión:** restaurar `SCA2_obtenerDatosCabeceraLive` v7 desde el historial de Appian y quitar `SCA2_obtenerPolizaPrerenovada` del paquete.

**En pantalla** (alta SCA2, CFERNA7, sin guardar la solicitud):

| 0732600000527 | 0732600003262 | 0732600002478 (sin renovación) |
| --- | --- | --- |
| ![314.27€ / 330.95€](img/112-prima-0732600000527.png) | ![190.8€ / 214.37€](img/112-prima-0732600003262.png) | ![332.94€ / NO DISPONIBLE](img/112-prima-0732600002478.png) |
