# 102 · SCA2: una sola gestión abierta en el detalle

> Entorno: Appian TEST (`appian-dev-mcp-c90b`). Paquete: `SCA2 Caducidad TM 27-11-2026`.

## Qué pasaba

En **Gestiones realizadas**, «Alta Solicitud» tenía su propio estado de expansión; las otras tarjetas usaban un índice independiente. Abrir una de esas tarjetas no cerraba «Alta Solicitud», aunque las demás ya se cerraban entre sí.

## Cambio

| Interfaz | Versión en TEST | Líneas de estado y enlaces |
| --- | --- | --- |
| `SCA2_DetalleSolicitud` | v86 → v87 | 956, 1336, 1504, 2720 |
| `SCA2_DetalleSolicitud_HistPiloto` | v6 → v7 | 1056, 1430, 1598, 2786 |

Las dos interfaces usan `local!gestionExpandida`: `-1` para ninguna, `0` para «Alta Solicitud» y el índice de la fila para las demás tarjetas. Los dos enlaces escriben el mismo estado: al pulsar una tarjeta distinta se cierra la anterior; al repetir la pulsación se cierra la actual. Se mantiene el inicio con todas plegadas. No cambian las entradas, la navegación a las gestiones ni el contenido de sus tarjetas.

[Diff SAIL de las dos interfaces](sail/102-detalle-acordeon-exclusivo.patch).

## Verificación en TEST

- Regresión en la solicitud **15789339**, desde el buscador: al cargar no hay ninguna tarjeta abierta. Pulsar «Alta Solicitud» y después «Acciones Administrativas»: antes quedaban ambas abiertas; ahora solo queda abierta la segunda. Volver a «Alta Solicitud» cierra «Acciones Administrativas»; pulsar de nuevo la tarjeta abierta la cierra. Se comprobó el cierre al repetir en ambas tarjetas.
- `testInterface` renderizó **Gestiones realizadas** sin errores para el detalle con las solicitudes **15789339** y **15788266**, y para la variante histórica con **15788266**. Pasó el caso de prueba predeterminado de cada interfaz.
- Se revisaron los dependientes: `SCA2_Buscador`, `SCA2_BandejaErrores`, `SCA2_MantenimientoPendientesAutorizar`, el record `SCA2 Solicitud`, la aplicación SCA2 y la llamada al histórico desde el detalle. No requieren cambios de interfaz.

## Paquete y reversión

Las dos interfaces ya estaban incluidas en **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`). Se comprobó su pertenencia después de guardar; el paquete conserva sus 146 objetos. Para revertir, restaurar v86 y v6 desde el historial de las respectivas interfaces.
