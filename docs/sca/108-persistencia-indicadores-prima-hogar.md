# SCA2: persistencia de los indicadores de simulación de prima de Hogar

**Appian TEST · 14/12/2026 · MCP `appian-dev-mcp-c90b`.**

El alta de NSE-Hogar ya enviaba devolución `"S"` y reserva `"N"` en las simulaciones de detección de PRRA y validación ([ronda anterior](107-indicadores-simulacion-alta-hogar.md)). Antes, mecanización solo disponía de la marca de reserva de catálogo; con `mcaRsvPrima = "N"`, su petición era `"N"/"N"`.

## Cambios en TEST

| Objeto | UUID | Versión | Cambio |
| --- | --- | --- | --- |
| `SCA2 Datos Solicitud` | `9a9209c7-aab4-4078-9bef-280de47fdd6e` | v6 → v7 | Campos de los indicadores aceptados. |
| `SCA2 Datos Solicitud Hist` | `cf8fc3ec-b497-4411-93d3-5ba5256bf678` | v4 → v5 | Mismos campos en el histórico; el archivado copia por nombre de columna. |
| `SCA2_simularAnulacion` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20051692` | v19 → v21 | Devuelve los indicadores aceptados por la simulación de validación. |
| `SCA2_AltaSolicitudPage` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20055716` | v65 → v66 | Añade los dos valores a `datosContexto`. |
| `SCA2 CMD Alta` | `0000f06f-28fc-8000-6693-7f0000014e7a` | v51.0 → v52.0 | El nodo 8 (`Write Datos`) mapea los indicadores al registro. |
| `SCA2_cargarSolicitud` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20054954` | v10 → v11 | Lee los indicadores y los devuelve en `datosCompletosSolicitud.datosSolicitud`. |
| `SCA2_MecanizacionPrincipal` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20060481` | v23 → v25 | Usa los dos valores si existen para NSE-Hogar; si falta uno, conserva la lógica anterior. |

En `sca2_datos_solicitud` y `sca2_datos_solicitud_hist`, el changeset Liquibase `0.0.2` añade las columnas nullable `MCADEVPRIMASIM` y `MCARSVPRIMASIM` (`VARCHAR(1)`), mapeadas a `mcaDevPrimaSim` y `mcaRsvPrimaSim`. No hay backfill ni cambios de significado en `MCARSVPRIMA` o en `RSVPRIMA`.

**Alta.** Solo se guarda `"S"/"N"` si la simulación de validación NSE-Hogar devuelve `success=true`. El control 204 de auditoría en una respuesta exitosa no impide guardarlos. Si falla, se omite la validación o el ramo no es NSE-Hogar, se dejan nulos. No cambian las decisiones de permitir o bloquear el alta ni se introduce ningún reintento. El relanzamiento desde errores ya recuperaba `datosContexto` del payload original, por lo que no necesita recalcular los indicadores.

**Mecanización.** Si hay ambos indicadores, se pasan tal cual a la petición SOAP de NSE-Hogar, sin usar la alternativa `"N"/"N"` si esa llamada falla. Si falta uno o ambos, y para cualquier otro ramo, sigue la lógica anterior basada en `mcaRsvPrima`. La solicitud previa `15789759` conserva ambas columnas nulas y la marca `"N"`: su petición de simulación sigue siendo `"N"/"N"`.

## Verificación en TEST

- Relectura de los campos en ambos record types, del nodo 8 en la versión publicada 52.0 y de las reglas e interfaces guardadas.
- `validateExpression` sin errores ni avisos para los casos aislados: alta Hogar exitosa con control 204 → `"S"/"N"`; alta fallida, no Hogar y wAutemis → nulos. Se comprobó también el constructor tipado del registro y la conservación de la marca histórica, sin ejecutar la escritura.
- Con las llamadas SOAP sustituidas por mapas de prueba, mecanización usó los indicadores guardados, sin volver a `"N"/"N"` ante un fallo; con valores nulos o parciales, se comprobó la misma selección que en v23. `testRule` y una aserción de solo lectura sobre `15789759` confirmaron que sus indicadores nuevos son nulos.
- El caso guardado de `SCA2_cargarSolicitud` pasó. La validación con el identificador nulo reproduce en v10 y v11 el rechazo del filtro de igualdad sin valor; no se cambió ese contrato. Se mantienen los avisos de diseño preexistentes.
- No se ejecutó un alta, una mecanización o ANL reales, ni se modificó la solicitud de referencia. No se verificó visualmente la interfaz.

Los siete objetos están incluidos en **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`), confirmado con `getPackage`.
