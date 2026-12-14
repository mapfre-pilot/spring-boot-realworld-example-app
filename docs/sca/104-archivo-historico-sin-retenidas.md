# 104 · SCA2: retirar las exclusiones del piloto de archivo histórico

> Entorno: Appian TEST. Decisión de ggalv10 (INBOX-136): «Quitar retenidas por completo».

## Cambio publicado

El temporizador diario de las **04:30 Europe/Madrid** sigue en `SCA2 CMD SimularArchivoHistorico` v9.0, que no se ha modificado. El lanzador acredita solicitudes cerradas y el traspaso copia sus filas de hasta 15 tablas SCA2 al histórico, las retira de las tablas vivas y comprueba la sincronización.

| Modelo | Antes → publicado | Cambio |
| --- | --- | --- |
| `SCA2 CMD ArchivoHistoricoNocturno` | v7.0 → v8.0 → v9.0 | N9 ya no exige el iniciador literal `devin` ni exactamente 34 IDs distintos y no vacíos. N4 deja de excluir esa lista; N8 deja de contarla; N11 conserva solo el límite de 10 y la acreditación del lote. Se eliminaron `idsRetenidos` y `retenidasFuera`, sin añadir una constante. La v9.0 corrige solo el control de solape N18. |
| `SCA2 CMD TraspasarArchivoHistorico` | v11.0 → v13.0 | El XOR N3 pasa directamente a la operación transaccional (N4) si hay IDs permitidos, o al resumen vacío (N5). Se eliminó el XOR N13 que repetía la lista de 34 IDs y se actualizó el mensaje de N11. No cambió el procedimiento de BD ni los pasos de Sync. |

La condición del primer XOR queda:

```sail
and(
  isusersystemadministrator(pp!initiator),
  isusersystemadministrator(loggedInUser())
)
```

Ambos modelos conservan el borrado de instancias terminadas a un día y las alertas a **SCA2 Alertas**. Inicio → N9 en el lanzador e Inicio → N3 en el traspaso. Tras guardar el borrador del traspaso desde Process Modeler, tanto su lectura directa como el listado de nodos coinciden con la v13.0 publicada en los 133 nodos, sus aristas y condiciones XOR: N3 → N4/N5, sin arco a N13. No se volvió a publicar el traspaso.

## Control de solape

N18 consulta directamente el informe de procesos **SCA2 Procesos por Solicitud HistPiloto** (`590366`), limitado al modelo de traspaso (`6329`), y asigna `pv!sinTraspasosAbiertos`. N19 solo continúa si el valor es verdadero. Antes, N18 consultaba una fila con el filtro `c1 not in {1,3} OR c1 is null` y exigía `totalCount=0` y lista vacía. Una sonda en TEST con esa misma consulta comprobó que devolvía **una fila, `totalCount=1` y `c1=1` (completado), sin error del informe**. Esa respuesta explica por qué el filtro puede dar un falso solape.

Ambos lanzadores del 14/12 se ejecutaron como `devin` y con el mismo N18 (incluida su asignación al iniciador). N18 no consulta los 34 IDs. A las 04:30 CET, el lanzador v7.0 `13537416` pasó N18 y después creó el traspaso `11422171`, que acabó a las 04:31 CET. A las 08:35 CET, el lanzador v8.0 `9330866` detectó 43 candidatos, pero N18 devolvió falso y se ejecutó el aviso a SCA2 Alertas. Antes y después de esa prueba el monitor solo mostró `11422171`, ya completado. La explicación mejor respaldada es que el filtro contó ese traspaso completado, que aún no existía al primer paso por N18. La búsqueda original no guardó sus filas ni su error en las instancias, por lo que **no se puede confirmar retrospectivamente la respuesta exacta de N18 a las 08:35**.

Desde la v9.0, N18 consulta el mismo informe sin el filtro de estado. Comprueba que el informe no devuelve un error, que existe una única columna `c1` de tipo `PROCESS_STATUS_ICON` y que el total coincide con las filas leídas y es menor de 500 (una página). Solo permite continuar si todas las filas son completadas (`1`) o canceladas (`3`), o si el informe válido confirma cero filas. Los estados activos, pausados, nulos o desconocidos y las lecturas incompletas siguen bloqueando. Las sondas en TEST comprobaron esos casos, además del contador ausente, la columna ausente y el error del informe.

## Prueba en TEST

Tras verificar que el monitor no mostraba traspasos abiertos, se repitió el flujo real una vez con `testProcessModel`, sin cambiar el temporizador. A las 08:43 CET, el simulador `269341309` (v9.0), el lanzador `269341310` (v9.0) y el traspaso `14582682` (v13.0) terminaron en `COMPLETED`. El lanzador registró `sinTraspasosAbiertos=true`, `errorDisparo=null` y ningún nodo de alerta se inició. El traspaso dejó Sync **`VERIFICADA`**, **10 expedientes archivados, 168 filas y 0 conflictos**.

## Paquete y reversión

- **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`): se verificaron los dos modelos de la tabla, sin objetos adicionales ni scripts de BD.
- **SCA2 Caducidad TM 27-11-2026**: la lectura antes/después del paquete es idéntica (147 objetos). Sus referencias a estos modelos no fijan una versión; una futura exportación de ese paquete puede incluir las versiones nuevas aunque no se haya editado el paquete.
- Copias y evidencias de TEST en `~/memory/appian_91b2ca/files/sca2-archivo-historico-candado/`: `before.json`, `target-after.json`, `child.json`, `overlap-target-published.json` (expresión completa de N18), `overlap-child-*-initial.json` (borrador, listado y publicada), `overlap-probe-rules.log`, `overlap-runtime.log`, detalles e historial `overlap-live-*.json` y lecturas de paquetes. Si se revierte solo N18 republicando la v8.0, se reintroduce el falso solape. Para revertir también la retirada de retenidas, restaurar la v7.0 del lanzador y la v11.0 del traspaso y cotejar las aristas de inicio y del XOR.
