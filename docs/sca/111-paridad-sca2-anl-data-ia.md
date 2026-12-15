# Paridad de campos de SCA y SCA2 en ANL y Data IA

En Appian TEST, SCA y SCA2 usan el mismo subproceso `ANL Alta` y la misma integración HTTP de Data IA. Los dos caminos definen las mismas 13 claves, pero eso no garantiza que todas tengan valor. **Con una solicitud real de Autos, el constructor SCA2 devolvió el nombre vacío, aunque la cabecera persistida tenía nombre para la misma solicitud, póliza y NIF.** No se comprobó un envío de ese caso a Data IA.

## Recorrido y condiciones de envío

| Salto | Objetos en TEST |
|---|---|
| SCA → ANL | `SCA Mecanizacion` (`0002ec01-57f1-8000-612e-7f0000014e7a`), nodos 12/22, pasa el CDT recibido del padre. `SCA Finalizar Mecanización` (`0002eebd-9493-8000-2062-7f0000014e7a`), nodos 2/41, usa `SCA_RecordToCdtSolicitudAnulacion` (`_a-0000ee64-4a6f-8000-9c9f-011c48011c48_17797752`). |
| SCA2 → ANL | `SCA2 CMD Mecanizar` (`0000f06f-4cfc-8000-66d3-7f0000014e7a`), nodo 301, usa `SCA2_construirSolicitudAnulacionAnlTraducida` (`_a-0000f07a-9a6a-8000-9d2b-011c48011c48_5501155`); el nodo 300 evita un alta nueva cuando ya existe ANL. La regla traduce códigos y ajusta la fecha; no modifica el nombre. |
| ANL → Data IA | `ANL Alta` (`0002ea90-3244-8000-afaa-7f0000014e7a`) → `ANL Aceptar` (`0002eaaa-8aa5-8000-b50e-7f0000014e7a`) → nodos 21/31 → `SCAC_procesarAutorizacionIAIntegracion` (`36c269b7-b4eb-44de-932b-3b5ac4b0ebd3`). |

Aceptar exige la observación `00000005` o `00000006` y la combinación de prefijo y origen de su ramal: nodo 31, `000*` y origen vacío o `wAutemis`; nodo 21, `200*`, `073*`, `873*` o `000*` y origen vacío, `NSE-Autos` o `NSE-Hogar`. Ambos exigen `SCA_flagDataIA()` y excluyen finalmente `NSE-Hogar`. No se verificó la bandera efectiva en una instancia.

Contrato TEST: `POST /anulaciones/anulaciones/v1/procesar`, sin query, `Content-Type: application/json`, `Host` por `SCAC_Host_AutorizacionIA`, API key en `x-api-key`, timeout de 8 s. La integración usa `a!toJson_17r1` y configura `removeNullsFromJson = true`: no se capturó si un nulo se convierte en una clave ausente o vacía en el POST efectivo. Ni la omisión de `datosCabecera` en SCA2 ni `actualizarMecanizacion = null()` alimentan esos 13 campos.

## Nombre: origen y pérdida de valor

La interfaz de alta pasa el resultado de `SCA2_construirContextoAlta` (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20056014`) como contexto al proceso. El constructor también se usa si el contexto no llega al nodo 13 de `SCA2 CMD Alta` (`0000f06f-28fc-8000-6693-7f0000014e7a`). Ese constructor no asigna `datosOtros.nombreApellido`. El nodo 7 crea `pv!solmap` mediante `SCA2_actualizacionVariablesPostGenerarStudAnul` (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20053396`), que toma `nombreApellidosTomador: ri!iniciarProcesoPCA.datosOtros.nombreApellido`. Aunque el nodo 7 también lee la cabecera, no la usa para ese campo. El nodo 8 guarda el valor en `nombreapellidostomador`, o `null` si `pv!solmap.datosPoliza.nombreApellidosTomador` está vacío. El diseño explica cómo puede producirse el nulo; no se inspeccionó la instancia de alta del caso ensayado.

