# SCA2: indicadores de prima en la simulación del alta de Hogar

**Appian TEST · 14/12/2026 · MCP `appian-dev-mcp-c90b`.**

La simulación del alta de pólizas `NSE-Hogar` envía siempre `indicadorDevolucionPrima = "S"` e `indicadorReservaPrimas = "N"`, tanto en la detección de PRRA como en la validación NSE del alta. El cambio no modifica la lógica de los demás ramos ni la simulación al mecanizar.

## Cambios en TEST

| Objeto | UUID | Versión | Cambio |
| --- | --- | --- | --- |
| `SCA2_AltaSolicitudPage` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20055716` | v64 → v65 | Pasa `polizaNSEHogar` por nombre en la llamada directa de detección de PRRA. |
| `SCA2_simularAnulacion` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20051692` | v18 → v19 | Pasa el indicador de Hogar que ya venía en `infoSolicitud` a la llamada de validación NSE y devuelve por separado la marca que se guardará en el alta. |
| `SCA2_simularAnulacionAltaNse` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20051650` | v2 → v3 | Añade el parámetro booleano `polizaNSEHogar` (por defecto, falso), fija los dos indicadores SOAP para Hogar y separa la marca de reserva persistida. |

**Antes.** La devolución en el alta de Hogar quedaba en `"N"` al no informarse un valor. La reserva procedía de `SCA2_posibilidadReservaPrima` (el servicio devuelve `mca_modificable_reserva` para la causa; si falta, se usa `"N"`). Si NSE rechazaba un indicador en `"S"` por no admitir reserva o devolución, la regla reintentaba con ese indicador en `"N"`, como se describe en la [ronda 25](46-ronda25-reserva-prima-autorizacion.md).

**Después.** Las dos llamadas identifican Hogar a partir de `local!tipoPoliza = "NSE-Hogar"` en el alta. El clasificador de origen reconoce los prefijos `073` y `873` del número de póliza normalizado a 13 caracteres. Para Hogar, la regla envía `"S"/"N"` en el orden devolución/reserva y no reintenta rebajando la devolución. Para el resto se mantienen los valores de entrada, el resultado del catálogo y los reintentos. `SCA2_simularAnulacionPoliza` sigue copiando los dos valores al cuerpo SOAP sin modificarlos.

La reserva del catálogo para Hogar se devuelve por separado en `result.mcaRsvPrimaAlta`. La validación del alta la entrega a `SCA2 CMD Alta` como `mcaRsvPrima`, en vez de persistir el `"N"` fijo del SOAP. Para los demás NSE, la marca que se guarda sigue siendo la reserva final tras los posibles reintentos; la rama wAutemis no cambia.

## Simulación al mecanizar (sin cambios)

`SCA2_MecanizacionPrincipal` v23 (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20060481`) detecta Hogar comparando el origen de póliza con `cons!SCA2_TXT_NSE_HOGAR`. En NSE, `sAnulacionS` envía **`"S"/"N"`** para Hogar y **`"N"/"S"`** para los demás. La rama `sAnulacionN` envía **`"N"/"N"` también para Hogar**: su resultado se usa si no hubo intento por `sAnulacionS` (por ejemplo, porque el alta guardó `mcaRsvPrima = "N"`) o si ese intento no tuvo éxito. Se dejó esta interfaz intacta; la marca guardada sigue siendo independiente de los indicadores fijos del alta.

## Verificación en TEST

| Caso sintético (`testRule` sobre `SCA2_simularAnulacionAltaNse`) | Devolución | Reserva | Marca de reserva para el alta |
| --- | --- | --- | --- |
| Hogar | `"S"` | `"N"` | `"N"` |
| Control no Hogar | `"N"` | `"N"` | `"N"` |

Los indicadores de la tabla son los devueltos por la regla como `mcaDevolucionPrima` y `mcaReservaPrima`, derivados de los mismos valores que se pasan a la integración. Ambos casos devolvieron `diagnostics.error: null` y ninguna marca de reintento. La evaluación de `SCA2_simularAnulacion` confirmó la devolución `"S"` para Hogar y `"N"` en el control, con `mcaRsvPrima = "N"` en ambos. NSE devolvió `Unmarshalling Error` con los datos sintéticos: se verificaron los indicadores calculados por Appian, no una simulación aceptada por el servicio. No se hizo una prueba visual.

`validateDesignObjects`: `hasErrors: false` en los tres objetos; casos guardados **3/3** en `SCA2_simularAnulacionAltaNse`, **2/2** en `SCA2_simularAnulacion` y **1/1** en `SCA2_AltaSolicitudPage`, sin fallos. La relectura confirmó las tres versiones nuevas y que el SAIL de mecanización no cambió.

## Paquete y reversión

Los tres objetos están en **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`). La interfaz ya estaba incluida; el MCP añadió las dos reglas (`added: 2, failed: 0`) y `getPackage` confirmó los tres objetos.

Para revertir, restaurar primero `SCA2_AltaSolicitudPage` v64 y `SCA2_simularAnulacion` v18; después restaurar `SCA2_simularAnulacionAltaNse` v2, que no admite el parámetro nuevo.
