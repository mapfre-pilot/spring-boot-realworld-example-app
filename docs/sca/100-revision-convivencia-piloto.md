# SCA/SCA2: revisión de la convivencia del piloto

**Appian TEST · Paquete SCA Convivencia piloto SCA2 30-11-2026.**

## Entrada desde Decidir Acción

`SCA_DecidirAccionPagina` (v1 → v2) aplica `a!defaultValue(ri!…, false)` a `error`, `creacionSolicitud`, `revisionSolicitud`, `entradaDecisora`, `showPopup` y `consultaSolicitud`. Conserva los mismos inputs y respeta los valores enviados. Antes, si se omitían los parámetros, el legacy evaluaba `not(ri!showPopup)` con un nulo. No se modificó `SCA_DecidirAccion` (v20).

## Pestañas para supervisores

En `SCA Decidir Accion` (v20 → v21) y `SCA_Site` (v15 → v16) se restauraron **Errores SCA2** (`errores-sca2`) y **Gestión de mantenimiento SCA2** (`gestion-mantenimiento-sca2`). Se usaron las definiciones de las dos páginas retiradas, sin revertir los sites: se conservaron sus UUID, las páginas principales con sus rutas y el mantenimiento legacy. Appian asignó UUID nuevos únicamente a las páginas restauradas.

```sail
and(
  rule!SCA2_pilotoHabilitado(usuario: loggedInUser()),
  a!isUserMemberOfGroup(loggedInUser(), cons!SCA2_GRP_SUPERVISORES)
)
```

Se comparó el historial de ambos sites con el site nativo de SCA2 y se probaron las interfaces de destino antes de restaurarlas. No se reprodujo el problema que motivó su retirada: ambas interfaces cargaron y heredan el permiso de lectura de SCA2, cuyo grupo de usuarios incluye a los supervisores. No hubo que modificar las interfaces.

## Validación en TEST

- `validateDesignObjects` devolvió `hasErrors:false, hasWarnings:false` para la fachada, ambos sites, `SCA2_BandejaErrores` (v20) y `SCA2_GestionMantenimientoMenu` (v8). `testInterface` de la fachada devolvió `ContentLayout` y `error:null` con entrada limpia y con `entradaDecisora=true, error=true, codMensaje=1`, omitiendo los demás flags.
- `testInterface` de las dos interfaces de las pestañas devolvió `ContentLayout` y `error:null` antes y después de restaurarlas. Se comprobó que la cuenta MCP pertenece a Supervisores; en los resultados se identificaron **Bandeja de errores** y **Cuadro de mando**, respectivamente.
- `validateExpression` devolvió 0 errores para las cuatro referencias de página restauradas y para las referencias de las dos páginas principales con parámetros URL. La comprobación no sustituye la navegación en el navegador con un usuario de ambos grupos; esa prueba no se hizo.
- La validación global del paquete conserva un error preexistente en `SCA_DecidirAccion`: el evaluador invoca directamente el legacy sin pasar por la fachada y devuelve `at function 'not' [line 182]: A null parameter has been passed.`. No se cambió el legacy para silenciar esta validación. El error que antes se notificaba también para la fachada ya no aparece.

## Paquetes y reversión

- **SCA Convivencia piloto SCA2 30-11-2026** (`ff33d1b7-02b7-4aff-b0e7-787285d64f70`): 7 objetos, incluidos la fachada y ambos sites. La descripción sigue diciendo que `/sca-site` está fuera de la entrega; el inventario sí contiene `SCA_Site`. Aclarar esa discrepancia antes de desplegar.
- **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`): 130 objetos. Se confirmó la inclusión de `SCA2_consultarSolicitudEnCurso`, los records `SCA2 Solicitud` y `SCA2 Solicitud Hist`, y `SCA2_GestionMantenimientoMenu`.

Para revertir la fachada, restaurar v1 desde su historial. Para revertir solo las pestañas, retirar las dos páginas restauradas sin tocar las demás. No se desplegó fuera de TEST.
