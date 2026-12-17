# SCA2 · Simulación de anulaciones FORD por REST

Entorno: Appian TEST. El cambio no requiere nuevos campos ni modifica objetos de SCA, SCAC, CORE o ANL.

## Alta

El formulario calcula `distribuidor` con `SCA2_nombreDistribuidor` a partir de la consulta de póliza (cliente `004` → `FORD`) y lo incluye en `infoSolicitud`. La ruta FORD exige **NSE-Autos** y **`distribuidor="FORD"`**.

- **FORD:** tanto la detección PRRA como la validación consultan `SCAC_posibilidadReservaPrima` a través de `SCA2_posibilidadReservaPrima`. Envían en `infoGeneral.codigoTipoAnulacion` la catalogación del alta sin traducir, con los datos de compañía, producto, acuerdo y clave de producción ya previstos por el catálogo. No envían ninguna marca de reserva al catálogo. La marca resultante (`N` si no se devuelve valor) se conserva como `mcaReservaPrima` y llega a `mcaRsvPrima` por la persistencia existente del alta. Después se simula por REST, reutilizando `SCAC_simularAnulacionPolizaRESTIntegracion`. Ambas simulaciones envían `canal.codigoOrigen="42"`. La detección PRRA usa `codSpto="0"` y reserva de simulación `N`, sin sobrescribir la marca de catálogo; la validación usa `codSpto="3"` y la marca del catálogo. La traducción `3 → 2`, `4 → 3` sigue aplicándose al tipo de anulación de la simulación, no a la petición de catálogo FORD.
- **NSE-Autos no FORD:** SOAP sin consultar el catálogo. Se solicita reserva `S` solo con catalogación `4`. Se conserva el reintento SOAP ante un rechazo de reserva o devolución y se guarda el indicador final de reserva.
- **Hogar, Vida y wAutemis:** se conservan sus rutas previas. Hogar mantiene el catálogo como fuente histórica de `mcaRsvPrima`, la simulación de alta `S/N` y la persistencia separada de esos indicadores cuando NSE acepta la simulación.

## Mecanización

Para NSE-Autos se vuelve a consultar la póliza con `SCA2_pObtenerPolizaFecha` y se identifica el distribuidor con la misma regla del alta, sin persistir el distribuidor. Para FORD el adaptador REST recibe el acuerdo, el NUUMA y los datos de la simulación; conserva la selección previa del indicador según la marca guardada y el fallback sin reserva. Sin confirmación de FORD se mantiene SOAP. Hogar sigue reutilizando sus indicadores persistidos cuando ambos existen.

El adaptador normaliza la respuesta REST al contrato SCA2 (`success`, `error`, `result`), incluido el código PRRA `4022`, los importes y los controles técnicos. Esta modificación afecta a la **simulación** de mecanización, no al servicio que materializa la anulación.

## Objetos en TEST

Los seis objetos están en `SCA2 Mejoras 14-12-2026` (`631885f9-062b-44b1-b54c-9e60581ddcd3`), confirmado con `getPackage`.

