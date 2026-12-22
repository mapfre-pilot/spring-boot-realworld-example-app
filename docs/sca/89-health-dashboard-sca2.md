# SCA2 — Health Dashboard de Appian TEST

**Fecha:** 1 de diciembre de 2026. **Resultado:** cuatro modelos con retención y alertas verificadas, 87 etiquetas aclaradas en 13 modelos y un nombre de instancia dinámico. Quedan **33 recomendaciones y 1 advertencia en 32 objetos**; no se descartó ningún aviso.

## Cambios publicados

| Modelo | Versión antes → después | Borrado de completadas | Destinatario de fallos antes → después |
| --- | --- | --- | --- |
| SCA2 Batch Reintentar Finalizaciones | 10.0 → 11.0 | Política del sistema → 1 día | SCA2 Administrators (1551) → SCA2 Alertas (1553) |
| SCA2 CMD SimularArchivoHistorico | 7.0 → 8.0 | Política del sistema → 1 día | SCA2 Administrators (1551) → SCA2 Alertas (1553) |
| SCA2 CMD SimularArchivoHistorico_HistPiloto | 2.0 → 3.0 | Política del sistema → 1 día | SCA2 Administrators (1551) → SCA2 Alertas (1553) |
| SCA2 CMD TraspasarArchivoHistorico | 9.0 → 10.0 | Política del sistema → 1 día | SCA2 Alertas (1553), sin cambio |

Para cada modelo se guardaron la lectura completa y el historial de versiones antes de editar. El primer intento devolvió HTTP 409 por usar el número de versión de la lista como token de escritura. Se repitió la lectura y se usó el `versionId` devuelto por la lectura del modelo actual. La relectura de las cuatro publicaciones muestra `cleanupAction: SYSTEM_DEFAULT → AUTO_DELETE` y `autoDeleteDelay: 0 → 1`, más el incremento de versión. No hay diferencias en la respuesta de nodos. La lectura MCP no devuelve el UUID del grupo de alertas; el cambio de destinatario se verificó por separado en las versiones publicadas en Modeler. No se provocaron fallos ni se comprobó la entrega.

Los cuatro modelos no estaban en el paquete **SCA2 Caducidad TM 27-11-2026**. Se añadieron y se releyó el paquete: **69 → 73 objetos**. Copias y diffs: `~/repos/sca2-health/antes/<uuid>.json`, `despues/<uuid>.json` y `despues/<uuid>-diff.json`; ambas carpetas contienen también la lectura del paquete. En esa fase no se editó ni publicó `SCA2 CMD ArchivoHistoricoNocturno`.

### Entorno autorizado

ggalv10 confirmó que el desarrollo SCA2 de este trabajo se realiza por el MCP de **Appian TEST**, según `appian-mcp-test.md`, y que `NORM-DEV-APPIAN-001` y las demás normas kdd-mapfre no aplican aquí. Se conservaron las cuatro publicaciones anteriores y se continuó en TEST.

### Etiquetas y nombre de instancia

Se cotejaron las expresiones y los valores de **35 PM SCA2** (706 nodos publicados, además de los modelos actuales), **87 interfaces, 243 reglas, 274 constantes y un informe de tareas** del listado MCP. Se revisaron coincidencias literales, `wrNodo`, `pp!name`, `tp!name`, `pp!id`, `a!processTaskLink` y `a!queryProcessAnalytics`. En Designer también se abrieron las columnas y la vista de filtros de tres informes de proceso: **SCA2 Ejecuciones Batch** (589836), **SCA2 Procesos por Solicitud HistPiloto** (590370) y **SCA2 Tareas CMP Induccion** (576446). Exponen nombres de instancia o de tarea en sus ámbitos; no se identificó un filtro por las etiquetas publicadas ni un informe de estos tres que consulte el modelo de argumentos.

