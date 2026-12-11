# SCA2: NUUMA en la consulta de Contra Anular

**Appian TEST · 11/12/2026 · MCP `appian-dev-mcp-c90b`.** Único objeto modificado: `SCA2_DetalleSolicitud` (v85 → v86).

## Causa y cambio

En la póliza `2002500167714` (solicitud `15789683`), CORE devuelve `CFERNA7` para la Contra Anulación de nivel 1 (gestión `43710420`). La tarjeta mostraba el nivel de esa gestión, pero para elegir el NUUMA leía el nivel actual de la solicitud (2). Por eso buscaba quién había retomado la tarea y mostraba `-` al no haber fecha de captura.

`local!nuumaCard` toma primero el nivel de la gestión CORE si la tarjeta es de Contra Anular. El resto de acciones y el respaldo si CORE no aporta nivel no cambian. Se conserva R20/R23: en Contra Anular de nivel superior a 1 se muestra quien retomó la tarea, o `-` hasta que alguien la retome, sin atribuirle el NUUMA del gestor anterior. No se modificaron datos ni procesos.

## Verificación en TEST

| Caso | Resultado |
| --- | --- |
| Contra Anular de nivel 1, solicitud en nivel 2, sin captura | La rama anterior no supera la aserción; la nueva devuelve `CFERNA7`. |
| Contra Anular de nivel 2 sin captura (gestión `43710423`) | La nueva rama conserva `-` aunque CORE devuelva un NUUMA. |
| Contra Anular de nivel 2 con captura (control) | La nueva rama muestra el NUUMA de quien retoma. |
| Gestión de otro tipo (control) | Conserva la selección anterior. |

Las aserciones se ejecutaron con `validateExpression` sobre la rama SAIL. `testInterface` con la solicitud `15789683` devolvió `error: null`, `timedOut: false` y dos tarjetas de Contra Anular. La prueba guardada de la interfaz dio 1/1 en verde.

En el buscador de SCA2 en TEST se abrió la solicitud `15789683` y se desplegaron ambas tarjetas: la primera mostró `Nuuma de usuario: CFERNA7` y la de nivel 2 mostró `-`. No se retomó ninguna tarea.

## Paquete y reversión

El paquete parcial **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`) conserva el UUID de `SCA2_DetalleSolicitud`; v86 es la versión vigente y no es borrador. No fue necesario volver a añadir el objeto.

[Diff SAIL v85 → v86](sail/96-nuuma-contra-anular.patch). v85, que contiene un cambio concurrente independiente del NUUMA, es la referencia de reversión. No se debe restaurar v84 sobre v86, ya que se perdería ese cambio.
