# 104 · SCA: error «save target» al seleccionar una solicitud en Decidir Acción

> Entorno: Appian TEST (`appian-dev-mcp-c90b`). Aplicación: **Sistema Comercial de Anulaciones** (SCA).

## Error

Al pulsar una solicitud del listado «Últimas solicitudes gestionadas» o un resultado del buscador de cliente/póliza en `decidiraccion`, Appian mostraba:

> The save target must be a local variable that does not refresh on every evaluation or on an interval, a process variable, or a node input (or a rule input passed one of those three), but instead was: false

Cadena: `SCA_DecidirAccionPagina` → `SCA_DecidirAccion` → `SCA_BuscadorSolicitudPrincipalEstrategicas` → `SCA_BuscadorTablaEstrategicas` / `SCA_BuscarSolicitudClientePolizaEstrategicas`.

## Causa

La fachada `SCA_DecidirAccionPagina` (v4) pasaba seis flags booleanos como `a!defaultValue(ri!x, false)`. El resultado de esa expresión es un valor, no una referencia, y los buscadores guardan sobre esos inputs (por ejemplo `a!save(ri!revisionSolicitud, true)` al pulsar una fila). Appian rechaza el guardado sobre `false`.

## Cambio

Solo en `SCA_DecidirAccionPagina` (v4 → v5): cada flag con valor por defecto se declara como variable local (`local!error`, `local!creacionSolicitud`, `local!revisionSolicitud`, `local!entradaDecisora`, `local!showPopup`, `local!consultaSolicitud`) inicializada con el mismo `a!defaultValue(ri!x, false)`, y se pasa la variable local a `SCA_DecidirAccion`. Los valores iniciales son los mismos y ahora son guardables. `mensajeError`, `numPoliza`, `codMensaje` y `numSolicitud` siguen pasando el rule input por referencia, así que el detalle piloto que se conserva al recargar (doc 103) no cambia.

[Diff SAIL](sail/104-fachada-save-target.patch). No se tocaron SCA2, `SCA_DecidirAccion` ni los buscadores.

## Verificación en TEST

- `validateDesignObjects`: sin errores ni avisos. `testInterface`: renderiza «Buscar solicitud por» sin error.
- Chrome con usuario no piloto en `decidiraccion`: clic en la solicitud `15789729` del listado → detalle con cabecera de la póliza `2002500319896`, sin error. Pestaña Póliza → búsqueda de `2002500319896` → clic en el resultado → detalle sin error.

## Paquete y reversión

- Nuevo paquete parcial **SCA Mejoras 14-12-2026** con `SCA_DecidirAccionPagina`.
- Para revertir, restaurar `SCA_DecidirAccionPagina` v4 (vuelve el error).