| Modelo | Versión antes → después | Número de etiquetas cambiadas |
| --- | --- | --- |
| SCA2 CMD CrearAccion | 35.0 → 36.0 | 17 |
| SCA2 CMD Decidir | 32.0 → 33.0 | 4 |
| SCA2 CMD CompletarAccion | 63.0 → 64.0 | 10 |
| SCA2 CMD Finalizar | 25.0 → 26.0 | 5 |
| SCA2 CMD Alta | 50.0 → 51.0 | 8 |
| SCA2 CMD Mecanizar | 52.0 → 53.0 | 8 |
| SCA2 CMD Caducar | 12.0 → 13.0 | 7 |
| SCA2 CMD Posponer | 21.0 → 22.0 | 3 |
| SCA2 CMD MecanizarNSE | 10.0 → 11.0 | 6 |
| SCA2 CMD ProcesarLoteErrores | 7.0 → 8.0 | 1 |
| SCA2 CMD ProcesarLoteErrores Candidato INBOX38 | 2.0 → 3.0 | 1 |
| SCA2 SUB CrearAccion Alta CORE y Registro de Acción | 2.0 → 3.0 | 7 |
| SCA2 CMD CompletarAccion Designer Candid | 2.0 → 3.0 | 10 |
| SCA2 CMD GuardarEjecucionArgumentos | 2.0 → 3.0 | Solo nombre de instancia |

Ejemplos: `Cargar` → `Cargar solicitud`, `Write Error` → `Registrar error`, `¿Write fail?` → `¿Falló la escritura del aplazamiento?`. Los cambios se agruparon en una única publicación por modelo. La relectura no mostró cambios fuera de las etiquetas o del nombre de instancia, más la versión; las PV, parámetros y conexiones permanecieron intactos en los diffs. Los 14 modelos se verificaron en el paquete (73 → 84 objetos, porque tres ya estaban incluidos). Las etiquetas antes/después por ID están en `~/repos/sca2-health/fase3-plan.json`, cotejadas con `despues/<uuid>-fase3-diff.json` para los modelos publicados. Las copias y listas de versiones previas están en `antes/<uuid>-fase3.json`.

El nombre de instancia pasó de `"SCA2 CMD GuardarEjecucionArgumentos"` a `="SCA2 CMD GuardarEjecucionArgumentos - " & tostring(pp!id)`. `pp!id` es el identificador de instancia, ya utilizado en expresiones de otros PM de SCA2. `SCA2_ContraAnulacionOpciones` usa la constante del modelo y lee `fv!processInfo.pv.resultados`, no el nombre. Las coincidencias exactas con el nombre anterior estaban en la propiedad de nombre del propio PM; las lecturas de `pp!name` encontradas pertenecen a otros modelos. Modeler aceptó la expresión y desapareció la recomendación; no se arrancó una instancia para comprobar el nombre renderizado.

### Archivo histórico nocturno: destinatarios de notificación (4/12/2026)

Se publicó **v7.0** de `SCA2 CMD ArchivoHistoricoNocturno` en Designer TEST. En **Users and Groups** de **#17 «Notificar a SCA2 Alertas»** y **#24 «Avisar a SCA2 Alertas: traspaso sin finalizar»**, se sustituyó `{togroup(1553)}` por `{cons!SCA2_GRP_ALERTAS}`. La constante es de tipo Group, tiene un solo valor y apunta al mismo grupo, **SCA2 Alertas (1553)**. No se cambió el asunto ni el cuerpo de las notificaciones.

El diff completo por MCP contra v6.0, cotejado también por ID de nodo, mostró estas diferencias adicionales al guardar en Designer:

- En **#12 «Traspasar y verificar Sync»**, los literales de `IsSynchronous` y `ChainIntoChild` pasaron de `0` a `null`. Las expresiones siguen siendo `true()` y `false()`, respectivamente. En #17 y #24, el literal de destinatarios pasó de `[]` a `null`; Designer mantiene los cuatro campos en modo expresión, con el cambio de expresión previsto solo en los dos destinatarios.
- Se reordenó la lista de nodos de la respuesta MCP, cambiaron coordenadas del lienzo y aparecieron campos vacíos `en_US`. No cambiaron los IDs, los tipos ni las conexiones. El **AND #23 «Traspaso y vigilancia del plazo»** no se editó: solo presenta esas diferencias de coordenadas e idioma. Modeler sigue mostrando el error preexistente de que el AND no tiene ninguna regla; no se añadieron reglas ni se modificó la bifurcación.

