# SCA2: enlaces de otras solicitudes desde el alta

**Appian TEST · 14/12/2026.** Publicado mediante `appian-dev-mcp-c90b`: `SCA2_AltaSolicitudPage` v63 → v64 y `SCA2_TablaOtrasSolAnulacion_HistPiloto` v2 → v3.

## Causa y comportamiento

En la pestaña **Otras sol. Anulación** del alta, los números parecían enlaces, pero la tabla recibía `idSolicitudSel: null`. El `a!dynamicLink` no tenía dónde guardar el número. Además, guardar solo el ID no bastaba: mientras la vista fuera `ALTA`, `SCA2_Buscador` seguía mostrando el alta.

- `SCA2_AltaSolicitudPage` v64 usa la misma tabla con histórico que el detalle. Al pulsar un número, guarda el ID seleccionado, limpia el tipo de acción y el ID de tarea, y cambia la vista a `DETALLE`. El buscador abre entonces `SCA2_DetalleSolicitud` para ese ID.
- `SCA2_TablaOtrasSolAnulacion_HistPiloto` v3 incorpora el input opcional `guardarSeleccion` al `saveInto` del enlace. Los detalles activo e histórico no lo pasan y mantienen su comportamiento.

No se modificaron objetos de SCA, SCAC, CORE ni la base de datos.

## Prueba en TEST

- Se releyó el SAIL publicado de las dos interfaces. En ambas, `validateDesignObjects` devolvió `hasErrors: false, hasWarnings: false, failCount: 0, totalCount: 1`.
- Con la póliza `0006375703463`, `testInterface` de `SCA2_Buscador` en modo `DETALLE` mostró «Solicitud Anulación» para `10300993` y `6365416`. Ambas evaluaciones devolvieron `resultType: "ContentLayout", error: null, timedOut: false, truncated: false`.
- **Sin verificar:** el clic completo desde el alta. La prueba en Chrome llegó al sitio con el usuario piloto, pero la entrada directa no abrió el alta de esa póliza. La evaluación de Appian comprueba el destino, no la interacción. No se generó ninguna solicitud.

## Paquete y reversión

Se añadieron las dos interfaces a **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`): `success: true, added: 2, failed: 0`. La relectura confirmó ambas en el paquete. No se tocó **SCA2 Caducidad TM 27-11-2026**.

[Diff SAIL](sail/enlaces-otras-solicitudes-alta.patch). Para revertir el código, restaurar primero el alta a v63 y luego la tabla histórica a v2, sin el input `guardarSeleccion`.
