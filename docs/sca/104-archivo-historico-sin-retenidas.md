# 104 · SCA2: retirar las exclusiones del piloto de archivo histórico

> Entorno: Appian TEST. Decisión de ggalv10 (INBOX-136): «Quitar retenidas por completo».

## Cambio publicado

El temporizador diario de las **04:30 Europe/Madrid** sigue en `SCA2 CMD SimularArchivoHistorico` v9.0, que no se ha modificado. El lanzador acredita solicitudes cerradas y el traspaso copia sus filas de hasta 15 tablas SCA2 al histórico, las retira de las tablas vivas y comprueba la sincronización.

| Modelo | Antes → publicado | Cambio |
| --- | --- | --- |
| `SCA2 CMD ArchivoHistoricoNocturno` | v7.0 → v8.0 | N9 ya no exige el iniciador literal `devin` ni exactamente 34 IDs distintos y no vacíos. N4 deja de excluir esa lista; N8 deja de contarla; N11 conserva solo el límite de 10 y la acreditación del lote. Se eliminaron `idsRetenidos` y `retenidasFuera`, sin añadir una constante. |
| `SCA2 CMD TraspasarArchivoHistorico` | v11.0 → v13.0 | El XOR N3 pasa directamente a la operación transaccional (N4) si hay IDs permitidos, o al resumen vacío (N5). Se eliminó el XOR N13 que repetía la lista de 34 IDs y se actualizó el mensaje de N11. No cambió el procedimiento de BD ni los pasos de Sync. |

La condición del primer XOR queda:

```sail
and(
  isusersystemadministrator(pp!initiator),
  isusersystemadministrator(loggedInUser())
)
```

Ambos modelos conservan el borrado de instancias terminadas a un día y las alertas a **SCA2 Alertas**. El arco de Inicio fue verificado en ambas versiones publicadas: Inicio → N9 en el lanzador e Inicio → N3 en el traspaso. El listado de nodos del **borrador** del traspaso aún devuelve el antiguo arco N3 → N13, aunque ese nodo ya no existe; la lectura por versión de v13.0 devuelve N3 → N4 correctamente. No republicar desde ese borrador sin cotejar el arco.

## Prueba en TEST

Se inició una sola vez el simulador real con `testProcessModel`, sin cambiar el temporizador. El simulador `9330865` (v9.0) y su hijo `9330866` (lanzador v8.0) terminaron en `COMPLETED`. El lanzador pasó la entrada de administradores, validó el informe de dependencias y detectó 43 candidatos. No inició ningún traspaso: el control de solape N18, intacto respecto de v7.0, devolvió `sinTraspasosAbiertos=false`. N20 registró «ERROR: hay un traspaso abierto o no se pudo verificar su ausencia» y el historial muestra que se ejecutó el nodo de aviso a **SCA2 Alertas**. El monitor devolvió el mismo único traspaso completado antes y después. **En esta prueba no hubo expedientes ni filas archivadas; no se verificaron Sync ni los conflictos.**

Una consulta de solo lectura del informe 590366, filtrada por los mismos estados que N18, devolvió filas y al menos una con estado `c1=1` (completada), a pesar de que el filtro debía excluirlo. Esa lectura posterior no identifica qué fila devolvió la consulta durante la ejecución. No se eliminó el control de solape ni se repitió el lote para sortearlo.

## Paquete y reversión

- **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`): los dos modelos de la tabla, sin scripts de BD. Queda pendiente una prueba completa de traspaso antes de desplegar.
- **SCA2 Caducidad TM 27-11-2026**: la lectura antes/después del paquete es idéntica (147 objetos). Sus referencias a estos modelos no fijan una versión; una futura exportación de ese paquete puede incluir las versiones nuevas aunque no se haya editado el paquete.
- Copias antes/después y evidencias de TEST: `~/memory/appian_91b2ca/files/sca2-archivo-historico-candado/` (`before.json`, `target-after.json`, `child.json`, `child-final.json`, historial de la prueba y lecturas del paquete). Para revertir, cargar y republicar el contenido del lanzador v7.0 y del traspaso v11.0, y verificar las aristas de inicio y del XOR antes de dar por restaurado el flujo.