**Evidencia de v6.0.** En la instancia `15615518` del 4/12, el hijo `11386144` terminó a las **04:31:08.360 CET**, con `errorCount=0` y `estadoSync=VERIFICADA`. El #12 esperó al hijo pese al literal `0`: terminó y dio paso a la XOR #13 a las **04:31:09.610 CET**. La instancia quedó `COMPLETED` y el temporizador de aviso se canceló sin ejecutar el #24. Esto verifica la ruta de éxito en v6.0, no la de v7.0 ni la entrega de alertas.

**Paquete y horario.** El UUID del modelo sigue incluido en **SCA2 Caducidad TM 27-11-2026** y v7.0 es su última versión publicada. El disparo diario de las **04:30 Europe/Madrid** sigue en `Temporizador_1` de `SCA2 CMD SimularArchivoHistorico` v9.0, con `pm!timezone`. Su subproceso #9 sigue apuntando al mismo modelo lanzador. Este no tiene temporizador de inicio propio; su espera interna #22 de **30 minutos** es idéntica en v6.0 y v7.0.

**Decisión y comprobación pendiente.** Se mantiene v7.0. Queda pendiente verificar la ejecución programada del **5/12/2026 a las 04:30 Europe/Madrid**: confirmar que el lanzador ejecuta v7.0 y, si el lote llega al #12, que este espera al hijo, verifica Sync y cancela la espera de aviso al finalizar correctamente. No se inició un proceso manual ni se forzó una alerta.

**Vuelta atrás.** Si hiciera falta, en Modeler: **Archivo → Versiones… → seleccionar v6.0 → Cargar → Guardar y publicar**. Se publicaría el contenido anterior como una versión nueva, no se borraría v7.0. Cotejar por MCP con la copia de v6.0, porque Designer puede volver a normalizar campos al guardar.

**Evidencia:** en `~/repos/sca2-health/`, copia `antes/0001f0c1-8304-8000-dbf6-7f0000014e7a-notificaciones-v6.json`, diff `nocturno-publicacion-resultado.json`, historial de la ejecución `nocturno-and-evidencia.json` y capturas `nocturno-v6-antes-nodo-{17,24}.png` y `nocturno-despues-nodo-{17,24}.png`.

## Decisiones y cambios no aplicados

