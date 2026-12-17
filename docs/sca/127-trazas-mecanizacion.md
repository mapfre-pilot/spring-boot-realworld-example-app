# SCA2: trazas de Mecanización en tabla, controles técnicos y decisión del usuario

**TASK-127 · Appian TEST · `appian-dev-mcp-c90b`.** Aprobado por ggalv10 y el analista el 17/12/2026.

## Cambios

| Objeto | Versión | Cambio |
|---|---|---|
| `SCA2_DetalleSolicitud` | v88 → v89 | La traza de la pestaña Mecanización pasa de un campo de texto a una tabla (Fecha y hora, Paso, Resultado con icono, Detalle) con una línea «Último paso». Si el último paso es la simulación, muestra «Pendiente de decisión del usuario». |
| `SCA2_MecanizacionPrincipal` | v30 → v31 | Las dos observaciones «Consulta NSE/NEW» (`guardarObservacion2/3`) pasan a ser una sola, escrita solo la primera vez por gestión. Incluye resultado (OK, REQUIERE AUTORIZACIÓN, RECHAZO, ERROR, SIN SIMULACIÓN), todos los controles técnicos (`código (tipo N) texto`), error, `nvlCumplimiento`, `msgInfo` y los datos de antes. CANCELAR escribe «Decisión del usuario: Cancelado», ACEPTAR del rechazo «Finalizada por control de rechazo»; ANULAR PÓLIZA y ACEPTAR del aviso pasan `decisionUsuario` («Anular» / «Aceptó») al CMD. |
| `SCA2 CMD Mecanizar` | PV + nodo 349 | Nueva variable de parámetro `decisionUsuario` y script task «Traza decisión del usuario» entre «Cargar solicitud» y «¿Ya ejecutado?». Sin decisión (relanzado desde errores) no escribe nada. |
| `SCA2_trazaMecanizacionFilas` | nueva | Convierte las observaciones CORE de la gestión en filas (paso y resultado reconocidos por prefijo). |
| `SCA2_insertarTrazaDecisionUsuario` | nueva | Escribe «Decisión del usuario: …» en observaciones CORE tipo 05. |
| `SCA2_TXT_TRAZA_DECISION_USUARIO` | nueva | `"Decisión del usuario: "` |
| `SCA2_INT_TRAZA_LONGITUD_MAX` | nueva | `400`: recorte de las trazas nuevas. Desde Appian no se ve límite (hay observaciones de 434 caracteres guardadas); el resultado y los controles van al principio para que no se pierdan. |

Las trazas siguen en observaciones CORE tipo 05 (`SCA2_insertarObservacionesInfoUsuario`). El detalle lo ve todo el mundo.

## Prueba en TEST

- `SCA2_trazaMecanizacionFilas` con las observaciones reales de 15789958 (circuito NEW, Data IA, SGO, STCAT) y con trazas de ejemplo nuevas: pasos y resultados correctos; lista vacía con `null`.
- `updateInterface` validó v31 y v89 sin errores; comprobación de «ya escrita» con 15789940 (tiene «Consulta NSE») devuelve `true`.
- Process model: comparado antes/después, solo cambia la conexión de «Cargar solicitud» y se añade el nodo 349.
- No se ha ejecutado una mecanización real (gasta póliza): falta ver en una gestión nueva la traza única y las decisiones.

## Paquete y reversión

Los 7 objetos están en **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`). [Diff SAIL](sail/127-trazas-mecanizacion.patch). Revertir: interfaces a v30/v88, quitar el nodo 349 y reconectar «Cargar solicitud» → «¿Ya ejecutado?» (la variable `decisionUsuario` puede quedarse).
