# SCA2 — Unificar la caché de cabecera por póliza

**Estado en TEST:** al abrir el alta, la cabecera se carga en vivo sin guardarla. Al crear la solicitud, `SCA2 CMD Alta` guarda la cabecera por `idSolicitud`. No se crean filas provisionales ni se cambia el esquema.

## Por qué hay más de una fila

Antes del cambio, la pantalla de alta consultaba la cabecera sin que hubiera una solicitud y la guardaba con la clave `POL-<número de póliza>`. El detalle y el proceso de alta usan el identificador de la solicitud. El índice único corresponde a ese identificador, no al número de póliza, por lo que ambas filas podían estar vigentes a la vez.

En la muestra de TEST, 63 de 577 pólizas analizadas tenían más de una fila: 54 tenían dos y 9 tenían entre tres y cinco. Una prueba de solo lectura del helper de búsqueda confirmó que ambas claves de una misma póliza devolvían IDs físicos distintos y ninguna tenía sobrantes para su propia clave.

## Por qué no basta con conservar la fila más reciente

La tabla también se consulta por solicitud para mostrar datos y trasladarlos al histórico. Eliminar la fila de una solicitud puede dejar sin datos su cabecera. Además, algunas filas de una misma póliza difieren en campos como tipo de productor o carterización. La carterización usa el contexto del gestor y la renovación obtiene la clave de cliente para «Otras solicitudes» de fuentes distintas en alta y detalle.

## Diseño aplicado

- `SCA2_obtenerDatosCabecera` v10 solo usa la caché con un identificador real. La pantalla de alta conserva la llamada existente, pero si se abandona y luego se reabre, vuelve a cargar en vivo.
- `SCA2_renovarCacheCabecera` v6 rechaza claves `POL-` y solo prepara una fila cuando el identificador y la póliza corresponden a una solicitud persistida. La Web API existente devuelve el error sin llamar a `a!writeRecords`. De este modo tampoco escribe al preparar el contexto de una solicitud cuyo identificador ya se generó pero aún no se guardó.
- El nodo «Write Datos» de `SCA2 CMD Alta` conserva su escritura por `idSolicitud`, `origenCache = "CACHE"` y caducidad a las 05:00 de Madrid del día siguiente con la caché activada. El detalle, la invalidación y el refresco programado siguen usando la solicitud.

## Alcance y riesgo residual

No hay promoción ni riesgo de que una renovación vuelva a asignar una fila a `POL-`. Las filas provisionales anteriores quedan físicamente en la tabla hasta su limpieza por separado, pero ya no se leen ni se renuevan. No se ejecuta una limpieza ni se necesita un changeset para el comportamiento nuevo. Una póliza puede tener varias solicitudes reales: cada una conserva su propia fila. El proceso sigue escribiendo los datos y luego la solicitud en nodos separados; si falla el segundo nodo, puede quedar la cabecera real ya escrita. Esta secuencia no cambió.

## Verificación en TEST

`testRule` devolvió los mismos datos de cliente, póliza, contacto y otras solicitudes antes y después, tanto para alta en vivo como para detalle. Preparar una renovación real conservó el ID físico; preparar una invalidación solo modificó el vencimiento de esa fila en el resultado. El refresco con clave provisional devolvió HTTP 400 sin alterar las filas observadas de la póliza de prueba. Las dos reglas están en el paquete `SCA2 Caducidad TM 27-11-2026`.

Con una póliza de pruebas ya usada, `testProcessModel` de `SCA2 CMD Alta` v51.0 terminó en `COMPLETED` sin error de escritura. La tabla pasó de una fila provisional ya caducada a esa misma fila histórica intacta más **una sola fila vigente**, con el nuevo identificador real, origen `CACHE` y caducidad a las 05:00 de Madrid. `testRule` recuperó la cabecera del nuevo detalle. La comparación de datos se hizo por reglas, no mediante una prueba visual de las pantallas.
