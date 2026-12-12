# SCA2: refresco de últimas solicitudes gestionadas

**TASK-99 · Mejora 1 de «Analisis SCA2.docx» · Appian TEST.** Publicación inicial: `SCA2_Buscador` v50 → v51. Corrección tras el aviso del analista: `SCA2_Buscador` v51 → v52 y `SCA2_consultarUltimaGestionREST` v1 → v2, mediante `appian-dev-mcp-c90b`.

## Comportamiento

En «Últimas solicitudes gestionadas», el botón **Refrescar** vuelve a consultar el listado sin recargar la página ni abrir una solicitud. Mantiene los filtros y no cambia la navegación de retorno. La versión v50 de TASK-95 sigue acotando el listado inicial a las gestiones del NUUMA del usuario.

La captura del aviso muestra la tabla con la columna **Origen**, que se reprodujo con un usuario piloto en Decidir Acción. En v51, al pulsar **Refrescar** se reevaluaban las variables exteriores del listado, pero la variable interna `local!response` de `SCA2_consultarUltimaGestionREST` solo dependía del NUUMA y del host. En la ruta mixta, las consultas internas de activos e histórico también podían conservar su valor si no cambiaban sus entradas. [Appian documenta esta limitación de las variables locales anidadas](https://docs.appian.com/suite/help/26.4/Local_Variables.html#refreshing-local-variables).

En v52, el botón incrementa `local!refrescoListado` y el contador llega a la variable que ejecuta la integración de últimas gestiones de CORE, así como a las consultas anidadas del listado mixto. El nuevo input entero `refrescoListado` de la regla es opcional; los demás llamadores conservan su comportamiento. No se añade sondeo ni se modifica el proceso de finalización.

## Prueba en TEST

- En [Decidir Acción (TEST)](https://mapfrespain-test.appiancloud.com/suite/sites/decidir-accion/page/decidiraccion), CFERNA7 (miembro de `SCA2 Piloto`) pulsó **Refrescar** dos veces en Chrome de escritorio con SSO Mapfre NO PRO. Cada clic devolvió HTTP 200 con una respuesta SAIL, conservó la tabla con **Origen** y dejó 10 filas sin navegar a otra página.
- En v52, `testInterface` devolvió `error: null` y `timedOut: false`, y renderizó el botón con los inputs de entrada directa y de Decidir Acción. En v2, `testRule` devolvió 56 gestiones para CFERNA7, tanto con el contador como sin él, con `error: null` y `timedOut: false`.
- El SAIL publicado conecta el cambio de contador con la llamada a CORE y las consultas del listado mixto. El HTTP 200 del navegador no demuestra por sí solo la llamada a CORE. No se pudo observar la traza de CORE por clic ni una fila nueva o modificada; no se crearon, modificaron ni finalizaron solicitudes para provocarla.

## Paquete y reversión

Se comprobó que **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`) contiene ambos objetos: la interfaz `SCA2_Buscador` ya constaba en el paquete y se añadió `SCA2_consultarUltimaGestionREST`.

[Diff SAIL](sail/99-buscador-refresco.patch): interfaz v50 → v52 y regla v1 → v2. Para revertir solo la corrección, restaurar primero la interfaz v51 y después la regla v1 (sin el input `refrescoListado`).