| Objeto | UUID | Versión |
|---|---|---|
| `SCA2_AltaSolicitudPage` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20055716` | 66 → 67 → 68 |
| `SCA2_simularAnulacion` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20051692` | 21 → 22 |
| `SCA2_simularAnulacionAltaNse` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20051650` | 3 → 4 |
| `SCA2_simularAnulacionPoliza` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20051194` | 3 → 4 |
| `SCA2_simularAnulacionPolizaRest` (nueva) | `_a-0000f0bf-3e32-8000-9d57-011c48011c48_5885190` | 2 → 3 → 4 |
| `SCA2_MecanizacionPrincipal` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20060481` | 25 → 26 → 27 |

## Verificación

- `validateExpression` con las integraciones sustituidas por respuestas sintéticas: alta FORD (PRRA y validación), SOAP no FORD (catalogaciones 3 y 4; aceptación y reintento), regresión Hogar y selección REST/SOAP de mecanización. También se verificaron el cuerpo REST de PRRA y el normal, y el mapeo de respuestas REST de éxito, PRRA y error de transporte. Resultado: `{"hasErrors":false,"hasWarnings":false,"errors":[],"warnings":[]}`.
- `testRule` sobre el adaptador publicado con entradas nulas y con `deteccionPRRA=true` sin póliza: `result=null`, `diagnostics.error=null`; no se invoca la integración.
- Se releyeron las seis versiones en Appian y se compararon con las expresiones locales. Los respaldos de los cinco objetos preexistentes están en `~/memory/appian_91b2ca/files/sca2-indicadores-hogar/` (`.antes-ford.sail`).
- No se ejecutaron altas, mecanizaciones ni ANL ni se hicieron escrituras de datos. No se comprobó la interfaz visualmente. Vida y wAutemis se revisaron por código, no con ejecuciones completas.

## Correcciones tras la prueba real en TEST

- **Producto del catálogo FORD:** SCA clásico deriva el producto NSE-Autos de `COD_TIPO_VEHIC`: `00000006`, `00000007`, `00000008` y `00000019` → `AU02`; resto → `AU01`. SCA2 usaba `COD_CATEGORIA` y podía enviar un producto vacío. El alta aplica ahora la regla de SCA clásico solo a las peticiones de catálogo FORD (PRRA y validación); no cambia el producto persistido por el alta ni el cálculo de otros ramos.
- **Contrato REST:** el adaptador clásico devuelve el JSON tal cual. El adaptador SCA2 traduce `listaControlesTecnicos` (incluidos `codigoControl`, `descripcion` y `tipoControl` → `codigo`, `nombre` y `tipoError`), `impDevolver` e `impReservar` al contrato SOAP. Mecanización usa la clave canónica `listaControlTecnico` para mostrar controles y detectar rechazos.
- **Póliza FORD `2002600000010` (solicitud `15787985`):** con `COD_CLIENTE=004` y `COD_TIPO_VEHIC=00000009`, se envió `AU01` al catálogo (catalogación `4`, acuerdo `21`). `SCAC_posibilidadReservaPrima` devolvió HTTP 200 en vez de 404, pero `SCA2_posibilidadReservaPrima` devolvió `null` para la causa `0010`; el alta conserva el fallback `N`. El `testRule` del adaptador REST con reserva `N` devolvió `success=true`, `error=null`, control normalizado `192` («Anulación al efecto o a la fecha», `tipoError="1"`) y ambos importes normalizados a `0`.
- **Consumidores:** las expresiones aisladas de alta y mecanización con controles REST de tipo `1`, `2` y `3`, y un control SOAP de tipo `2`, dieron `{"hasErrors":false,"hasWarnings":false,"errors":[],"warnings":[]}`. En mecanización, el tipo `2` se detecta como rechazo, los tipos `1` y `3` producen observaciones `00000001` y `00000005`, respectivamente, y los importes alimentan `mcaReservaPrima` e `importeRsvPrima`. Alta conserva su tratamiento previo de controles tipo `2`, que permite avanzar.

### Detección PRRA y códigos de error

- SCA clásico y SCA2 v3 enviaban el origen vacío en la detección PRRA. Con la póliza `2002600000010`, el servicio devolvía `4000/4007` («El código canal origen del suplemento es un dato obligatorio»). El adaptador v4 reutiliza el origen `42` de la validación REST; no lo confunde con el canal de contratación SOAP `1`. La prueba directa con `codSpto="0"` y origen `42` devolvió HTTP 200.
- El adaptador conserva el código completo, tanto si el cuerpo devuelve un texto como si devuelve una lista. Las aserciones sintéticas verificaron `4000` escalar, `4022` escalar y en lista, una lista sin `4022`, el texto de PRRA y una respuesta sin código, con `{"hasErrors":false,"hasWarnings":false,"errors":[],"warnings":[]}`.
- `testRule` de `SCA2_simularAnulacionAltaNse` con esa póliza, tanto con `deteccionPRRA=true` como con `false`: `success=true`, `error=null`, control `192` (tipo `1`) e importes de devolución y reserva `0`. La póliza no produjo un `4022` real. La detección solo marca PRRA con `4022`; otro error de esa primera llamada no bloquea por sí solo el alta, que pasa a la validación normal.

## Mecanización: reserva con importe válido

En TEST, `SCA2_MecanizacionPrincipal` v29 muestra reserva «No» cuando el importe es nulo o cero. Para NSE-Autos (REST y SOAP) usa `importeReservar`; para NSE-Hogar conserva `importeDevolver`. Los importes decimales distintos de cero cuentan como reserva. En wAutemis conserva `confirReserva` si `importeOperacion` es distinto de cero.

Si falla la simulación o falta el importe correspondiente, se muestra un error y se bloquea la anulación, incluso desde el aviso. Cero no bloquea una simulación correcta. No se modificaron los adaptadores ni la lógica de controles técnicos.

`testRule` sobre la simulación FORD para `0005336166030` devolvió `success=true`, `error=null`, `importeDevolver=0` e `importeReservar=0`. Las comprobaciones aisladas de la lógica SAIL cubrieron importes nulos, cero y decimales, errores de simulación, Hogar y wAutemis: `{"hasErrors":false,"hasWarnings":false,"errors":[],"warnings":[]}`. No se ejecutó la anulación ni se verificó visualmente la pantalla.
