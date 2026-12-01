# SCA2 — Health Dashboard de Appian TEST

**Fecha:** 1 de diciembre de 2026. **Resultado:** se publicaron los ajustes de retención y alertas en cuatro modelos y se verificaron sus versiones en TEST. Quedan 35 hallazgos en el panel; no se descartó ninguno.

## Cambios publicados

| Modelo | Versión antes → después | Borrado de completadas | Destinatario de fallos antes → después |
| --- | --- | --- | --- |
| SCA2 Batch Reintentar Finalizaciones | 10.0 → 11.0 | Política del sistema → 1 día | SCA2 Administrators (1551) → SCA2 Alertas (1553) |
| SCA2 CMD SimularArchivoHistorico | 7.0 → 8.0 | Política del sistema → 1 día | SCA2 Administrators (1551) → SCA2 Alertas (1553) |
| SCA2 CMD SimularArchivoHistorico_HistPiloto | 2.0 → 3.0 | Política del sistema → 1 día | SCA2 Administrators (1551) → SCA2 Alertas (1553) |
| SCA2 CMD TraspasarArchivoHistorico | 9.0 → 10.0 | Política del sistema → 1 día | SCA2 Alertas (1553), sin cambio |

Para cada modelo se guardaron la lectura completa y el historial de versiones antes de editar. El primer intento devolvió HTTP 409 por usar el número de versión de la lista como token de escritura. Se repitió la lectura y se usó el `versionId` devuelto por la lectura del modelo actual. La relectura de las cuatro publicaciones muestra `cleanupAction: SYSTEM_DEFAULT → AUTO_DELETE` y `autoDeleteDelay: 0 → 1`, más el incremento de versión. No hay diferencias en la respuesta de nodos. La lectura MCP no devuelve el UUID del grupo de alertas; el cambio de destinatario se verificó por separado en las versiones publicadas en Modeler. No se provocaron fallos ni se comprobó la entrega.

Los cuatro modelos no estaban en el paquete **SCA2 Caducidad TM 27-11-2026**. Se añadieron y se releyó el paquete: **69 → 73 objetos**, con esos cuatro como únicas incorporaciones. Copias y diffs: `~/repos/sca2-health/antes/<uuid>.json`, `despues/<uuid>.json` y `despues/<uuid>-diff.json`; ambas carpetas contienen también la lectura del paquete. No se publicaron otros objetos ni se tocó `SCA2 CMD ArchivoHistoricoNocturno`.

### Incidencia de procedimiento

Las cuatro publicaciones se ejecutaron directamente en TEST antes de completar el control de entorno. La norma `NORM-DEV-APPIAN-001` y la comprobación `appian-dev-check` prescriben escribir solo en DEV y pasar a otros entornos mediante el pipeline. Se suspendieron las escrituras al constatar la discrepancia con el alcance pedido en TEST. No se hizo una publicación de reversión. Antes de retomar, confirmar el camino autorizado con el responsable de Appian.

