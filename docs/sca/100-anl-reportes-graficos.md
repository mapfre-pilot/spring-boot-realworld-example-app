# ANL: gráficos y filtro de fechas en Reportes

**Mejora 2 de «Analisis SCA2.docx» · Appian TEST.** El cuadro de la captura corresponde a «Reportes» del [site ANL Anulaciones](https://mapfrespain-test.appiancloud.com/suite/sites/anulaciones), que `ANL_HomePage` abre mediante `ANL_Reportes`. Se modificaron seis interfaces de ANL con `appian-dev-mcp-c90b`. No se modificaron `SCA2_CuadroMando` ni `ANL_HomePage`.

## Comportamiento

- **Últimos N días** sigue siendo el modo inicial, con 7 días por defecto. **Desde/Hasta** permite elegir ambas fechas e incluye los dos extremos. Si falta una fecha o «Hasta» es anterior a «Desde», no se muestran los gráficos. Los cuatro componentes de datos comparten el intervalo; el nuevo parámetro `hasta` es opcional para conservar las llamadas desde Inicio.
- Los gráficos de errores mantienen la evolución por fecha. Antes, `BUSINESS_ERROR` incluía el texto literal y separaba en series distintas los mensajes de una misma categoría. Ahora se agrupa por código, se conserva el subcódigo explícito (por ejemplo, `4004 M519|01`) y se usa «Sin código» si no hay código. La leyenda usa etiquetas cortas y su tooltip contiene los mensajes completos distintos de cada categoría.
- «Recibidas vs Concluidas» mantiene las etiquetas «Anulación Recibida» y «Anulación Concluida» aunque una serie no tenga datos.

| Interfaz | Anterior → publicada en TEST | Cambio |
| --- | --- | --- |
| `ANL_Reportes` | v1 → v3 | Calcula el intervalo común y valida su orden antes de mostrar los gráficos. |
| `ANL_GPH_Filtros` | v1 → v2 | Selector de periodo y controles «Desde» y «Hasta». |
| `ANL_GPH_TotalRamoPoliza` | v3 → v4 | Aplica ambos límites a la fecha de calendario. |
| `ANL_GPH_TotalTipoFlujo` | v1 → v2 | Aplica ambos límites sin cambiar las categorías del gráfico. |
| `ANL_GPH_TotalCreadasCompletadas` | v1 → v2 | Aplica ambos límites y usa dos series con etiquetas estables. |
| `ANL_GPH_ErrorTipoIntegracion` | v3 → v4 | Aplica ambos límites y agrupa los errores por fecha y categoría. |

## Prueba en TEST

- `testInterface` devolvió `error: null`, `timedOut: false` y `truncated: false` para Reportes, Inicio y los casos históricos de NEW y NSE.
- En el site, «Últimos 7 días» y «Desde/Hasta» (05/12/2026–12/12/2026) mostraron el mismo resumen y los mismos cinco puntos comprobados. Un rango invertido mostró el aviso y ocultó los gráficos. Inicio siguió renderizando y se vieron ambas etiquetas de «Recibidas vs Concluidas»; esto no acredita que hubiera datos de anulaciones concluidas.
- Con «Desde» y «Hasta» iguales al 13/11/2026, NEW (tipo de integración 7) mostró 8 errores «Sin código» y agrupó los 20 errores `4004` en `M213|01` (1), `M519|01` (7) y `M523|01` (12). Se comprobó visualmente el tooltip completo de `4004 M519|01`.
- Para el 16/11/2026, NSE (tipo de integración 3) mostró los 24 errores sin código en una sola serie y series separadas para `4023` y `4027`. El resultado de `testInterface` incluía los mensajes de «Sin código»; no se comprobó que cupieran todos a la vez en el tooltip.

## Paquete y reversión

**ANL Reportes graficos 12-12-2026** (`6fee6c02-d58b-4dcf-a72b-8f80c254e6c2`), en la aplicación **Anulaciones**, contiene exactamente las seis interfaces de la tabla. Se verificó que **SCA2 Caducidad TM 27-11-2026** conservaba sus 126 objetos y no incluía objetos ANL.

Para volver atrás en TEST, restaurar desde el historial de Appian las versiones anteriores de la tabla. Restaurar primero `ANL_Reportes` para que deje de pasar los nuevos parámetros; después, restaurar `ANL_GPH_Filtros` y los cuatro gráficos. Verificar que las firmas vuelvan a coincidir con las anteriores y que «Inicio» y «Reportes» funcionen, con el selector de días original en «Reportes» y sin «Desde/Hasta». Si se había previsto promover el paquete ANL, detener esa promoción y comprobar las versiones que se van a exportar antes de reanudarla. Retirar el paquete no revierte las interfaces ya publicadas.
