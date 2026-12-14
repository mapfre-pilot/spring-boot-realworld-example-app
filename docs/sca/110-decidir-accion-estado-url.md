# 110 · SCA: tras el alta, Decidir Acción vuelve al inicio en vez de abrir la Contra Anulación

> Entorno: Appian TEST (`appian-dev-mcp-c90b`). Aplicación: **Sistema Comercial de Anulaciones** (SCA). Sustituye el cambio de [104](104-fachada-save-target.md).

## Síntoma

Al entrar desde la decisora, dar de alta la solicitud y pulsar OK en «Su solicitud se ha generado correctamente…», la página vuelve a «No existe ninguna solicitud para la póliza … ¿Desea crearla?» en vez de abrir la Contra Anulación. Caso: póliza 2002100396450, solicitud 15789770 (nivel 1, `CONTRAANULAR`).

## Causa

- En un site, los rule inputs de la página viajan en la URL (`$sp`) y cada `a!save` sobre ellos la actualiza.
- El OK de nivel 1 de `SCA_GenerarSolicitudPopupEstrategicas` es un `a!startProcessLink` a «SCA Alta Contra Anulacion». Ese proceso no tiene tareas, y al terminar Appian reconstruye la página desde la URL.
- Hasta el 12/12 los flags (`entradaDecisora`, `creacionSolicitud`…) se guardaban en la URL. Al volver valían `false` y se abría la Contra Anulación.
- La fachada v5 (doc 104) los copiaba a variables locales. Los guardados no llegaban a la URL, así que al volver seguían `entradaDecisora=true` y `creacionSolicitud=true`, como los mandó la decisora.

## Cambio

- `SCA_DecidirAccionPagina` v5 → v6: pasa los 10 parámetros de la página directamente a `SCA_DecidirAccion` (como en la v1). `numPolizaPopup`, `showDetalle` e `idSolicitud` siguen como locales. La página sigue con 10 entradas URL, el límite de Appian.
- `SCA_DecidirAccion` v23 → v24: las condiciones que leen los flags usan `a!defaultValue(ri!x, false)`, para que una URL limpia (flags nulos) no falle. A las interfaces hijas se les sigue pasando `ri!x`, así que pueden guardar sobre ellos y no vuelve el error «save target».

[Diff SAIL](sail/110-decidir-accion-estado-url.patch).

## Verificación en TEST

- `testInterface` de la fachada sin parámetros: muestra «Buscar solicitud por».
- Chrome, usuario no piloto: búsqueda por póliza `2002500319896` y clic en la solicitud `15789729` → detalle sin error. Tras F5 se mantiene el detalle.
- Chrome: botón «ALTA SOLICITUD ANULACIÓN» del buscador → formulario de alta. Tras F5 sigue el formulario: el flag guardado ya llega a la URL (con la v5 se volvía al buscador). Se canceló sin crear nada.
- No probado: el recorrido completo de decisora → alta → OK → Contra Anulación, porque crea una solicitud real y necesita un usuario de oficina (JJGONZ2, SSO).

## Paquete y reversión

- Paquete parcial **SCA Mejoras 14-12-2026** (`2c00e56c-0418-4193-a97f-9b6387c1b339`), recreado en TEST porque el anterior ya no existía, con `SCA_DecidirAccionPagina` y `SCA_DecidirAccion`.
- Para revertir: `SCA_DecidirAccionPagina` v5 y `SCA_DecidirAccion` v23 (vuelve el retorno al inicio).
