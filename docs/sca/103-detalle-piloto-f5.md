# 103 · SCA2: conservar el detalle al recargar Decidir Acción

> Entorno: Appian TEST (`appian-dev-mcp-c90b`).

## Cambio

La selección original del listado piloto vivía en variables locales: F5 volvía a evaluar la interfaz sin la solicitud seleccionada. La primera solución publicó una página separada `detalle-sca2`. Se ha retirado esa página de **SCA Decidir Accion** y **SCA_Site**; en Decidir Acción se abre el detalle sin cambiar de página ni de pestaña.

`decidiraccion` conserva sus diez parámetros URL. El clic de una fila SCA2 reutiliza dos parámetros existentes, enlazados por referencia desde `SCA_DecidirAccionPagina`: guarda el ID entero en `numSolicitud` y una marca interna (`SCA2_DETALLE_PILOTO`) en `mensajeError`. Appian incorpora ambos al parámetro cifrado `$sp` al actualizar la página. No se interpreta la marca como error: solo identifica el detalle interno con los flags de entrada a falso, sin póliza y sin código de error. Los enlaces de Decisora y los enlaces internos existentes no emiten esa combinación.

Al recargar, solo un usuario piloto recupera el detalle si el ID existe en SCA2 activa o histórica. Un ID existente que llegue **sin la marca**, una marca con ID inexistente, los enlaces externos de Decisora y las entradas no piloto conservan el despacho anterior. Los IDs que no admiten una conversión exacta (por ejemplo `PDTE-*`, ceros a la izquierda o fuera del rango de entero) conservan la selección local, sin persistencia al recargar. Las filas CORE de solo consulta no escriben en la URL.

**Volver** del detalle activo utiliza el enlace existente a `decidiraccion` sin selección. No se tocó el detalle histórico ni su flecha al buscador nativo de SCA2. En **SCA_Site** se recupera la navegación local del buscador; la persistencia de este cambio solo corresponde a `decidiraccion`.

| Objeto | Versión anterior → publicada en TEST |
| --- | --- |
| `SCA_DecidirAccion` | v22 → v23 |
| `SCA2_Buscador` | v53 → v55 |
| `SCA2_BuscadorTablaPiloto` | v8 → v9 |
| `SCA2_BuscadorTabla` | v22 → v23 |
| Site `SCA Decidir Accion` | v23 → v24 |
| Site `SCA_Site` | v18 → v19 |

[Diff SAIL de las cuatro interfaces](sail/103-detalle-piloto-f5.patch). No cambiaron `SCA_DecidirAccionPagina`, Decisora ni la cabecera de detalle.

## Verificación en TEST

- Chrome con **CFERNA7**: entrada limpia → listado mixto; clic en fila SCA2 → detalle en `decidiraccion` con `$sp`, sin otra pestaña; F5 → mismo detalle; Volver y F5 → listado. Se repitió tras retirar la página del menú.
- `testInterface`, cuenta no piloto: entrada limpia, ID sin marca, ID con marca y entrada de error Decisora renderizaron `ContentLayout` sin error. `validateDesignObjects` pasó para los dos sites y las tres interfaces SCA2. El chequeo estático de `SCA_DecidirAccion` al invocarla directamente sin inputs conserva el diagnóstico previo de `not(ri!showPopup)` con nulo; la fachada pasa un booleano y sus pruebas de ejecución no muestran ese error.
- Revisión Decisora: las tres URLs emitidas por la regla existente con validación simulada abrieron `decidiraccion` en Chrome, pero no mostraron la cabecera esperada de SCA2. La comprobación previa también se quedó en ese punto; no se acredita la revisión completa con esas muestras.
- Regresión de navegador: con la sesión SSO de un piloto con solicitudes activas, ejecutar `SCA2_PILOTO_F5=1 npm test -- --grep @detalle-f5` en `qa/sca2-regresion-playwright`. No tramita ni modifica una solicitud.

## Paquetes y reversión

- **SCA Convivencia piloto SCA2 30-11-2026** contiene los dos sites y conserva `SCA_DecidirAccion` y su fachada original.
- **SCA2 Caducidad TM 27-11-2026** conserva el buscador y ambas tablas. `SCA2_DetalleSolicitudPagina` se retiró del paquete y quedó sin uso en TEST, para no borrar el objeto.
- Para revertir a la navegación local sin la pestaña nueva, restaurar `SCA_DecidirAccion` v22, `SCA2_Buscador` v52 y las tablas v7 y v21, en ese orden. No hace falta volver a añadir la página de detalle.
