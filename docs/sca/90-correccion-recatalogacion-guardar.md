# 90 · Corrección de «Tipo catalogación» al guardar el alta SCA2

**Ronda del 02/12/2026.** En PRO, al pulsar **GUARDAR** en `SCA2_AltaSolicitudPage`, el desplegable «Tipo catalogación» falló al renderizar: `A dropdown component [label="Tipo catalogación"] has an invalid value for "value". All selected values must be present in the choiceValues array, but value was 1 and choiceValues was 2.`

## Causa

El desplegable toma su valor de `local!tipoCatalogacion` y sus opciones de `local!catalogacionDD`, que se construye con la lista del servicio de catalogación y su valor por defecto. En el `saveInto` de **GUARDAR**, si no hay una solicitud en curso, el bloque «Paridad SCA (GUARDAR)» asignaba `"1"` si la fecha de anulación coincidía con la de efecto de la anualidad en curso, o `"2"` si coincidía con la de vencimiento. No comprobaba que el código estuviera entre las opciones del desplegable. Así, si solo se ofrece `"2"` y coincide la fecha de efecto, el valor pasa a `"1"` y el desplegable ya no puede renderizarse.

La recatalogación por fecha viene de la [ronda 23-A](pruebas/r23-a-autemis-anl.md) y el fallo ya era posible en la v51. La v61 solo añadió `cachearPorPoliza: true` a la consulta de cabecera con respecto a la v60; no introdujo la recatalogación.

## Corrección y paquete

Opción A, aprobada por `ggalv10`: recatalogar solo si el código está en `local!catalogacionDD`. En el bloque indicado del `saveInto` de **GUARDAR**, el único cambio entre v61 y v62 es:

```diff
-                      a!save(local!tipoCatalogacion, "1"),
+                      if(contains(touniformstring(a!defaultValue(index(local!catalogacionDD, "codCatalogacion", null), {})), "1"), a!save(local!tipoCatalogacion, "1"), {}),
-                        a!save(local!tipoCatalogacion, "2"),
+                        if(contains(touniformstring(a!defaultValue(index(local!catalogacionDD, "codCatalogacion", null), {})), "2"), a!save(local!tipoCatalogacion, "2"), {}),
```

Si el código no está disponible, se conserva la catalogación seleccionada. No se añaden opciones al desplegable ni se cambia el guardado de la fecha de anulación (`local!fechaAnulacionCambio`). Se mantiene la prioridad de la fecha de efecto si ambas fechas coinciden.

`ggalv10` aplicó el cambio manualmente en PRO, según el seguimiento de la incidencia. En Appian TEST se publicó `SCA2_AltaSolicitudPage` **v62** y se añadió la interfaz al paquete parcial **SCA2 Caducidad TM 27-11-2026**, que no la incluía, para conservar el cambio en el próximo despliegue.

**Comprobación en TEST:** `testInterface` sin entradas renderizó la interfaz sin error. No se pulsó **GUARDAR** ni se consumieron pólizas; esa prueba no ejecuta la recatalogación ni reproduce el caso de PRO.
