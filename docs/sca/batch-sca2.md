# Batches SCA2 en Appian TEST

| Batch SCA con timer de inicio | Programación en SCA | Estado en SCA2 |
|---|---|---|
| [Mecanización NSE (1) v13.0](https://mapfrespain-test.appiancloud.com/suite/process/startdesigner.none?idToOpen=15854) | Lunes a viernes a las 02:30, `Europe/Madrid` | [SCA2 v5.0](https://mapfrespain-test.appiancloud.com/suite/process/startdesigner.none?idToOpen=4198&version=5.0), mismo horario. Primera fecha fija: 22/12/2026 a las 02:30. |
| [Reserva Prima SGO v73.0](https://mapfrespain-test.appiancloud.com/suite/process/startdesigner.none?idToOpen=14622) | Todos los días a las 00:10, `Europe/Madrid` | [Batch SCA2 v6.0](https://mapfrespain-test.appiancloud.com/suite/process/startdesigner.none?idToOpen=6075&version=6.0), mismo horario. Primera fecha fija: 22/12/2026 a las 00:10. El [trabajador de SCA2](https://mapfrespain-test.appiancloud.com/suite/process/startdesigner.none?idToOpen=6121) no tiene temporizador propio. SCA mantiene el volcado. |

El 21/12/2026 se publicaron los dos modelos de SCA2 en TEST con `devin`, el mismo iniciador observado en los batch programados de referencia de SCA2. Se copiaron hora, recurrencia y zona horaria del nodo de inicio de los modelos clásicos, sin modificar esos modelos. Se actualizaron las descripciones de los dos batch de SCA2 y no se modificaron sus interruptores, su lógica ni los modelos Reintentar Finalizaciones, ArchivoHistorico o BarridoCaducidad.

Al reabrir las versiones publicadas se verificaron ambos temporizadores; el MCP de TEST devolvió cero instancias antes e inmediatamente después de publicar. En el paquete parcial **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`) se añadió Mecanización NSE y se comprobó que Reserva Prima ya estaba incluida. La primera ejecución programada de cada batch queda pendiente de comprobar: revisar iniciador, estado, hora de inicio y fin y eventos de error, pausa o excepción antes del borrado automático a un día.

## Resumen operativo

[Gestiones mantenimiento → Batch](https://mapfrespain-test.appiancloud.com/suite/sites/sca2/page/gestiones-mantenimiento) muestra el estado de habilitación y las últimas 25 ejecuciones visibles de los dos modelos de SCA2, con su estado, inicio, fin e identificador. Es de solo lectura y respeta los permisos de Process Analytics. El estado es el del proceso, no el de cada solicitud; tampoco es un histórico tras la limpieza de instancias ni incluye las ejecuciones de SCA.

## Reserva Prima

- La cola `SCA2 Cola Reserva Prima` usa `sca2_anulaciones.sca2_cola_reserva_prima`. Conserva el filtro por fecha y estado pendiente, el lote de 30 y el lanzamiento paralelo de trabajadores. La consulta selecciona explícitamente los once campos que SCA pasa al trabajador, incluidos ambos datos de anulación; si no se indica la lista, Appian entrega solo el ID. Los marcados como ejecutados se escriben en esa misma cola.
- Se preservaron las llamadas compartidas de observaciones y alta en ANL, los correos y el reencolado en Transaction Manager tras 10 minutos. No se modificaron sus objetos originales ni se registró un nuevo productor.
- El correo diario reutiliza una sola consulta y recupera solo el campo que lista; conserva el límite de 5.000 filas de SCA, por el que Appian emite una advertencia. No se copió el valor de ejemplo que tenía el trabajador SCA: la entrada real viene del batch.
- Antes de autorizar el corte: probar con datos sintéticos en un circuito aislado el alta con evento de ANL, el correo, la transacción TM y la escritura en cola. Los nodos de escritura y arranque usan las versiones disponibles en TEST; sus efectos reales no se han ejecutado. Acordar el traspaso del volcado y la programación sin que convivan dos consumidores.
- Propuesta, no aplicada: evaluar transacciones TM por ítem con clave idempotente y reintento solo de fallos, para evitar reencolar el batch entero tras cada lote. Si se necesita histórico de operación más allá de Process Analytics, evaluar un registro específico de ejecuciones de SCA2.

## Validación aislada en TEST

- **Mecanización NSE:** la versión 4.0 del modelo filtra por `origenPoliza` en las expresiones de selección y recuento. Conserva `MECANIZADA`, `ANL` y el máximo de 500. Se evaluó la expresión publicada en modo lectura, sin errores ni candidatas en TEST; no se llamó al trabajador. La prueba funcional necesita una solicitud de TEST con póliza NSE que CORE y ANL puedan procesar y que el barrido de SCA excluya.
- **Reserva Prima:** la proyección se verificó con tres filas sintéticas. Solo se devolvió la vencida pendiente, con sus datos de anulación; se excluyeron la futura y la ya ejecutada. Se retiraron las tres filas y la cola quedó vacía. El buzón de CCR y los destinatarios del informe siguen siendo los de SCA; no se ha verificado un buzón de captura accesible. Transaction Manager tiene registrado el modelo SCA, no el de SCA2.
- **Alcance de esta validación aislada:** no se cambió el volcado ni el Transaction Manager, no se escribieron datos de negocio en CORE ni ANL y no se enviaron correos. No sustituye la comprobación de las primeras ejecuciones programadas.
