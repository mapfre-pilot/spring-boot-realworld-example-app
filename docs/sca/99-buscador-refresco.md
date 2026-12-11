# SCA2: refresco de últimas solicitudes gestionadas

**TASK-99 · Mejora 1 de «Analisis SCA2.docx» · Appian TEST.** Único objeto modificado: `SCA2_Buscador` (v50 → v51), mediante `appian-dev-mcp-c90b`.

## Comportamiento

En «Últimas solicitudes gestionadas», el botón **Refrescar** vuelve a consultar el listado sin recargar la página ni abrir una solicitud. Mantiene los filtros y no cambia la navegación de retorno. La versión v50 de TASK-95 sigue acotando el listado inicial a las gestiones del NUUMA del usuario.

El botón incrementa `local!refrescoListado`. Con ese contador, `a!refreshVariable` vuelve a evaluar las consultas existentes del listado: últimas gestiones de CORE, solicitudes CORE por cliente o póliza cuando corresponda, comprobación de histórico y resultados SCA2 activos e históricos. No se añade sondeo ni se modifica el proceso de finalización.

## Prueba en TEST

- En [el buscador de TEST](https://mapfrespain-test.appiancloud.com/suite/sites/sca2/page/buscador), CFERNA7 (miembro de `SCA2 Piloto`) pulsó **Refrescar** en Chrome de escritorio con SSO Mapfre NO PRO: la petición de interfaz devolvió HTTP 200, se mostraron 10 filas antes y después y se mantuvo la URL.
- `testInterface` devolvió `error: null` y `timedOut: false`, y renderizó el botón con los inputs de búsqueda directa y con los de entrada desde Decidir Acción.
- La prueba fue de solo lectura: no se creó, modificó ni finalizó ninguna solicitud para provocar la aparición de una fila nueva.

## Paquete y reversión

Se confirmó que **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`) conserva la interfaz `_a-0000f069-4f37-8000-9cc8-011c48011c48_20055660` y que su versión publicada en TEST es v51. Ya estaba incluida por TASK-95; no se añadió un duplicado.

[Diff SAIL v50 → v51](sail/99-buscador-refresco.patch). Para revertir, restaurar v50 desde el historial de la interfaz.