`SCA2_construirSolicitudAnulacionAnl` (`_a-0000f07a-9a6a-8000-9d2b-011c48011c48_5493600`) lee los records por solicitud y delega en `SCA2_RecordToCdtSolicitudAnulacion` (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20051758`):

| Origen | Tabla SCA2 | Campo `nombreapellidostomador` (UUID) | Vacíos SCA2 / filas | Vacíos SCA / filas |
|---|---|---|---:|---:|
| Vida Riesgo | `sca2_datos_poliza_vida` | `7425c3cd-0fdf-4794-b4e9-19869ec4ffda` | 11/11 | 20/30 |
| NSE-Hogar | `sca2_datos_poliza_hogar` | `a913101e-00bf-4231-9329-7b339b0d1a97` | 30/30 | 0/30 |
| Resto, incluidos NSE-Autos, wAutemis y wAutemisM | `sca2_datos_poliza_autos` | `00dce667-2da5-4f31-bf65-86142a0e2541` | 30/30 | 10/30 |

SCA también lee `datosOtros.nombreApellido` en el alta, y su finalización selecciona los records SCA de Vida/Hogar/Autos con la misma lógica. La muestra confirma que SCA puede tener valores informados, no que siempre los tenga ni que sean casos comparables de IA. Los nodos 21/31 usan directamente `pv!solicitudAnulacion.datosPoliza.nombreApellidosTomador`, no `ANL Anulacion.CLIENTE`.

## Las 13 claves

| Clave JSON | Fuente efectiva y riesgo |
|---|---|
| `IdCompania` | ANL devuelve `"41"` o `"1"` según origen; no depende de la compañía del CDT. |
| `numPoliza` | Record básico de solicitud vía CDT; 0 vacíos de 30 en SCA2. |
| `IdSolicitud` | Record básico de solicitud vía CDT; 0 vacíos de 30 en SCA2. |
| `fechaAnulacion` | CDT, formato `dd/MM/yyyy`. SCA2 toma fecha CORE, o la persistida como respaldo; 0 vacíos de 30 en los datos de solicitud. Puede cambiar el día respecto a SCA. |
| `tipoAnulacion` | ANL clasifica con la catalogación y las dos fechas planas; si no se cumple ninguna condición, conserva la catalogación, vacía en 10/30 filas SCA2. Frente a SCA Finalizar, el vencimiento plano de Vida puede quedar vacío en SCA2; no es el vencimiento del JSON. |
| `codigoMotivoSpto` | CDT. SCA2 conserva el código base si el trío traducido no está completo; no rellena un base vacío. 0 vacíos de 30. |
| `codigoDetalleSpto` | Mismo comportamiento; 0 vacíos de 30. |
| `codigoCausaSpto` | Mismo comportamiento; 0 vacíos de 30. |
| `nombre` | Nombre del tomador del CDT. Vacío reproducido en un caso real SCA2 con nombre disponible en cabecera. |
| `documentoIdentificativo` | NIF guardado en ANL. SCA2 selecciona el NIF de Vida/Hogar/Autos; SCA Finalizar puede obtenerlo de otros campos. 0 vacíos de 71 en las tablas de póliza SCA2. |
| `fechaSolicitudAnulacionSCA` | `datosSolicitud.fecSolicitudAnul` en el CDT, no el alta de ANL; 0 vacíos de 30. |
| `fechaVencimiento` | `datosPoliza.fechaDeVencimiento` del CDT (Vida/Hogar/Autos), no la fecha plana de clasificación; 0 vacíos de 71 en las tablas de póliza SCA2. |
| `rsvaPrima` | Marca del record ANL, mismo defecto `"N"` del llamador. No es el importe. |

Los recuentos son muestras de primeras páginas, no tasas globales. En 19 filas SCA2 Autos con nombre de póliza vacío se encontró cabecera con nombre y coincidencia por solicitud, póliza y NIF. Al cruzar 100 filas de ANL con las muestras de SCA2 no hubo coincidencias; 8 búsquedas por ID con `ANL_getAnulacionByFilter_qr` devolvieron 8 listas vacías sin errores. La prueba del constructor sin efectos secundarios devolvió `nombreVacio: true`, `nifPresente: true` y `vencimientoPresente: true`. Esto no demuestra que el caso ejecutara 21/31 ni que Data IA recibiera un JSON sin nombre.

## Fuente y formato de la corrección

| Origen | SCA | Datos ya cargados en SCA2 al dar de alta |
|---|---|---|
| wAutemis | El alta normal y Estratégicas extraen `NOMBRE`, `APE1`, `APE2` de `DATOS_PCA.DATOS_TO` con `keyval` y sustituyen `;` por espacio tras convertir a texto. | `local!to` es el mismo objeto; se puede reproducir esa expresión. |
| NSE Autos/Hogar | El alta normal (`SCA_AltaSolicitudAnulacion`, `_a-0000eb64-971e-8000-9c0e-011c48011c48_1677215`) extrae `nomtercero`, `ape1tercero`, `ape2tercero` del primer participante `TO`; Estratégicas (`_a-0000eebe-52f3-8000-9ca6-011c48011c48_18289725`) usa las mismas claves y serialización sobre `poconpolizat.array[1].datospersonales.array[1]`. | `local!tomadorNSE` es el participante `TO` del que se obtiene el NIF. La respuesta ya cargada también permite leer la otra ruta; no se demostró que ambas produzcan el mismo valor. |
| Vida Riesgo | Estratégicas guarda directamente en el record Vida el resultado de concatenar `personName.name`, `firstSurname` y `secondSurname` con espacios, de la búsqueda de clientes con rol 12. No usa el nombre del contexto genérico en esa asignación. | `local!searchAPI.personName` está cargado, pero la búsqueda de alta SCA2 no usa el filtro de rol 12. Es la misma respuesta de la que SCA2 toma el NIF de Vida. |

| Regla publicada en TEST | Versión | Cambio |
|---|---|---|
| `SCA2_construirContextoAlta` | 20 → 21 | Rellena `datosOtros.nombreApellido`: expresión exacta de SCA para wAutemis; primer participante `TO` para NSE Autos/Hogar, como el alta normal; para Vida, búsqueda adicional de clientes con rol 12 y formato de SCA. La búsqueda anterior de Vida sigue alimentando los mismos datos; no se usa para el nombre nuevo. |
| `SCA2_construirSolicitudAnulacionAnl` | 1 → 2 | Si el nombre está vacío, consulta directamente `SCA2 Datos Cabecera` (`04f597de-5acd-45b2-9ab3-277713cd00a6`). Exige una sola fila por solicitud + póliza + NIF no vacío y nombre presente. Une nombre y apellidos con un espacio si tiene ambos, y actualiza solo el nombre del CDT; sin coincidencia devuelve el CDT original. No lee CORE para el respaldo y no modifica pedidos ya persistidos. |

Las copias de las versiones 20 y 1 se guardaron en `files/sca2-anl-parametros/` antes del cambio. `getObjectDependents` confirmó los mismos consumidores y no cambiaron las firmas. No se editó `SCA2 CMD Alta`, que ya persiste el nombre en Autos/Hogar/Vida, ni se alteró la rama IA.

- `validateDesignObjects`: ambos objetos sin errores; el constructor de alta pasó sus 2 pruebas guardadas. El histórico tiene un aviso MEDIUM por no tener pruebas guardadas.
- `testRule` histórico: dos casos reales, vacío con respaldo → nombre esperado, y vacío sin respaldo → sigue vacío. El resto del CDT fue idéntico en ambos frente a la versión anterior. No se encontró una solicitud con nombre ya informado en las 562 filas de póliza SCA2 examinadas; ese tercer caso se comprobó con una aserción en `validateExpression` sobre la rama real, con un CDT sintético, y conservó el CDT íntegro.
- `testRule` del constructor de alta: nombre informado y sin errores para wAutemis, NSE Autos, NSE Hogar y Vida (4/4), sin iniciar procesos ni generar solicitudes.
- Paquete `SCA2 Mejoras 14-12-2026` (`631885f9-062b-44b1-b54c-9e60581ddcd3`): 2 añadidos, 0 fallidos; ambos se confirmaron en la relectura. No se ejecutó el POST a Data IA.
