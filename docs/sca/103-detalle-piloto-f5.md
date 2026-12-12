# 103 · SCA2: conservar el detalle del piloto al recargar

> Entorno: Appian TEST (`appian-dev-mcp-c90b`).

## Causa y solución

El clic del listado piloto guardaba la solicitud seleccionada en una variable local de interfaz. F5 volvía a evaluar la página sin esa selección y mostraba el listado. `decidiraccion` ya utiliza las diez plazas de parámetros URL de Appian; tampoco se puede reutilizar `numSolicitud` sin alterar rutas existentes: es entero y el identificador de SCA2 es texto.

La página piloto `detalle-sca2` lleva `idSolicitud` como texto en el parámetro cifrado `$sp`. La tabla mixta pasa además la póliza que ya entregaba al detalle; la tabla simple solo pasa el ID. La configuración de página fija `desdeDecidirAccion` a verdadero en **SCA Decidir Accion** y a falso en **SCA_Site**, donde también se sirve el piloto. Ambas páginas comprueban `rule!SCA2_pilotoHabilitado(usuario: loggedInUser())`.

| Objeto | Versión anterior → publicada en TEST |
| --- | --- |
| `SCA2_DetalleSolicitudPagina` | Nueva → v1 |
| `SCA2_Buscador` | v52 → v53 |
| `SCA2_BuscadorTablaPiloto` | v7 → v8 |
| `SCA2_BuscadorTabla` | v21 → v22 |
| Site `SCA Decidir Accion` | v21 → v23 |
| Site `SCA_Site` | v16 → v18 |

El buscador solo configura el destino para el piloto dentro de SCA; las tablas conservan los enlaces anteriores cuando no reciben ese destino. Las filas SCA, Conflicto y CORE sin registro SCA2 no se redirigen a la página nueva. La fachada comprueba que el ID exista en activo o en histórico y llama al detalle actual sin modificarlo. Para una solicitud activa, la flecha existente vuelve al listado de su site, sin selección de detalle. Si el ID solo existe en histórico, el detalle actual sigue delegando a `SCA2_DetalleSolicitud_HistPiloto`, cuya flecha original vuelve al buscador de SCA2; no se cambió esa interfaz ni su destino. Tampoco se modificaron `SCA_DecidirAccionPagina`, `SCA_DecidirAccion`, Decisora ni `SCA_DatosCabecera`.

[Diff SAIL de las cuatro interfaces](sail/103-detalle-piloto-f5.patch).

## Verificación en TEST

- Chrome con **CFERNA7**: entrada limpia al listado mixto en **SCA Decidir Accion**; clic en una fila SCA2, detalle en la misma pestaña con `$sp`, recarga en el mismo detalle y vuelta al listado, que se mantiene al recargar. Se comprobó también el ciclo en **SCA_Site** desde el listado inicial.
- `validateDesignObjects`: comprobaciones de los seis objetos sin errores. Casos de interfaz: fachada 1/1, tabla mixta 2/2, tabla simple 1/1.
- `validateExpression`: sin errores ni advertencias para los enlaces de ambas tablas, la URL de ambas páginas nuevas y los parámetros de revisión Decisora en `decidiraccion`. `testInterface` devolvió `ContentLayout` sin error en la entrada limpia y la entrada de error Decisora, y al evaluar la fachada como no piloto.
- La prueba de revisión Decisora en Chrome abrió una URL cifrada de `decidiraccion` generada por la regla existente con una validación simulada, pero no llegó a mostrar «Más datos» con la fila utilizada. No queda verificada la revisión completa de Decisora en navegador.

## Paquetes y reversión

- **SCA2 Caducidad TM 27-11-2026**: verificadas las cuatro interfaces. Para revertir, restaurar primero el buscador v52, luego las tablas v7 y v21.
- **SCA Convivencia piloto SCA2 30-11-2026**: verificados los dos sites. Tras restaurar los enlaces del buscador, quitar únicamente `detalle-sca2` de cada site antes de retirar la fachada, conservando las páginas y los parámetros anteriores.