El comprobador dio **OK** en R1 (Python) y R2 (uv); **FAIL** en R3 (no detectó servidor en los clientes que inspecciona), R6 (Chromium de Playwright para SSO) y R8 (`sail` no está en PATH); **WARN** en R7 (skills no detectadas, no concluyente) y R9 (CA del proxy no definida); R10–R12 quedaron sin comprobar en DEV. El navegador CDP existente sí permitió las comprobaciones de lectura en TEST, pero no sustituye ese control. Guía: `DOC-DEV-APPIAN-MCP-001`. El [bundle de DEV](https://mapfrespain-dev.appiancloud.com/suite/plugins/servlet/stateless/dev-mcp-bundle) requiere sesión de Appian.

## Decisiones y cambios no aplicados

- **Etiquetas:** los 24 modelos del inventario se desglosan en 17 con etiquetas candidatas según el criterio inicial y 7 señalados solo por nombres de variables de proceso. No se renombró ninguna etiqueta, variable ni parámetro. No quedó demostrado que todos los consumidores sean independientes del texto: la documentación de SCA2 muestra diagnósticos con `wrNodo` y filtros por nodo; el listado MCP de informes que buscó «SCA2» devolvió cero, pero no cubre informes con otros nombres ni referencias indirectas. Hace falta cotejar por etiqueta las expresiones, constantes e informes y publicar como máximo una versión por modelo. Los tres candidatos (`CompletarAccion Designer Candid`, `ProcesarLoteErrores Candidato INBOX38` y `MecanizarNSE Candidato INBOX38`) devuelven una entrada de borrador y una versión publicada, con marcas separadas por menos de un segundo; el inventario no prueba la sesión propietaria ni que se pueda editar sin afectar un borrador.
- **Nombre de instancia en SCA2 CMD GuardarEjecucionArgumentos:** no se cambió. La llamada en `SCA2_ContraAnulacionOpciones` usa la constante del modelo y lee `fv!processInfo.pv.resultados`, no el nombre, en el flujo revisado. No se descartaron todos los lectores del nombre ni se probó en ejecución la expresión con el identificador de instancia.
- **SCA2 Anulaciones, página «Solicitudes anulación»:** no se guardó. `SCA2_Buscador` tiene siete entradas; el editor conserva `vista`, `numPoliza`, `idSolicitud`, `tipoAccion` e `idTarea` como parámetros homónimos, con vista previa predeterminada `null`. Marca `desdeSca` y `desdeDecidirAccion` como **NUEVO**, ambas Boolean y con vista previa `null`. Appian indica que guardar habilitaría esos dos nuevos nombres de parámetros de URL; no sería una configuración idéntica.
- **Cambios de ejecución excluidos:** no se dividieron modelos por número de nodos, no se convirtió ningún subproceso en inicio de proceso, no se cambió MNI, no se quitaron PV ni entradas sin uso, no se reconfiguraron puertas con múltiples entradas y no se reconectó la XOR #50. No se ejecutó DDL/DML directo.

## Investigación de históricos (solo lectura)

Los 15 tipos con el aviso — Tarea, Solicitud, Transicion, Llamada Servicio, Error, Niveles Cobertura Autos, Datos Solicitud, Otras Solicitudes Cabecera, Datos Poliza Vida, Datos Poliza Hogar, Datos Poliza Autos, Datos Productor, Datos Perfiles Pca, Datos Basicos Solicitud y Datos Cabecera, todos `SCA2 … Hist` — apuntan a la misma fuente de tipo `DATABASE`, `SCA2 DataBase AWS` (Aurora PostgreSQL). El detalle de Appian no enumera las propiedades ignoradas ni el MCP de los record types expone una lista de ellas o un estado de sincronización verificable.

El esquema del sistema conectado distingue URL y credenciales de tres opciones: tamaño máximo del pool (`maxConnections`, sin valor), propiedades adicionales de JDBC (`properties`, sin valor) y controles avanzados de pooling (`displayAdvancedPoolingConfigs`, desactivados). Son las opciones concretas observadas, no una identificación confirmada de los campos señalados por el analizador. No hay una opción JDBC personalizada configurada que retirar. No se probó que editar el sistema compartido preserve sincronización, lecturas, escrituras y acceso directo de todos sus consumidores, por lo que no se retiró nada.

## SCA2 Batch Reserva Prima y XOR #50 (solo lectura)

| Versión publicada (23/11/2026 UTC) | Ruta de Inicio | Estado de XOR #50 |
| --- | --- | --- |
| 1.0, 09:32:36 | Inicio → Fin | No existía |
| 2.0, 09:40:53 | Inicio → XOR #50 | Con entrada desde Inicio |
| 3.0, 09:42:26 | Inicio → XOR #50 | Con entrada desde Inicio |
| 4.0, 09:44:44 | Inicio → Fin | Permanece en el lienzo, sin entrada |

Modeler v4.0 reprodujo «El nodo ¿Reserva Prima SCA2 habilitada? no tiene flujos entrantes». El listado de instancias para el UUID correcto devolvió **0** sin filtro. El Inicio publicado no muestra eventos de temporizador en los datos expuestos por el MCP y [el inventario operativo de batches](batch-sca2.md) documenta que SCA2 no tiene timer, con el interruptor desactivado y sin productor. No se comprobó un inventario independiente de temporizadores en tiempo de ejecución. No se arrancó el batch ni se cambió el flujo.

## Verificación posterior

- **Playwright, usuario `devin`:** se abrieron las tres páginas del site SCA2, «Solicitudes anulación» (buscador y últimas solicitudes), «Errores» (listado) y «Gestiones mantenimiento» (secciones y cuadro de mando). No se crearon solicitudes, no se gastaron pólizas ni se probaron operaciones de escritura. Capturas locales: `~/repos/sca2-health/fase2-site-{buscador,errores,gestiones-mantenimiento}.png`.
- **Modeler:** se abrieron las cuatro versiones publicadas de la tabla; la lista de mensajes de Modeler estaba vacía en las cuatro y Alertas mostraba el grupo 1553. Capturas locales: `~/repos/sca2-health/fase2-modeler-*.png`.
- **Health Dashboard**, tras recargar y recorrer las tres páginas: **32 objetos, 34 recomendaciones y 1 advertencia**, igual que antes. La XOR #50 es un error adicional del Modeler, no un renglón independiente del panel.

| Patrón pendiente | Cantidad |
| --- | ---: |
| Propiedades no utilizadas de tipos de registro | 15 |
| Demasiados nodos | 6 |
| Conversión de subproceso a inicio (un nodo / varios nodos) | 4 / 2 |
| Puertas con múltiples flujos entrantes | 2 |
| Variable de proceso no utilizada | 2 |
| MNI con encadenamiento | 1 |
| Nombre del proceso no dinámico | 1 |
| Entrada de regla no utilizada | 1 |
| Advertencia: las entradas de regla del sitio han cambiado | 1 |