- **30 etiquetas conservadas por referencias al texto:** IDs de nodo abajo. Los literales se usan, entre otros, para poblar `wrNodo` y consultar `SCA2 Error.nodo` por igualdad en `SCA2_obtenerErrorPendiente`. Se conservaron también coincidencias cruzadas entre modelos cuando no era posible aislar el consumidor. Las expresiones y ubicaciones están en `~/repos/sca2-health/fase3-cotejo.json`.
- **16 etiquetas pendientes por el contrato del MCP:** `SCA2 CMD ObtenerDocumentoGD` (#14, #15, #200), `SCA2 CMD GenerarPdf` (#12, #14, #22, #33) y `SCA2 CMD Procesar Reserva Prima` (#102, #105, #107, #108, #110, #111, #113, #117, #121). La lectura devuelve listas de permisos o mapas de configuración DOCX que el esquema de escritura del modelo completo no acepta. No se transformaron esos valores para forzar una publicación; el MCP publica cada actualización individual por separado, no permite agruparlas en un borrador por nodo.
- **Otros modelos:** no se publicaron las cinco etiquetas candidatas de `SCA2 Batch Reserva Prima` (#102–#106), por el error preexistente de la XOR #50 que impide una publicación válida sin cambiar el flujo. `SCA2 CMD MecanizarNSE Candidato INBOX38` v1.0 solo contiene Inicio y Fin (etiquetas publicadas `Start` y `End`), fuera del criterio del inventario de nodos de actividad. No se cambiaron las PV de los modelos señalados solo por nombres de variables.
- **SCA2 Anulaciones, página «Solicitudes anulación»:** no se guardó. `SCA2_Buscador` tiene siete entradas; el editor conserva `vista`, `numPoliza`, `idSolicitud`, `tipoAccion` e `idTarea` como parámetros homónimos, con vista previa predeterminada `null`. Marca `desdeSca` y `desdeDecidirAccion` como **NUEVO**, ambas Boolean y con vista previa `null`. Appian indica que guardar habilitaría esos dos nuevos nombres de parámetros de URL; no sería una configuración idéntica.
- **Cambios de ejecución excluidos:** no se dividieron modelos por número de nodos, no se convirtió ningún subproceso en inicio de proceso, no se cambió MNI, no se quitaron PV ni entradas sin uso, no se reconfiguraron puertas con múltiples entradas y no se reconectó la XOR #50. No se ejecutó DDL/DML directo.

| Modelo | IDs de etiquetas conservadas por referencias |
| --- | --- |
| SCA2 CMD CrearAccion | 7, 11, 13, 16, 31, 34 |
| SCA2 CMD Decidir | 9, 10, 13 |
| SCA2 CMD CompletarAccion | 5, 9, 11, 330 |
| SCA2 CMD Finalizar | 8 |
| SCA2 CMD Alta | 8, 9, 11 |
| SCA2 CMD Mecanizar | 5, 13, 320, 333 |
| SCA2 CMD Caducar | 5, 6 |
| SCA2 CMD Posponer | 5 |
| SCA2 SUB CrearAccion Alta CORE y Registro de Acción | 7, 16 |
| SCA2 CMD CompletarAccion Designer Candid | 5, 9, 11, 330 |

## Investigación de históricos (solo lectura)

Los 15 tipos con el aviso — Tarea, Solicitud, Transicion, Llamada Servicio, Error, Niveles Cobertura Autos, Datos Solicitud, Otras Solicitudes Cabecera, Datos Poliza Vida, Datos Poliza Hogar, Datos Poliza Autos, Datos Productor, Datos Perfiles Pca, Datos Basicos Solicitud y Datos Cabecera, todos `SCA2 … Hist` — apuntan a la misma fuente de tipo `DATABASE`, `SCA2 DataBase AWS` (Aurora PostgreSQL). El detalle de Appian no enumera las propiedades ignoradas ni el MCP de los record types expone una lista de ellas o un estado de sincronización verificable.

Se abrió con Playwright el detalle de la recomendación en Designer para los 15 tipos. Todos mostraron el mismo texto genérico: «Este tipo de registro utiliza todas las propiedades de conexión del sistema conectado de la fuente de datos, excepto las que no se enumeran en la documentación de Appian». El único control de la recomendación fue «Descartar», que no se pulsó. Evidencia: `~/repos/sca2-health/fase3-hist-designer.json`.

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

- **Playwright, usuario `devin`:** se abrieron las tres páginas del site SCA2, «Solicitudes anulación» (buscador y últimas solicitudes), «Errores» (listado) y «Gestiones mantenimiento» (cuadro de mando). No se crearon solicitudes, no se gastaron pólizas ni se probaron operaciones de escritura. Capturas locales: `~/repos/sca2-health/fase3-site-{buscador,errores,gestiones-mantenimiento}.png`.
- **Modeler:** no mostró mensajes en ninguna de las 14 versiones de la última fase, ni en las cuatro verificadas previamente para retención y alertas (grupo 1553). Evidencia: `~/repos/sca2-health/fase3-modeler.json`, `fase3-GuardarEjecucionArgumentos.png`, `fase3-Posponer.png`, `fase3-ProcesarLoteErrores-Candidato-INBOX38.png` y `fase2-modeler-*.png`.
- **Health Dashboard**, tras recargar y recorrer las tres páginas: **32 objetos, 33 recomendaciones y 1 advertencia**, una recomendación menos. La XOR #50 es un error adicional del Modeler, no un renglón independiente del panel.

| Patrón pendiente | Cantidad |
| --- | ---: |
| Propiedades no utilizadas de tipos de registro | 15 |
| Demasiados nodos | 6 |
| Conversión de subproceso a inicio (un nodo / varios nodos) | 4 / 2 |
| Puertas con múltiples flujos entrantes | 2 |
| Variable de proceso no utilizada | 2 |
| MNI con encadenamiento | 1 |
| Entrada de regla no utilizada | 1 |
| Advertencia: las entradas de regla del sitio han cambiado | 1 |

## Anexo: etiquetas publicadas, antes y después

### SCA2 CMD CrearAccion

| ID | Antes | Después |
| --- | --- | --- |
| 3 | Cargar | Cargar solicitud |
| 8 | Write Error | Registrar error |
| 9 | Write PDTE_MECANIZAR + Tarea | Guardar estado pendiente de mecanizar y tarea |
| 32 | ¿Write fail? | ¿Falló la escritura de la tarea previa de Verti? |
| 37 | ¿Write fail? | ¿Falló la escritura del cierre de la tarea de Verti? |
| 39 | Capturar error escritura | Capturar error de escritura de la tarea previa de Verti |
| 40 | Capturar error escritura | Capturar error de escritura del cierre de la tarea de Verti |
| 200 | ¿Write fail? | ¿Falló la escritura del estado finalizado? |
| 201 | Capturar error escritura | Capturar error de escritura del estado finalizado |
| 202 | ¿Write fail? | ¿Falló la escritura del cambio de nivel? |
| 203 | Capturar error escritura | Capturar error de escritura del cambio de nivel |
| 204 | ¿Write fail? | ¿Falló la escritura de la asignación? |
| 205 | Capturar error escritura | Capturar error de escritura de la asignación |
| 206 | ¿Write fail? | ¿Falló la escritura del estado pendiente de mecanizar y su tarea? |
| 207 | Capturar error escritura | Capturar error de escritura del estado pendiente de mecanizar y su tarea |
| 208 | ¿Write fail? | ¿Falló la escritura de la tarea? |
| 209 | Capturar error escritura | Capturar error de escritura de la tarea |

### SCA2 CMD Decidir

| ID | Antes | Después |
| --- | --- | --- |
| 3 | Cargar | Cargar solicitud |
| 7 | Write Error | Registrar error |
| 8 | Write Error bloqueado | Registrar error bloqueado |
| 20 | Write DUE enviado / idGestionSGC | Guardar envío DUE e identificador de gestión SGC |

### SCA2 CMD CompletarAccion

| ID | Antes | Después |
| --- | --- | --- |
| 3 | Cargar | Cargar solicitud |
| 7 | Write PDTE_FINALIZAR | Guardar estado pendiente de finalizar |
| 199 | Write Error | Registrar error |
| 200 | ¿Write fail? | ¿Falló la escritura de la transición correcta? |
| 202 | ¿Write fail? | ¿Falló la escritura de la autorización? |
| 204 | ¿Write fail? | ¿Falló la escritura del estado de decisión? |
| 206 | ¿Write fail? | ¿Falló la escritura de la tarea? |
| 208 | ¿Write fail? | ¿Falló la escritura de la trazabilidad? |
| 340 | Write FINALIZADA_POSITIVO / CANCELADA | Guardar estado finalizado positivo o cancelado |
| 341 | ¿Write fail? | ¿Falló la escritura del estado finalizado positivo o cancelado? |

### SCA2 CMD Finalizar

| ID | Antes | Después |
| --- | --- | --- |
| 3 | Cargar | Cargar solicitud |
| 6 | Success? | ¿Se finalizó la solicitud? |
| 9 | Write Error | Registrar error |
| 17 | Write Error exceso de tiempo (R46-B) | Registrar error por tiempo de espera NSE |
| 200 | ¿Write fail? | ¿Falló la escritura del estado finalizado? |

### SCA2 CMD Alta

| ID | Antes | Después |
| --- | --- | --- |
| 6 | Write Error | Registrar error |
| 200 | ¿Write fail? | ¿Falló la escritura de los motivos reales? |
| 201 | Capturar error escritura | Capturar error de escritura de los motivos reales |
| 202 | ¿Write fail? | ¿Falló la escritura de la solicitud? |
| 203 | Capturar error escritura | Capturar error de escritura de la solicitud |
| 204 | ¿Write fail? | ¿Falló la escritura de los datos de la solicitud? |
| 205 | Capturar error escritura | Capturar error de escritura de los datos de la solicitud |
| 206 | Write Solicitud Error | Guardar solicitud con error |

### SCA2 CMD Mecanizar

| ID | Antes | Después |
| --- | --- | --- |
| 7 | Write Tarea VERTI | Guardar tarea de Verti |
| 12 | Write Error | Registrar error |
| 16 | Cargar | Cargar solicitud |
| 200 | ¿Write fail? | ¿Falló la escritura del resultado de mecanización? |
| 202 | ¿Write fail? | ¿Falló la escritura de la tarea de Verti? |
| 204 | ¿Write fail? | ¿Falló la escritura del estado caducado? |
| 306 | Write Mecanización OK | Guardar mecanización correcta |
| 332 | Write Tarea INDUCCION | Guardar tarea de inducción |

### SCA2 CMD Caducar

| ID | Antes | Después |
| --- | --- | --- |
| 8 | Success? | ¿Se finalizó la solicitud? |
| 9 | Write Error | Registrar error |
| 11 | Cargar | Cargar solicitud |
| 200 | ¿Write fail? | ¿Falló la escritura del estado caducado? |
| 201 | Capturar error escritura | Capturar error de escritura del estado caducado |
| 202 | ¿Write fail? | ¿Falló la escritura del resultado omitido? |
| 203 | Capturar error escritura | Capturar error de escritura del resultado omitido |

### SCA2 CMD Posponer

| ID | Antes | Después |
| --- | --- | --- |
| 3 | Cargar | Cargar solicitud |
| 199 | Write Error | Registrar error |
| 200 | ¿Write fail? | ¿Falló la escritura del aplazamiento? |

### SCA2 CMD MecanizarNSE

| ID | Antes | Después |
| --- | --- | --- |
| 3 | Cargar | Cargar solicitud |
| 32 | Write nivel siguiente (vigente) | Guardar paso al nivel siguiente para póliza vigente |
| 33 | Write FINALIZADA (anulada) | Guardar estado finalizado para póliza anulada |
| 34 | ¿Write fail? | ¿Falló la escritura del nivel siguiente de la póliza vigente? |
| 35 | ¿Write fail? | ¿Falló la escritura del estado finalizado de la póliza anulada? |
| 99 | Write Error | Registrar error |

### SCA2 CMD ProcesarLoteErrores

| ID | Antes | Después |
| --- | --- | --- |
| 33 | ¿Qué hacer? | ¿Terminar, omitir, relanzar o descartar el error? |

### SCA2 CMD ProcesarLoteErrores Candidato INBOX38

| ID | Antes | Después |
| --- | --- | --- |
| 33 | ¿Qué hacer? | ¿Terminar, omitir, relanzar o descartar el error? |

### SCA2 SUB CrearAccion Alta CORE y Registro de Acción

| ID | Antes | Después |
| --- | --- | --- |
| 9 | Write PDTE_MECANIZAR + Tarea | Guardar estado pendiente de mecanizar y tarea |
| 204 | ¿Write fail? | ¿Falló la escritura de la asignación? |
| 205 | Capturar error escritura | Capturar error de escritura de la asignación |
| 206 | ¿Write fail? | ¿Falló la escritura del estado pendiente de mecanizar y su tarea? |
| 207 | Capturar error escritura | Capturar error de escritura del estado pendiente de mecanizar y su tarea |
| 208 | ¿Write fail? | ¿Falló la escritura de la tarea? |
| 209 | Capturar error escritura | Capturar error de escritura de la tarea |

### SCA2 CMD CompletarAccion Designer Candid

| ID | Antes | Después |
| --- | --- | --- |
| 3 | Cargar | Cargar solicitud |
| 7 | Write PDTE_FINALIZAR | Guardar estado pendiente de finalizar |
| 199 | Write Error | Registrar error |
| 200 | ¿Write fail? | ¿Falló la escritura de la transición correcta? |
| 202 | ¿Write fail? | ¿Falló la escritura de la autorización? |
| 204 | ¿Write fail? | ¿Falló la escritura del estado de decisión? |
| 206 | ¿Write fail? | ¿Falló la escritura de la tarea? |
| 208 | ¿Write fail? | ¿Falló la escritura de la trazabilidad? |
| 340 | Write FINALIZADA_POSITIVO / CANCELADA | Guardar estado finalizado positivo o cancelado |
| 341 | ¿Write fail? | ¿Falló la escritura del estado finalizado positivo o cancelado? |
