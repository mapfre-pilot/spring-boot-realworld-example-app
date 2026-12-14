# SCA2 · Simulación de anulaciones FORD por REST

Entorno: Appian TEST. El cambio no requiere nuevos campos ni modifica objetos de SCA, SCAC, CORE o ANL.

## Alta

El formulario calcula `distribuidor` con `SCA2_nombreDistribuidor` a partir de la consulta de póliza (cliente `004` → `FORD`) y lo incluye en `infoSolicitud`. La ruta FORD exige **NSE-Autos** y **`distribuidor="FORD"`**.

- **FORD:** tanto la detección PRRA como la validación consultan `SCAC_posibilidadReservaPrima` a través de `SCA2_posibilidadReservaPrima`. Envían en `infoGeneral.codigoTipoAnulacion` la catalogación del alta sin traducir, con los datos de compañía, producto, acuerdo y clave de producción ya previstos por el catálogo. No envían ninguna marca de reserva al catálogo. La marca resultante (`N` si no se devuelve valor) se conserva como `mcaReservaPrima` y llega a `mcaRsvPrima` por la persistencia existente del alta. Después se simula por REST, reutilizando `SCAC_simularAnulacionPolizaRESTIntegracion`. La detección PRRA sigue el mapeo de SCA clásico (`codSpto="0"`, origen vacío y reserva de simulación `N`, sin sobrescribir la marca de catálogo); en la validación se usa `codSpto="3"`, origen `42` y la marca del catálogo. La traducción `3 → 2`, `4 → 3` sigue aplicándose al tipo de anulación de la simulación, no a la petición de catálogo FORD.
- **NSE-Autos no FORD:** SOAP sin consultar el catálogo. Se solicita reserva `S` solo con catalogación `4`. Se conserva el reintento SOAP ante un rechazo de reserva o devolución y se guarda el indicador final de reserva.
- **Hogar, Vida y wAutemis:** se conservan sus rutas previas. Hogar mantiene el catálogo como fuente histórica de `mcaRsvPrima`, la simulación de alta `S/N` y la persistencia separada de esos indicadores cuando NSE acepta la simulación.

## Mecanización

Para NSE-Autos se vuelve a consultar la póliza con `SCA2_pObtenerPolizaFecha` y se identifica el distribuidor con la misma regla del alta, sin persistir el distribuidor. Para FORD el adaptador REST recibe el acuerdo, el NUUMA y los datos de la simulación; conserva la selección previa del indicador según la marca guardada y el fallback sin reserva. Sin confirmación de FORD se mantiene SOAP. Hogar sigue reutilizando sus indicadores persistidos cuando ambos existen.

El adaptador normaliza la respuesta REST al contrato SCA2 (`success`, `error`, `result`), incluido el código PRRA `4022`, los importes y los controles técnicos. Esta modificación afecta a la **simulación** de mecanización, no al servicio que materializa la anulación.

## Objetos en TEST

Los seis objetos están en `SCA2 Mejoras 14-12-2026` (`631885f9-062b-44b1-b54c-9e60581ddcd3`), confirmado con `getPackage`.

| Objeto | UUID | Versión |
|---|---|---|
| `SCA2_AltaSolicitudPage` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20055716` | 66 → 67 |
| `SCA2_simularAnulacion` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20051692` | 21 → 22 |
| `SCA2_simularAnulacionAltaNse` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20051650` | 3 → 4 |
| `SCA2_simularAnulacionPoliza` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20051194` | 3 → 4 |
| `SCA2_simularAnulacionPolizaRest` (nueva) | `_a-0000f0bf-3e32-8000-9d57-011c48011c48_5885190` | 2 |
| `SCA2_MecanizacionPrincipal` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20060481` | 25 → 26 |

## Verificación

- `validateExpression` con las integraciones sustituidas por respuestas sintéticas: alta FORD (PRRA y validación), SOAP no FORD (catalogaciones 3 y 4; aceptación y reintento), regresión Hogar y selección REST/SOAP de mecanización. También se verificaron el cuerpo REST de PRRA y el normal, y el mapeo de respuestas REST de éxito, PRRA y error de transporte. Resultado: `{"hasErrors":false,"hasWarnings":false,"errors":[],"warnings":[]}`.
- `testRule` sobre el adaptador publicado con entradas nulas y con `deteccionPRRA=true` sin póliza: `result=null`, `diagnostics.error=null`; no se invoca la integración.
- Se releyeron las seis versiones en Appian y se compararon con las expresiones locales. Los respaldos de los cinco objetos preexistentes están en `~/memory/appian_91b2ca/files/sca2-indicadores-hogar/` (`.antes-ford.sail`).
- No se ejecutaron integraciones reales de catálogo o simulación FORD, altas, mecanizaciones ni ANL. No se comprobó la respuesta REST real ni la interfaz visualmente. Vida y wAutemis se revisaron por código, no con ejecuciones completas.
