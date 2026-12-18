# SCA2: mostrar RETOMAR al cerrar el aviso de reasignación

En Appian TEST, `SCA2_DetalleSolicitud` pasó de v90 a v91 mediante `appian-dev-mcp-c90b`. Es el único objeto modificado y ya pertenece al paquete **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`); no hubo que añadirlo de nuevo.

**Causa.** REASIGNAR actualizaba el campo `asignadoA` de la tarea, pero cerrar el aviso solo cambiaba `local!showPopupReasignar`. La consulta `local!tareas`, que proporciona el asignado usado en el botón RETOMAR, no dependía de ese valor y podía conservar el asignado anterior.

**Cambio.** La consulta de tareas se vuelve a ejecutar al cambiar la visibilidad del aviso, incluido al cerrarlo. RETOMAR vuelve a evaluar la asignación con el dato actualizado, sin F5. No cambian los permisos, la escritura de reasignación, el estado de la solicitud ni la interfaz del aviso.

[Diff SAIL](sail/detalle-retomar-tras-reasignar.patch). Para revertir, restaurar `SCA2_DetalleSolicitud` v90.

## Verificación en TEST

- `testInterface` con una solicitud activa devolvió `resultType: ContentLayout`, `error: null` y `timedOut: false`. `validateDesignObjects` ejecutó el caso guardado: 1 caso, 0 fallos. Su comprobación sin inputs señala un filtro por identificador nulo en `SCA2_cargarSolicitud`; se reprodujo llamando a esa regla sin identificador, fuera de la lógica editada.
- **Prueba funcional:** acceder como SISANS a [Solicitudes anulación de SCA2 (TEST)](https://mapfrespain-test.appiancloud.com/suite/sites/sca2/page/buscador), buscar por póliza `2002500058914` y abrir la solicitud `15790047`. En **Gestiones realizadas → Contra Anulación**, comprobar que inicialmente aparece REASIGNAR pero no RETOMAR. Pulsar REASIGNAR y cerrar con **×** el aviso azul «La tarea se ha reasignado correctamente». Comprobar que aparece RETOMAR sin refrescar la página. No pulsar RETOMAR ni dar de alta o cerrar ninguna solicitud.
