# SCA2: mantener el filtro por NUUMA al finalizar

**Appian TEST · 17/12/2026 · MCP `appian-dev-mcp-c90b`.** Único objeto modificado: `SCA2_Buscador` (v58 → v59). No se modificaron solicitudes ni la base de datos.

## Causa y cambio

Al terminar una gestión, el retorno del detalle borra `idSolicitud` pero conserva `vista = "DETALLE"`. El buscador volvía al listado, aunque `esListadoInicial` solo aceptaba `BUSQUEDA` y dejaba sin aplicar el filtro de las consultas vigentes e históricas. El filtro acota los IDs de solicitud a las últimas gestiones que CORE devuelve para el NUUMA de la sesión; no compara directamente códigos de oficina.

En v59, `local!esListadoInicial` acepta también `DETALLE`, siempre que el ID esté vacío y se cumplan los criterios iniciales existentes:

```diff
-    local!vista = "BUSQUEDA",
+    or(local!vista = "BUSQUEDA", local!vista = "DETALLE"),
```

No cambia la vista guardada, el modo ampliado, la tabla elegida ni la excepción de `SCA2 Supervisores`. Tampoco cambia el detalle con ID ni el tratamiento de búsquedas con criterios válidos.

**Caso límite:** una póliza inválida deja `fPolizaBusq` vacío y conserva el listado inicial filtrado, como ya ocurría en `BUSQUEDA`. Si se pulsa «BUSCAR SOLICITUD» en modo no mixto y queda exactamente una fila, el botón puede abrir su detalle. No se cambió esta lógica.

## Verificación

| Comprobación | Resultado |
| --- | --- |
| `validateDesignObjects` | 33 comprobaciones; sin errores ni advertencias de `check`; 0 fallos de 1 prueba. El guardado avisó de la variable preexistente `local!dummy` escrita pero no leída. |
| `testInterface`: `DETALLE` sin ID / `BUSQUEDA` | Ambas devolvieron el listado «Últimas solicitudes gestionadas». |
| `testInterface`: `DETALLE` con ID `15790034` | Devolvió los componentes de detalle, sin el listado de últimas solicitudes. |
| Predicado de listado inicial | `DETALLE` sin ID pasó de falso a verdadero; con ID o criterio siguió en falso. `BUSQUEDA` conservó el filtro para una póliza inválida. |

Las evaluaciones de interfaz se hicieron con la cuenta supervisora del MCP. No verifican el alcance real de las filas para un usuario no supervisor ni reproducen el clic del caso límite.

## Paquete y reversión

**SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`) ya incluía `SCA2_Buscador`; no hubo que añadirlo. La v58 queda en el historial de Appian para reversión.
