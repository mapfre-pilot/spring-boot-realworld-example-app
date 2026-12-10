# SCA2 TEST: aviso de rehabilitación al finalizar en oficina

Incidencia de referencia: solicitud SCA2 `15789411`. TEST registró una mecanización, la tarea `1052` «CONTRA ANULAR NIVEL 2» del grupo `CE_RM` y el cierre positivo de CFERNA7 (`CE_RM_OFICINA`). No quedó registrado el estado contractual en el momento del cierre. La consulta posterior de Autemis devolvió `V` (vigente); no acredita cuál era el estado al cerrar.

## Cambio aprobado

- Solo `SCA2_ContraAnulacionOpciones` (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20056435`), **v90 → v91**, en Appian TEST. Las copias de antes y después se conservaron fuera del repositorio.
- Al pulsar **FINALIZAR**, si `local!estadoFinalizarCA = "3"` y el perfil es `cons!SCA2_TXT_PERFIL_CE_RM`, se consulta `SCA2_obtenerEstadoPoliza`. Solo si devuelve `"A"`, el modal Sí/No existente dice: «La póliza está anulada, debe proceder a su operativa habitual para gestionar la rehabilitación de la póliza. ¿Desea continuar?».
- Los demás casos mantienen la confirmación genérica. No se toca el botón **POSITIVO**, el flujo de confirmación o de cierre, la generación de SGO ni las escrituras. SCA ya distingue el caso `CE_RM + 3 + A` en su botón **FINALIZAR**; aquí solo se iguala el aviso, no se sustituye el modal.

## Verificación en TEST

Se evaluó el bloque SAIL guardado en v91 sustituyendo únicamente la consulta de póliza por un estado simulado. Se verificó el texto exacto.

| Perfil | Resultado | Estado simulado | Resultado |
| --- | --- | --- | --- |
| `CE_RM` | `3` positivo | `A` anulada | Aviso de rehabilitación |
| `CE_RM` | `3` positivo | `V` vigente | Confirmación genérica |
| Otro perfil (SI24) | `3` positivo | `A` anulada | Confirmación genérica |
| `CE_RM` | `4` negativo | `A` anulada | Confirmación genérica |
| `CE_RM` | `3` positivo | Sin dato | Confirmación genérica |

El control negativo deliberado (exigir la confirmación genérica con `CE_RM + 3 + A`) falló como se esperaba. `testInterface` renderizó `SCA2_ContraAnulacionOpciones` con su caso predeterminado y `SCA2_ContraAnulacionModalSiNo` v8 con ambos textos; sin error de evaluación. Estas pruebas no ejecutan `saveInto` ni el cierre real.

La captura `sca2-aviso-rehabilitar-resultados.png` resume los resultados de MCP. La vista previa de Designer no mostró la prueba aislada; no se dispone de una captura del aviso dentro de la aplicación.

No se pudo hacer el recorrido de punta a punta con una póliza anulada autorizada: no estaba disponible `Polizasgeneral.xlsx` y no se identificó una póliza apta asignada a oficina. No se creó ni avanzó ninguna solicitud, ni se reutilizaron las pólizas excluidas.

## Paquete parcial

El paquete **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`) ya contenía la interfaz modificada. Se verificó su presencia tras guardar la v91: una entrada para su UUID y los mismos 114 objetos antes y después. No se duplicó ni retiró ninguna entrada.
