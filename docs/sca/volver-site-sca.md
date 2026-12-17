# SCA2: volver al site de SCA

**Appian TEST, 17/12/2026.** En el alta dentro de SCA, la flecha ← tenía un `a!safeLink` fijo que llevaba a `/suite/sites/sca2/page/buscador`. Ahora vuelve en la misma pestaña a **Solicitudes anulación** de SCA (`/suite/sites/decidir-accion/page/decidiraccion`). No se modificaron los sites ni objetos de SCA o SCAC.

## Cambios publicados

| Interfaz SCA2 | Versión | Cambio |
| --- | --- | --- |
| `SCA2_AltaSolicitudPage` | 71 → 72 | Flecha del alta. |
| `SCA2_DatosCabecera_Estrategicas` | 4 → 5 | Destino alternativo de la cabecera cuando no se recibe un enlace de retorno. |
| `SCA2_DetalleSolicitud` | 89 → 90 | Destino alternativo de la flecha del detalle activo. |
| `SCA2_DetalleSolicitud_HistPiloto` | 7 → 8 | Flecha del detalle histórico. |
| `SCA2_DetalleTareas` | 51 → 52 | Tres destinos alternativos de retorno desde tareas. |
| `SCA2_DetalleTareas_HistPiloto` | 1 → 2 | Dos destinos de retorno en tareas históricas. |

Se conservaron los enlaces que ya iban a SCA y los que volvían dentro de la página. En los enlaces migrados de «Volver al detalle», se conserva la solicitud mediante los parámetros que ya usa la página de SCA: `numSolicitud` y `mensajeError: "SCA2_DETALLE_PILOTO"`.

## Dependencias y retirada pendiente

Tras los cambios, `getObjectDependents` para **SCA2 Anulaciones** solo devuelve **SCA2 Sistema Comercial de Anulaciones** (`Contenido de la aplicación`, `totalCount: 1`). El site (v11) sigue en TEST y en el paquete; no se ha retirado. Los marcadores o enlaces externos no están cubiertos por el inventario de Appian.

| Página antigua | Equivalente en `decidir-accion` y `sca-site` |
| --- | --- |
| Solicitudes anulación (`buscador`) | `decidiraccion` y `b-squeda`, respectivamente. Ambas usan `SCA_DecidirAccionPagina`, que abre el buscador SCA2 para el grupo piloto cuando el piloto está habilitado. |
| Errores (`errores`) | Errores SCA2 (`errores-sca2`), misma interfaz. |
| Gestiones mantenimiento (`gestiones-mantenimiento`) | Gestión de mantenimiento SCA2 (`gestion-mantenimiento-sca2`), misma interfaz; no confundir con la pestaña de mantenimiento de SCA. |

Las tres páginas tienen equivalente, pero **los permisos no son idénticos**: en los sites de SCA, Errores y Mantenimiento SCA2 requieren que el piloto esté habilitado para el usuario **y** que este pertenezca a Supervisores SCA2; las páginas antiguas comprobaban solo Supervisores SCA2, además de los permisos del site. Confirmar que los perfiles afectados tienen acceso y revisar accesos directos externos antes de autorizar la retirada.

Se contrastaron las referencias por ruta, UUID del site y UUID de sus tres páginas con el inventario de 89 interfaces, 261 reglas, 276 constantes, 36 modelos de proceso y sus nodos, 98 integraciones, 41 tipos de registro, un sistema conectado y el site de SCA2. `SCA_crearUriDecisora` v10 no apunta al site antiguo. El MCP devolvió metadatos pero no el cuerpo de las dos Web APIs SCA2 ni de la Web API SCA Decisora; sus posibles enlaces literales no quedan descartados por el grafo de dependencias.

## Verificación y paquete

- Chrome TEST, con un usuario piloto: en la misma entrada al alta, antes la flecha acabó en `/suite/sites/sca2/page/buscador` (403); después abrió el buscador en `/suite/sites/decidir-accion/page/decidiraccion`. No se rellenó ni se envió el formulario de alta. [Antes: alta](img/volver-site-sca/01-alta-antes.png) · [Antes: destino](img/volver-site-sca/02-destino-antes.png) · [Después: alta](img/volver-site-sca/03-alta-despues.png) · [Después: destino](img/volver-site-sca/04-destino-despues.png).
- `validateDesignObjects`: alta y ambas interfaces de tareas sin errores de diseño ni fallos de casos. Los detalles activo e histórico pasan el caso guardado, pero la evaluación genérica sin entrada devuelve `a!queryFilter`: el valor para `=` «no debe ser nulo ni estar vacío». La cabecera no tiene errores de diseño; su caso 2 pasa y el caso 1 falla al consultar Vida con póliza `X` (`El parámetro jsonText no era JSON válido.`). No se modificaron estas consultas ni los casos guardados.
- `testInterface` con una solicitud existente: detalle activo, histórico y ambas interfaces de tareas con la vista de acción abierta devolvieron `resultType: "ContentLayout", error: null, timedOut: false, truncated: false` y el enlace a SCA. Estas pruebas evalúan los enlaces, no pulsan acciones de negocio.
- **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`): `success: true, added: 4, failed: 0`. La relectura confirmó 55 objetos, con las seis interfaces (dos ya estaban) y el site **SCA2 Anulaciones**.

## Reversión

[Copias SAIL anteriores al cambio](sail/volver-site-sca/) y [diff de las seis interfaces](sail/volver-site-sca.patch). Si hace falta revertir, restaurar las expresiones de las versiones indicadas en la tabla, sin cambiar sus inputs.
