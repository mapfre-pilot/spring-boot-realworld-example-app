# SCA2 — Diseño técnico de bajo nivel de procesos BPM

## Alcance y cómo leer las fichas

Inventario de **36 modelos con versión numerada en Appian TEST** (app `SCA2 Sistema Comercial de Anulaciones`). Se cruzaron `listApplicationObjects`, `listObjectVersions` y `getProcessModel` con versión explícita: se usa la última entrada numerada no borrador, no el objeto de trabajo sin versión. «Publicado» no significa activo, alcanzable desde producción ni programado; se incluyen candidatos, pruebas y regularizaciones para no perder grafos publicados. No se ejecutaron procesos, reglas, transacciones ni SQL; el contraste con MCP fue exclusivamente de lectura.

- ID de nodo estable dentro de su ficha. **C1, C2…** identifican condiciones XOR en orden; **D** es la salida por defecto, no una condición inventada. El diagrama y su tabla usan los mismos IDs. El PNG es una vista de navegación: para detalle o diagramas grandes, consultar el Mermaid ampliable o la tabla.
- **E/S** incluye entradas, parámetros personalizados, salidas del servicio y destino de guardado expuesto. Se eliminan comentarios/espacios e IDs de campos en expresiones (`RT:Nombre.campo` equivale a la referencia al record); se conservan operaciones, literales y orden lógico. Una entrada sin expresión ni valor serializado no demuestra que su valor en ejecución sea nulo.
- **R**: lectura identificada en un contexto de consulta de records; **W/D**: escritura/borrado por nodo; **S**: sincronización Appian, no escritura de negocio en la tabla. La matriz no atribuye una operación a las simples referencias para construir o indexar valores. La detección de lecturas indirectas es estática, conservadora y no sigue procedimientos remotos ni destinos dinámicos.
- **Fallo**: se explicitan las conexiones, condiciones, salidas de error, `PauseOnError` y caminos de excepción que expone el modelo. Una rama con nombre de error no equivale a un capturador técnico. Si no hay tratamiento expuesto, figura «no verificado»; no implica que Appian no tenga tratamiento por defecto.
- `INITIATOR` y `DESIGNER` son configuraciones de asignación de **nodo**; no identifican necesariamente al usuario efectivamente ejecutor ni a la cuenta de autenticación de un connected system. La identidad efectiva y el detalle de los destinatarios de alertas de proceso son **no verificados**. Los nodos explícitos de alerta/correo sí muestran sus destinatarios configurados cuando el MCP los devuelve.

## Inventario de modelos
| Modelo | Versión | UUID | Clasificación |
| ----------------------------- | --------- | ----------------------------- | ------------------------- |
| [SCA2 CMD CrearAccion](#sca2-cmd-crearaccion) | 36.0 | `0000f06f-0eaa-8000-6594-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD Decidir](#sca2-cmd-decidir) | 33.0 | `0000f06f-0eab-8000-6595-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD CompletarAccion](#sca2-cmd-completaraccion) | 64.0 | `0000f06f-1307-8000-65b1-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD Finalizar](#sca2-cmd-finalizar) | 26.0 | `0000f06f-1309-8000-65b3-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD Alta](#sca2-cmd-alta) | 51.0 | `0000f06f-28fc-8000-6693-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD Mecanizar](#sca2-cmd-mecanizar) | 53.0 | `0000f06f-4cfc-8000-66d3-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD Caducar](#sca2-cmd-caducar) | 13.0 | `0000f06f-4f07-8000-670d-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD BarridoCaducidad](#sca2-cmd-barridocaducidad) | 11.0 | `0000f06f-4f69-8000-671e-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD Posponer](#sca2-cmd-posponer) | 22.0 | `0000f06f-8a47-8000-6751-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD ObtenerDocumentoGD](#sca2-cmd-obtenerdocumentogd) | 6.0 | `0000f06f-c12b-8000-67ae-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD GenerarPdf](#sca2-cmd-generarpdf) | 4.0 | `0000f06f-c1d7-8000-67b4-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD MarcarErrorRelanzado](#sca2-cmd-marcarerrorrelanzado) | 39.0 | `0000f073-49f2-8000-d0e7-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD MecanizarNSE](#sca2-cmd-mecanizarnse) | 11.0 | `0000f095-7c8e-8000-d60a-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 Batch Mecanizacion NSE](#sca2-batch-mecanizacion-nse) | 4.0 | `0000f095-7c92-8000-d60c-7f0000014e7a` | batch / trabajador; actividad no verificada |
| [SCA2 CMD RefrescarCacheCabecera](#sca2-cmd-refrescarcachecabecera) | 8.0 | `0000f095-81a8-8000-d613-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD ProcesarLoteErrores](#sca2-cmd-procesarloteerrores) | 8.0 | `0001f0ba-bbae-8000-da82-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 Batch Reserva Prima](#sca2-batch-reserva-prima) | 4.0 | `0001f0c0-dcb4-8000-db76-7f0000014e7a` | batch / trabajador; actividad no verificada |
| [SCA2 CMD Procesar Reserva Prima](#sca2-cmd-procesar-reserva-prima) | 4.0 | `0001f0c0-dd7c-8000-db79-7f0000014e7a` | batch / trabajador; actividad no verificada |
| [SCA2 Batch Reintentar Finalizaciones](#sca2-batch-reintentar-finalizaciones) | 11.0 | `0001f0c0-e046-8000-db86-7f0000014e7a` | batch / trabajador; actividad no verificada |
| [SCA2 CMD SimularArchivoHistorico](#sca2-cmd-simulararchivohistorico) | 9.0 | `0001f0c0-fab0-8000-dbb7-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD TraspasarArchivoHistorico](#sca2-cmd-traspasararchivohistorico) | 11.0 | `0001f0c0-fddc-8000-dbc9-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD SimularArchivoHistorico_HistPiloto](#sca2-cmd-simulararchivohistorico-histpiloto) | 3.0 | `0001f0c1-2afa-8000-dbd2-7f0000014e7a` | candidato / piloto / puntual |
| [SCA2 CMD ArchivoHistoricoNocturno](#sca2-cmd-archivohistoriconocturno) | 6.0 | `0001f0c1-8304-8000-dbf6-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD ProcesarLoteErrores Candidato INBOX38](#sca2-cmd-procesarloteerrores-candidato-inbox38) | 3.0 | `0001f0c1-84b7-8000-dc08-7f0000014e7a` | candidato / piloto / puntual |
| [SCA2 SUB MecanizarNSE Crear y Registrar Autorización](#sca2-sub-mecanizarnse-crear-y-registrar-autorizacion) | 2.0 | `0004f0c1-850d-8000-dc0a-7f0000014e7a` | subproceso (consumo según grafo) |
| [SCA2 CMD MecanizarNSE Candidato INBOX38](#sca2-cmd-mecanizarnse-candidato-inbox38) | 1.0 | `0001f0c1-850d-8000-dc0a-7f0000014e7a` | candidato / piloto / puntual |
| [SCA2 SUB CrearAccion Alta CORE y Registro de Acción](#sca2-sub-crearaccion-alta-core-y-registro-de-accion) | 3.0 | `0004f0c1-8ce4-8000-dc1f-7f0000014e7a` | subproceso (consumo según grafo) |
| [SCA2 CMD Guardar Variable de Aplicación](#sca2-cmd-guardar-variable-de-aplicacion) | 6.0 | `0001f0c2-1412-8000-dc45-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD Caducar TM](#sca2-cmd-caducar-tm) | 3.0 | `0001f0c3-9868-8000-dc92-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD Encolar Caducidad TM](#sca2-cmd-encolar-caducidad-tm) | 6.0 | `0001f0c3-9a3e-8000-dc95-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 CMD GuardarEjecucionArgumentos](#sca2-cmd-guardarejecucionargumentos) | 3.0 | `0001f0c3-a2d2-8000-dc9c-7f0000014e7a` | circuito principal o auxiliar |
| [SCA2 SUB Mecanizar Espera y Gestión ANL](#sca2-sub-mecanizar-espera-y-gestion-anl) | 2.0 | `0001f0c4-c656-8000-dcf9-7f0000014e7a` | subproceso (consumo según grafo) |
| [SCA2 CMD CompletarAccion Designer Candid](#sca2-cmd-completaraccion-designer-candid) | 3.0 | `002ef0c1-8dfb-8000-dc22-7f0000014e7a` | candidato / piloto / puntual |
| [SCA2 SUB CompletarAccion Documentos y Cierre Externo](#sca2-sub-completaraccion-documentos-y-cierre-externo) | 2.0 | `0001f0c1-8ce4-8000-dc1f-7f0000014e7a` | subproceso (consumo según grafo) |
| [SCA2 CMD Regularizar caducidad 15789198](#sca2-cmd-regularizar-caducidad-15789198) | 2.0 | `0001f0c6-0efd-8000-dd43-7f0000014e7a` | candidato / piloto / puntual |
| [SCA2 TEST Resultado Hijo 6bee8155](#sca2-test-resultado-hijo-6bee8155) | 2.0 | `0001f0cc-123c-8000-ddfc-7f0000014e7a` | candidato / piloto / puntual |

## Puntos de entrada y dependencias

Las interfaces se asocian cuando se localiza `a!startProcess(processModel: cons!…)` en su expresión. El índice de dependientes se usa como evidencia auxiliar, no como prueba de arranque. La alternativa con reglas o valores dinámicos puede no quedar resuelta.

En TEST hay dos Web APIs SCA2. Sus metadatos se leen por MCP; sus cuerpos no se devolvieron. No se infiere un enlace API → PM a partir del nombre o de que exista una integración LoopBack que invoque el endpoint.

| Web API / ruta | HTTP | Visibilidad | PM que inicia |
| -------- | -------- | -------- | -------- |
| `SCA2_guardarContacto` / `sca2-contacto` | POST | Privada | No verificado (sin cuerpo en MCP) |
| `SCA2_refrescarCacheCabecera` / `sca2-cache-cabecera` | POST | Privada | No verificado (sin cuerpo en MCP) |

### Árbol de llamadas entre PM

Proyección de las llamadas BPM publicadas. El índice que sigue conserva todos los arcos de los Start Process y subprocesos, los cruces y los bucles, sin desplegar recursivamente los ciclos. Las ramas se ejecutan solo cuando se cumple el camino del nodo.

```text
Entradas SCA2 (vista de navegación; no es una secuencia única)
├─ Alta → Decidir → CrearAccion / Finalizar / Decidir
├─ Acción → CompletarAccion / Posponer → revisar arcos por nodo
├─ Mecanizar y Batch Mecanizacion NSE → ramas a CORE, ANL y otros CMD
├─ BarridoCaducidad → Encolar Caducidad TM → TM Add Transactions
│  └─ [despacho TM según 81, no arista directa] Caducar TM → Caducar / TM Complete
├─ ProcesarLoteErrores → MarcarErrorRelanzado → comando original
└─ SimularArchivoHistorico → ArchivoHistoricoNocturno → revisar arcos por nodo
```

| Origen | Nodo | Destino | Modo |
| -------------------------- | ------ | --------------------------------------------- | -------------- |
| SCA2 CMD CrearAccion | 15 | SCA2 CMD Decidir | síncrono |
| SCA2 CMD CrearAccion | 14 | SCA2 CMD Finalizar | síncrono |
| SCA2 CMD CrearAccion | 36 | CMP Inducir Cliente Completo (inducción Verti) · 0002ea05-adcc-8000-8c7a-7f0000014e7a | asíncrono |
| SCA2 CMD Decidir | 12 | SCA2 CMD CrearAccion | síncrono |
| SCA2 CMD Decidir | 11 | SCA2 CMD Decidir | asíncrono |
| SCA2 CMD Decidir | 15 | SCA2 CMD Finalizar | síncrono |
| SCA2 CMD CompletarAccion | 8 | SCA2 CMD Finalizar | síncrono |
| SCA2 CMD CompletarAccion | 10 | SCA2 CMD CrearAccion | síncrono |
| SCA2 CMD CompletarAccion | 12 | SCA2 CMD Decidir | síncrono |
| SCA2 CMD Alta | 12 | SCA2 CMD Decidir | síncrono |
| SCA2 CMD Mecanizar | 301 | ANL Alta (externo al inventario SCA2) · 0002ea90-3244-8000-afaa-7f0000014e7a | asíncrono |
| SCA2 CMD Mecanizar | 322 | SCA2 CMD CrearAccion | asíncrono |
| SCA2 CMD Mecanizar | 334 | CMP Inducir Cliente Completo (inducción Verti) · 0002ea05-adcc-8000-8c7a-7f0000014e7a | síncrono |
| SCA2 CMD BarridoCaducidad | 9 | SCA2 CMD Encolar Caducidad TM | síncrono |
| SCA2 CMD MarcarErrorRelanzado | 10 | SCA2 CMD Decidir | asíncrono |
| SCA2 CMD MarcarErrorRelanzado | 11 | SCA2 CMD CrearAccion | asíncrono |
| SCA2 CMD MarcarErrorRelanzado | 12 | SCA2 CMD CompletarAccion | asíncrono |
| SCA2 CMD MarcarErrorRelanzado | 13 | SCA2 CMD Finalizar | asíncrono |
| SCA2 CMD MarcarErrorRelanzado | 14 | SCA2 CMD Mecanizar | asíncrono |
| SCA2 CMD MarcarErrorRelanzado | 15 | SCA2 CMD Caducar | asíncrono |
| SCA2 CMD MarcarErrorRelanzado | 16 | SCA2 CMD Alta | asíncrono |
| SCA2 CMD MarcarErrorRelanzado | 17 | SCA2 CMD MecanizarNSE | asíncrono |
| SCA2 CMD MecanizarNSE | 23 | Destino por constante externa; UUID no verificado (véase entrada del nodo) | asíncrono |
| SCA2 CMD MecanizarNSE | 30 | ANL OS FinalizarMecanizacion · 0012eabd-4050-8000-bc63-7f0000014e7a | asíncrono |
| SCA2 CMD MecanizarNSE | 36 | SCA2 CMD CrearAccion | asíncrono |
| SCA2 Batch Mecanizacion NSE | 6 | SCA2 CMD MecanizarNSE | asíncrono |
| SCA2 CMD ProcesarLoteErrores | 34 | SCA2 CMD MarcarErrorRelanzado | síncrono |
| SCA2 CMD ProcesarLoteErrores | 43 | SCA2 CMD ProcesarLoteErrores | asíncrono |
| SCA2 Batch Reserva Prima | 106 | TM Mark Transaction as Complete · 0002e398-aab5-8000-855d-014d98014d98 | síncrono |
| SCA2 Batch Reserva Prima | 105 | TM Add Transactions to Job Type · 0002e3ab-560e-8000-855d-014d98014d98 | síncrono |
| SCA2 Batch Reserva Prima | 118 | SCA2 CMD Procesar Reserva Prima | asíncrono |
| SCA2 CMD Procesar Reserva Prima | 108 | ANL OSS AltaSGO · 0002eaaa-9908-8000-b535-7f0000014e7a | asíncrono |
| SCA2 CMD SimularArchivoHistorico | 9 | SCA2 CMD ArchivoHistoricoNocturno | síncrono |
| SCA2 CMD ArchivoHistoricoNocturno | 12 | SCA2 CMD TraspasarArchivoHistorico | síncrono |
| SCA2 CMD ProcesarLoteErrores Candidato INBOX38 | 34 | SCA2 CMD MarcarErrorRelanzado | síncrono |
| SCA2 CMD ProcesarLoteErrores Candidato INBOX38 | 42 | SCA2 CMD ProcesarLoteErrores Candidato INBOX38 | asíncrono |
| SCA2 CMD Caducar TM | 6 | SCA2 CMD Caducar | síncrono |
| SCA2 CMD Caducar TM | 8 | TM Mark Transaction as Complete · 0002e398-aab5-8000-855d-014d98014d98 | síncrono |
| SCA2 CMD Encolar Caducidad TM | 9 | TM Add Transactions to Job Type · 0002e3ab-560e-8000-855d-014d98014d98 | síncrono |
| SCA2 CMD CompletarAccion Designer Candid | 8 | SCA2 CMD Finalizar | síncrono |
| SCA2 CMD CompletarAccion Designer Candid | 10 | SCA2 CMD CrearAccion | síncrono |
| SCA2 CMD CompletarAccion Designer Candid | 12 | SCA2 CMD Decidir | síncrono |
| SCA2 CMD CompletarAccion Designer Candid | 8002 | SCA2 SUB CompletarAccion Documentos y Cierre Externo | síncrono |

## SCA2 CMD CrearAccion {#sca2-cmd-crearaccion}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-0eaa-8000-6594-7f0000014e7a` / `36.0` |
| Constante(s) | `SCA2_PM_CMD_CREAR_ACCION` |
| Arranque desde PM | SCA2 CMD Decidir N12 (síncrono); SCA2 CMD CompletarAccion N10 (síncrono); SCA2 CMD Mecanizar N322 (asíncrono); SCA2 CMD MarcarErrorRelanzado N11 (asíncrono); SCA2 CMD MecanizarNSE N36 (asíncrono); SCA2 CMD CompletarAccion Designer Candid N10 (síncrono) |
| Interfaces (arranques estáticos) | `SCA2_VertiVencimientoPrincipal` |
| Índice de dependientes adicional | SCA2 Procesos por Solicitud HistPiloto (Datos del informe > Contexto del informe) |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 21, `INITIATOR` × 3 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `accionCalc` | Any Type | Variable | No expuesto | Consumida por Accion?; usos: N5, N17, N18; Asignada por Cargar solicitud; destinos: N3 |
| `destino` | Text | Variable | No expuesto | Consumida por Destino nivel?; usos: N12, N11 |
| `err` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N8 |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Start Decidir; usos: N15, N14, N13, N11, N16, N9, N8, N7, N4, N3, N19, N22, N31, N34, N36 |
| `nuevoNivel` | Number (Integer) | Variable | No expuesto | Consumida por Write Nivel; usos: N11 |
| `sol` | Map | Variable | No expuesto | Consumida por Write FIN; usos: N13, N11, N10, N16, N9, N8, N7, N4, N17, N19, N21, N22, N31, N34, N36 |
| `wrErr` | Boolean | Variable | No expuesto | Consumida por ¿Falló la escritura del estado finalizado?; usos: N200, N202, N204, N206, N208, N18, N32, N37; Asignada por Write FIN; destinos: N13, N11, N16, N17, N34 |
| `wrErrMsg` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N8; Asignada por Write FIN; destinos: N13, N11, N16, N17, N21, N34 |
| `wrCodigo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N8, N34; Asignada por Capturar error de escritura del estado finalizado; destinos: N201, N203, N205, N207, N209, N17, N21, N39, N34, N40 |
| `wrNodo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N8, N34; Asignada por Capturar error de escritura del estado finalizado; destinos: N201, N203, N205, N207, N209, N17, N21, N39, N34, N40 |
| `obsRes` | Any Type | Variable | No expuesto | Asignada por Inicia Subproceso (obs CORE); destinos: N19 |
| `sgcFinRes` | Any Type | Variable | No expuesto | Asignada por Finalizar gestión SGC (NO_MECANIZAR); destinos: N22 |
| `seleccionVerti` | Text | Parámetro opcional | No expuesto | Consumida por Guardar estado pendiente de mecanizar y tarea; usos: N9, N3, N34 |
| `idTareaVerti` | Text | Parámetro opcional | No expuesto | Consumida por ¿Vuelve de VERTI?; usos: N33, N34 |
| `pedirVerti` | Boolean | Variable | No expuesto | Consumida por ¿Inducción VERTI previa?; usos: N30; Asignada por Cargar solicitud; destinos: N3 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n3
    n2(["N2 · End"])
    n3["N3 · Cargar solicitud"]
    n3 -->  n4
    n4{"N4 · ¿Ya ejecutado?"}
    %% N4 C1 → N2: index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0
    n4 -->|"C1 · Si"| n2
    n4 -->|"D"| n30
    n5{"N5 · Accion?"}
    %% N5 C1 → N17: or(or(pv!accionCalc="AUTORIZACION",pv!accionCalc="CONTRAANULAR"),pv!accionCalc="AUTORIZACION NIVEL 2",pv!accionCalc="AUTORIZACION NIVEL 3",pv!accionCalc="ACCIONES ADMINISTRATIVAS",pv!accionCalc="ACCIONES ADMINISTRATIVAS NIVEL 2",pv!accionCalc="ACCIONES ADMINISTRATIVAS NIVEL 3",pv!accionCalc="CONTRA ANULAR NIVEL 2",pv!accionCalc="CONTRA ANULAR NIVEL 3")
    n5 -->|"C1 · Humana"| n17
    %% N5 C2 → N17: or(pv!accionCalc="MECANIZAR",pv!accionCalc="MECANIZAR NIVEL 2",pv!accionCalc="MECANIZAR NIVEL 3")
    n5 -->|"C2 · Mecanizar (alta gestión CORE)"| n17
    %% N5 C3 → N10: or(pv!accionCalc="IR A NIVEL 2",pv!accionCalc="IR A NIVEL 3")
    n5 -->|"C3 · Cambio nivel"| n10
    %% N5 C4 → N22: pv!accionCalc="NO_MECANIZAR"
    n5 -->|"C4 · No mecanizar → cambio nivel / fin (SCA: Nivel 3? → Cambio de nivel) · pv!accionCalc=#34;NO_MECANIZAR#34;"| n22
    %% N5 C5 → N16: pv!accionCalc="CAMBIO ASIGNACION"
    n5 -->|"C5 · Cambio asignacion · pv!accionCalc=#34;CAMBIO ASIGNACION#34;"| n16
    %% N5 C6 → N13: pv!accionCalc="FIN PROCESO"
    n5 -->|"C6 · Fin · pv!accionCalc=#34;FIN PROCESO#34;"| n13
    %% N5 C7 → N21: pv!accionCalc="ERROR"
    n5 -->|"C7 · Error decisión · pv!accionCalc=#34;ERROR#34;"| n21
    n5 -->|"D"| n8
    n7["N7 · Write Tarea"]
    n7 -->  n208
    n8["N8 · Registrar error"]
    n8 -->  n2
    n9["N9 · Guardar estado pendiente de mecanizar y tarea"]
    n9 -->  n206
    n10["N10 · Cambio de nivel (IR A NIVEL N / NO_MECANIZAR)"]
    n10 -->  n11
    n11["N11 · Write Nivel"]
    n11 -->  n202
    n12{"N12 · Destino nivel?"}
    %% N12 C1 → N13: pv!destino="FIN"
    n12 -->|"C1 · FIN · pv!destino=#34;FIN#34;"| n13
    n12 -->|"D"| n15
    n13["N13 · Write FIN"]
    n13 -->  n200
    n14["N14 · Start Finalizar"]
    n14 -->  n2
    n15["N15 · Start Decidir"]
    n15 -->  n2
    n16["N16 · Write Asignacion"]
    n16 -->  n204
    n17["N17 · Alta gestion CORE"]
    n17 -->  n18
    n18{"N18 · ¿Alta CORE ok?"}
    %% N18 C1 → N8: a!defaultValue(pv!wrErr, false)
    n18 -->|"C1 · Error · a!defaultValue(pv!wrErr, false)"| n8
    %% N18 C2 → N19: left(a!defaultValue(pv!accionCalc,""),9)="MECANIZAR"
    n18 -->|"C2 · Mecanizar"| n19
    n18 -->|"D"| n7
    n19["N19 · Inicia Subproceso (obs CORE)"]
    n19 -->  n9
    n21["N21 · Capturar error decisión"]
    n21 -->  n8
    n22["N22 · Finalizar gestión SGC (NO_MECANIZAR)"]
    n22 -->  n10
    n30{"N30 · ¿Inducción VERTI previa?"}
    %% N30 C1 → N31: a!defaultValue(pv!pedirVerti, false)
    n30 -->|"C1 · Sí: pantalla VERTI tras CA negativa · a!defaultValue(pv!pedirVerti, false)"| n31
    n30 -->|"D"| n33
    n31["N31 · Write Tarea VERTI (previa)"]
    n31 -->  n32
    n32{"N32 · ¿Falló la escritura de la tarea previa de Verti?"}
    %% N32 C1 → N39: a!defaultValue(pv!wrErr, false)
    n32 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n39
    n32 -->|"D"| n2
    n33{"N33 · ¿Vuelve de VERTI?"}
    %% N33 C1 → N34: a!isNotNullOrEmpty(pv!idTareaVerti)
    n33 -->|"C1 · Sí: cerrar tarea VERTI · a!isNotNullOrEmpty(pv!idTareaVerti)"| n34
    n33 -->|"D"| n5
    n34["N34 · Write cierre tarea VERTI"]
    n34 -->  n37
    n35{"N35 · ¿Inducir Verti sin mecanizar?"}
    %% N35 C1 → N36: false
    n35 -->|"C1 · Sí · false"| n36
    n35 -->|"D"| n5
    n36["N36 · Inducción Verti (CMP) sin mecanizar"]
    n36 -->  n5
    n37{"N37 · ¿Falló la escritura del cierre de la tarea de Verti?"}
    %% N37 C1 → N40: a!defaultValue(pv!wrErr, false)
    n37 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n40
    n37 -->|"D"| n35
    n39["N39 · Capturar error de escritura de la tarea previa de Verti"]
    n39 -->  n8
    n40["N40 · Capturar error de escritura del cierre de la tarea de Verti"]
    n40 -->  n8
    n200{"N200 · ¿Falló la escritura del estado finalizado?"}
    %% N200 C1 → N201: a!defaultValue(pv!wrErr, false)
    n200 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n201
    n200 -->|"D"| n14
    n201["N201 · Capturar error de escritura del estado finalizado"]
    n201 -->  n8
    n202{"N202 · ¿Falló la escritura del cambio de nivel?"}
    %% N202 C1 → N203: a!defaultValue(pv!wrErr, false)
    n202 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n203
    n202 -->|"D"| n12
    n203["N203 · Capturar error de escritura del cambio de nivel"]
    n203 -->  n8
    n204{"N204 · ¿Falló la escritura de la asignación?"}
    %% N204 C1 → N205: a!defaultValue(pv!wrErr, false)
    n204 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n205
    n204 -->|"D"| n2
    n205["N205 · Capturar error de escritura de la asignación"]
    n205 -->  n8
    n206{"N206 · ¿Falló la escritura del estado pendiente de mecanizar y su tarea?"}
    %% N206 C1 → N207: a!defaultValue(pv!wrErr, false)
    n206 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n207
    n206 -->|"D"| n2
    n207["N207 · Capturar error de escritura del estado pendiente de mecanizar y su tarea"]
    n207 -->  n8
    n208{"N208 · ¿Falló la escritura de la tarea?"}
    %% N208 C1 → N209: a!defaultValue(pv!wrErr, false)
    n208 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n209
    n208 -->|"D"| n2
    n209["N209 · Capturar error de escritura de la tarea"]
    n209 -->  n8
```

![Grafo de SCA2 CMD CrearAccion](img/89-bpm-sca2-cmd-crearaccion.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N3 (encadenada) | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 Cargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `sol` `= rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol` | `index(index(ac!sol,"estado",null),"procesoActivo",null)` → `accionCalc`<br>`and(tostring(a!defaultValue(index(rule!SCA2_ConsultaConceptosFuncionalesSuscripcionInteligenteRecord(), "FLAG", null), "")) = "S", left(upper(a!defaultValue(tostring(index(index(ac!sol,"estado",null),"procesoActivo",null)), "")), 9) = "MECANIZAR", and(a!isNullOrEmpty(pv!seleccionVerti), a!isNotNullOrEmpty(index(index(ac!sol,"estado",null),"procesoActivo",null)), search("CONTRA", upper(a!defaultValue(tostring(index(index(index(a!queryRecordType(recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.tipo'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Tarea.estado', operator: "<>", value: "PENDIENTE")}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: a!sortInfo(field: 'RT:SCA2 Tarea.id', ascending: false)), fetchTotalCount: false), "data", {}), 1, null), 'RT:SCA2 Tarea.tipo', null)), ""))) > 0, a!isNotNullOrEmpty(reject(fn!isnull, a!forEach(items: a!defaultValue(index(rule!SCA2_determinarContacto(numPoliza: a!defaultValue(index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null), index(index(ac!sol,"estado",null),"numPoliza",null)), codCia: index(index(ac!sol,"datosPerfilesPca",null),"codcompania",null), canalEntrada: index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"canalentrada",null), lineaNegocio: index(index(ac!sol,"estado",null),"lineaNegocio",null), claveProduccion: a!defaultValue(index(index(ac!sol,"datosPolizaAutos",null),"claveproduccion",null), a!defaultValue(index(index(ac!sol,"datosPolizaHogar",null),"claveproduccion",null), index(index(ac!sol,"datosPolizaVida",null),"claveproduccion",null))), codigoCatalogacion: index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"catalogacion",null), codigoMotivoAnulacion: index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"codmotivo",null), codigoCausaAnulacion: index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"codcausa",null), fechaAnulacion: if(a!isNullOrEmpty(index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"fecanulacion",null)), null, datetext(todate(index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"fecanulacion",null)), "yyyy-MM-dd")), codDetalleAnulacion: index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"coddetalle",null), codSolicitud: pv!idSolicitud, nuuma: index(index(ac!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(ac!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(ac!sol,"datosPerfilesPca",null),"codsubperfil",null), anulaTecnico: index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"mcaanulatecnico",null), anulaExperto: index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"mcaanulaexperto",null)), "listaContactos", {}), {}), expression: if(or(index(fv!item, "codContacto", "") = "VERTI", index(fv!item, "codContacto", "") = "VENCIMIENTO"), fv!item, null))))))` → `pedirVerti` | → N4 (encadenada) | Llamadas: `SCA2_ConsultaConceptosFuncionalesSuscripcionInteligenteRecord`, `SCA2_cargarSolicitud`, `SCA2_determinarContacto`<br>Integraciones: `SCA2_guardarContactoIntegracion`, `SCA2_determinarContactoREST`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud`, `sca2_tarea` | No verificado |
| **N4 ¿Ya ejecutado?**<br>XOR · `core.4` | — | — | C1 → N2 · Si: `index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0`<br>→ N30 · D (encadenada) | Llamadas: `SCA2_claveIdempotencia`<br>R: `sca2_transicion` | C1 → N2 · Si |
| **N5 Accion?**<br>XOR · `core.4` | — | — | C1 → N17 · Humana: `or(or(pv!accionCalc="AUTORIZACION",pv!accionCalc="CONTRAANULAR"),pv!accionCalc="AUTORIZACION NIVEL 2",pv!accionCalc="AUTORIZACION NIVEL 3",pv!accionCalc="ACCIONES ADMINISTRATIVAS",pv!accionCalc="ACCIONES ADMINISTRATIVAS NIVEL 2",pv!accionCalc="ACCIONES ADMINISTRATIVAS NIVEL 3",pv!accionCalc="CONTRA ANULAR NIVEL 2",pv!accionCalc="CONTRA ANULAR NIVEL 3")`<br>C2 → N17 · Mecanizar (alta gestión CORE): `or(pv!accionCalc="MECANIZAR",pv!accionCalc="MECANIZAR NIVEL 2",pv!accionCalc="MECANIZAR NIVEL 3")`<br>C3 → N10 · Cambio nivel: `or(pv!accionCalc="IR A NIVEL 2",pv!accionCalc="IR A NIVEL 3")`<br>C4 → N22 · No mecanizar → cambio nivel / fin (SCA: Nivel 3? → Cambio de nivel): `pv!accionCalc="NO_MECANIZAR"`<br>C5 → N16 · Cambio asignacion: `pv!accionCalc="CAMBIO ASIGNACION"`<br>C6 → N13 · Fin: `pv!accionCalc="FIN PROCESO"`<br>C7 → N21 · Error decisión: `pv!accionCalc="ERROR"`<br>→ N8 · D (encadenada) | — | C7 → N21 · Error decisión |
| **N7 Write Tarea**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `INITIATOR` | `Records` `={'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': rule!SCA2_obtenerIdTareaPendiente(idSolicitud: pv!idSolicitud, tipo: index(index(pv!sol,"estado",null),"procesoActivo",null)), 'RT:SCA2 Tarea.idSolicitud': pv!idSolicitud, 'RT:SCA2 Tarea.numPoliza': index(index(pv!sol,"estado",null),"numPoliza",null), 'RT:SCA2 Tarea.nombreTarea': index(index(pv!sol,"estado",null),"procesoActivo",null), 'RT:SCA2 Tarea.tipo': index(index(pv!sol,"estado",null),"procesoActivo",null), 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.proceso': "SCA2 CMD CrearAccion", 'RT:SCA2 Tarea.asignadoA': if(and(tointeger(index(index(pv!sol,"estado",null),"nivelIntervencion",null)) <> 1,or(index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null) = "CE_MF_SI24_EXPERTO", a!defaultValue(index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), "") <> "CE_RM")),null, index(index(pv!sol,"estado",null),"usuario",null)), 'RT:SCA2 Tarea.propietario': index(index(pv!sol,"estado",null),"usuario",null), 'RT:SCA2 Tarea.grupo': index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), 'RT:SCA2 Tarea.prioridad': "NORMAL", 'RT:SCA2 Tarea.fechaCreacion': now(), 'RT:SCA2 Tarea.fechaCaducidad': rule!SCA2_obtenerCaducidadNivel(codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), mecanizar: false, fechaVencimiento: index(index(pv!sol,"datosPoliza",null),"fechaDeVencimiento",null), nivel: index(index(pv!sol,"estado",null),"nivelIntervencion",null)), 'RT:SCA2 Tarea.tokenTarea': "TK-" & tostring(pp!id) & "-" & text(now(),"yyyyMMddHHmmss")), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.caducidadTarea': rule!SCA2_calcularCaducidadAccion(fechaVencimiento: rule!SCA2_textoAFecha(texto: a!defaultValue(index(index(pv!sol,"datosCabecera",null),"polizaFechavencimiento",null), index(index(pv!sol,"datosPoliza",null),"fechadevencimiento",null)))), 'RT:SCA2 Solicitud.estadoSolicitud': "EN_ACCION", 'RT:SCA2 Solicitud.estadoTarea': "PENDIENTE", 'RT:SCA2 Solicitud.interfazActiva': if(contains(index(index(pv!sol,"estado",null),"procesoActivo",null),"AUTORIZACION"),"AUTORIZACION",if(contains(index(index(pv!sol,"estado",null),"procesoActivo",null),"ACCIONES"),"ACC_ADM","CONTRA_ANULAR")), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CrearAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "EN_ACCION", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N208 (encadenada) | Llamadas: `SCA2_calcularCaducidadAccion`, `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_obtenerCaducidadNivel`, `SCA2_obtenerIdTareaPendiente`, `SCA2_textoAFecha`<br>R: `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N8 Registrar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD CrearAccion", nodo: a!defaultValue(pv!wrNodo, "Accion?"), codigo: a!defaultValue(pv!wrCodigo, "ACCION_DESCONOCIDA")), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': "SCA2 CMD CrearAccion", 'RT:SCA2 Error.nodo': a!defaultValue(pv!wrNodo, "Accion?"), 'RT:SCA2 Error.codigo': a!defaultValue(pv!wrCodigo, "ACCION_DESCONOCIDA"), 'RT:SCA2 Error.mensaje': a!defaultValue(pv!wrErrMsg, if(a!isNullOrEmpty(pv!err), "", a!toJson(pv!err))), 'RT:SCA2 Error.payload': if(a!isNullOrEmpty(pv!err), "", a!toJson(pv!err)), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD CrearAccion", nodo: a!defaultValue(pv!wrNodo, "Accion?"), codigo: a!defaultValue(pv!wrCodigo, "ACCION_DESCONOCIDA")), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now()), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "ERROR", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.error': a!defaultValue(pv!wrErrMsg, "Accion no reconocida: " & index(index(pv!sol,"estado",null),"procesoActivo",null)))}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 (encadenada) | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error`, `sca2_solicitud` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N9 Guardar estado pendiente de mecanizar y tarea**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': rule!SCA2_obtenerIdTareaPendiente(idSolicitud: pv!idSolicitud, tipo: index(index(pv!sol,"estado",null),"procesoActivo",null)), 'RT:SCA2 Tarea.idSolicitud': pv!idSolicitud, 'RT:SCA2 Tarea.numPoliza': index(index(pv!sol,"estado",null),"numPoliza",null), 'RT:SCA2 Tarea.nombreTarea': index(index(pv!sol,"estado",null),"procesoActivo",null), 'RT:SCA2 Tarea.tipo': index(index(pv!sol,"estado",null),"procesoActivo",null), 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.proceso': "SCA2 CMD CrearAccion", 'RT:SCA2 Tarea.asignadoA': if(and(tointeger(index(index(pv!sol,"estado",null),"nivelIntervencion",null)) <> 1,or(index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null) = "CE_MF_SI24_EXPERTO", a!defaultValue(index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), "") <> "CE_RM")),null, index(index(pv!sol,"estado",null),"usuario",null)), 'RT:SCA2 Tarea.propietario': index(index(pv!sol,"estado",null),"usuario",null), 'RT:SCA2 Tarea.grupo': index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), 'RT:SCA2 Tarea.prioridad': "NORMAL", 'RT:SCA2 Tarea.fechaCreacion': now(), 'RT:SCA2 Tarea.fechaCaducidad': rule!SCA2_obtenerCaducidadNivel(codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), mecanizar: true, fechaVencimiento: index(index(pv!sol,"datosPoliza",null),"fechaDeVencimiento",null), nivel: index(index(pv!sol,"estado",null),"nivelIntervencion",null)), 'RT:SCA2 Tarea.tokenTarea': if(a!isNullOrEmpty(pv!seleccionVerti), "TK-" & tostring(pp!id) & "-" & text(now(),"yyyyMMddHHmmss"), left("VERTI:" & pv!seleccionVerti, 64))), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.caducidadTarea': rule!SCA2_calcularCaducidadAccion(fechaVencimiento: rule!SCA2_textoAFecha(texto: a!defaultValue(index(index(pv!sol,"datosCabecera",null),"polizaFechavencimiento",null), index(index(pv!sol,"datosPoliza",null),"fechadevencimiento",null)))), 'RT:SCA2 Solicitud.estadoSolicitud': "PDTE_MECANIZAR", 'RT:SCA2 Solicitud.estadoTarea': "PENDIENTE", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CrearAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "PDTE_MECANIZAR", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N206 (encadenada) | Llamadas: `SCA2_calcularCaducidadAccion`, `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_obtenerCaducidadNivel`, `SCA2_obtenerIdTareaPendiente`, `SCA2_textoAFecha`<br>R: `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N10 Cambio de nivel (IR A NIVEL N / NO_MECANIZAR)**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `nuevoNivel` `=if(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null),0)>=3, 3, a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null),0)+1)` → `nuevoNivel`<br>`destino` `=if(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null),0)>=3,"FIN","DECIDIR")` → `destino` | — | → N11 (encadenada) | — | No verificado |
| **N11 Write Nivel**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': if(pv!destino="FIN","FIN","EN_DECISION"), 'RT:SCA2 Solicitud.nivelIntervencion': pv!nuevoNivel, 'RT:SCA2 Solicitud.fecInicioNivel': now(), 'RT:SCA2 Solicitud.caducidadTarea': rule!SCA2_calcularCaducidadNivel(propietario: a!localVariables(local!nuumaGestor: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), local!carterizado: index(index(pv!sol,"datosCabecera",null),"clienteCarterizado",null), local!nuumaPropietario: index(index(pv!sol,"datosCabecera",null),"clienteNuumapropietario",null), rule!SCA2_esPropietarioPoliza(codCia: "41", nuuma: local!nuumaGestor, claveProd: index(index(pv!sol,"datosPoliza",null),"claveproduccion",null), numPoliza: index(index(pv!sol,"estado",null),"numPoliza",null), idSolicitud: pv!idSolicitud, codRetornoCarterizacion: if(a!isNullOrEmpty(local!carterizado), null, if(and(left(upper(tostring(local!carterizado)), 1) = "S", a!isNotNullOrEmpty(local!nuumaGestor), lower(a!defaultValue(tostring(local!nuumaPropietario), "")) = lower(tostring(local!nuumaGestor))), 0, 1)), mcaPropiedadClave: null, mcaPropiedadPoliza: null)), mismoNivel: tointeger(pv!nuevoNivel) = tointeger(index(index(pv!sol,"estado",null),"nivelIntervencion",null)), fechaCaducidadAnterior: todate(index(index(pv!sol,"estado",null),"caducidadTarea",null)), fechaVencimiento: rule!SCA2_textoAFecha(texto: a!defaultValue(index(index(pv!sol,"datosCabecera",null),"polizaFechavencimiento",null), index(index(pv!sol,"datosPoliza",null),"fechadevencimiento",null))), fechaBase: today()), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CrearAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "NIVEL", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N202 (encadenada) | Llamadas: `SCA2_calcularCaducidadNivel`, `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_esPropietarioPoliza`, `SCA2_textoAFecha`<br>Integraciones: `SCA2_consultaPropiedadClaveIntegracion`, `SCA2_consultarCabeceraRestIntegracion`<br>R: `sca2_datos_cabecera`<br>W: `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N12 Destino nivel?**<br>XOR · `core.4` | — | — | C1 → N13 · FIN: `pv!destino="FIN"`<br>→ N15 · D (encadenada) | — | No verificado |
| **N13 Write FIN**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "FIN", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CrearAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "FIN", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N200 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>W: `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N14 Start Finalizar**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_FINALIZAR`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N15 Start Decidir**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_DECIDIR`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N16 Write Asignacion**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': index(index(index(a!queryRecordType(recordType: 'RT:SCA2 Tarea', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'RT:SCA2 Tarea.idSolicitud', operator:"=", value:pv!idSolicitud),a!queryFilter(field:'RT:SCA2 Tarea.estado', operator:"=", value:"PENDIENTE")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1)), "data", null),1,null),'RT:SCA2 Tarea.id',null), 'RT:SCA2 Tarea.grupo': index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), 'RT:SCA2 Tarea.asignadoA': if(and(tointeger(index(index(pv!sol,"estado",null),"nivelIntervencion",null)) <> 1,or(index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null) = "CE_MF_SI24_EXPERTO", a!defaultValue(index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), "") <> "CE_RM")),null, index(index(pv!sol,"estado",null),"usuario",null)), 'RT:SCA2 Tarea.propietario': index(index(pv!sol,"estado",null),"usuario",null)), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CrearAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "CAMBIO_ASIGNACION", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N204 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>R: `sca2_tarea`<br>W: `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N17 Alta gestion CORE**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `resp` `=rule!SCA2_altaGestionCore(sol: pv!sol, accion: pv!accionCalc)` | `not(toboolean(a!defaultValue(index(ac!resp, "success", null), false)))` → `wrErr`<br>`if(toboolean(a!defaultValue(index(ac!resp, "success", null), false)), null, "Alta gestion CORE")` → `wrNodo`<br>`if(toboolean(a!defaultValue(index(ac!resp, "success", null), false)), null, "CORE_ALTA_GESTION")` → `wrCodigo`<br>`if(toboolean(a!defaultValue(index(ac!resp, "success", null), false)), null, tostring(index(ac!resp, "mensaje", "")))` → `wrErrMsg` | → N18 (encadenada) | Llamadas: `SCA2_altaGestionCore`<br>Integraciones: `SCA2_guardarMecanizacionIntegracion`, `SCA2_altaContraAnulIntegracion`, `SCA2_crearAutorizacionIntegracion`, `SCA2_altaAccAdmIntegracion` | No verificado |
| **N18 ¿Alta CORE ok?**<br>XOR · `core.4` | — | — | C1 → N8 · Error: `a!defaultValue(pv!wrErr, false)`<br>C2 → N19 · Mecanizar: `left(a!defaultValue(pv!accionCalc,""),9)="MECANIZAR"`<br>→ N7 · D (encadenada) | — | C1 → N8 · Error |
| **N19 Inicia Subproceso (obs CORE)**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `resp` `=rule!SCA2_insertarObservacionesInfoUsuario(nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codSolicitud: tostring(pv!idSolicitud), txtObservaciones: "Inicia Subproceso Appian " & tostring(pv!idSolicitud) & " - " & tostring(index(index(pv!sol,"estado",null),"numPoliza",null)), tipoGestion: "5", codCiaUsuario: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null))` | `ac!resp` → `obsRes` | → N9 (encadenada) | Llamadas: `SCA2_insertarObservacionesInfoUsuario`<br>Integraciones: `SCA2_insertarObservacionesIntegracion` | No verificado |
| **N21 Capturar error decisión**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Accion?"` → `wrNodo`<br>`"DECISION_ERROR"` → `wrCodigo`<br>`a!defaultValue(index(index(pv!sol,"estado",null),"error",null), "El servicio de reglas devolvió ERROR")` → `wrErrMsg` | → N8 (encadenada) | — | No verificado |
| **N22 Finalizar gestión SGC (NO_MECANIZAR)**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_finalizarGestionSGC(idSolicitud: pv!idSolicitud, sol: pv!sol, soloPayload: false)` → `sgcFinRes` | → N10 (encadenada) | Llamadas: `SCA2_finalizarGestionSGC`<br>Integraciones: `SCA2_refrescarCacheCabeceraIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`, `SCA2_consultarSolicitudesIntegracion`, `SCA2_APIClients_search`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_insertarNotificacionExternaIntegracion`, `SCA2_CargaGestionPCAIntegration`, `SCA2_consultaReservaPrima`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_visualizarDatosSolicitudIntegracion`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_Benefits`, `SCA2_consultaClaveVida`, `SCA2_consultarPolizasIntegracion`, `SCA2_consultaPropiedadClaveIntegracion`, `SCA2_APIClients_Address`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultaEstructuraComercialVida`, `SCA2_consultaDetalleSolicitudIntegracion`, `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion`, `SCA2_consultaClaveIntegracion`, `SCA2_comprobarPropietarioIntegracion`<br>Expansión no verificada: `CMP_APIClients_integralityDiscountPercent_POST`, `CMP_APIUsuarios_ObtenerRoles`, `CMP_obtenerNuuma`, `SCA_CMP_APIClients_Perfil`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N30 ¿Inducción VERTI previa?**<br>XOR · `core.4` | — | — | C1 → N31 · Sí: pantalla VERTI tras CA negativa: `a!defaultValue(pv!pedirVerti, false)`<br>→ N33 · D (encadenada) | — | No verificado |
| **N31 Write Tarea VERTI (previa)**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': rule!SCA2_obtenerIdTareaPendiente(idSolicitud: pv!idSolicitud, tipo: "VERTI"), 'RT:SCA2 Tarea.idSolicitud': pv!idSolicitud, 'RT:SCA2 Tarea.numPoliza': index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null), 'RT:SCA2 Tarea.nombreTarea': "Gestión VERTI/Vencimiento", 'RT:SCA2 Tarea.tipo': "VERTI", 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.asignadoA': if(and(tointeger(index(index(pv!sol,"estado",null),"nivelIntervencion",null)) <> 1,index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null) = "CE_MF_SI24_EXPERTO"),null, index(index(pv!sol,"estado",null),"usuario",null)), 'RT:SCA2 Tarea.propietario': index(index(pv!sol,"estado",null),"usuario",null), 'RT:SCA2 Tarea.grupo': "SCA2 Users", 'RT:SCA2 Tarea.prioridad': "MEDIA", 'RT:SCA2 Tarea.fechaCreacion': now(), 'RT:SCA2 Tarea.fechaCaducidad': a!defaultValue(index(index(pv!sol,"estado",null),"caducidadTarea",null), adddays(now(), 7)), 'RT:SCA2 Tarea.tokenTarea': "VERTI-PRE"), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "EN_ACCION", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.interfazActiva': "VERTI")}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N32 (encadenada) | Llamadas: `SCA2_obtenerIdTareaPendiente`<br>R: `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N32 ¿Falló la escritura de la tarea previa de Verti?**<br>XOR · `core.4` | — | — | C1 → N39 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D (encadenada) | — | No verificado |
| **N33 ¿Vuelve de VERTI?**<br>XOR · `core.4` | — | — | C1 → N34 · Sí: cerrar tarea VERTI: `a!isNotNullOrEmpty(pv!idTareaVerti)`<br>→ N5 · D (encadenada) | — | No verificado |
| **N34 Write cierre tarea VERTI**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables( local!idSolicitud: index(index(pv!sol, "estado", null), "id", null), local!resumen: if( and(a!isNotNullOrEmpty(local!idSolicitud), a!isNotNullOrEmpty(pv!idSolicitud), a!isNotNullOrEmpty(tointeger(pv!idTareaVerti))), 'RT:SCA2 Solicitud'( 'RT:SCA2 Solicitud.id': local!idSolicitud, 'RT:SCA2 Solicitud.estadoTarea': if(a!isNullOrEmpty(index( a!queryRecordType( recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.id'}, filters: a!queryLogicalExpression( operator: "AND", filters: { a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Tarea.id', operator: "<>", value: tointeger(pv!idTareaVerti)), a!queryFilter(field: 'RT:SCA2 Tarea.estado', operator: "=", value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE) } ), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: false ), "data", {} )), cons!SCA2_TXT_ESTADO_TAREA_COMPLETADA, cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE) ), {} ), {'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': tointeger(pv!idTareaVerti), 'RT:SCA2 Tarea.estado': "COMPLETADA", 'RT:SCA2 Tarea.fechaCierre': now(), 'RT:SCA2 Tarea.tokenTarea': left("VERTI:" & a!defaultValue(pv!seleccionVerti, "NINGUNO"), 64)), local!resumen} )`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write cierre tarea VERTI", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N37 (encadenada) | R: `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N35 ¿Inducir Verti sin mecanizar?**<br>XOR · `core.4` | — | — | C1 → N36 · Sí: `false`<br>→ N5 · D (encadenada) | — | No verificado |
| **N36 Inducción Verti (CMP) sin mecanizar**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `DESIGNER` | `ProcessModel` `=cons!SCA2_PM_CMP_INDUCIR_CLIENTE`<br>`ProcessParameters` `={aplicacion: "SCA", cliente: a!map(idCliente: index(index(rule!SCA_obtenerDatosCabecera(numPoliza: index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null), idSolicitud: pv!idSolicitud),"datosCliente",null),"idCliente",null)), codCia: a!defaultValue(index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null), "41"), entidad: "00", inducirA: 1, nPoliza: index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null), nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), producto: index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"codproducto",null), usuarioAppian: user(pp!initiator, "username")}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N5 (encadenada) | Llamadas: `SCA_obtenerDatosCabecera`<br>Expansión no verificada: `SCA_obtenerDatosCabecera` | `Timeout` (sin destino expuesto) |
| **N37 ¿Falló la escritura del cierre de la tarea de Verti?**<br>XOR · `core.4` | — | — | C1 → N40 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N35 · D (encadenada) | — | No verificado |
| **N39 Capturar error de escritura de la tarea previa de Verti**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Tarea VERTI (previa)"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N8 (encadenada) | — | No verificado |
| **N40 Capturar error de escritura del cierre de la tarea de Verti**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write cierre tarea VERTI"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N8 (encadenada) | — | No verificado |
| **N200 ¿Falló la escritura del estado finalizado?**<br>XOR · `core.4` | — | — | C1 → N201 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N14 · D (encadenada) | — | No verificado |
| **N201 Capturar error de escritura del estado finalizado**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write FIN"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N8 (encadenada) | — | No verificado |
| **N202 ¿Falló la escritura del cambio de nivel?**<br>XOR · `core.4` | — | — | C1 → N203 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N12 · D (encadenada) | — | No verificado |
| **N203 Capturar error de escritura del cambio de nivel**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Nivel"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N8 (encadenada) | — | No verificado |
| **N204 ¿Falló la escritura de la asignación?**<br>XOR · `core.4` | — | — | C1 → N205 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D (encadenada) | — | No verificado |
| **N205 Capturar error de escritura de la asignación**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Asignacion"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N8 (encadenada) | — | No verificado |
| **N206 ¿Falló la escritura del estado pendiente de mecanizar y su tarea?**<br>XOR · `core.4` | — | — | C1 → N207 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D (encadenada) | — | No verificado |
| **N207 Capturar error de escritura del estado pendiente de mecanizar y su tarea**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write PDTE_MECANIZAR"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N8 (encadenada) | — | No verificado |
| **N208 ¿Falló la escritura de la tarea?**<br>XOR · `core.4` | — | — | C1 → N209 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D (encadenada) | — | No verificado |
| **N209 Capturar error de escritura de la tarea**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Tarea"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N8 (encadenada) | — | No verificado |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N7 · Write Tarea | `SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Solicitud.estadoSolicitud = "EN_ACCION"`<br>`SCA2 Solicitud.estadoTarea = "PENDIENTE"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "EN_ACCION"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"` |
| N8 · Registrar error | `SCA2 Error.codigo = a!defaultValue(pv!wrCodigo, "ACCION_DESCONOCIDA")`<br>`SCA2 Error.estado = "PENDIENTE"`<br>`SCA2 Solicitud.estadoSolicitud = "ERROR"` |
| N9 · Guardar estado pendiente de mecanizar y tarea | `SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Solicitud.estadoSolicitud = "PDTE_MECANIZAR"`<br>`SCA2 Solicitud.estadoTarea = "PENDIENTE"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "PDTE_MECANIZAR"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"` |
| N11 · Write Nivel | `SCA2 Solicitud.estadoSolicitud = if(pv!destino="FIN","FIN","EN_DECISION")`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "NIVEL"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"` |
| N13 · Write FIN | `SCA2 Solicitud.estadoSolicitud = "FIN"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "FIN"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"` |
| N16 · Write Asignacion | `SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "CAMBIO_ASIGNACION"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"` |
| N17 · Alta gestion CORE | `wrCodigo ← if(toboolean(a!defaultValue(index(ac!resp, "success", null), false)), null, "CORE_ALTA_GESTION")` |
| N21 · Capturar error decisión | `wrCodigo ← "DECISION_ERROR"` |
| N31 · Write Tarea VERTI (previa) | `SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Solicitud.estadoSolicitud = "EN_ACCION"` |
| N34 · Write cierre tarea VERTI | `SCA2 Solicitud.estadoTarea = if(a!isNullOrEmpty(index( a!queryRecordType( recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.id'}, filters: a!queryLogicalExpression( operator: "AND", filters: { a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Tarea.id', operator: "<>", value: tointeger(pv!idTareaVerti)), a!queryFilter(field: 'RT:SCA2 Tarea.estado', operator: "=", value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE) } ), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: false ), "data", {} )), cons!SCA2_TXT_ESTADO_TAREA_COMPLETADA, cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE)`<br>`SCA2 Tarea.estado = "COMPLETADA"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N39 · Capturar error de escritura de la tarea previa de Verti | `wrCodigo ← "WRITE_FAIL"` |
| N40 · Capturar error de escritura del cierre de la tarea de Verti | `wrCodigo ← "WRITE_FAIL"` |
| N201 · Capturar error de escritura del estado finalizado | `wrCodigo ← "WRITE_FAIL"` |
| N203 · Capturar error de escritura del cambio de nivel | `wrCodigo ← "WRITE_FAIL"` |
| N205 · Capturar error de escritura de la asignación | `wrCodigo ← "WRITE_FAIL"` |
| N207 · Capturar error de escritura del estado pendiente de mecanizar y su tarea | `wrCodigo ← "WRITE_FAIL"` |
| N209 · Capturar error de escritura de la tarea | `wrCodigo ← "WRITE_FAIL"` |

## SCA2 CMD Decidir {#sca2-cmd-decidir}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-0eab-8000-6595-7f0000014e7a` / `33.0` |
| Constante(s) | `SCA2_PM_CMD_DECIDIR` |
| Arranque desde PM | SCA2 CMD CrearAccion N15 (síncrono); SCA2 CMD Decidir N11 (asíncrono); SCA2 CMD CompletarAccion N12 (síncrono); SCA2 CMD Alta N12 (síncrono); SCA2 CMD MarcarErrorRelanzado N10 (asíncrono); SCA2 CMD CompletarAccion Designer Candid N12 (síncrono) |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 13, `INITIATOR` × 4 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `accion` | Text | Variable | No expuesto | Consumida por Write Decidida DETALLE; usos: N10, N9, N6, N16; Asignada por Consultar reglas; destinos: N5 |
| `codPerfil` | Text | Variable | No expuesto | Consumida por Write Decidida DETALLE; usos: N10, N9; Asignada por Consultar reglas; destinos: N5 |
| `codSubPerfil` | Text | Variable | No expuesto | Consumida por Write Decidida DETALLE; usos: N10, N9; Asignada por Consultar reglas; destinos: N5 |
| `decision` | Map | Variable | No expuesto | Consumida por Registrar error bloqueado; usos: N8, N7, N6, N16 |
| `destinoMecanizar` | Text | Variable | No expuesto | Consumida por Acción tras mecanizar?; usos: N14, N13; Asignada por Consultar reglas; destinos: N5 |
| `err` | Any Type | Variable | No expuesto | Consumida por Registrar error bloqueado; usos: N8, N7 |
| `errorDecision` | Map | Variable | No expuesto | Consumida por Registrar error bloqueado; usos: N8; Asignada por Consultar reglas; destinos: N5 |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Start CrearAccion; usos: N12, N11, N10, N9, N8, N7, N5, N4, N3, N15, N13, N16 |
| `intentos` | Number (Integer) | Variable | No expuesto | Consumida por Resultado; usos: N6; Asignada por Consultar reglas; destinos: N5 |
| `lineaCalc` | Any Type | Variable | No expuesto | Asignada por Cargar solicitud; destinos: N3 |
| `nivelCalc` | Any Type | Variable | No expuesto | Consumida por Resultado; usos: N6; Asignada por Cargar solicitud; destinos: N3 |
| `origenCalc` | Any Type | Variable | No expuesto | Consumida por Resultado; usos: N6; Asignada por Cargar solicitud; destinos: N3 |
| `regla` | Text | Parámetro opcional | No expuesto | Consumida por Start Decidir (reintento); usos: N11, N6, N5 |
| `sol` | Map | Variable | No expuesto | Consumida por Write Decidida DETALLE; usos: N10, N9, N8, N6, N5, N4, N13, N16, N20 |
| `wrErr` | Boolean | Variable | No expuesto | Consumida por ¿Falló la escritura de Detalle?; usos: N200, N202, N204; Asignada por Write Decidida DETALLE; destinos: N10, N9, N13 |
| `wrErrMsg` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N7; Asignada por Write Decidida DETALLE; destinos: N10, N9, N13 |
| `wrCodigo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N7, N5; Asignada por Capturar error de escritura de Detalle; destinos: N201, N203, N205 |
| `wrNodo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N7, N5; Asignada por Capturar error de escritura de Detalle; destinos: N201, N203, N205 |
| `notif` | Map | Variable | No expuesto | Consumida por DUE SI24; usos: N18, N19 |
| `enviarDue` | Boolean | Variable | No expuesto | Consumida por ¿Enviar DUE / SGC?; usos: N17, N20; Asignada por Notificar nivel (SGC CE_RM / DUE SI24); destinos: N16 |
| `idGestionSGC` | Text | Variable | No expuesto | Consumida por Notificar nivel (SGC CE_RM / DUE SI24); usos: N16, N17, N20; Asignada por Notificar nivel (SGC CE_RM / DUE SI24); destinos: N16 |
| `notifRes` | Any Type | Variable | No expuesto | No se identificó uso en expresiones serializadas |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n3
    n2(["N2 · End"])
    n3["N3 · Cargar solicitud"]
    n3 -->  n4
    n4{"N4 · ¿Ya ejecutado?"}
    %% N4 C1 → N2: index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Decidir", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0
    n4 -->|"C1 · Si"| n2
    n4 -->|"D"| n5
    n5["N5 · Consultar reglas"]
    n5 -->  n6
    n6{"N6 · Resultado"}
    %% N6 C1 → N7: and(index(pv!decision,"accion",null)="ERROR", pv!intentos < 3)
    n6 -->|"C1 · Error#60;3"| n7
    %% N6 C2 → N8: and(index(pv!decision,"accion",null)="ERROR", pv!intentos >= 3)
    n6 -->|"C2 · Error#62;=3"| n8
    %% N6 C3 → N13: pv!regla="mecanizar"
    n6 -->|"C3 · Mecanizar · pv!regla=#34;mecanizar#34;"| n13
    %% N6 C4 → N9: and(pv!origenCalc="wAutemis", index(pv!sol,"pdteAutorizar",null)="N")
    n6 -->|"C4 · SGO/STCAT"| n9
    %% N6 C5 → N10: or(pv!accion="ERROR", index(pv!decision,"accion","")="FIN PROCESO", index(pv!decision,"accion","")="ERROR", todecimal(a!defaultValue(pv!nivelCalc, 0))>1)
    n6 -->|"C5 · Decidida"| n10
    n6 -->|"D"| n9
    n7["N7 · Registrar error"]
    n7 -->  n11
    n8["N8 · Registrar error bloqueado"]
    n8 -->  n2
    n9["N9 · Write Decidida POPUP_SGO"]
    n9 -->  n202
    n10["N10 · Write Decidida DETALLE"]
    n10 -->  n200
    n11["N11 · Start Decidir (reintento)"]
    n11 -->  n2
    n12["N12 · Start CrearAccion"]
    n12 -->  n2
    n13["N13 · Write Destino Mecanizar"]
    n13 -->  n204
    n14{"N14 · Acción tras mecanizar?"}
    %% N14 C1 → N12: left(pv!destinoMecanizar,9)="MECANIZAR"
    n14 -->|"C1 · Mecanizar (alta gestión CORE) · left(pv!destinoMecanizar,9)=#34;MECANIZAR#34;"| n12
    %% N14 C2 → N2: pv!destinoMecanizar="REDIRECCION_VIDA"
    n14 -->|"C2 · Redirección Vida · pv!destinoMecanizar=#34;REDIRECCION_VIDA#34;"| n2
    %% N14 C3 → N15: pv!destinoMecanizar="FIN PROCESO"
    n14 -->|"C3 · Fin proceso · pv!destinoMecanizar=#34;FIN PROCESO#34;"| n15
    n14 -->|"D"| n12
    n15["N15 · Start Finalizar"]
    n15 -->  n2
    n16["N16 · Notificar nivel (SGC CE_RM / DUE SI24)"]
    n16 -->  n17
    n17{"N17 · ¿Enviar DUE / SGC?"}
    %% N17 C1 → N18: a!defaultValue(pv!enviarDue,false)
    n17 -->|"C1 · DUE SI24 · a!defaultValue(pv!enviarDue,false)"| n18
    %% N17 C2 → N20: a!isNotNullOrEmpty(pv!idGestionSGC)
    n17 -->|"C2 · SGC CE_RM · a!isNotNullOrEmpty(pv!idGestionSGC)"| n20
    n17 -->|"D"| n12
    n18["N18 · DUE SI24"]
    n18 -->  n19
    n19["N19 · Registrar notif. externa SI24"]
    n19 -->  n20
    n20["N20 · Guardar envío DUE e identificador de gestión SGC"]
    n20 -->  n12
    n200{"N200 · ¿Falló la escritura de Detalle?"}
    %% N200 C1 → N201: a!defaultValue(pv!wrErr, false)
    n200 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n201
    n200 -->|"D"| n16
    n201["N201 · Capturar error de escritura de Detalle"]
    n201 -->  n7
    n202{"N202 · ¿Falló la escritura de SGO?"}
    %% N202 C1 → N203: a!defaultValue(pv!wrErr, false)
    n202 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n203
    n202 -->|"D"| n12
    n203["N203 · Capturar error de escritura de SGO"]
    n203 -->  n7
    n204{"N204 · ¿Falló la escritura de Mecanización?"}
    %% N204 C1 → N205: a!defaultValue(pv!wrErr, false)
    n204 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n205
    n204 -->|"D"| n14
    n205["N205 · Capturar error de escritura de Mecanización"]
    n205 -->  n7
```

![Grafo de SCA2 CMD Decidir](img/89-bpm-sca2-cmd-decidir.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N3 (encadenada) | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 Cargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `sol` `= rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol` | `index(index(ac!sol,"estado",null),"origenPoliza",null)` → `origenCalc`<br>`index(index(ac!sol,"estado",null),"nivelIntervencion",null)` → `nivelCalc`<br>`index(index(ac!sol,"estado",null),"lineaNegocio",null)` → `lineaCalc` | → N4 (encadenada) | Llamadas: `SCA2_cargarSolicitud`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N4 ¿Ya ejecutado?**<br>XOR · `core.4` | — | — | C1 → N2 · Si: `index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Decidir", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0`<br>→ N5 · D (encadenada) | Llamadas: `SCA2_claveIdempotencia`<br>R: `sca2_transicion` | C1 → N2 · Si |
| **N5 Consultar reglas**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `decision` `=a!localVariables( local!dto: rule!SCA2_mapearDatosDecidirAccion( datosSolicitud: pv!sol, origenPoliza: index(index(pv!sol,"estado",null),"origenPoliza",null), nivelIntervencion: if(a!isNotNullOrEmpty(index(index(pv!sol,"estado",null),"nivelIntervencion",null)), index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1) ), if( a!isNullOrEmpty(local!dto), a!map(accion:"ERROR", grupo:"ERROR", subgrupo:"ERROR", error:"DTO decision nulo (mapearDatosDecidirAccion)"), rule!SCA2_consultarServiciosReglas( scaServicioReglas: index(local!dto, 1, local!dto), poliza: index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null), codCia: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null), regla: a!defaultValue(pv!regla, "accion") ) ) )` → `decision` | `index(ac!decision, "accion", null)` → `accion`<br>`a!localVariables( local!error: index(ac!decision, "error", null), if( typeof(local!error) = typeof(""), a!map(mensaje: local!error), local!error ) )` → `errorDecision`<br>`if(and(a!isNotNullOrEmpty(index(ac!decision, "grupo", null)), index(ac!decision, "grupo", null) <> "ERROR"), index(ac!decision, "grupo", null), index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null))` → `codPerfil`<br>`if(and(a!isNotNullOrEmpty(index(ac!decision, "subgrupo", null)), not(index(ac!decision, "grupo", "") = "CE_RM"), index(ac!decision, "grupo", null) <> "ERROR"), index(ac!decision, "subgrupo", null), index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null))` → `codSubPerfil`<br>`a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Decidir", nodo: a!defaultValue(pv!wrNodo, "Consultar reglas"), codigo: a!defaultValue(pv!wrCodigo, "DECISION_ERROR")), "intentos", 0), 0) + 1` → `intentos`<br>`a!localVariables(local!acc: upper(trim(tostring(a!defaultValue(index(ac!decision,"accion",null),"")))), local!accN: if(substitute(local!acc," ","_")="NO_MECANIZAR","NO_MECANIZAR",if(local!acc="","ERROR",local!acc)), if(and(local!accN="MECANIZAR", index(index(pv!sol,"estado",null),"lineaNegocio",null)="3"),"REDIRECCION_VIDA",local!accN))` → `destinoMecanizar` | → N6 (encadenada) | Llamadas: `SCA2_consultarServiciosReglas`, `SCA2_mapearDatosDecidirAccion`, `SCA2_obtenerErrorPendiente`<br>Integraciones: `SCA2_scaServiciosReglas`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_consultarPolizasIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion`<br>Expansión no verificada: `SCAC_consultaBBDDSCA`<br>R: `sca2_error` | `a!localVariables( local!error: index(ac!decision, "error", null), if( typeof(local!error) = typeof(""), a!map(mensaje: local!error), local!error ) )` → `errorDecision` |
| **N6 Resultado**<br>XOR · `core.4` | — | — | C1 → N7 · Error&lt;3: `and(index(pv!decision,"accion",null)="ERROR", pv!intentos < 3)`<br>C2 → N8 · Error>=3: `and(index(pv!decision,"accion",null)="ERROR", pv!intentos >= 3)`<br>C3 → N13 · Mecanizar: `pv!regla="mecanizar"`<br>C4 → N9 · SGO/STCAT: `and(pv!origenCalc="wAutemis", index(pv!sol,"pdteAutorizar",null)="N")`<br>C5 → N10 · Decidida: `or(pv!accion="ERROR", index(pv!decision,"accion","")="FIN PROCESO", index(pv!decision,"accion","")="ERROR", todecimal(a!defaultValue(pv!nivelCalc, 0))>1)`<br>→ N9 · D (encadenada) | — | C1 → N7 · Error&lt;3<br>C2 → N8 · Error>=3<br>C5 → N10 · Decidida |
| **N7 Registrar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Decidir", nodo: a!defaultValue(pv!wrNodo, "Consultar reglas"), codigo: a!defaultValue(pv!wrCodigo, "DECISION_ERROR")), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': "SCA2 CMD Decidir", 'RT:SCA2 Error.nodo': a!defaultValue(pv!wrNodo, "Consultar reglas"), 'RT:SCA2 Error.codigo': a!defaultValue(pv!wrCodigo, "DECISION_ERROR"), 'RT:SCA2 Error.mensaje': a!defaultValue(pv!wrErrMsg, if(a!isNullOrEmpty(pv!err), a!toJson(pv!decision), a!toJson(pv!err))), 'RT:SCA2 Error.payload': if(a!isNullOrEmpty(pv!err), a!toJson(pv!decision), a!toJson(pv!err)), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Decidir", nodo: a!defaultValue(pv!wrNodo, "Consultar reglas"), codigo: a!defaultValue(pv!wrCodigo, "DECISION_ERROR")), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N11 (encadenada) | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N8 Registrar error bloqueado**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': "SCA2 CMD Decidir", 'RT:SCA2 Error.nodo': "Consultar reglas", 'RT:SCA2 Error.codigo': "DECISION_ERROR", 'RT:SCA2 Error.mensaje': if(a!isNullOrEmpty(pv!err), a!toJson(pv!decision), a!toJson(pv!err)), 'RT:SCA2 Error.payload': if(a!isNullOrEmpty(pv!err), a!toJson(pv!decision), a!toJson(pv!err)), 'RT:SCA2 Error.intentos': 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "BLOQUEADO", 'RT:SCA2 Error.fechaCreacion': now()), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "ERROR_DECISION", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.nodoRelanzar': "Consultar reglas", 'RT:SCA2 Solicitud.error': if(a!isNullOrEmpty(pv!errorDecision), "", a!toJson(pv!errorDecision)))}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 (encadenada) | W: `sca2_error`, `sca2_solicitud` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N9 Write Decidida POPUP_SGO**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "DECIDIDA", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.procesoActivo': pv!accion, 'RT:SCA2 Solicitud.interfazActiva': "POPUP_SGO", 'RT:SCA2 Solicitud.grupoAsignacion': pv!codPerfil), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Decidir", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "DECIDIDA", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Decidir", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), 'RT:SCA2 Datos Perfiles Pca'('RT:SCA2 Datos Perfiles Pca.id': index(index(pv!sol,"datosPerfilesPca",null),"id",null), 'RT:SCA2 Datos Perfiles Pca.codperfil': pv!codPerfil, 'RT:SCA2 Datos Perfiles Pca.codsubperfil': pv!codSubPerfil), a!forEach(items: index(a!queryRecordType(recordType: 'RT:SCA2 Error', fields: {'RT:SCA2 Error.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Error.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Error.comando', operator: "=", value: "SCA2 CMD Decidir"), a!queryFilter(field: 'RT:SCA2 Error.codigo', operator: "=", value: "DECISION_ERROR"), a!queryFilter(field: 'RT:SCA2 Error.estado', operator: "in", value: {"PENDIENTE", "BLOQUEADO"})}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 100)), "data", {}), expression: 'RT:SCA2 Error'('RT:SCA2 Error.id': fv!item['RT:SCA2 Error.id'], 'RT:SCA2 Error.estado': "RELANZADO", 'RT:SCA2 Error.resueltoPor': tostring(pp!initiator), 'RT:SCA2 Error.fechaResolucion': now()))}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N202 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>R: `sca2_error`<br>W: `sca2_datos_perfiles_pca`, `sca2_error`, `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N10 Write Decidida DETALLE**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "DECIDIDA", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.procesoActivo': pv!accion, 'RT:SCA2 Solicitud.interfazActiva': "DETALLE", 'RT:SCA2 Solicitud.grupoAsignacion': pv!codPerfil), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Decidir", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "DECIDIDA", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Decidir", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), 'RT:SCA2 Datos Perfiles Pca'('RT:SCA2 Datos Perfiles Pca.id': index(index(pv!sol,"datosPerfilesPca",null),"id",null), 'RT:SCA2 Datos Perfiles Pca.codperfil': pv!codPerfil, 'RT:SCA2 Datos Perfiles Pca.codsubperfil': pv!codSubPerfil), a!forEach(items: index(a!queryRecordType(recordType: 'RT:SCA2 Error', fields: {'RT:SCA2 Error.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Error.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Error.comando', operator: "=", value: "SCA2 CMD Decidir"), a!queryFilter(field: 'RT:SCA2 Error.codigo', operator: "=", value: "DECISION_ERROR"), a!queryFilter(field: 'RT:SCA2 Error.estado', operator: "in", value: {"PENDIENTE", "BLOQUEADO"})}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 100)), "data", {}), expression: 'RT:SCA2 Error'('RT:SCA2 Error.id': fv!item['RT:SCA2 Error.id'], 'RT:SCA2 Error.estado': "RELANZADO", 'RT:SCA2 Error.resueltoPor': tostring(pp!initiator), 'RT:SCA2 Error.fechaResolucion': now()))}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N200 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>R: `sca2_error`<br>W: `sca2_datos_perfiles_pca`, `sca2_error`, `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N11 Start Decidir (reintento)**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_DECIDIR`<br>`ProcessParameters`<br>`IsSynchronous` `0`<br>`idSolicitud` `=pv!idSolicitud`<br>`regla` `=pv!regla` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N12 Start CrearAccion**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_CREAR_ACCION`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N13 Write Destino Mecanizar**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': if(left(pv!destinoMecanizar,9)="MECANIZAR","EN_ACCION",if(pv!destinoMecanizar="REDIRECCION_VIDA","PDTE_REDIRECCION_VIDA","DECIDIDA")), 'RT:SCA2 Solicitud.procesoActivo': if(pv!destinoMecanizar="REDIRECCION_VIDA","MECANIZAR",pv!destinoMecanizar), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Decidir", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': pv!destinoMecanizar, 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Decidir", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), a!forEach(items: index(a!queryRecordType(recordType: 'RT:SCA2 Error', fields: {'RT:SCA2 Error.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Error.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Error.comando', operator: "=", value: "SCA2 CMD Decidir"), a!queryFilter(field: 'RT:SCA2 Error.codigo', operator: "=", value: "DECISION_ERROR"), a!queryFilter(field: 'RT:SCA2 Error.estado', operator: "in", value: {"PENDIENTE", "BLOQUEADO"})}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 100)), "data", {}), expression: 'RT:SCA2 Error'('RT:SCA2 Error.id': fv!item['RT:SCA2 Error.id'], 'RT:SCA2 Error.estado': "RELANZADO", 'RT:SCA2 Error.resueltoPor': tostring(pp!initiator), 'RT:SCA2 Error.fechaResolucion': now()))}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N204 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>R: `sca2_error`<br>W: `sca2_error`, `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N14 Acción tras mecanizar?**<br>XOR · `core.4` | — | — | C1 → N12 · Mecanizar (alta gestión CORE): `left(pv!destinoMecanizar,9)="MECANIZAR"`<br>C2 → N2 · Redirección Vida: `pv!destinoMecanizar="REDIRECCION_VIDA"`<br>C3 → N15 · Fin proceso: `pv!destinoMecanizar="FIN PROCESO"`<br>→ N12 · D (encadenada) | — | No verificado |
| **N15 Start Finalizar**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_FINALIZAR`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N16 Notificar nivel (SGC CE_RM / DUE SI24)**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `notif` `=rule!SCA2_notificarNivel(idSolicitud: pv!idSolicitud, sol: pv!sol, decision: pv!decision, accion: pv!accion, soloPayload: false)` → `notif` | `a!defaultValue(index(ac!notif,"enviarDue",false),false)` → `enviarDue`<br>`if(a!isNullOrEmpty(index(ac!notif,"idGestionSGC",null)), pv!idGestionSGC, tostring(index(ac!notif,"idGestionSGC",null)))` → `idGestionSGC` | → N17 (encadenada) | Llamadas: `SCA2_notificarNivel`<br>Integraciones: `SCA2_refrescarCacheCabeceraIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`, `SCA2_consultarSolicitudesIntegracion`, `SCA2_APIClients_search`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_insertarNotificacionExternaIntegracion`, `SCA2_CargaGestionPCAIntegration`, `SCA2_consultaReservaPrima`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_visualizarDatosSolicitudIntegracion`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_Benefits`, `SCA2_consultaClaveVida`, `SCA2_consultarPolizasIntegracion`, `SCA2_consultaPropiedadClaveIntegracion`, `SCA2_APIClients_Address`, `SCA2_consultarNotificacionesExtIntegracion`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultaEstructuraComercialVida`, `SCA2_consultaDetalleSolicitudIntegracion`, `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion`, `SCA2_consultaClaveIntegracion`, `SCA2_comprobarPropietarioIntegracion`<br>Expansión no verificada: `CMP_APIClients_integralityDiscountPercent_POST`, `CMP_APIUsuarios_ObtenerRoles`, `CMP_obtenerNuuma`, `SCA_CMP_APIClients_Perfil`<br>R: `sca2_datos_cabecera`, `sca2_datos_solicitud` | No verificado |
| **N17 ¿Enviar DUE / SGC?**<br>XOR · `core.4` | — | — | C1 → N18 · DUE SI24: `a!defaultValue(pv!enviarDue,false)`<br>C2 → N20 · SGC CE_RM: `a!isNotNullOrEmpty(pv!idGestionSGC)`<br>→ N12 · D (encadenada) | — | No verificado |
| **N18 DUE SI24**<br>Send E-Mail · `internal3.sendemail3`<br>runAs `INITIATOR` | `From` `process`<br>`FromEmailValue` `=getProcessEmail(pp!id)`<br>`To` `=toemailaddress(index(pv!notif,"destinatario",null))`<br>`Cc`<br>`Bcc`<br>`SendErrorsTo`<br>`SendErrorsToEmailValue`<br>`ReplyTo`<br>`Subject` `=index(pv!notif,"asunto","")`<br>`Attachments`<br>`Priority` `0`<br>`IsHTML` `=true()`<br>`BodyTemplate`<br>`RuntimeBodyTemplate`<br>`BodyHTML` `=index(pv!notif,"cuerpoHtml")`<br>`HeaderTemplate`<br>`FooterTemplate`<br>`Email Sender Display Name` `SCA2` | `UsersWithMissingAddresses` (sin destino expuesto)<br>`InvalidAddresses` (sin destino expuesto)<br>`ToValidAddresses` (sin destino expuesto)<br>`CcValidAddresses` (sin destino expuesto)<br>`BccValidAddresses` (sin destino expuesto) | → N19 (encadenada) | — | No verificado |
| **N19 Registrar notif. externa SI24**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `res` `=rule!SCA2_insertarNotificacionExterna(insertarNotificacionExterna: index(pv!notif,"notifExterna",null))` → `notifRes` | — | → N20 (encadenada) | Llamadas: `SCA2_insertarNotificacionExterna`<br>Integraciones: `SCA2_insertarNotificacionExternaIntegracion` | No verificado |
| **N20 Guardar envío DUE e identificador de gestión SGC**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.dueEnviado': if(a!defaultValue(pv!enviarDue,false), true, index(index(pv!sol,"estado",null),"dueEnviado",null)), 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), if(and(a!isNotNullOrEmpty(pv!idGestionSGC), a!isNotNullOrEmpty(index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"id",null))), 'RT:SCA2 Datos Basicos Solicitud'('RT:SCA2 Datos Basicos Solicitud.id': index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"id",null), 'RT:SCA2 Datos Basicos Solicitud.idgestionsgc': pv!idGestionSGC), {})}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N12 (encadenada) | W: `sca2_datos_basicos_solicitud`, `sca2_solicitud` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N200 ¿Falló la escritura de Detalle?**<br>XOR · `core.4` | — | — | C1 → N201 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N16 · D (encadenada) | — | No verificado |
| **N201 Capturar error de escritura de Detalle**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Decidida DETALLE"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N7 (encadenada) | — | No verificado |
| **N202 ¿Falló la escritura de SGO?**<br>XOR · `core.4` | — | — | C1 → N203 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N12 · D (encadenada) | — | No verificado |
| **N203 Capturar error de escritura de SGO**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Decidida POPUP_SGO"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N7 (encadenada) | — | No verificado |
| **N204 ¿Falló la escritura de Mecanización?**<br>XOR · `core.4` | — | — | C1 → N205 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N14 · D (encadenada) | — | No verificado |
| **N205 Capturar error de escritura de Mecanización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Destino Mecanizar"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N7 (encadenada) | — | No verificado |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N7 · Registrar error | `SCA2 Error.codigo = a!defaultValue(pv!wrCodigo, "DECISION_ERROR")`<br>`SCA2 Error.estado = "PENDIENTE"` |
| N8 · Registrar error bloqueado | `SCA2 Error.codigo = "DECISION_ERROR"`<br>`SCA2 Error.estado = "BLOQUEADO"`<br>`SCA2 Solicitud.estadoSolicitud = "ERROR_DECISION"` |
| N9 · Write Decidida POPUP_SGO | `SCA2 Solicitud.estadoSolicitud = "DECIDIDA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "DECIDIDA"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Decidir", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"`<br>`SCA2 Error.estado = "RELANZADO"` |
| N10 · Write Decidida DETALLE | `SCA2 Solicitud.estadoSolicitud = "DECIDIDA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "DECIDIDA"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Decidir", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"`<br>`SCA2 Error.estado = "RELANZADO"` |
| N13 · Write Destino Mecanizar | `SCA2 Solicitud.estadoSolicitud = if(left(pv!destinoMecanizar,9)="MECANIZAR","EN_ACCION",if(pv!destinoMecanizar="REDIRECCION_VIDA","PDTE_REDIRECCION_VIDA","DECIDIDA"))`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = pv!destinoMecanizar`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Decidir", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"`<br>`SCA2 Error.estado = "RELANZADO"` |
| N201 · Capturar error de escritura de Detalle | `wrCodigo ← "WRITE_FAIL"` |
| N203 · Capturar error de escritura de SGO | `wrCodigo ← "WRITE_FAIL"` |
| N205 · Capturar error de escritura de Mecanización | `wrCodigo ← "WRITE_FAIL"` |

## SCA2 CMD CompletarAccion {#sca2-cmd-completaraccion}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-1307-8000-65b1-7f0000014e7a` / `64.0` |
| Constante(s) | `SCA2_PM_CMD_COMPLETAR_ACCION` |
| Arranque desde PM | SCA2 CMD MarcarErrorRelanzado N12 (asíncrono) |
| Interfaces (arranques estáticos) | `SCA2_AccionesAdministrativasPrincipal`, `SCA2_AnulacionFueraNormaPrincipal`, `SCA2_ContraAnulacionOpciones`, `SCA2_MecanizacionPrincipal` |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 24, `INITIATOR` × 5 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Start finalizar; usos: N8, N10, N12, N7, N9, N11, N5, N4, N3, N199, N300, N310, N330, N340, N303, N351, N360, N362, N363, N364, N373, N370, N380 |
| `idTarea` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Write AUTORIZACION; usos: N9, N11, N5, N4, N199, N330, N373, N370 |
| `resultado` | Any Type | Parámetro opcional | No expuesto | Consumida por Start finalizar; usos: N8, N11, N6, N5, N13, N14, N199, N200, N301, N302, N300, N310, N312, N330, N340, N303, N350, N351, N360, N373, N370, N371, N380, N384; Asignada por Capturar error documentos; destinos: N312 |
| `sol` | Map | Variable | No expuesto | Consumida por Guardar estado pendiente de finalizar; usos: N7, N9, N11, N5, N330, N340, N303, N360 |
| `wrErr` | Boolean | Variable | No expuesto | Consumida por Registrar error; usos: N199, N200, N202, N204, N206, N208, N341; Asignada por Guardar estado pendiente de finalizar; destinos: N7, N9, N11, N5, N14, N312, N321, N330, N340, N353, N383 |
| `wrErrMsg` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N199; Asignada por Guardar estado pendiente de finalizar; destinos: N7, N9, N11, N5, N14, N312, N321, N330, N340, N353, N383 |
| `wrCodigo` | Text | Variable | No expuesto | Consumida por Write AUTORIZACION; usos: N9, N11, N5, N14, N199, N330, N340; Asignada por Write AUTORIZACION; destinos: N9, N11, N5, N14, N312, N321, N330, N340, N353, N383 |
| `wrNodo` | Text | Variable | No expuesto | Consumida por Write AUTORIZACION; usos: N9, N11, N5, N14, N199, N330, N340; Asignada por Write AUTORIZACION; destinos: N9, N11, N5, N14, N312, N321, N330, N340, N353, N383 |
| `docsResult` | Any Type | Variable | No expuesto | Consumida por ¿Docs GD ok?; usos: N311, N312, N380; Asignada por Subir documentos GD; destinos: N310 |
| `caSuccess` | Boolean | Variable | No expuesto | Consumida por ¿CA ok?; usos: N320; Asignada por Finalizar CA PCA; destinos: N301 |
| `caErr` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199, N320, N321; Asignada por Finalizar CA PCA; destinos: N301 |
| `caBody` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199, N320, N321; Asignada por Finalizar CA PCA; destinos: N301 |
| `relanzado` | Boolean | Parámetro opcional | No expuesto | Consumida por ¿Ya ejecutado?; usos: N4, N13, N330 |
| `autRes` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199, N304; Asignada por Actualizar Autorizacion; destinos: N303 |
| `fsSuccess` | Boolean | Variable | No expuesto | Consumida por ¿Finalizar Solicitud ok?; usos: N352; Asignada por Finalizar Solicitud; destinos: N351 |
| `fsErr` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199, N352, N353; Asignada por Finalizar Solicitud; destinos: N351 |
| `fsBody` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199, N352, N353; Asignada por Finalizar Solicitud; destinos: N351 |
| `imprRes` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199, N361; Asignada por Guardar impresion CA; destinos: N360 |
| `llamadaInicio` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364; Asignada por Finalizar CA PCA; destinos: N301, N302, N351 |
| `llamadaFin` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364; Asignada por Finalizar CA PCA; destinos: N301, N302, N351 |
| `llamadaOk` | Boolean | Variable | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364; Asignada por Finalizar CA PCA; destinos: N301, N302, N351 |
| `llamadaHttp` | Number (Integer) | Variable | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364; Asignada por Finalizar CA PCA; destinos: N301, N302, N351 |
| `llamadaMsg` | Text | Variable | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364; Asignada por Finalizar CA PCA; destinos: N301, N302, N351 |
| `llamadaWrErr` | Boolean | Variable | No expuesto | Asignada por Registrar llamada Finalizar CA PCA; destinos: N362, N363, N364 |
| `ejArgErr` | Boolean | Variable | No expuesto | Consumida por ¿Grabacion argumento fallida?; usos: N372; Asignada por Grabar ejecucion argumento; destinos: N370 |
| `ejArgErrMsg` | Text | Variable | No expuesto | Consumida por Anotar fallo grabacion argumento; usos: N373; Asignada por Grabar ejecucion argumento; destinos: N370 |
| `adjuntoCompraventa` | {urn:com:appian:recordtype:datatype}a2953258-c308-418f-b5b3-1b3fd024ad92 | Variable | No expuesto | Consumida por ¿Guardar compraventa?; usos: N381, N382; Asignada por Preparar adjunto compraventa; destinos: N380 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n3
    n2(["N2 · End"])
    n3["N3 · Cargar solicitud"]
    n3 -->  n4
    n4{"N4 · ¿Ya ejecutado?"}
    %% N4 C1 → N2: and(not(a!defaultValue(pv!relanzado, false)), index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0)
    n4 -->|"C1 · Si"| n2
    n4 -->|"D"| n5
    n5["N5 · Write Tarea"]
    n5 -->  n206
    n6{"N6 · Cancel?"}
    %% N6 C1 → N7: or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5")
    n6 -->|"C1 · Cancelado"| n7
    %% N6 C2 → N9: a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="6"
    n6 -->|"C2 · Autorizacion"| n9
    %% N6 C3 → N310: and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")
    n6 -->|"C3 · Autorizacion aceptada"| n310
    %% N6 C4 → N310: and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{}))))
    n6 -->|"C4 · AccAdm con documentos"| n310
    n6 -->|"D"| n11
    n7["N7 · Guardar estado pendiente de finalizar"]
    n7 -->  n310
    n8["N8 · Start finalizar"]
    n8 -->  n2
    n9["N9 · Write AUTORIZACION"]
    n9 -->  n202
    n10["N10 · Start crearaccion"]
    n10 -->  n2
    n11["N11 · Write Decidir"]
    n11 -->  n204
    n12["N12 · Start decidir"]
    n12 -->  n2
    n13{"N13 · ¿Trazabilidad?"}
    %% N13 C1 → N14: and(not(a!defaultValue(pv!relanzado, false)), a!isNotNullOrEmpty(index(pv!resultado,"operacion",null)))
    n13 -->|"C1 · SI"| n14
    n13 -->|"D"| n6
    n14["N14 · Guardar Trazabilidad"]
    n14 -->  n208
    n199["N199 · Registrar error"]
    n199 -->  n2
    n200{"N200 · ¿Falló la escritura de la transición correcta?"}
    %% N200 C1 → N199: a!defaultValue(pv!wrErr, false)
    n200 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    %% N200 C2 → N11: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))
    n200 -->|"C2 · CA negativa (Decidir → mecanizar)"| n11
    %% N200 C3 → N340: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3")
    n200 -->|"C3 · CA positiva"| n340
    %% N200 C4 → N340: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9")
    n200 -->|"C4 · CA cancelada"| n340
    %% N200 C5 → N11: and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")
    n200 -->|"C5 · Autorizacion aceptada"| n11
    n200 -->|"D"| n8
    n202{"N202 · ¿Falló la escritura de la autorización?"}
    %% N202 C1 → N199: a!defaultValue(pv!wrErr, false)
    n202 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    n202 -->|"D"| n10
    n204{"N204 · ¿Falló la escritura del estado de decisión?"}
    %% N204 C1 → N199: a!defaultValue(pv!wrErr, false)
    n204 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    n204 -->|"D"| n12
    n206{"N206 · ¿Falló la escritura de la tarea?"}
    %% N206 C1 → N199: a!defaultValue(pv!wrErr, false)
    n206 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    n206 -->|"D"| n13
    n208{"N208 · ¿Falló la escritura de la trazabilidad?"}
    %% N208 C1 → N199: a!defaultValue(pv!wrErr, false)
    n208 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    n208 -->|"D"| n6
    n300{"N300 · Llamada cierre?"}
    %% N300 C1 → N330: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!localVariables(local!g: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: pv!idSolicitud),"MSSConsultaGestion",{}),{}), local!ca: reject(fn!isnull, a!forEach(items: local!g, expression: if(tostring(a!defaultValue(index(fv!item,"accionRealizada",""),""))="2", fv!item, null))), local!ult: index(local!ca, length(local!ca), null), and(a!isNotNullOrEmpty(local!ca), left(upper(tostring(a!defaultValue(index(local!ult,"codEstGestion",""),""))),10)="FINALIZADA")))
    n300 -->|"C1 · CA ya finalizada en CORE"| n330
    %% N300 C2 → N301: a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true
    n300 -->|"C2 · Finalizar CA"| n301
    %% N300 C3 → N302: a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion"
    n300 -->|"C3 · Autorizacion"| n302
    n300 -->|"D"| n330
    n301["N301 · Finalizar CA PCA"]
    n301 -->  n362
    n302["N302 · Aceptar Autorizacion"]
    n302 -->  n363
    n303["N303 · Actualizar Autorizacion"]
    n303 -->  n304
    n304{"N304 · ¿Autorizacion ok?"}
    %% N304 C1 → N330: a!defaultValue(index(pv!autRes,"success",null),false)=true
    n304 -->|"C1 · OK"| n330
    n304 -->|"D"| n199
    n310["N310 · Subir documentos GD"]
    n310 -->  n311
    n311{"N311 · ¿Docs GD ok?"}
    %% N311 C1 → N312: not(a!defaultValue(index(pv!docsResult, "success", true), true))
    n311 -->|"C1 · Error"| n312
    n311 -->|"D"| n380
    n312["N312 · Capturar error documentos"]
    n312 -->  n199
    n320{"N320 · ¿CA ok?"}
    %% N320 C1 → N321: or(a!defaultValue(pv!caSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!caBody, ""))) > 0, search("<respuesta>false</respuesta>", tostring(a!defaultValue(pv!caBody, ""))) > 0, a!isNotNullOrEmpty(pv!caErr))
    n320 -->|"C1 · Error"| n321
    n320 -->|"D"| n371
    n321["N321 · Capturar error CA"]
    n321 -->  n199
    n330["N330 · Write Transicion OK"]
    n330 -->  n200
    n340["N340 · Guardar estado finalizado positivo o cancelado"]
    n340 -->  n341
    n341{"N341 · ¿Falló la escritura del estado finalizado positivo o cancelado?"}
    %% N341 C1 → N199: a!defaultValue(pv!wrErr, false)
    n341 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    n341 -->|"D"| n2
    n350{"N350 · ¿CA positiva?"}
    %% N350 C1 → N351: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3")
    n350 -->|"C1 · Sí"| n351
    %% N350 C2 → N351: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9")
    n350 -->|"C2 · CA cancelada (finalizar solicitud)"| n351
    %% N350 C3 → N360: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))
    n350 -->|"C3 · CA negativa (gestion 4)"| n360
    n350 -->|"D"| n330
    n351["N351 · Finalizar Solicitud"]
    n351 -->  n364
    n352{"N352 · ¿Finalizar Solicitud ok?"}
    %% N352 C1 → N353: or(a!defaultValue(pv!fsSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, search("<faultcode>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, a!isNotNullOrEmpty(pv!fsErr))
    n352 -->|"C1 · No"| n353
    n352 -->|"D"| n330
    n353["N353 · Capturar error Finalizar Solicitud"]
    n353 -->  n199
    n360["N360 · Guardar impresion CA"]
    n360 -->  n361
    n361{"N361 · ¿Impresion ok?"}
    %% N361 C1 → N330: tostring(a!defaultValue(index(pv!imprRes,"success",null),false))="true"
    n361 -->|"C1 · OK"| n330
    n361 -->|"D"| n199
    n362["N362 · Registrar llamada Finalizar CA PCA"]
    n362 -->  n320
    n363["N363 · Registrar llamada Aceptar Autorizacion"]
    n363 -->  n303
    n364["N364 · Registrar llamada Finalizar Solicitud"]
    n364 -->  n352
    n370["N370 · Grabar ejecucion argumento"]
    n370 -->  n372
    n371{"N371 · ¿Argumento cerrado?"}
    %% N371 C1 → N370: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","3","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))
    n371 -->|"C1 · Sí"| n370
    n371 -->|"D"| n350
    n372{"N372 · ¿Grabacion argumento fallida?"}
    %% N372 C1 → N373: a!defaultValue(pv!ejArgErr, false)
    n372 -->|"C1 · Sí · a!defaultValue(pv!ejArgErr, false)"| n373
    n372 -->|"D"| n350
    n373["N373 · Anotar fallo grabacion argumento"]
    n373 -->  n350
    n380["N380 · Preparar adjunto compraventa"]
    n380 -->  n381
    n381{"N381 · ¿Guardar compraventa?"}
    %% N381 C1 → N384: a!isNullOrEmpty(pv!adjuntoCompraventa)
    n381 -->|"C1 · Sin cambios · a!isNullOrEmpty(pv!adjuntoCompraventa)"| n384
    %% N381 C2 → N383: or(a!isNullOrEmpty(pv!adjuntoCompraventa['RT:SCA2 Adjunto Compraventa.idSolicitud']), a!isNullOrEmpty(pv!adjuntoCompraventa['RT:SCA2 Adjunto Compraventa.numGestion']))
    n381 -->|"C2 · Falta solicitud o gestión"| n383
    n381 -->|"D"| n382
    n382["N382 · Guardar adjunto compraventa"]
    n382 -->  n384
    n383["N383 · Capturar falta de clave compraventa"]
    n383 -->  n199
    n384{"N384 · Continuar tras documentos"}
    %% N384 C1 → N11: and( and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{})))), not(or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5")), not(and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")) )
    n384 -->|"C1 · AccAdm con documentos (→ Decidir)"| n11
    n384 -->|"D"| n300
```

![Grafo de SCA2 CMD CompletarAccion](img/89-bpm-sca2-cmd-completaraccion.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N3 (encadenada) | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 Cargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `sol` `= rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol` | — | → N4 (encadenada) | Llamadas: `SCA2_cargarSolicitud`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N4 ¿Ya ejecutado?**<br>XOR · `core.4` | — | — | C1 → N2 · Si: `and(not(a!defaultValue(pv!relanzado, false)), index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0)`<br>→ N5 · D (encadenada) | Llamadas: `SCA2_claveIdempotencia`<br>R: `sca2_transicion` | C1 → N2 · Si |
| **N5 Write Tarea**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables( local!idSolicitud: index(index(pv!sol, "estado", null), "id", null), local!resumen: if( and(a!isNotNullOrEmpty(local!idSolicitud), a!isNotNullOrEmpty(pv!idSolicitud), a!isNotNullOrEmpty(pv!idTarea)), 'RT:SCA2 Solicitud'( 'RT:SCA2 Solicitud.id': local!idSolicitud, 'RT:SCA2 Solicitud.estadoTarea': if(a!isNullOrEmpty(index( a!queryRecordType( recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.id'}, filters: a!queryLogicalExpression( operator: "AND", filters: { a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Tarea.id', operator: "<>", value: pv!idTarea), a!queryFilter(field: 'RT:SCA2 Tarea.estado', operator: "=", value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE) } ), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: false ), "data", {} )), cons!SCA2_TXT_ESTADO_TAREA_COMPLETADA, cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE) ), {} ), {'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "COMPLETADA", 'RT:SCA2 Tarea.fechaCierre': now()), if(or(a!isNullOrEmpty(index(pv!resultado,"observaciones",null)), a!isNullOrEmpty(index(index(pv!sol,"datos",null),"id",null))), {}, 'RT:SCA2 Datos Solicitud'('RT:SCA2 Datos Solicitud.id': index(index(pv!sol,"datos",null),"id",null), 'RT:SCA2 Datos Solicitud.fecimpresion': left(tostring(index(pv!resultado,"observaciones",null)), 255))), local!resumen} )`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Tarea", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N206 (encadenada) | R: `sca2_tarea`<br>W: `sca2_datos_solicitud`, `sca2_solicitud`, `sca2_tarea` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N6 Cancel?**<br>XOR · `core.4` | — | — | C1 → N7 · Cancelado: `or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5")`<br>C2 → N9 · Autorizacion: `a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="6"`<br>C3 → N310 · Autorizacion aceptada: `and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")`<br>C4 → N310 · AccAdm con documentos: `and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{}))))`<br>→ N11 · D (encadenada) | — | No verificado |
| **N7 Guardar estado pendiente de finalizar**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "PDTE_FINALIZAR", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.interfazActiva': index(index(pv!sol,"estado",null),"interfazActiva",null), 'RT:SCA2 Solicitud.procesoActivo': index(index(pv!sol,"estado",null),"procesoActivo",null)), rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud)}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N310 (encadenada) | Llamadas: `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`<br>W: `sca2_solicitud` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N8 Start finalizar**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_FINALIZAR`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud`<br>`estadoFinal` `=if(or(tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))="CANCELADO", tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))="9"), "CANCELADA", null())` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N9 Write AUTORIZACION**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.procesoActivo': "AUTORIZACION", 'RT:SCA2 Solicitud.estadoTarea': "PENDIENTE", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "EN_ACCION", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write AUTORIZACION", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N202 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>W: `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N10 Start crearaccion**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_CREAR_ACCION`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N11 Write Decidir**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables(local!clave: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea)), local!prev: index(index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', fields: {'RT:SCA2 Transicion.id'}, filters: a!queryFilter(field: 'RT:SCA2 Transicion.claveIdempotencia', operator: "=", value: local!clave), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)), "data", {}), 1, null), local!idPrevio: index(local!prev, 'RT:SCA2 Transicion.id', null), {'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.id': local!idPrevio, 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "DECIDIR", 'RT:SCA2 Transicion.claveIdempotencia': local!clave, 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), if(a!isNullOrEmpty(index(pv!resultado, "anulaExpertos", null)), {}, a!localVariables(local!ds: index(index(a!queryRecordType(recordType: 'RT:SCA2 Datos Solicitud', fields: {'RT:SCA2 Datos Solicitud.id'}, filters: a!queryFilter(field: 'RT:SCA2 Datos Solicitud.idSolicitud', operator: "=", value: pv!idSolicitud), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)), "data", {}), 1, null), if(a!isNullOrEmpty(local!ds), {}, 'RT:SCA2 Datos Solicitud'('RT:SCA2 Datos Solicitud.id': index(local!ds, 'RT:SCA2 Datos Solicitud.id', null), 'RT:SCA2 Datos Solicitud.mcaanulaexperto': tostring(a!defaultValue(index(pv!resultado, "anulaExpertos", false), false)), 'RT:SCA2 Datos Solicitud.mcaanulatecnico': tostring(a!defaultValue(index(pv!resultado, "anulaTecnicos", false), false))))))})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Decidir", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N204 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>R: `sca2_datos_solicitud`, `sca2_transicion`<br>W: `sca2_datos_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N12 Start decidir**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_DECIDIR`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud`<br>`regla` `="mecanizar"` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N13 ¿Trazabilidad?**<br>XOR · `core.4` | — | — | C1 → N14 · SI: `and(not(a!defaultValue(pv!relanzado, false)), a!isNotNullOrEmpty(index(pv!resultado,"operacion",null)))`<br>→ N6 · D (encadenada) | — | No verificado |
| **N14 Guardar Trazabilidad**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `='RT:SCA2 Trazabilidad Cliente'('RT:SCA2 Trazabilidad Cliente.id': null, 'RT:SCA2 Trazabilidad Cliente.fecha': now(), 'RT:SCA2 Trazabilidad Cliente.sistema': "SCA", 'RT:SCA2 Trazabilidad Cliente.plataforma': "APPIAN", 'RT:SCA2 Trazabilidad Cliente.ip': a!defaultValue(index(pv!resultado,"ipUsuario",null),cons!SCA2_TXT_IP_TRAZABILIDAD), 'RT:SCA2 Trazabilidad Cliente.perfilUsuario': index(pv!resultado,"perfilUsuario",null), 'RT:SCA2 Trazabilidad Cliente.operacion': index(pv!resultado,"operacion",null), 'RT:SCA2 Trazabilidad Cliente.resultadoOperacion': index(pv!resultado,"resultadoOperacion",null), 'RT:SCA2 Trazabilidad Cliente.cliente': index(pv!resultado,"cliente",null), 'RT:SCA2 Trazabilidad Cliente.poliza': index(pv!resultado,"poliza",null), 'RT:SCA2 Trazabilidad Cliente.tipoPersona': index(pv!resultado,"tipoPersona",null))`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Guardar Trazabilidad", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N208 (encadenada) | W: `sca2_trazabilidad_cliente` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N199 Registrar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables( local!autFail: and(not(a!defaultValue(pv!wrErr, false)), a!isNotNullOrEmpty(pv!autRes), a!defaultValue(index(pv!autRes,"success",null),false) <> true), local!imprFail: and(not(a!defaultValue(pv!wrErr, false)), not(local!autFail), a!isNotNullOrEmpty(pv!imprRes), tostring(a!defaultValue(index(pv!imprRes,"success",null),false)) <> "true"), local!errNodo: if(local!autFail, "Actualizar Autorizacion", if(local!imprFail, "Guardar impresion CA", pv!wrNodo)), local!errCodigo: if(local!autFail, "AUT_GUARDAR_FAIL", if(local!imprFail, "IMPR_GUARDAR_FAIL", pv!wrCodigo)), local!errMsg: if(local!autFail, a!defaultValue(tostring(index(index(pv!autRes,"error",null),"faultString",null)), "Error guardando la autorizacion (guardarAutorizacion)"), if(local!imprFail, a!defaultValue(tostring(index(pv!imprRes,"error",null)), "Error guardando la impresion de la contra anulacion (IGenerarContraAnul.guardarImpr)"), pv!wrErrMsg)), if(a!isNotNullOrEmpty(pv!idTarea), {'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: index(split(pp!name, " - "), 1, pp!name), nodo: local!errNodo, codigo: local!errCodigo), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': index(split(pp!name, " - "), 1, pp!name), 'RT:SCA2 Error.nodo': local!errNodo, 'RT:SCA2 Error.codigo': local!errCodigo, 'RT:SCA2 Error.mensaje': local!errMsg, 'RT:SCA2 Error.payload': a!toJson(a!map(nodo: local!errNodo, idTarea: pv!idTarea, resultado: pv!resultado, finalizarCAPca: index(pv!resultado, "finalizarCAPca", null), estadoFinalizar: index(pv!resultado, "estadoFinalizar", null), mcaEstadoFinal: index(pv!resultado, "mcaEstadoFinal", null), operacion: index(pv!resultado, "operacion", null), respuesta: tostring(a!defaultValue(pv!caBody, "")), errorIntegracion: tostring(a!defaultValue(pv!caErr, "")), respuestaFinalizarSolicitud: tostring(a!defaultValue(pv!fsBody, "")), errorFinalizarSolicitud: tostring(a!defaultValue(pv!fsErr, "")))), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: index(split(pp!name, " - "), 1, pp!name), nodo: local!errNodo, codigo: local!errCodigo), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now()), 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.fechaCierre': null)}, {'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: index(split(pp!name, " - "), 1, pp!name), nodo: local!errNodo, codigo: local!errCodigo), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': index(split(pp!name, " - "), 1, pp!name), 'RT:SCA2 Error.nodo': local!errNodo, 'RT:SCA2 Error.codigo': local!errCodigo, 'RT:SCA2 Error.mensaje': local!errMsg, 'RT:SCA2 Error.payload': a!toJson(a!map(nodo: local!errNodo, idTarea: pv!idTarea, resultado: pv!resultado, finalizarCAPca: index(pv!resultado, "finalizarCAPca", null), estadoFinalizar: index(pv!resultado, "estadoFinalizar", null), mcaEstadoFinal: index(pv!resultado, "mcaEstadoFinal", null), operacion: index(pv!resultado, "operacion", null), respuesta: tostring(a!defaultValue(pv!caBody, "")), errorIntegracion: tostring(a!defaultValue(pv!caErr, "")), respuestaFinalizarSolicitud: tostring(a!defaultValue(pv!fsBody, "")), errorFinalizarSolicitud: tostring(a!defaultValue(pv!fsErr, "")))), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: index(split(pp!name, " - "), 1, pp!name), nodo: local!errNodo, codigo: local!errCodigo), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now())}) )`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 (encadenada) | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error`, `sca2_tarea` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N200 ¿Falló la escritura de la transición correcta?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>C2 → N11 · CA negativa (Decidir → mecanizar): `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))`<br>C3 → N340 · CA positiva: `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3")`<br>C4 → N340 · CA cancelada: `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9")`<br>C5 → N11 · Autorizacion aceptada: `and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")`<br>→ N8 · D (encadenada) | — | No verificado |
| **N202 ¿Falló la escritura de la autorización?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N10 · D (encadenada) | — | No verificado |
| **N204 ¿Falló la escritura del estado de decisión?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N12 · D (encadenada) | — | No verificado |
| **N206 ¿Falló la escritura de la tarea?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N13 · D (encadenada) | — | No verificado |
| **N208 ¿Falló la escritura de la trazabilidad?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N6 · D (encadenada) | — | No verificado |
| **N300 Llamada cierre?**<br>XOR · `core.4` | — | — | C1 → N330 · CA ya finalizada en CORE: `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!localVariables(local!g: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: pv!idSolicitud),"MSSConsultaGestion",{}),{}), local!ca: reject(fn!isnull, a!forEach(items: local!g, expression: if(tostring(a!defaultValue(index(fv!item,"accionRealizada",""),""))="2", fv!item, null))), local!ult: index(local!ca, length(local!ca), null), and(a!isNotNullOrEmpty(local!ca), left(upper(tostring(a!defaultValue(index(local!ult,"codEstGestion",""),""))),10)="FINALIZADA")))`<br>C2 → N301 · Finalizar CA: `a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true`<br>C3 → N302 · Autorizacion: `a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion"`<br>→ N330 · D (encadenada) | Llamadas: `SCA2_consultaGestion`<br>Integraciones: `SCA2_consultaGestionIntegracion` | No verificado |
| **N301 Finalizar CA PCA**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `38e21b61-4811-4bfe-a514-65a5b55ec3b0`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IContraAnularPCA"`<br>`consulta` `='type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}finalizarContraAnulPca'(MSEFinalizarContraAnulPca: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}finalizarContraAnulDTO'(mcaEstadoFinal: index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"mcaEstadoFinal",null), nivelIntervencion: index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"nivelIntervencion",null), codSolicitud: index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"codSolicitud",null), infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(nuuma: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"nuuma",null), codCiaUsuario: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"codCiaUsuario",null), codPerfil: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"codPerfil",null), codSubPerfil: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"codSubPerfil",null))))`<br>`inicioLlamada` `=now()` | `Success` → `caSuccess`<br>`Result` (sin destino expuesto)<br>`Error` → `caErr`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Result.body` → `caBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N362 (encadenada) | Integraciones: `SCA2_finalizarContraAnulPcaIntegracion` | `Success` → `caSuccess`<br>`Error` → `caErr` |
| **N302 Aceptar Autorizacion**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `8b3152ca-5fdb-4fd6-9225-6e6a56f0355f`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGestionarAutorizacionesPCA"`<br>`consulta` `='type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}aceptarAutorizacion'(MSEAceptarAutorizacion: index(pv!resultado,"mSEAceptarAutorizacion",null))`<br>`inicioLlamada` `=now()` | `Success` (sin destino expuesto)<br>`Result` (sin destino expuesto)<br>`Error` (sin destino expuesto)<br>`ConnectedSystem` (sin destino expuesto)<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N363 (encadenada) | Integraciones: `SCA2_aceptarAutorizacionIntegracion` | `Success` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N303 Actualizar Autorizacion**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `if(a!defaultValue(index(pv!resultado, "autorizacionGuardada", null), false), a!map(success: true, omitida: true), rule!SCA2_guardarAutorizacion(mseGuardarAutorizacionDTO: a!localVariables(local!r: pv!resultado, local!iu: a!defaultValue(index(index(local!r,"mSEAceptarAutorizacion",null),"infoUsuario",null), a!map()), a!map(codSolicitud: pv!idSolicitud, codPca: null, descPca: null, mcaAutorizada: a!defaultValue(index(local!r,"mcaEstadoFinal",null),"S"), nivelIntervencion: tostring(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null),1)), numSgo: null, fecAnulAutorizada: index(local!r,"fechaAutorizada",null), infoUsuario: a!map(codCiaUsuario: index(local!iu,"codCiaUsuario",null), nuuma: index(local!iu,"nuuma",null), codPerfil: index(local!iu,"codPerfil",null), codSubPerfil: index(local!iu,"codSubPerfil",null)), codEstado: a!defaultValue(index(local!r,"codEstado",null),"2"), codGestion: index(local!r,"codGestion",null), tipoAutorizacion: index(local!r,"tipoAutorizacion",null)))))` → `autRes` | → N304 (encadenada) | Llamadas: `SCA2_guardarAutorizacion`<br>Integraciones: `SCA2_guardarAutorizacionIntegracion` | No verificado |
| **N304 ¿Autorizacion ok?**<br>XOR · `core.4` | — | — | C1 → N330 · OK: `a!defaultValue(index(pv!autRes,"success",null),false)=true`<br>→ N199 · D (encadenada) | — | No verificado |
| **N310 Subir documentos GD**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_subirDocumentosGD(codSolicitud: pv!idSolicitud, listaNombreDocs: index(pv!resultado, "listaNombreDocs", {}), tipoGestion: index(pv!resultado, "tipoGestion", null), nuuma: index(pv!resultado, "nuuma", null))` → `docsResult` | → N311 (encadenada) | Llamadas: `SCA2_subirDocumentosGD`<br>Integraciones: `SCA2_searchDocumentosIntegracion`, `SCA2_consultarDocumentosIntegracion`, `SCA2_modificarCrearDocumentosAdminIntegracion`, `SCA2_modificarCrearDocumentoDniIntegracion`, `SCA2_modificarCrearDocumentoCartaIntegracion`, `SCA2_altaDocumentoIntegracion`<br>Expansión no verificada: `CMP_existeObjeto` | No verificado |
| **N311 ¿Docs GD ok?**<br>XOR · `core.4` | — | — | C1 → N312 · Error: `not(a!defaultValue(index(pv!docsResult, "success", true), true))`<br>→ N380 · D (encadenada) | — | C1 → N312 · Error |
| **N312 Capturar error documentos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Subir documentos GD"` → `wrNodo`<br>`"DOC_GD_FAIL"` → `wrCodigo`<br>`a!defaultValue(tostring(property(pv!docsResult, "mensaje", null)), "Error subiendo documentos")` → `wrErrMsg`<br>`true` → `wrErr`<br>`a!update(pv!resultado, "listaNombreDocs", a!forEach(items: a!defaultValue(index(pv!resultado, "listaNombreDocs", {}), {}), expression: a!localVariables(local!partes: split(tostring(fv!item), "_"), local!res: index(index(pv!docsResult, "resultados", {}), where(a!forEach(a!defaultValue(index(pv!docsResult, "resultados", {}), {}), tostring(index(fv!item, "idDoc", "")) & "_" & tostring(index(fv!item, "tipoDocumento", "")) = index(local!partes, 1, "") & "_" & index(local!partes, 2, "")), true), {}), local!ref: index(local!res, 1, "idReferencia", null), if(and(length(local!partes) = 2, a!isNotNullOrEmpty(local!ref), not(a!defaultValue(index(local!res, 1, "omitido", false), false))), tostring(fv!item) & "_" & tostring(local!ref), fv!item))))` → `resultado` | → N199 (encadenada) | — | No verificado |
| **N320 ¿CA ok?**<br>XOR · `core.4` | — | — | C1 → N321 · Error: `or(a!defaultValue(pv!caSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!caBody, ""))) > 0, search("<respuesta>false</respuesta>", tostring(a!defaultValue(pv!caBody, ""))) > 0, a!isNotNullOrEmpty(pv!caErr))`<br>→ N371 · D (encadenada) | — | C1 → N321 · Error |
| **N321 Capturar error CA**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Finalizar CA PCA"` → `wrNodo`<br>`"FINALIZAR_CA_ERROR"` → `wrCodigo`<br>`if(a!isNotNullOrEmpty(pv!caErr), a!defaultValue(tostring(index(pv!caErr, "message", null)), tostring(pv!caErr)), if(search("<faultstring>", tostring(a!defaultValue(pv!caBody, ""))) > 0, index(split(index(split(tostring(pv!caBody), "<faultstring>"), 2, ""), "</faultstring>"), 1, ""), if(search("<respuesta>false</respuesta>", tostring(a!defaultValue(pv!caBody, ""))) > 0, "IContraAnularPCA ha devuelto respuesta=false", "IContraAnularPCA no ha devuelto éxito")))` → `wrErrMsg`<br>`true` → `wrErr` | → N199 (encadenada) | — | No verificado |
| **N330 Write Transicion OK**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables(local!clave: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea) & if(a!defaultValue(pv!relanzado, false), "-R" & pp!id, "")), local!prev: index(index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', fields: {'RT:SCA2 Transicion.id'}, filters: a!queryFilter(field: 'RT:SCA2 Transicion.claveIdempotencia', operator: "=", value: local!clave), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)), "data", {}), 1, null), local!idPrevio: index(local!prev, 'RT:SCA2 Transicion.id', null), {'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.id': local!idPrevio, 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': if(and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3"),"FINALIZADA_POSITIVO",if(and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9"),"CANCELADA","PDTE_FINALIZAR")), 'RT:SCA2 Transicion.claveIdempotencia': local!clave, 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Transicion OK", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N200 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>R: `sca2_transicion`<br>W: `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N340 Guardar estado finalizado positivo o cancelado**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': if(tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))="9","CANCELADA","FINALIZADA_POSITIVO"), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 2, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.interfazActiva': "FIN", 'RT:SCA2 Solicitud.estadoTarea': "COMPLETADA", 'RT:SCA2 Solicitud.procesoActivo': null()), rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud)}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write FINALIZADA_POSITIVO", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N341 (encadenada) | Llamadas: `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`<br>W: `sca2_solicitud` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N341 ¿Falló la escritura del estado finalizado positivo o cancelado?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D (encadenada) | — | No verificado |
| **N350 ¿CA positiva?**<br>XOR · `core.4` | — | — | C1 → N351 · Sí: `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3")`<br>C2 → N351 · CA cancelada (finalizar solicitud): `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9")`<br>C3 → N360 · CA negativa (gestion 4): `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))`<br>→ N330 · D (encadenada) | — | No verificado |
| **N351 Finalizar Solicitud**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `71a92ce6-69ef-4731-b519-358a052e6996`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGenerarContraAnul"`<br>`consulta` `='type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}finalizarSolicitud'(MSEFinalizarSolicitud: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mseFinalizarSolicitudDTO'(idSolicitud: pv!idSolicitud, infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(codCiaUsuario: "", nuuma: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"nuuma",null), codPerfil: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"codPerfil",null), codSubPerfil: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"codSubPerfil",null))))`<br>`inicioLlamada` `=now()` | `Success` → `fsSuccess`<br>`Result` (sin destino expuesto)<br>`Error` → `fsErr`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Result.body` → `fsBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N364 (encadenada) | Integraciones: `SCA2_finalizarSolicitudIntegracion` | `Success` → `fsSuccess`<br>`Error` → `fsErr` |
| **N352 ¿Finalizar Solicitud ok?**<br>XOR · `core.4` | — | — | C1 → N353 · No: `or(a!defaultValue(pv!fsSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, search("<faultcode>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, a!isNotNullOrEmpty(pv!fsErr))`<br>→ N330 · D (encadenada) | — | No verificado |
| **N353 Capturar error Finalizar Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Finalizar Solicitud"` → `wrNodo`<br>`"FINALIZAR_SOLICITUD_ERROR"` → `wrCodigo`<br>`if(a!isNotNullOrEmpty(pv!fsErr), a!defaultValue(tostring(index(pv!fsErr, "message", null)), tostring(pv!fsErr)), if(search("<faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, index(split(index(split(tostring(pv!fsBody), "<faultstring>"), 2, ""), "</faultstring>"), 1, ""), "IGenerarContraAnul.finalizarSolicitud no ha devuelto éxito"))` → `wrErrMsg`<br>`true` → `wrErr` | → N199 (encadenada) | — | No verificado |
| **N360 Guardar impresion CA**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `a!localVariables(local!gestCore: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: tostring(pv!idSolicitud)), "MSSConsultaGestion", {}), {}), local!imprCore: reject(fn!isnull, a!forEach(items: local!gestCore, expression: if(tostring(a!defaultValue(index(fv!item, "accionRealizada", ""), "")) = "4", fv!item, null))), local!docsCore: a!defaultValue(index(index(rule!SCA2_consultarDocumentos(codSolicitud: tointeger(pv!idSolicitud)), "MSSConsultarDocumentos", null), "listaDocumentos", {}), {}), local!yaGuardada: and(a!isNotNullOrEmpty(local!imprCore), a!isNotNullOrEmpty(local!docsCore)), if(local!yaGuardada, a!map(success: true, omitida: true, numGestionImpr: tostring(a!defaultValue(index(index(local!imprCore, length(local!imprCore), null), "numGestion", null), "")), numDocumentos: length(local!docsCore), idDocumento: tostring(a!defaultValue(index(index(local!docsCore, length(local!docsCore), null), "idDocumento", null), "")), body: "Impresión omitida: ya existe gestión CORE 4 y documento persistido", error: null), a!localVariables(local!perf: a!defaultValue(index(pv!sol,"datosPerfilesPca",null), a!map()), local!mse: a!defaultValue(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null), a!map()), local!iu: a!defaultValue(index(local!mse,"infoUsuario",null), a!map()), local!codCia: tointeger(a!defaultValue(index(local!iu,"codCiaUsuario",null), a!defaultValue(index(local!perf,"codcompania",null), 41))), local!nuuma: a!defaultValue(index(local!iu,"nuuma",null), a!defaultValue(index(pv!resultado,"nuuma",null), index(local!perf,"nuuma",null))), local!codPerfil: a!defaultValue(index(local!iu,"codPerfil",null), index(local!perf,"codperfil",null)), local!codSubPerfil: a!defaultValue(index(local!iu,"codSubPerfil",null), index(local!perf,"codsubperfil",null)), local!nivel: tostring(a!defaultValue(index(local!mse,"nivelIntervencion",null), a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))), local!mcaFJ: a!defaultValue(index(pv!resultado,"mcaFisicoJuridico",null), "F"), local!consulta: index(rule!SCA2_consultaImpr(codCia: local!codCia, nuuma: local!nuuma, codPerfil: local!codPerfil, codSubPerfil: local!codSubPerfil, codSolicitud: pv!idSolicitud, mcaFisicoJuridico: local!mcaFJ), "MSSConsultaImpr", null), local!codPlantilla: tostring(a!defaultValue(index(index(index(local!consulta,"listadoPlantillaDTO",null),1,null),"codPlantilla",null), "1")), local!res: rule!SCA2_guardarImprIntegracion(host: cons!SCAC_VAL_HOST_CORE7, endpoint: "PCA_CORECFSA_HTTPRouter/IGenerarContraAnul", consulta: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}guardarImpr'(MSEGuardarImpr: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}guardarImpresionDTO'(codPlantilla: local!codPlantilla, codSolicitud: pv!idSolicitud, nivelIntervencion: local!nivel, infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(codCiaUsuario: local!codCia, nuuma: local!nuuma, codPerfil: local!codPerfil, codSubPerfil: local!codSubPerfil)))), local!body: tostring(a!defaultValue(index(index(local!res,"result",null),"body",null), "")), local!yaImpresa: or(search("<codigo>4115</codigo>", local!body)>0, search("ya tiene una impresion", local!body)>0), local!ok: or(and(tostring(a!defaultValue(index(local!res,"success",null),false))="true", search("<faultstring>", local!body)=0, search("<respuesta>false</respuesta>", local!body)=0), local!yaImpresa), local!msgCore: if(search("<msg>", local!body)>0, index(split(index(split(local!body,"<msg>"),2,""),"</msg>"),1,""), if(search("<faultstring>", local!body)>0, index(split(index(split(local!body,"<faultstring>"),2,""),"</faultstring>"),1,""), "")), a!map(success: local!ok, omitida: local!yaImpresa, codPlantilla: local!codPlantilla, nivelIntervencion: local!nivel, nuuma: local!nuuma, body: left(local!body, 4000), error: if(local!ok, null, if(a!isNotNullOrEmpty(local!msgCore), local!msgCore, if(a!isNotNullOrEmpty(index(local!res,"error",null)), tostring(a!defaultValue(index(index(local!res,"error",null),"message",null), index(local!res,"error",null))), "IGenerarContraAnul.guardarImpr no ha devuelto éxito")))))))` → `imprRes` | → N361 (encadenada) | Llamadas: `SCA2_consultaGestion`, `SCA2_consultaImpr`, `SCA2_consultarDocumentos`, `SCA2_guardarImprIntegracion`<br>Integraciones: `SCA2_guardarImprIntegracion`, `SCA2_searchDocumentosIntegracion`, `SCA2_consultarDocumentosIntegracion`, `SCA2_consultaImprIntegracion`, `SCA2_consultaGestionIntegracion` | No verificado |
| **N361 ¿Impresion ok?**<br>XOR · `core.4` | — | — | C1 → N330 · OK: `tostring(a!defaultValue(index(pv!imprRes,"success",null),false))="true"`<br>→ N199 · D (encadenada) | — | No verificado |
| **N362 Registrar llamada Finalizar CA PCA**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Llamada Servicio.nodo': "Finalizar CA PCA", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_finalizarContraAnulPcaIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N320 (encadenada) | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N363 Registrar llamada Aceptar Autorizacion**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Llamada Servicio.nodo': "Aceptar Autorizacion", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_aceptarAutorizacionIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N303 (encadenada) | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N364 Registrar llamada Finalizar Solicitud**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Llamada Servicio.nodo': "Finalizar Solicitud", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_finalizarSolicitudIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N352 (encadenada) | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N370 Grabar ejecucion argumento**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `INITIATOR` | `Records` `=a!localVariables(local!ea: index(pv!resultado, "ejecucionArgumento", null), local!ef: tostring(a!defaultValue(index(pv!resultado, "estadoFinalizar", null), "")), local!cod: tostring(index(local!ea, "codTipoArgumento", null)), local!reg: if(a!isNullOrEmpty(local!cod), null, index(index(a!queryRecordType(recordType: 'RT:SCA2 Cat Tipo Argumento', fields: {'RT:SCA2 Cat Tipo Argumento.regateable'}, filters: a!queryFilter(field: 'RT:SCA2 Cat Tipo Argumento.codTpArg', operator: "=", value: local!cod), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)), "data", {}), 1, null)), local!eco: upper(tostring(index(local!ea, "argumentoEconomico", null))), {'RT:SCA2 Ejecucion Argumento'('RT:SCA2 Ejecucion Argumento.idSolicitud': pv!idSolicitud, 'RT:SCA2 Ejecucion Argumento.idTarea': pv!idTarea, 'RT:SCA2 Ejecucion Argumento.numPoliza': tostring(index(pv!resultado, "poliza", null)), 'RT:SCA2 Ejecucion Argumento.lineaNegocio': tointeger(index(local!ea, "lineaNegocio", null)), 'RT:SCA2 Ejecucion Argumento.codTpArg': local!cod, 'RT:SCA2 Ejecucion Argumento.descArg': left(tostring(index(local!ea, "descTipoArgumento", null)), 100), 'RT:SCA2 Ejecucion Argumento.codIdCampana': left(tostring(index(local!ea, "codIdCampana", null)), 30), 'RT:SCA2 Ejecucion Argumento.resultado': if(local!ef = "3", "POSITIVO", "NEGATIVO"), 'RT:SCA2 Ejecucion Argumento.mcaEstadoFinal': local!ef, 'RT:SCA2 Ejecucion Argumento.mcaEconomico': if(a!isNullOrEmpty(local!eco), null, if(contains({"S", "1", "TRUE"}, local!eco), "S", "N")), 'RT:SCA2 Ejecucion Argumento.mcaRegateable': index(local!reg, 'RT:SCA2 Cat Tipo Argumento.regateable', null), 'RT:SCA2 Ejecucion Argumento.numTreboles': if(local!ef = "3", tointeger(index(local!ea, "numBonAplic", null)), null), 'RT:SCA2 Ejecucion Argumento.perfilUsuario': tostring(index(local!ea, "codPerfil", null)), 'RT:SCA2 Ejecucion Argumento.usuario': tostring(pp!initiator), 'RT:SCA2 Ejecucion Argumento.fecha': now())})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `ejArgErr`<br>`Error` → `ejArgErrMsg` | → N372 (encadenada) | R: `sca2_cat_tipo_argumento`<br>W: `sca2_ejecucion_argumento` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `ejArgErr`<br>`Error` → `ejArgErrMsg` |
| **N371 ¿Argumento cerrado?**<br>XOR · `core.4` | — | — | C1 → N370 · Sí: `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","3","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))`<br>→ N350 · D (encadenada) | — | No verificado |
| **N372 ¿Grabacion argumento fallida?**<br>XOR · `core.4` | — | — | C1 → N373 · Sí: `a!defaultValue(pv!ejArgErr, false)`<br>→ N350 · D (encadenada) | — | No verificado |
| **N373 Anotar fallo grabacion argumento**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `INITIATOR` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': index(split(pp!name, " - "), 1, pp!name), 'RT:SCA2 Error.nodo': "Grabar ejecucion argumento", 'RT:SCA2 Error.codigo': "EJEC_ARG_FAIL", 'RT:SCA2 Error.mensaje': "No se pudo grabar la ejecucion del argumento (Cuadro de Gestion); el cierre siguio igual: " & a!defaultValue(pv!ejArgErrMsg, ""), 'RT:SCA2 Error.payload': a!toJson(a!map(idTarea: pv!idTarea, estadoFinalizar: index(pv!resultado, "estadoFinalizar", null), ejecucionArgumento: index(pv!resultado, "ejecucionArgumento", null))), 'RT:SCA2 Error.intentos': 1, 'RT:SCA2 Error.estado': "DESCARTADO", 'RT:SCA2 Error.fechaCreacion': now(), 'RT:SCA2 Error.fechaResolucion': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N350 (encadenada) | W: `sca2_error` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N380 Preparar adjunto compraventa**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_prepararAdjuntoCompraventa(idSolicitud: pv!idSolicitud, resultado: pv!resultado, docsResult: pv!docsResult, fechaEntrega: today())` → `adjuntoCompraventa` | → N381 (encadenada) | Llamadas: `SCA2_prepararAdjuntoCompraventa`<br>R: `sca2_adjunto_compraventa` | No verificado |
| **N381 ¿Guardar compraventa?**<br>XOR · `core.4` | — | — | C1 → N384 · Sin cambios: `a!isNullOrEmpty(pv!adjuntoCompraventa)`<br>C2 → N383 · Falta solicitud o gestión: `or(a!isNullOrEmpty(pv!adjuntoCompraventa['RT:SCA2 Adjunto Compraventa.idSolicitud']), a!isNullOrEmpty(pv!adjuntoCompraventa['RT:SCA2 Adjunto Compraventa.numGestion']))`<br>→ N382 · D (encadenada) | — | No verificado |
| **N382 Guardar adjunto compraventa**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={pv!adjuntoCompraventa}`<br>`PauseOnError` `1`<br>`RecordType` `='RT:SCA2 Adjunto Compraventa'`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N384 (encadenada) | W: `sca2_adjunto_compraventa` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N383 Capturar falta de clave compraventa**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Guardar adjunto compraventa"` → `wrNodo`<br>`"ADJUNTO_SIN_CLAVE"` → `wrCodigo`<br>`"Falta la solicitud o el número de gestión para guardar la compraventa"` → `wrErrMsg`<br>`true()` → `wrErr` | → N199 (encadenada) | — | No verificado |
| **N384 Continuar tras documentos**<br>XOR · `core.4` | — | — | C1 → N11 · AccAdm con documentos (→ Decidir): `and( and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{})))), not(or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5")), not(and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")) )`<br>→ N300 · D (encadenada) | — | No verificado |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N5 · Write Tarea | `SCA2 Solicitud.estadoTarea = if(a!isNullOrEmpty(index( a!queryRecordType( recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.id'}, filters: a!queryLogicalExpression( operator: "AND", filters: { a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Tarea.id', operator: "<>", value: pv!idTarea), a!queryFilter(field: 'RT:SCA2 Tarea.estado', operator: "=", value: cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE) } ), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: false ), "data", {} )), cons!SCA2_TXT_ESTADO_TAREA_COMPLETADA, cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE)`<br>`SCA2 Tarea.estado = "COMPLETADA"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N7 · Guardar estado pendiente de finalizar | `SCA2 Solicitud.estadoSolicitud = "PDTE_FINALIZAR"` |
| N9 · Write AUTORIZACION | `SCA2 Solicitud.estadoTarea = "PENDIENTE"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "EN_ACCION"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea))`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N11 · Write Decidir | `SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "DECIDIR"`<br>`SCA2 Transicion.claveIdempotencia = local!clave`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N14 · Guardar Trazabilidad | `wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N199 · Registrar error | `SCA2 Error.codigo = local!errCodigo`<br>`SCA2 Error.estado = "PENDIENTE"`<br>`SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Error.codigo = local!errCodigo`<br>`SCA2 Error.estado = "PENDIENTE"` |
| N312 · Capturar error documentos | `wrCodigo ← "DOC_GD_FAIL"` |
| N321 · Capturar error CA | `wrCodigo ← "FINALIZAR_CA_ERROR"` |
| N330 · Write Transicion OK | `SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = if(and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3"),"FINALIZADA_POSITIVO",if(and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9"),"CANCELADA","PDTE_FINALIZAR"))`<br>`SCA2 Transicion.claveIdempotencia = local!clave`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N340 · Guardar estado finalizado positivo o cancelado | `SCA2 Solicitud.estadoSolicitud = if(tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))="9","CANCELADA","FINALIZADA_POSITIVO")`<br>`SCA2 Solicitud.estadoTarea = "COMPLETADA"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N353 · Capturar error Finalizar Solicitud | `wrCodigo ← "FINALIZAR_SOLICITUD_ERROR"` |
| N362 · Registrar llamada Finalizar CA PCA | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |
| N363 · Registrar llamada Aceptar Autorizacion | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |
| N364 · Registrar llamada Finalizar Solicitud | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |
| N370 · Grabar ejecucion argumento | `SCA2 Ejecucion Argumento.resultado = if(local!ef = "3", "POSITIVO", "NEGATIVO")` |
| N373 · Anotar fallo grabacion argumento | `SCA2 Error.codigo = "EJEC_ARG_FAIL"`<br>`SCA2 Error.estado = "DESCARTADO"` |
| N383 · Capturar falta de clave compraventa | `wrCodigo ← "ADJUNTO_SIN_CLAVE"` |

## SCA2 CMD Finalizar {#sca2-cmd-finalizar}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-1309-8000-65b3-7f0000014e7a` / `26.0` |
| Constante(s) | `SCA2_PM_CMD_FINALIZAR` |
| Arranque desde PM | SCA2 CMD CrearAccion N14 (síncrono); SCA2 CMD Decidir N15 (síncrono); SCA2 CMD CompletarAccion N8 (síncrono); SCA2 CMD MarcarErrorRelanzado N13 (asíncrono); SCA2 CMD CompletarAccion Designer Candid N8 (síncrono) |
| Interfaces (arranques estáticos) | `SCA2_MantenimientoPendientesAutorizar` |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 11 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `err` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N9; Asignada por Finalizar Solicitud; destinos: N5 |
| `idGestionCalc` | Any Type | Variable | No expuesto | Consumida por idGestionSGC?; usos: N7, N203, N204; Asignada por Cargar solicitud; destinos: N3 |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Registrar error; usos: N9, N8, N5, N4, N3, N13, N202, N14, N15, N17, N204 |
| `resultBody` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N9; Asignada por Finalizar Solicitud; destinos: N5 |
| `sol` | Map | Variable | No expuesto | Consumida por Registrar error; usos: N9, N8, N5, N4, N13, N14, N204 |
| `successPca` | Boolean | Variable | No expuesto | Consumida por ¿Se finalizó la solicitud?; usos: N6, N203, N204; Asignada por Finalizar Solicitud; destinos: N5 |
| `wrErr` | Boolean | Variable | No expuesto | Consumida por ¿Falló la escritura del estado finalizado?; usos: N200; Asignada por Write FINALIZADA; destinos: N8 |
| `wrErrMsg` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N9; Asignada por Write FINALIZADA; destinos: N8, N12 |
| `wrCodigo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N9, N203; Asignada por Capturar error escritura; destinos: N201, N12 |
| `wrNodo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N9, N203; Asignada por Capturar error escritura; destinos: N201, N12 |
| `estadoFinal` | Text | Parámetro opcional | No expuesto | Consumida por Write FINALIZADA; usos: N8, N14, N204 |
| `sgcFinRes` | Any Type | Variable | No expuesto | Consumida por Success SGC?; usos: N11, N12, N203, N204; Asignada por Finalizar gestión SGC; destinos: N13 |
| `llamadaInicio` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada Finalizar Solicitud; usos: N202; Asignada por Finalizar Solicitud; destinos: N5 |
| `llamadaFin` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada Finalizar Solicitud; usos: N202; Asignada por Finalizar Solicitud; destinos: N5 |
| `llamadaOk` | Boolean | Variable | No expuesto | Consumida por Registrar llamada Finalizar Solicitud; usos: N202; Asignada por Finalizar Solicitud; destinos: N5 |
| `llamadaHttp` | Number (Integer) | Variable | No expuesto | Consumida por Registrar llamada Finalizar Solicitud; usos: N202; Asignada por Finalizar Solicitud; destinos: N5 |
| `llamadaMsg` | Text | Variable | No expuesto | Consumida por Registrar llamada Finalizar Solicitud; usos: N202; Asignada por Finalizar Solicitud; destinos: N5 |
| `llamadaWrErr` | Boolean | Variable | No expuesto | Asignada por Registrar llamada Finalizar Solicitud; destinos: N202 |
| `mecNseRes` | Any Type | Variable | No expuesto | Consumida por ¿Esperar respuesta NSE? (R44-A); usos: N15, N17; Asignada por Actualizar mecanización NSE (R44-A); destinos: N14 |
| `contadorNse` | Number (Integer) | Variable | No expuesto | Consumida por Actualizar mecanización NSE (R44-A); usos: N14, N15, N17; Asignada por Actualizar mecanización NSE (R44-A); destinos: N14 |
| `falloRegistroFin` | Boolean | Variable | No expuesto | Consumida por ¿Se puede recuperar la escritura local?; usos: N203; Asignada por Registrar error; destinos: N9 |
| `erroresRegistroFin` | {urn:com:appian:recordtype:datatype}d7111f93-55f3-4b43-b921-aedadd2af7c3 [lista] | Variable | No expuesto | Consumida por ¿Se puede recuperar la escritura local?; usos: N203, N204; Asignada por Registrar error; destinos: N9 |
| `errorCapturaFin` | Text | Variable | No expuesto | Asignada por Registrar recuperación local confirmada; destinos: N204 |
| `resultadoCapturaFin` | Text | Variable | No expuesto | Asignada por Registrar recuperación local confirmada; destinos: N204 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n3
    n2(["N2 · End"])
    n3["N3 · Cargar solicitud"]
    n3 -->  n4
    n4{"N4 · ¿Ya ejecutado?"}
    %% N4 C1 → N2: index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Finalizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0
    n4 -->|"C1 · Si"| n2
    n4 -->|"D · Otro"| n14
    n5["N5 · Finalizar Solicitud"]
    n5 -->  n202
    n6{"N6 · ¿Se finalizó la solicitud?"}
    %% N6 C1 → N9: pv!successPca<>true
    n6 -->|"C1 · Error · pv!successPca#60;#62;true"| n9
    n6 -->|"D · Otro"| n7
    n7{"N7 · idGestionSGC?"}
    %% N7 C1 → N8: or(a!isNullOrEmpty(pv!idGestionCalc), pv!idGestionCalc="0")
    n7 -->|"C1 · Sin SGC"| n8
    n7 -->|"D · Otro"| n13
    n8["N8 · Write FINALIZADA"]
    n8 -->  n200
    n9["N9 · Registrar error"]
    n9 -->  n203
    n11{"N11 · Success SGC?"}
    %% N11 C1 → N12: tostring(a!defaultValue(index(pv!sgcFinRes, "codigo", 0), 0)) <> "0"
    n11 -->|"C1 · Error"| n12
    n11 -->|"D · Otro"| n8
    n12["N12 · Capturar error SGC"]
    n12 -->  n9
    n13["N13 · Finalizar gestión SGC"]
    n13 -->  n11
    n14["N14 · Actualizar mecanización NSE (R44-A)"]
    n14 -->  n15
    n15{"N15 · ¿Esperar respuesta NSE? (R44-A)"}
    %% N15 C1 → N16: and(a!defaultValue(index(pv!mecNseRes, "esperar", false), false), a!defaultValue(pv!contadorNse, 0) < cons!SCA2_VAL_ESPERA_NSE_FINALIZAR_MAX_INTENTOS)
    n15 -->|"C1 · Esperar"| n16
    %% N15 C2 → N17: and( a!defaultValue(index(pv!mecNseRes, "esperar", false), false), a!localVariables( local!gestiones: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: pv!idSolicitud), "MSSConsultaGestion", {}), {}), local!mecanizaciones: if( a!isNullOrEmpty(local!gestiones), {}, index( local!gestiones, wherecontains( tostring(cons!SCA2_TXT_ACCION_GESTION_MECANIZACION), touniformstring(a!forEach(local!gestiones, tostring(index(fv!item, "accionRealizada", "")))) ), {} ) ), upper(tostring(if( a!isNullOrEmpty(local!mecanizaciones), "", index(index(local!mecanizaciones, length(local!mecanizaciones), null), "codEstGestion", "") ))) = cons!SCA2_TXT_EST_GESTION_INCOMPLETA ) )
    n15 -->|"C2 · Exceso de tiempo"| n17
    n15 -->|"D · Otro"| n5
    n16["N16 · Esperar NSE (R44-A, 30 s R46-B)"]
    n16 -->  n14
    n17["N17 · Registrar error por tiempo de espera NSE"]
    n17 -->  n5
    n200{"N200 · ¿Falló la escritura del estado finalizado?"}
    %% N200 C1 → N201: a!defaultValue(pv!wrErr, false)
    n200 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n201
    n200 -->|"D · Otro"| n2
    n201["N201 · Capturar error escritura"]
    n201 -->  n9
    n202["N202 · Registrar llamada Finalizar Solicitud"]
    n202 -->  n6
    n203{"N203 · ¿Se puede recuperar la escritura local?"}
    %% N203 C1 → N204: if(a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false()), and(not(a!defaultValue(pv!falloRegistroFin, true())), pv!wrCodigo = "WRITE_FAIL", pv!wrNodo = "Write FINALIZADA", a!defaultValue(pv!successPca, false()), or(a!isNullOrEmpty(pv!idGestionCalc), pv!idGestionCalc = "0", tostring(index(pv!sgcFinRes, "codigo", null)) = "0"), count(pv!erroresRegistroFin) = 1, a!isNotNullOrEmpty(index(pv!erroresRegistroFin, 1, null)['RT:SCA2 Error.id'])), false())
    n203 -->|"C1 · Confirmada"| n204
    n203 -->|"D · Sin captura"| n2
    n204["N204 · Registrar recuperación local confirmada"]
    n204 -->  n2
```

![Grafo de SCA2 CMD Finalizar](img/89-bpm-sca2-cmd-finalizar.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N3 | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 Cargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `sol` `= rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol` | `index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"idgestionsgc",null)` → `idGestionCalc` | → N4 | Llamadas: `SCA2_cargarSolicitud`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N4 ¿Ya ejecutado?**<br>XOR · `core.4` | — | — | C1 → N2 · Si: `index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Finalizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0`<br>→ N14 · D · Otro | Llamadas: `SCA2_claveIdempotencia`<br>R: `sca2_transicion` | C1 → N2 · Si |
| **N5 Finalizar Solicitud**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `71a92ce6-69ef-4731-b519-358a052e6996`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGenerarContraAnul"`<br>`consulta` `= 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}finalizarSolicitud'(MSEFinalizarSolicitud: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mseFinalizarSolicitudDTO'(idSolicitud: pv!idSolicitud, infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(codCiaUsuario: "",nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null),codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null),codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null))))`<br>`inicioLlamada` `=now()` | `Success` → `successPca`<br>`Result` (sin destino expuesto)<br>`Error` → `err`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Result.body` → `resultBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N202 | Integraciones: `SCA2_finalizarSolicitudIntegracion` | `Success` → `successPca`<br>`Error` → `err` |
| **N6 ¿Se finalizó la solicitud?**<br>XOR · `core.4` | — | — | C1 → N9 · Error: `pv!successPca<>true`<br>→ N7 · D · Otro | — | C1 → N9 · Error |
| **N7 idGestionSGC?**<br>XOR · `core.4` | — | — | C1 → N8 · Sin SGC: `or(a!isNullOrEmpty(pv!idGestionCalc), pv!idGestionCalc="0")`<br>→ N13 · D · Otro | — | No verificado |
| **N8 Write FINALIZADA**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': a!defaultValue(pv!estadoFinal, "FINALIZADA"), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.interfazActiva': "FIN", 'RT:SCA2 Solicitud.estadoTarea': "COMPLETADA", 'RT:SCA2 Solicitud.procesoActivo': null(), 'RT:SCA2 Solicitud.nodoRelanzar': null(), 'RT:SCA2 Solicitud.error': null()), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Finalizar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': a!defaultValue(pv!estadoFinal, "FINALIZADA"), 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Finalizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud)}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N200 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`<br>W: `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N9 Registrar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Finalizar", nodo: a!defaultValue(pv!wrNodo, "Finalizar PCA/SGC"), codigo: a!defaultValue(pv!wrCodigo, "FINALIZAR_ERROR")), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': "SCA2 CMD Finalizar", 'RT:SCA2 Error.nodo': a!defaultValue(pv!wrNodo, "Finalizar PCA/SGC"), 'RT:SCA2 Error.codigo': a!defaultValue(pv!wrCodigo, "FINALIZAR_ERROR"), 'RT:SCA2 Error.mensaje': a!defaultValue(pv!wrErrMsg, if(a!isNullOrEmpty(pv!err), "", a!defaultValue(if(search("<faultstring>", tostring(pv!resultBody))>0,index(split(index(split(tostring(pv!resultBody),"<faultstring>"),2,""),"</faultstring>"),1,""),null),a!defaultValue(tostring(pv!resultBody), joinarray(tostring(pv!err), " &#124; "))))), 'RT:SCA2 Error.payload': if(a!isNullOrEmpty(pv!err), "", a!defaultValue(tostring(pv!resultBody), joinarray(tostring(pv!err), " &#124; "))), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Finalizar", nodo: a!defaultValue(pv!wrNodo, "Finalizar PCA/SGC"), codigo: a!defaultValue(pv!wrCodigo, "FINALIZAR_ERROR")), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now()), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "ERROR", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.nodoRelanzar': "Finalizar PCA", 'RT:SCA2 Solicitud.error': if(a!isNullOrEmpty(pv!err), "", a!defaultValue(tostring(pv!resultBody), joinarray(tostring(pv!err), " &#124; "))))}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `falloRegistroFin`<br>`Error` (sin destino expuesto)<br>`if(a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false()), ac!RecordsUpdated, {})` → `erroresRegistroFin` | → N203 | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error`, `sca2_solicitud` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `falloRegistroFin`<br>`Error` (sin destino expuesto)<br>`if(a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false()), ac!RecordsUpdated, {})` → `erroresRegistroFin` |
| **N11 Success SGC?**<br>XOR · `core.4` | — | — | C1 → N12 · Error: `tostring(a!defaultValue(index(pv!sgcFinRes, "codigo", 0), 0)) <> "0"`<br>→ N8 · D · Otro | — | C1 → N12 · Error |
| **N12 Capturar error SGC**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Finalizar Gestión SGC"` → `wrNodo`<br>`"SGC_FINALIZAR_ERROR"` → `wrCodigo`<br>`a!defaultValue(tostring(index(pv!sgcFinRes, "mensaje", null)), "Error al finalizar la gestión SGC " & tostring(index(pv!sgcFinRes, "idGestionSGC", "")))` → `wrErrMsg` | → N9 | — | No verificado |
| **N13 Finalizar gestión SGC**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_finalizarGestionSGC(idSolicitud: pv!idSolicitud, sol: pv!sol, soloPayload: false)` → `sgcFinRes` | → N11 | Llamadas: `SCA2_finalizarGestionSGC`<br>Integraciones: `SCA2_refrescarCacheCabeceraIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`, `SCA2_consultarSolicitudesIntegracion`, `SCA2_APIClients_search`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_insertarNotificacionExternaIntegracion`, `SCA2_CargaGestionPCAIntegration`, `SCA2_consultaReservaPrima`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_visualizarDatosSolicitudIntegracion`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_Benefits`, `SCA2_consultaClaveVida`, `SCA2_consultarPolizasIntegracion`, `SCA2_consultaPropiedadClaveIntegracion`, `SCA2_APIClients_Address`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultaEstructuraComercialVida`, `SCA2_consultaDetalleSolicitudIntegracion`, `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion`, `SCA2_consultaClaveIntegracion`, `SCA2_comprobarPropietarioIntegracion`<br>Expansión no verificada: `CMP_APIClients_integralityDiscountPercent_POST`, `CMP_APIUsuarios_ObtenerRoles`, `CMP_obtenerNuuma`, `SCA_CMP_APIClients_Perfil`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N14 Actualizar mecanización NSE (R44-A)**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_actualizarMecanizacionAnulacionNse(idSolicitud: pv!idSolicitud, sol: pv!sol, estadoFinal: pv!estadoFinal)` → `mecNseRes`<br>`a!defaultValue(pv!contadorNse, 0) + 1` → `contadorNse` | → N15 | Llamadas: `SCA2_actualizarMecanizacionAnulacionNse`<br>Integraciones: `SCA2_consultarEquiposIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_actualizarMecanizacionIntegracion`, `SCA2_consultarPolizasIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion`, `SCA2_consultaGestionIntegracion` | No verificado |
| **N15 ¿Esperar respuesta NSE? (R44-A)**<br>XOR · `core.4` | — | — | C1 → N16 · Esperar: `and(a!defaultValue(index(pv!mecNseRes, "esperar", false), false), a!defaultValue(pv!contadorNse, 0) < cons!SCA2_VAL_ESPERA_NSE_FINALIZAR_MAX_INTENTOS)`<br>C2 → N17 · Exceso de tiempo: `and( a!defaultValue(index(pv!mecNseRes, "esperar", false), false), a!localVariables( local!gestiones: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: pv!idSolicitud), "MSSConsultaGestion", {}), {}), local!mecanizaciones: if( a!isNullOrEmpty(local!gestiones), {}, index( local!gestiones, wherecontains( tostring(cons!SCA2_TXT_ACCION_GESTION_MECANIZACION), touniformstring(a!forEach(local!gestiones, tostring(index(fv!item, "accionRealizada", "")))) ), {} ) ), upper(tostring(if( a!isNullOrEmpty(local!mecanizaciones), "", index(index(local!mecanizaciones, length(local!mecanizaciones), null), "codEstGestion", "") ))) = cons!SCA2_TXT_EST_GESTION_INCOMPLETA ) )`<br>→ N5 · D · Otro | Llamadas: `SCA2_consultaGestion`<br>Integraciones: `SCA2_consultaGestionIntegracion` | No verificado |
| **N16 Esperar NSE (R44-A, 30 s R46-B)**<br>Intermediate Consuming Event · `event.timer` | `delayUntil` `now() + intervalds(0, 0, 30)` | — | → N14 (override asignación) | — | No verificado |
| **N17 Registrar error por tiempo de espera NSE**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Finalizar", nodo: "Esperar NSE/ANL", codigo: "ANL_EXCESO_TIEMPO"), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': "SCA2 CMD Finalizar", 'RT:SCA2 Error.nodo': "Esperar NSE/ANL", 'RT:SCA2 Error.codigo': "ANL_EXCESO_TIEMPO", 'RT:SCA2 Error.mensaje': "Exceso de tiempo: tras " & cons!SCA2_VAL_ESPERA_NSE_FINALIZAR_MAX_INTENTOS & " consultas cada 30 segundos ANL no ha recibido respuesta de NSE/NEW (sin número de suplemento). La solicitud se finaliza y la mecanización queda INCOMPLETA; revise la anulación en ANL.", 'RT:SCA2 Error.payload': left("mecanizacion=" & tostring(index(pv!mecNseRes, "estadoMecanizacion", "")) & "; suplemento=" & tostring(index(pv!mecNseRes, "suplemento", "")) & "; consultas=" & tostring(pv!contadorNse), 4000), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Finalizar", nodo: "Esperar NSE/ANL", codigo: "ANL_EXCESO_TIEMPO"), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE, 'RT:SCA2 Error.fechaCreacion': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N5 | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N200 ¿Falló la escritura del estado finalizado?**<br>XOR · `core.4` | — | — | C1 → N201 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D · Otro | — | No verificado |
| **N201 Capturar error escritura**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write FINALIZADA"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N9 | — | No verificado |
| **N202 Registrar llamada Finalizar Solicitud**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD Finalizar", 'RT:SCA2 Llamada Servicio.nodo': "Finalizar Solicitud", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_finalizarSolicitudIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N6 | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N203 ¿Se puede recuperar la escritura local?**<br>XOR · `core.4` | — | — | C1 → N204 · Confirmada: `if(a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false()), and(not(a!defaultValue(pv!falloRegistroFin, true())), pv!wrCodigo = "WRITE_FAIL", pv!wrNodo = "Write FINALIZADA", a!defaultValue(pv!successPca, false()), or(a!isNullOrEmpty(pv!idGestionCalc), pv!idGestionCalc = "0", tostring(index(pv!sgcFinRes, "codigo", null)) = "0"), count(pv!erroresRegistroFin) = 1, a!isNotNullOrEmpty(index(pv!erroresRegistroFin, 1, null)['RT:SCA2 Error.id'])), false())`<br>→ N2 · D · Sin captura | — | C1 → N204 · Confirmada |
| **N204 Registrar recuperación local confirmada**<br>Execute Stored Procedure · `internal3.execute_stored_procedure`<br>runAs `DESIGNER` | `DataSource` `=cons!SCA2_CS_BD_AWS`<br>`ProcedureName` `="sca2_anulaciones.sca2_pm_capturar_reintento_fin"`<br>`StoredProcedurePauseOnError` `=false()`<br>`RunValidation` `=true()`<br>`ProcedureTimeout`<br>`AutoCommit` `=true()`<br>`id_error` `=index(pv!erroresRegistroFin, 1, null)['RT:SCA2 Error.id']`<br>`id_solicitud` `=pv!idSolicitud`<br>`version_origen` `=a!defaultValue(index(index(pv!sol, "estado", null), "version", null), 0)`<br>`estado_origen` `=index(index(pv!sol, "estado", null), "estadoSolicitud", null)`<br>`estado_final` `=a!defaultValue(pv!estadoFinal, "FINALIZADA")`<br>`proceso_original` `=pp!id`<br>`inicio_utc` `=index(split(a!toJson({pp!starttime}), char(34)), 2, null)`<br>`pca_confirmado` `=a!defaultValue(pv!successPca, false())`<br>`sgc_confirmado_o_no_aplica` `=or(a!isNullOrEmpty(pv!idGestionCalc), pv!idGestionCalc = "0", tostring(index(pv!sgcFinRes, "codigo", null)) = "0")` | `ErrorMessage` → `errorCapturaFin`<br>`ErrorOccurred` (sin destino expuesto)<br>`ResultSets` (sin destino expuesto)<br>`Parameters` (sin destino expuesto)<br>`ac!parameters.salida` → `resultadoCapturaFin` | → N2 | SQL → `sca2_pm_capturar_reintento_fin` | `StoredProcedurePauseOnError` `=false()`<br>`ProcedureTimeout`<br>`ErrorMessage` → `errorCapturaFin`<br>`ErrorOccurred` (sin destino expuesto) |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N8 · Write FINALIZADA | `SCA2 Solicitud.estadoSolicitud = a!defaultValue(pv!estadoFinal, "FINALIZADA")`<br>`SCA2 Solicitud.estadoTarea = "COMPLETADA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = a!defaultValue(pv!estadoFinal, "FINALIZADA")`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Finalizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"` |
| N9 · Registrar error | `SCA2 Error.codigo = a!defaultValue(pv!wrCodigo, "FINALIZAR_ERROR")`<br>`SCA2 Error.estado = "PENDIENTE"`<br>`SCA2 Solicitud.estadoSolicitud = "ERROR"` |
| N12 · Capturar error SGC | `wrCodigo ← "SGC_FINALIZAR_ERROR"` |
| N17 · Registrar error por tiempo de espera NSE | `SCA2 Error.codigo = "ANL_EXCESO_TIEMPO"`<br>`SCA2 Error.estado = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE` |
| N201 · Capturar error escritura | `wrCodigo ← "WRITE_FAIL"` |
| N202 · Registrar llamada Finalizar Solicitud | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |

## SCA2 CMD Alta {#sca2-cmd-alta}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-28fc-8000-6693-7f0000014e7a` / `51.0` |
| Constante(s) | `SCA2_PM_CMD_ALTA` |
| Arranque desde PM | SCA2 CMD MarcarErrorRelanzado N16 (asíncrono) |
| Interfaces (arranques estáticos) | `SCA2_AltaSolicitudPage` |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 14, `INITIATOR` × 1 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `cab` | Map | Variable | No expuesto | Consumida por Write Solicitud; usos: N9, N8 |
| `canal` | Text | Parámetro opcional | No expuesto | Consumida por Write Solicitud; usos: N9, N8, N6, N13, N206 |
| `catal` | Any Type | Variable | No expuesto | Consumida por Write Datos; usos: N8; Asignada por Contexto; destinos: N7 |
| `causaReal` | Text | Parámetro opcional | No expuesto | Consumida por Write Motivos reales; usos: N11, N8, N6, N13 |
| `ctx` | Any Type | Variable | No expuesto | Asignada por Contexto; destinos: N7 |
| `datosContexto` | Map | Parámetro opcional | No expuesto | Consumida por Write Solicitud; usos: N9, N8, N7, N6, N3, N13, N206 |
| `detalleReal` | Text | Parámetro opcional | No expuesto | Consumida por Write Motivos reales; usos: N11, N8, N6, N13 |
| `err` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N6; Asignada por generarStudAnul; destinos: N4 |
| `generar` | Map | Variable | No expuesto | Consumida por Contexto; usos: N7, N6; Asignada por generarStudAnul; destinos: N4, N15 |
| `gestionSGC` | Text | Parámetro opcional | No expuesto | Consumida por Write Datos; usos: N8, N6, N13 |
| `idProceso` | Any Type | Variable | No expuesto | Asignada por Contexto; destinos: N7 |
| `idSolicitud` | Text | Variable | No expuesto | Consumida por Start Decidir; usos: N12, N11, N9, N8, N7, N6, N5, N206, N207; Asignada por generarStudAnul; destinos: N4, N15 |
| `idioma` | Text | Parámetro opcional | No expuesto | Consumida por Write Solicitud; usos: N9, N6, N13, N206 |
| `isPolizaPRRA` | Boolean | Parámetro opcional | No expuesto | Consumida por Poliza PRRA y NSE?; usos: N10, N9, N8, N6, N206 |
| `lineaNegocio` | Text | Parámetro opcional | No expuesto | Consumida por Write Solicitud; usos: N9, N8, N6, N13, N206 |
| `motivoReal` | Text | Parámetro opcional | No expuesto | Consumida por Write Motivos reales; usos: N11, N8, N6, N13 |
| `numPoliza` | Text | Parámetro obligatorio | No expuesto | Consumida por Write Solicitud; usos: N9, N8, N7, N6, N13, N206 |
| `origen` | Text | Parámetro opcional | No expuesto | Consumida por Write Datos; usos: N8, N6 |
| `origenPoliza` | Text | Parámetro opcional | No expuesto | Consumida por Write Motivos reales; usos: N11, N10, N9, N8, N7, N6, N3, N206; Asignada por PreGenerar; destinos: N3 |
| `pre` | Map | Variable | No expuesto | Consumida por Write Datos; usos: N8, N4 |
| `rol` | Text | Parámetro opcional | No expuesto | Consumida por Write Solicitud; usos: N9, N8, N206 |
| `solmap` | Any Type | Variable | No expuesto | Consumida por Write Datos; usos: N8; Asignada por Contexto; destinos: N7 |
| `success` | Boolean | Variable | No expuesto | Asignada por generarStudAnul; destinos: N4, N15 |
| `telefonoExpertos` | Text | Parámetro opcional | No expuesto | Consumida por Write Datos; usos: N8, N6 |
| `usuario` | Text | Parámetro opcional | No expuesto | Consumida por Write Solicitud; usos: N9, N8, N6, N13, N206 |
| `idCompania` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Write Motivos reales; usos: N11, N8, N6 |
| `rsvPrima` | Number (Decimal) | Parámetro opcional | No expuesto | Consumida por Write Motivos reales; usos: N11, N8, N6 |
| `wrErr` | Boolean | Variable | No expuesto | Consumida por ¿Falló la escritura de los motivos reales?; usos: N200, N202, N204; Asignada por Write Motivos reales; destinos: N11, N9, N8, N206 |
| `wrErrMsg` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N6; Asignada por Write Motivos reales; destinos: N11, N9, N8, N206 |
| `wrCodigo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N6; Asignada por Capturar error de escritura de los motivos reales; destinos: N201, N203, N205 |
| `wrNodo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N6; Asignada por Capturar error de escritura de los motivos reales; destinos: N201, N203, N205 |
| `idSolicitudExistente` | Text | Parámetro opcional | No expuesto | Consumida por Write Solicitud; usos: N9, N4, N206, N15, N14 |
| `propietarioNivel` | Boolean | Variable | No expuesto | Asignada por Contexto; destinos: N7 |
| `mcaRsvPrima` | Text | Parámetro opcional | No expuesto | Consumida por Write Motivos reales; usos: N11, N8 |
| `llamadaInicio` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada generarStudAnul; usos: N207; Asignada por generarStudAnul; destinos: N4 |
| `llamadaFin` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada generarStudAnul; usos: N207; Asignada por generarStudAnul; destinos: N4 |
| `llamadaOk` | Boolean | Variable | No expuesto | Consumida por Registrar llamada generarStudAnul; usos: N207; Asignada por generarStudAnul; destinos: N4 |
| `llamadaHttp` | Number (Integer) | Variable | No expuesto | Consumida por Registrar llamada generarStudAnul; usos: N207; Asignada por generarStudAnul; destinos: N4 |
| `llamadaMsg` | Text | Variable | No expuesto | Consumida por Registrar llamada generarStudAnul; usos: N207; Asignada por generarStudAnul; destinos: N4 |
| `llamadaWrErr` | Boolean | Variable | No expuesto | Asignada por Registrar llamada generarStudAnul; destinos: N207 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n13
    n2(["N2 · End"])
    n3["N3 · PreGenerar"]
    n3 -->  n14
    n4["N4 · generarStudAnul"]
    n4 -->  n207
    n5{"N5 · Resultado?"}
    %% N5 C1 → N206: or(a!isNullOrEmpty(pv!idSolicitud), left(pv!idSolicitud, 5) = "PDTE-")
    n5 -->|"C1 · Error"| n206
    n5 -->|"D"| n7
    n6["N6 · Registrar error"]
    n6 -->  n2
    n7["N7 · Contexto"]
    n7 -->  n8
    n8["N8 · Write Datos"]
    n8 -->  n204
    n9["N9 · Write Solicitud"]
    n9 -->  n202
    n10{"N10 · Poliza PRRA y NSE?"}
    %% N10 C1 → N11: and(a!defaultValue(pv!isPolizaPRRA,false), or(pv!origenPoliza="NSE-Autos",pv!origenPoliza="NSE-Hogar"))
    n10 -->|"C1 · PRRA"| n11
    n10 -->|"D"| n12
    n11["N11 · Write Motivos reales"]
    n11 -->  n200
    n12["N12 · Start Decidir"]
    n12 -->  n2
    n13["N13 · Construir Contexto"]
    n13 -->  n3
    n14{"N14 · ¿Reanudar?"}
    %% N14 C1 → N15: and(not(a!isNullOrEmpty(pv!idSolicitudExistente)), left(tostring(pv!idSolicitudExistente), 5) <> "PDTE-")
    n14 -->|"C1 · Reanudar"| n15
    n14 -->|"D"| n4
    n15["N15 · Reanudar"]
    n15 -->  n7
    n200{"N200 · ¿Falló la escritura de los motivos reales?"}
    %% N200 C1 → N201: a!defaultValue(pv!wrErr, false)
    n200 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n201
    n200 -->|"D"| n12
    n201["N201 · Capturar error de escritura de los motivos reales"]
    n201 -->  n6
    n202{"N202 · ¿Falló la escritura de la solicitud?"}
    %% N202 C1 → N203: a!defaultValue(pv!wrErr, false)
    n202 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n203
    n202 -->|"D"| n10
    n203["N203 · Capturar error de escritura de la solicitud"]
    n203 -->  n6
    n204{"N204 · ¿Falló la escritura de los datos de la solicitud?"}
    %% N204 C1 → N205: a!defaultValue(pv!wrErr, false)
    n204 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n205
    n204 -->|"D"| n9
    n205["N205 · Capturar error de escritura de los datos de la solicitud"]
    n205 -->  n6
    n206["N206 · Guardar solicitud con error"]
    n206 -->  n6
    n207["N207 · Registrar llamada generarStudAnul"]
    n207 -->  n5
```

![Grafo de SCA2 CMD Alta](img/89-bpm-sca2-cmd-alta.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N13 (encadenada) | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 PreGenerar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `pre` `= rule!SCA2_PreGenerarStudAnul(iniciarProcesoPCA: pv!datosContexto)` → `pre` | `a!defaultValue(pv!origenPoliza, index(ac!pre,"origenPoliza",null))` → `origenPoliza` | → N14 (encadenada) | Llamadas: `SCA2_PreGenerarStudAnul`<br>Integraciones: `SCA2_pBuscarPolizaIntegracion` | No verificado |
| **N4 generarStudAnul**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `172871a7-13dc-4dd0-946a-ab8894492fd1`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGenerarContraAnul"`<br>`consulta` `='type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}generarStudAnul'(MSEGenerarStudAnul: index(pv!pre,"studAnul",null))`<br>`inicioLlamada` `=now()` | `Success` → `success`<br>`Result` (sin destino expuesto)<br>`Error` → `err`<br>`ConnectedSystem` (sin destino expuesto)<br>`a!defaultValue(ac!Success, false)` → `success`<br>`rule!SCA2_mapSalidaGenerarStudAnul(body: ac!Result.body, success: ac!Success)` → `generar`<br>`a!localVariables(local!id: index(index(rule!SCA2_mapSalidaGenerarStudAnul(body: ac!Result.body, success: ac!Success),"result",null),"idSolicitud",null), if(a!isNullOrEmpty(local!id), a!defaultValue(if(and(a!isNotNullOrEmpty(pv!idSolicitudExistente), left(tostring(pv!idSolicitudExistente), 5) = "PDTE-"), tostring(pv!idSolicitudExistente), null), "PDTE-" & tostring(pp!id)), tostring(local!id)))` → `idSolicitud`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N207 (encadenada) | Llamadas: `SCA2_mapSalidaGenerarStudAnul`<br>Integraciones: `SCA2_generarStudAnul` | `Success` → `success`<br>`Error` → `err`<br>`a!defaultValue(ac!Success, false)` → `success` |
| **N5 Resultado?**<br>XOR · `core.4` | — | — | C1 → N206 · Error: `or(a!isNullOrEmpty(pv!idSolicitud), left(pv!idSolicitud, 5) = "PDTE-")`<br>→ N7 · D (encadenada) | — | C1 → N206 · Error |
| **N6 Registrar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Alta", nodo: a!defaultValue(pv!wrNodo, "generarStudAnul"), codigo: a!defaultValue(pv!wrCodigo, "ALTA_ERROR")), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': "SCA2 CMD Alta", 'RT:SCA2 Error.nodo': a!defaultValue(pv!wrNodo, "generarStudAnul"), 'RT:SCA2 Error.codigo': a!defaultValue(pv!wrCodigo, "ALTA_ERROR"), 'RT:SCA2 Error.mensaje': a!defaultValue(pv!wrErrMsg, a!defaultValue(index(index(pv!generar,"error",null),"faultString",null), a!defaultValue(tostring(index(pv!generar,"error",null)), joinarray(tostring(pv!err), " &#124; ")))), 'RT:SCA2 Error.payload': a!toJson(a!map(numPoliza: pv!numPoliza, datosContexto: pv!datosContexto, motivoReal: pv!motivoReal, detalleReal: pv!detalleReal, causaReal: pv!causaReal, origen: pv!origen, canal: pv!canal, lineaNegocio: pv!lineaNegocio, gestionSGC: pv!gestionSGC, telefonoExpertos: pv!telefonoExpertos, idioma: pv!idioma, usuario: pv!usuario, isPolizaPRRA: pv!isPolizaPRRA, origenPoliza: pv!origenPoliza, idCompania: pv!idCompania, rsvPrima: pv!rsvPrima, errorTecnico: a!defaultValue(tostring(index(pv!generar,"error",null)), joinarray(tostring(pv!err), " &#124; ")))), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Alta", nodo: a!defaultValue(pv!wrNodo, "generarStudAnul"), codigo: a!defaultValue(pv!wrCodigo, "ALTA_ERROR")), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 (encadenada) | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N7 Contexto**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `post` `= rule!SCA2_actualizacionVariablesPostGenerarStudAnul(iniciarProcesoPCA: pv!datosContexto, generarStudAnul: pv!generar, fechaAnulacion: index(pv!datosContexto,"fechaAnulacion",null), origenPoliza: pv!origenPoliza, socioTeCuidamos: a!defaultValue(index(pv!datosContexto,"socioTeCuidamos",null), false), mcaAnulaExperto: false, mcaAnulaTecnico: false)`<br>`cabh` `= rule!SCA2_obtenerDatosCabecera(numPoliza: pv!numPoliza, idSolicitud: pv!idSolicitud)` → `cab` | `index(ac!post,"datosContextoNegocio",null)` → `ctx`<br>`index(ac!post,"idProceso",null)` → `idProceso`<br>`index(ac!post,"registrarStudAnul",null)` → `solmap`<br>`rule!SCA2_determinarCatalogacionRenovada(catalogacion: index(index(pv!datosContexto,"datosCod",null),"codTpCatalogacion",null), origenPoliza: pv!origenPoliza, numPoliza: pv!numPoliza)` → `catal`<br>`a!localVariables(local!nuumaGestor: rule!CMP_obtenerNuuma(user(pp!initiator, "email")), local!carterizado: index(ac!cabh,"carterizado",null), local!nuumaPropietario: index(ac!cabh,"nuumaPropietario",null), rule!SCA2_esPropietarioPoliza(codCia: "41", nuuma: local!nuumaGestor, claveProd: a!defaultValue(index(index(ac!cabh,"datosPoliza",null),"claveProduccion",null), index(ac!cabh,"claveProduccion",null)), numPoliza: pv!numPoliza, idSolicitud: pv!idSolicitud, codRetornoCarterizacion: if(a!isNullOrEmpty(local!carterizado), null, if(and(left(upper(tostring(local!carterizado)), 1) = "S", a!isNotNullOrEmpty(local!nuumaGestor), lower(a!defaultValue(tostring(local!nuumaPropietario), "")) = lower(tostring(local!nuumaGestor))), 0, 1)), mcaPropiedadClave: null, mcaPropiedadPoliza: null))` → `propietarioNivel` | → N8 (encadenada) | Llamadas: `CMP_obtenerNuuma`, `SCA2_actualizacionVariablesPostGenerarStudAnul`, `SCA2_determinarCatalogacionRenovada`, `SCA2_esPropietarioPoliza`, `SCA2_obtenerDatosCabecera`<br>Integraciones: `SCA2_refrescarCacheCabeceraIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`, `SCA2_consultarSolicitudesIntegracion`, `SCA2_APIClients_search`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_consultaReservaPrima`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_Benefits`, `SCA2_consultaClaveVida`, `SCA2_consultarPolizasIntegracion`, `SCA2_consultaPropiedadClaveIntegracion`, `SCA2_APIClients_Address`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultaEstructuraComercialVida`, `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion`, `SCA2_consultaClaveIntegracion`<br>Expansión no verificada: `CMP_APIClients_integralityDiscountPercent_POST`, `CMP_APIUsuarios_ObtenerRoles`, `CMP_obtenerNuuma`, `SCA_CMP_APIClients_Perfil`<br>R: `sca2_datos_cabecera` | No verificado |
| **N8 Write Datos**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Datos Basicos Solicitud'('RT:SCA2 Datos Basicos Solicitud.idSolicitud': pv!idSolicitud, 'RT:SCA2 Datos Basicos Solicitud.numpoliza': pv!numPoliza, 'RT:SCA2 Datos Basicos Solicitud.idgestionsgc': a!defaultValue(pv!gestionSGC, tostring(a!defaultValue(index(pv!solmap,"datosCompletosSolicitud","datosBasicosSolicitud","idGestionSGC",null), 0))), 'RT:SCA2 Datos Basicos Solicitud.codramo': if(a!isNullOrEmpty(index(pv!solmap,"datosCompletosSolicitud","datosBasicosSolicitud","codRamo",null)), null, tostring(index(pv!solmap,"datosCompletosSolicitud","datosBasicosSolicitud","codRamo",null))), 'RT:SCA2 Datos Basicos Solicitud.codproducto': if(a!isNullOrEmpty(index(pv!solmap,"datosCompletosSolicitud","datosBasicosSolicitud","codProducto",null)), null, tostring(index(pv!solmap,"datosCompletosSolicitud","datosBasicosSolicitud","codProducto",null))), 'RT:SCA2 Datos Basicos Solicitud.descproducto': if(a!isNullOrEmpty(index(pv!solmap,"datosCompletosSolicitud","datosBasicosSolicitud","descProducto",null)), null, tostring(index(pv!solmap,"datosCompletosSolicitud","datosBasicosSolicitud","descProducto",null))), 'RT:SCA2 Datos Basicos Solicitud.codciacontraria': if(a!isNullOrEmpty(index(pv!pre,"regularizacionIniciarProceso","codCiaContraria",null)), null, tostring(index(pv!pre,"regularizacionIniciarProceso","codCiaContraria",null))), 'RT:SCA2 Datos Basicos Solicitud.numfax': if(a!isNullOrEmpty(index(pv!solmap,"datosCompletosSolicitud","datosBasicosSolicitud","numFax",null)), null, tostring(index(pv!solmap,"datosCompletosSolicitud","datosBasicosSolicitud","numFax",null)))), 'RT:SCA2 Datos Solicitud'('RT:SCA2 Datos Solicitud.idSolicitud': pv!idSolicitud, 'RT:SCA2 Datos Solicitud.codmotivo': if(and(a!defaultValue(pv!isPolizaPRRA,false), or(pv!origenPoliza="NSE-Autos",pv!origenPoliza="NSE-Hogar")), if(pv!origenPoliza="NSE-Hogar",pv!motivoReal,"3"), pv!motivoReal), 'RT:SCA2 Datos Solicitud.coddetalle': if(and(a!defaultValue(pv!isPolizaPRRA,false), or(pv!origenPoliza="NSE-Autos",pv!origenPoliza="NSE-Hogar")), if(pv!origenPoliza="NSE-Hogar",pv!detalleReal,"8"), pv!detalleReal), 'RT:SCA2 Datos Solicitud.codcausa': if(and(a!defaultValue(pv!isPolizaPRRA,false), or(pv!origenPoliza="NSE-Autos",pv!origenPoliza="NSE-Hogar")), if(pv!origenPoliza="NSE-Hogar",pv!causaReal,"19"), pv!causaReal), 'RT:SCA2 Datos Solicitud.catalogacion': pv!catal, 'RT:SCA2 Datos Solicitud.origen': a!defaultValue(pv!origen, if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codTpOrigen",null)), null, tostring(index(pv!datosContexto,"datosCod","codTpOrigen",null)))), 'RT:SCA2 Datos Solicitud.usuario': a!defaultValue(if(a!isNullOrEmpty(index(pv!solmap,"datosPerfilesPca","nuuma",null)), null, tostring(index(pv!solmap,"datosPerfilesPca","nuuma",null))), pv!usuario, tostring(pp!initiator)), 'RT:SCA2 Datos Solicitud.fecsolicitudanul': a!localVariables( local!respSolsR53: rule!SCA2_consultarSolicitudes(numPoliza: pv!numPoliza, codInt: "", tpBusqueda: "0"), local!solsCore: if(rule!SCA2_esCoreNoDisponible(local!respSolsR53), xpathsnippet(null, "/*/soapenv:Body/*"), a!flatten(index(local!respSolsR53, "MSSConsultarSolicitudes", {}))), local!solCore: index(a!forEach(items: local!solsCore, expression: if(tostring(index(fv!item, "idSolicitud", "")) = tostring(pv!idSolicitud), fv!item, {})), 1, null), a!defaultValue(index(local!solCore, "fecSolicitud", null), text(now(), "dd/MM/yyyy HH:mm:ss"))), 'RT:SCA2 Datos Solicitud.estadosolicitud': "ALTA", 'RT:SCA2 Datos Solicitud.canaldeejecucion': a!defaultValue(if(a!isNullOrEmpty(index(pv!solmap,"datosPerfilesPca","codPerfil",null)), null, tostring(index(pv!solmap,"datosPerfilesPca","codPerfil",null))), pv!canal), 'RT:SCA2 Datos Solicitud.perfilredmapfre': a!defaultValue(if(a!isNullOrEmpty(index(pv!solmap,"datosPerfilesPca","codSubPerfil",null)), null, tostring(index(pv!solmap,"datosPerfilesPca","codSubPerfil",null))), pv!rol), 'RT:SCA2 Datos Solicitud.fecestado': now(), 'RT:SCA2 Datos Solicitud.fecanulacion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosFec","fecAnulacion",null)), null, tostring(index(pv!datosContexto,"datosFec","fecAnulacion",null))), 'RT:SCA2 Datos Solicitud.fecefecimpagado': if(a!isNullOrEmpty(index(pv!datosContexto,"datosFec","fecImpagoPCA",null)), null, tostring(index(pv!datosContexto,"datosFec","fecImpagoPCA",null))), 'RT:SCA2 Datos Solicitud.fecimpresion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosOtros","observaciones",null)), null, left(tostring(index(pv!datosContexto,"datosOtros","observaciones",null)), 255)), 'RT:SCA2 Datos Solicitud.desccausa': if(a!isNullOrEmpty(index(pv!datosContexto,"datosOtros","descCausa",null)), null, tostring(index(pv!datosContexto,"datosOtros","descCausa",null))), 'RT:SCA2 Datos Solicitud.canalentrada': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codTpCanalEntrada",null)), null, tostring(index(pv!datosContexto,"datosCod","codTpCanalEntrada",null))), 'RT:SCA2 Datos Solicitud.contacto': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codTpCanalEntrada",null)), null, tostring(index(pv!datosContexto,"datosCod","codTpCanalEntrada",null))), 'RT:SCA2 Datos Solicitud.codmediocomunicacion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codMedioComunicacion",null)), null, tostring(index(pv!datosContexto,"datosCod","codMedioComunicacion",null))), 'RT:SCA2 Datos Solicitud.tlfexperto': pv!telefonoExpertos, 'RT:SCA2 Datos Solicitud.mcaanulaexperto': "false", 'RT:SCA2 Datos Solicitud.mcaanulatecnico': "false", 'RT:SCA2 Datos Solicitud.sociotecuidamos': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","socioTeCuidamos",null)), null, tostring(index(pv!datosContexto,"datosCod","socioTeCuidamos",null))), 'RT:SCA2 Datos Solicitud.perfiltecuidamos': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","perfilTeCuidamos",null)), null, tostring(index(pv!datosContexto,"datosCod","perfilTeCuidamos",null))), 'RT:SCA2 Datos Solicitud.idcompania': pv!idCompania, 'RT:SCA2 Datos Solicitud.rsvprima': pv!rsvPrima, 'RT:SCA2 Datos Solicitud.mcarsvprima': pv!mcaRsvPrima), 'RT:SCA2 Datos Perfiles Pca'('RT:SCA2 Datos Perfiles Pca.idSolicitud': pv!idSolicitud, 'RT:SCA2 Datos Perfiles Pca.codcompania': if(a!isNullOrEmpty(index(pv!solmap,"datosPerfilesPca","codCompania",null)), null, tostring(index(pv!solmap,"datosPerfilesPca","codCompania",null))), 'RT:SCA2 Datos Perfiles Pca.codperfil': if(a!isNullOrEmpty(index(pv!solmap,"datosPerfilesPca","codPerfil",null)), null, tostring(index(pv!solmap,"datosPerfilesPca","codPerfil",null))), 'RT:SCA2 Datos Perfiles Pca.codsubperfil': if(a!isNullOrEmpty(index(pv!solmap,"datosPerfilesPca","codSubPerfil",null)), null, tostring(index(pv!solmap,"datosPerfilesPca","codSubPerfil",null))), 'RT:SCA2 Datos Perfiles Pca.nuuma': if(a!isNullOrEmpty(index(pv!solmap,"datosPerfilesPca","nuuma",null)), null, tostring(index(pv!solmap,"datosPerfilesPca","nuuma",null)))), 'RT:SCA2 Datos Productor'('RT:SCA2 Datos Productor.idSolicitud': pv!idSolicitud, 'RT:SCA2 Datos Productor.desccanal': if(a!isNullOrEmpty(index(pv!datosContexto,"datosProductor","desccanal",null)), null, tostring(index(pv!datosContexto,"datosProductor","desccanal",null))), 'RT:SCA2 Datos Productor.descsubcanal': if(a!isNullOrEmpty(index(pv!datosContexto,"datosProductor","descsubcanal",null)), null, tostring(index(pv!datosContexto,"datosProductor","descsubcanal",null))), 'RT:SCA2 Datos Productor.idsubcanal': if(a!isNullOrEmpty(index(pv!datosContexto,"datosProductor","idsubcanal",null)), null, tostring(index(pv!datosContexto,"datosProductor","idsubcanal",null))), 'RT:SCA2 Datos Productor.esredtel': if(a!isNullOrEmpty(index(pv!datosContexto,"datosProductor","esredtel",null)), null, tostring(index(pv!datosContexto,"datosProductor","esredtel",null))), 'RT:SCA2 Datos Productor.essi24': if(a!isNullOrEmpty(index(pv!datosContexto,"datosProductor","essi24",null)), null, tostring(index(pv!datosContexto,"datosProductor","essi24",null))), 'RT:SCA2 Datos Productor.estele': if(a!isNullOrEmpty(index(pv!datosContexto,"datosProductor","estele",null)), null, tostring(index(pv!datosContexto,"datosProductor","estele",null))), 'RT:SCA2 Datos Productor.idcanal': if(a!isNullOrEmpty(index(pv!datosContexto,"datosProductor","idcanal",null)), null, tostring(index(pv!datosContexto,"datosProductor","idcanal",null))), 'RT:SCA2 Datos Productor.anulaexpertos': a!defaultValue(index(pv!datosContexto,"datosProductor","anulaExpertos",null), false), 'RT:SCA2 Datos Productor.anulatecnicos': a!defaultValue(index(pv!datosContexto,"datosProductor","anulaTecnicos",null), false)), a!match(value: pv!lineaNegocio, whenTrue: fv!value="2", then: 'RT:SCA2 Datos Poliza Hogar'('RT:SCA2 Datos Poliza Hogar.idSolicitud': pv!idSolicitud, 'RT:SCA2 Datos Poliza Hogar.idpoliza': pv!numPoliza, 'RT:SCA2 Datos Poliza Hogar.niftomador': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","nifTomador",null)), null, tostring(index(pv!solmap,"datosPoliza","nifTomador",null))), 'RT:SCA2 Datos Poliza Hogar.nombreapellidostomador': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","nombreApellidosTomador",null)), null, tostring(index(pv!solmap,"datosPoliza","nombreApellidosTomador",null))), 'RT:SCA2 Datos Poliza Hogar.tipocliente': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","tipoCliente",null)), null, tostring(index(pv!solmap,"datosPoliza","tipoCliente",null))), 'RT:SCA2 Datos Poliza Hogar.identificadorclave': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","identificadorClave",null)), null, tostring(index(pv!solmap,"datosPoliza","identificadorClave",null))), 'RT:SCA2 Datos Poliza Hogar.estadopoliza': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","estadoPoliza",null)), null, tostring(index(pv!solmap,"datosPoliza","estadoPoliza",null))), 'RT:SCA2 Datos Poliza Hogar.fechadevencimiento': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","fechaDeVencimiento",null)), null, tostring(index(pv!solmap,"datosPoliza","fechaDeVencimiento",null))), 'RT:SCA2 Datos Poliza Hogar.numapli': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","numApli",null)), null, tostring(index(pv!datosContexto,"datosNumCod","numApli",null))), 'RT:SCA2 Datos Poliza Hogar.claveproduccion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codClaveProduccion",null)), null, tostring(index(pv!datosContexto,"datosCod","codClaveProduccion",null))), 'RT:SCA2 Datos Poliza Hogar.codramo': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","codRamo",null)), null, tostring(index(pv!datosContexto,"datosNumCod","codRamo",null))), 'RT:SCA2 Datos Poliza Hogar.producto': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","codProducto",null)), null, tostring(index(pv!datosContexto,"datosNumCod","codProducto",null))), 'RT:SCA2 Datos Poliza Hogar.primaanual': if(a!isNullOrEmpty(index(pv!datosContexto,"datosOtros","prima",null)), null, tostring(index(pv!datosContexto,"datosOtros","prima",null))), 'RT:SCA2 Datos Poliza Hogar.codciapoliza': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","codCompania",null)), null, tostring(index(pv!datosContexto,"datosNumCod","codCompania",null))), 'RT:SCA2 Datos Poliza Hogar.tomadorCodint': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codInt",null)), null, tostring(index(pv!datosContexto,"datosCod","codInt",null))), 'RT:SCA2 Datos Poliza Hogar.tomadorNumdocumento': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","numDocumento",null)), null, tostring(index(pv!datosContexto,"datosCod","numDocumento",null))), 'RT:SCA2 Datos Poliza Hogar.tomadorTipodecliente': if(a!isNullOrEmpty(index(pv!datosContexto,"datosOtros","tipCliente",null)), null, tostring(index(pv!datosContexto,"datosOtros","tipCliente",null))), 'RT:SCA2 Datos Poliza Hogar.tomadorCodcalificacion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","tomador","codCalificacion",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","tomador","codCalificacion",null))), 'RT:SCA2 Datos Poliza Hogar.tomadorFechadenacimiento': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","tomador","fechaDeNacimiento",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","tomador","fechaDeNacimiento",null))), 'RT:SCA2 Datos Poliza Hogar.estructuracomercialClaveproduccion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codClaveProduccion",null)), null, tostring(index(pv!datosContexto,"datosCod","codClaveProduccion",null))), 'RT:SCA2 Datos Poliza Hogar.estructuracomercialDgt': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","estructComercial","DGT",null)), null, tostring(index(pv!datosContexto,"datosNumCod","estructComercial","DGT",null))), 'RT:SCA2 Datos Poliza Hogar.estructuracomercialCodsubcentral': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","estructComercial","codSubcentral",null)), null, tostring(index(pv!datosContexto,"datosNumCod","estructComercial","codSubcentral",null))), 'RT:SCA2 Datos Poliza Hogar.estructuracomercialCodoficinadirecta': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","estructComercial","codOfidir",null)), null, tostring(index(pv!datosContexto,"datosNumCod","estructComercial","codOfidir",null))), 'RT:SCA2 Datos Poliza Hogar.estructuracomercialNombreoficinadirecta': if(a!isNullOrEmpty(index(pv!datosContexto,"datosReemplazo","oficinaDirectaUsuario",null)), null, tostring(index(pv!datosContexto,"datosReemplazo","oficinaDirectaUsuario",null))), 'RT:SCA2 Datos Poliza Hogar.estructuracomercialCodoficinacomercial': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","estructuraComercial","codOficinaComercial",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","estructuraComercial","codOficinaComercial",null))), 'RT:SCA2 Datos Poliza Hogar.acuerdo': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","acuerdo",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","acuerdo",null))), 'RT:SCA2 Datos Poliza Hogar.tipodeacuerdo': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","tipoDeAcuerdo",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","tipoDeAcuerdo",null))), 'RT:SCA2 Datos Poliza Hogar.estructuracomercialCodclaseagente': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","estructuraComercial","codClaseAgente",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","estructuraComercial","codClaseAgente",null))), 'RT:SCA2 Datos Poliza Hogar.estadorecibosFecefectoreciboimp': if(a!isNullOrEmpty(index(pv!datosContexto,"datosFec","fecImpagoPCA",null)), null, tostring(index(pv!datosContexto,"datosFec","fecImpagoPCA",null))), 'RT:SCA2 Datos Poliza Hogar.fechadeefectoanulacion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","fechaDeEfectoAnulacion",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","fechaDeEfectoAnulacion",null))), 'RT:SCA2 Datos Poliza Hogar.lineadenegocio': pv!lineaNegocio, 'RT:SCA2 Datos Poliza Hogar.fecefecto': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","fechaDeEfectoInicial",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","fechaDeEfectoInicial",null)))), whenTrue: fv!value="3", then: 'RT:SCA2 Datos Poliza Vida'('RT:SCA2 Datos Poliza Vida.idSolicitud': pv!idSolicitud, 'RT:SCA2 Datos Poliza Vida.idpoliza': pv!numPoliza, 'RT:SCA2 Datos Poliza Vida.lineadenegocio': pv!lineaNegocio, 'RT:SCA2 Datos Poliza Vida.niftomador': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","nifTomador",null)), null, tostring(index(pv!solmap,"datosPoliza","nifTomador",null))), 'RT:SCA2 Datos Poliza Vida.nombreapellidostomador': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","nombreApellidosTomador",null)), null, tostring(index(pv!solmap,"datosPoliza","nombreApellidosTomador",null))), 'RT:SCA2 Datos Poliza Vida.tipocliente': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","tipoCliente",null)), null, tostring(index(pv!solmap,"datosPoliza","tipoCliente",null))), 'RT:SCA2 Datos Poliza Vida.identificadorclave': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","identificadorClave",null)), null, tostring(index(pv!solmap,"datosPoliza","identificadorClave",null))), 'RT:SCA2 Datos Poliza Vida.estadopoliza': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","estadoPoliza",null)), null, tostring(index(pv!solmap,"datosPoliza","estadoPoliza",null))), 'RT:SCA2 Datos Poliza Vida.fechadevencimiento': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","fechaDeVencimiento",null)), null, tostring(index(pv!solmap,"datosPoliza","fechaDeVencimiento",null))), 'RT:SCA2 Datos Poliza Vida.numapli': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","numApli",null)), null, tostring(index(pv!datosContexto,"datosNumCod","numApli",null))), 'RT:SCA2 Datos Poliza Vida.claveproduccion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codClaveProduccion",null)), null, tostring(index(pv!datosContexto,"datosCod","codClaveProduccion",null))), 'RT:SCA2 Datos Poliza Vida.premiumamn': if(a!isNullOrEmpty(index(pv!datosContexto,"datosOtros","prima",null)), null, tostring(index(pv!datosContexto,"datosOtros","prima",null))), 'RT:SCA2 Datos Poliza Vida.tomadorclientid': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codInt",null)), null, tostring(index(pv!datosContexto,"datosCod","codInt",null))), 'RT:SCA2 Datos Poliza Vida.estructuracomercialclaveproduccion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codClaveProduccion",null)), null, tostring(index(pv!datosContexto,"datosCod","codClaveProduccion",null))), 'RT:SCA2 Datos Poliza Vida.estructuracomercialdgt': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","estructComercial","DGT",null)), null, tostring(index(pv!datosContexto,"datosNumCod","estructComercial","DGT",null))), 'RT:SCA2 Datos Poliza Vida.estructuracomercialcodsubcentral': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","estructComercial","codSubcentral",null)), null, tostring(index(pv!datosContexto,"datosNumCod","estructComercial","codSubcentral",null))), 'RT:SCA2 Datos Poliza Vida.estructuracomercialcodoficinadirecta': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","estructComercial","codOfidir",null)), null, tostring(index(pv!datosContexto,"datosNumCod","estructComercial","codOfidir",null))), 'RT:SCA2 Datos Poliza Vida.estructuracomercialnombreoficinadirecta': if(a!isNullOrEmpty(index(pv!datosContexto,"datosReemplazo","oficinaDirectaUsuario",null)), null, tostring(index(pv!datosContexto,"datosReemplazo","oficinaDirectaUsuario",null)))), default: 'RT:SCA2 Datos Poliza Autos'('RT:SCA2 Datos Poliza Autos.idSolicitud': pv!idSolicitud, 'RT:SCA2 Datos Poliza Autos.idpoliza': pv!numPoliza, 'RT:SCA2 Datos Poliza Autos.niftomador': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","nifTomador",null)), null, tostring(index(pv!solmap,"datosPoliza","nifTomador",null))), 'RT:SCA2 Datos Poliza Autos.nombreapellidostomador': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","nombreApellidosTomador",null)), null, tostring(index(pv!solmap,"datosPoliza","nombreApellidosTomador",null))), 'RT:SCA2 Datos Poliza Autos.tipocliente': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","tipoCliente",null)), null, tostring(index(pv!solmap,"datosPoliza","tipoCliente",null))), 'RT:SCA2 Datos Poliza Autos.identificadorclave': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","identificadorClave",null)), null, tostring(index(pv!solmap,"datosPoliza","identificadorClave",null))), 'RT:SCA2 Datos Poliza Autos.estadopoliza': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","estadoPoliza",null)), null, tostring(index(pv!solmap,"datosPoliza","estadoPoliza",null))), 'RT:SCA2 Datos Poliza Autos.fechadevencimiento': if(a!isNullOrEmpty(index(pv!solmap,"datosPoliza","fechaDeVencimiento",null)), null, tostring(index(pv!solmap,"datosPoliza","fechaDeVencimiento",null))), 'RT:SCA2 Datos Poliza Autos.numapli': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","numApli",null)), null, tostring(index(pv!datosContexto,"datosNumCod","numApli",null))), 'RT:SCA2 Datos Poliza Autos.claveproduccion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codClaveProduccion",null)), null, tostring(index(pv!datosContexto,"datosCod","codClaveProduccion",null))), 'RT:SCA2 Datos Poliza Autos.codramo': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","codRamo",null)), null, tostring(index(pv!datosContexto,"datosNumCod","codRamo",null))), 'RT:SCA2 Datos Poliza Autos.producto': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","codProducto",null)), null, tostring(index(pv!datosContexto,"datosNumCod","codProducto",null))), 'RT:SCA2 Datos Poliza Autos.primaanual': if(a!isNullOrEmpty(index(pv!datosContexto,"datosOtros","prima",null)), null, tostring(index(pv!datosContexto,"datosOtros","prima",null))), 'RT:SCA2 Datos Poliza Autos.codciapoliza': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","codCompania",null)), null, tostring(index(pv!datosContexto,"datosNumCod","codCompania",null))), 'RT:SCA2 Datos Poliza Autos.tomadorCodint': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codInt",null)), null, tostring(index(pv!datosContexto,"datosCod","codInt",null))), 'RT:SCA2 Datos Poliza Autos.tomadorNumdocumento': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","numDocumento",null)), null, tostring(index(pv!datosContexto,"datosCod","numDocumento",null))), 'RT:SCA2 Datos Poliza Autos.tomadorTipodecliente': if(a!isNullOrEmpty(index(pv!datosContexto,"datosOtros","tipCliente",null)), null, tostring(index(pv!datosContexto,"datosOtros","tipCliente",null))), 'RT:SCA2 Datos Poliza Autos.tomadorCodcalificacion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","tomador","codCalificacion",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","tomador","codCalificacion",null))), 'RT:SCA2 Datos Poliza Autos.tomadorFechadenacimiento': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","tomador","fechaDeNacimiento",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","tomador","fechaDeNacimiento",null))), 'RT:SCA2 Datos Poliza Autos.estructuracomercialClaveproduccion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codClaveProduccion",null)), null, tostring(index(pv!datosContexto,"datosCod","codClaveProduccion",null))), 'RT:SCA2 Datos Poliza Autos.estructuracomercialDgt': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","estructComercial","DGT",null)), null, tostring(index(pv!datosContexto,"datosNumCod","estructComercial","DGT",null))), 'RT:SCA2 Datos Poliza Autos.estructuracomercialCodsubcentral': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","estructComercial","codSubcentral",null)), null, tostring(index(pv!datosContexto,"datosNumCod","estructComercial","codSubcentral",null))), 'RT:SCA2 Datos Poliza Autos.estructuracomercialCodoficinadirecta': if(a!isNullOrEmpty(index(pv!datosContexto,"datosNumCod","estructComercial","codOfidir",null)), null, tostring(index(pv!datosContexto,"datosNumCod","estructComercial","codOfidir",null))), 'RT:SCA2 Datos Poliza Autos.estructuracomercialNombreoficinadirecta': if(a!isNullOrEmpty(index(pv!datosContexto,"datosReemplazo","oficinaDirectaUsuario",null)), null, tostring(index(pv!datosContexto,"datosReemplazo","oficinaDirectaUsuario",null))), 'RT:SCA2 Datos Poliza Autos.estructuracomercialCodoficinacomercial': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","estructuraComercial","codOficinaComercial",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","estructuraComercial","codOficinaComercial",null))), 'RT:SCA2 Datos Poliza Autos.acuerdo': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","acuerdo",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","acuerdo",null))), 'RT:SCA2 Datos Poliza Autos.tipodeacuerdo': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","tipoDeAcuerdo",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","tipoDeAcuerdo",null))), 'RT:SCA2 Datos Poliza Autos.estructuracomercialCodclaseagente': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","estructuraComercial","codClaseAgente",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","estructuraComercial","codClaseAgente",null))), 'RT:SCA2 Datos Poliza Autos.estadorecibosFecefectoreciboimp': if(a!isNullOrEmpty(index(pv!datosContexto,"datosFec","fecImpagoPCA",null)), null, tostring(index(pv!datosContexto,"datosFec","fecImpagoPCA",null))), 'RT:SCA2 Datos Poliza Autos.fechadeefectoanulacion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","fechaDeEfectoAnulacion",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","fechaDeEfectoAnulacion",null))), 'RT:SCA2 Datos Poliza Autos.lineadenegocio': pv!lineaNegocio, 'RT:SCA2 Datos Poliza Autos.vehiculoMatricula': if(a!isNullOrEmpty(index(pv!datosContexto,"datosOtros","identificadorClave",null)), null, tostring(index(pv!datosContexto,"datosOtros","identificadorClave",null))), 'RT:SCA2 Datos Poliza Autos.vehiculoCodtipcntrlocalizador': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","vehiculo","codTipCntrLocalizador",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","vehiculo","codTipCntrLocalizador",null))), 'RT:SCA2 Datos Poliza Autos.vehiculoCodtiplocalizador': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","vehiculo","codTipLocalizador",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","vehiculo","codTipLocalizador",null))), 'RT:SCA2 Datos Poliza Autos.codpromocion': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","codPromocion",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","codPromocion",null))), 'RT:SCA2 Datos Poliza Autos.codgama': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","codGama",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","codGama",null))), 'RT:SCA2 Datos Poliza Autos.descgama': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","descGama",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","descGama",null))), 'RT:SCA2 Datos Poliza Autos.conductorEstadocivil': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","conductor","estadoCivil",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","conductor","estadoCivil",null))), 'RT:SCA2 Datos Poliza Autos.conductorFechacarne': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","conductor","fechaCarne",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","conductor","fechaCarne",null))), 'RT:SCA2 Datos Poliza Autos.fechaefectoanualidadcurso': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","fechaEfectoAnualidadCurso",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","fechaEfectoAnualidadCurso",null))), 'RT:SCA2 Datos Poliza Autos.fechadeefectoinicial': if(a!isNullOrEmpty(index(pv!datosContexto,"datosPolizaAutos","fechaDeEfectoInicial",null)), null, tostring(index(pv!datosContexto,"datosPolizaAutos","fechaDeEfectoInicial",null))))), 'RT:SCA2 Niveles Cobertura Autos'('RT:SCA2 Niveles Cobertura Autos.idSolicitud': pv!idSolicitud, 'RT:SCA2 Niveles Cobertura Autos.grupodecobertura': index(pv!datosContexto,"niveles","grupodecobertura",null), 'RT:SCA2 Niveles Cobertura Autos.niveldeprima': index(pv!datosContexto,"niveles","niveldeprima",null), 'RT:SCA2 Niveles Cobertura Autos.mcasiniestro': index(pv!datosContexto,"niveles","mcasiniestro",null)), 'RT:SCA2 Otras Solicitudes Cabecera'('RT:SCA2 Otras Solicitudes Cabecera.idSolicitud': pv!idSolicitud, 'RT:SCA2 Otras Solicitudes Cabecera.numpoliza': pv!numPoliza, 'RT:SCA2 Otras Solicitudes Cabecera.idlineanegocio': pv!lineaNegocio, 'RT:SCA2 Otras Solicitudes Cabecera.fecsolicitud': now(), 'RT:SCA2 Otras Solicitudes Cabecera.codestsolic': "ALTA"), 'RT:SCA2 Trazabilidad Cliente'('RT:SCA2 Trazabilidad Cliente.fecha': now(), 'RT:SCA2 Trazabilidad Cliente.sistema': "SCA2", 'RT:SCA2 Trazabilidad Cliente.plataforma': pv!canal, 'RT:SCA2 Trazabilidad Cliente.ip': "", 'RT:SCA2 Trazabilidad Cliente.perfilUsuario': pv!rol, 'RT:SCA2 Trazabilidad Cliente.operacion': "Alta Solicitud Anulacion", 'RT:SCA2 Trazabilidad Cliente.resultadoOperacion': "OK", 'RT:SCA2 Trazabilidad Cliente.cliente': tostring(pp!initiator), 'RT:SCA2 Trazabilidad Cliente.poliza': pv!numPoliza, 'RT:SCA2 Trazabilidad Cliente.tipoPersona': index(pv!datosContexto,"tipoPersona",null)) , if(a!defaultValue(cons!SCA2_USAR_CACHE_CABECERA, false), 'RT:SCA2 Datos Cabecera'('RT:SCA2 Datos Cabecera.id': rule!SCA2_obtenerIdFilaCacheCabecera(idSolicitud: pv!idSolicitud), 'RT:SCA2 Datos Cabecera.idSolicitud': pv!idSolicitud, 'RT:SCA2 Datos Cabecera.clienteNombre': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "nombre", null)), null, tostring(index(pv!cab, "datosCliente", "nombre", null))), 'RT:SCA2 Datos Cabecera.clienteApellidos': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "apellidos", null)), null, tostring(index(pv!cab, "datosCliente", "apellidos", null))), 'RT:SCA2 Datos Cabecera.clienteNif': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "nif", null)), null, tostring(index(pv!cab, "datosCliente", "nif", null))), 'RT:SCA2 Datos Cabecera.clienteApoderado': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "apoderado", null)), null, tostring(index(pv!cab, "datosCliente", "apoderado", null))), 'RT:SCA2 Datos Cabecera.clienteCarterizado': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "carterizado", null)), null, tostring(index(pv!cab, "datosCliente", "carterizado", null))), 'RT:SCA2 Datos Cabecera.clienteNuumapropietario': if(or(a!isNullOrEmpty(index(pv!cab, "datosCliente", "nuumaPropietario", null)), lower(tostring(index(pv!cab, "datosCliente", "nuumaPropietario", null))) = "null"), null, tostring(index(pv!cab, "datosCliente", "nuumaPropietario", null))), 'RT:SCA2 Datos Cabecera.clienteRsvprima': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "rsvPrima", null)), null, tostring(index(pv!cab, "datosCliente", "rsvPrima", null))), 'RT:SCA2 Datos Cabecera.clienteDtointegralidadnuevaproduccion': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "dtoIntegralidadNuevaProduccion", null)), null, tostring(index(pv!cab, "datosCliente", "dtoIntegralidadNuevaProduccion", null))), 'RT:SCA2 Datos Cabecera.clienteTreboles': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "treboles", null)), null, tostring(index(pv!cab, "datosCliente", "treboles", null))), 'RT:SCA2 Datos Cabecera.clienteActivoclubmapfre': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "activoClubMapfre", null)), null, tostring(index(pv!cab, "datosCliente", "activoClubMapfre", null))), 'RT:SCA2 Datos Cabecera.clientePerfilclubmapfre': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "perfilClubMapfre", null)), null, tostring(index(pv!cab, "datosCliente", "perfilClubMapfre", null))), 'RT:SCA2 Datos Cabecera.clienteTipoclientevalor': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "tipoClienteValor", null)), null, tostring(tointeger(index(pv!cab, "datosCliente", "tipoClienteValor", null)))), 'RT:SCA2 Datos Cabecera.clienteTipoclientedesc': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "tipoClienteDesc", null)), null, tostring(index(pv!cab, "datosCliente", "tipoClienteDesc", null))), 'RT:SCA2 Datos Cabecera.clienteIdcliente': if(a!isNullOrEmpty(index(pv!cab, "datosCliente", "idCliente", null)), null, tostring(index(pv!cab, "datosCliente", "idCliente", null))), 'RT:SCA2 Datos Cabecera.polizaNumeropoliza': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "numeroPoliza", null)), null, tostring(index(pv!cab, "datosPoliza", "numeroPoliza", null))), 'RT:SCA2 Datos Cabecera.polizaNombreproducto': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "nombreProducto", null)), null, tostring(index(pv!cab, "datosPoliza", "nombreProducto", null))), 'RT:SCA2 Datos Cabecera.polizaVehiculo': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "vehiculo", null)), null, tostring(index(pv!cab, "datosPoliza", "vehiculo", null))), 'RT:SCA2 Datos Cabecera.polizaLineanegocio': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "lineaNegocio", null)), null, tostring(index(pv!cab, "datosPoliza", "lineaNegocio", null))), 'RT:SCA2 Datos Cabecera.polizaFormapago': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "formaPago", null)), null, tostring(index(pv!cab, "datosPoliza", "formaPago", null))), 'RT:SCA2 Datos Cabecera.polizaFechaefecto': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "fechaEfecto", null)), null, tostring(index(pv!cab, "datosPoliza", "fechaEfecto", null))), 'RT:SCA2 Datos Cabecera.polizaFechavencimiento': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "fechaVencimiento", null)), null, tostring(index(pv!cab, "datosPoliza", "fechaVencimiento", null))), 'RT:SCA2 Datos Cabecera.polizaAntiguedad': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "antiguedad", null)), null, tostring(index(pv!cab, "datosPoliza", "antiguedad", null))), 'RT:SCA2 Datos Cabecera.polizaPlanpago': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "planPago", null)), null, tostring(index(pv!cab, "datosPoliza", "planPago", null))), 'RT:SCA2 Datos Cabecera.polizaPrimaactualrenovacion': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "primaActualRenovacion", null)), null, tostring(index(pv!cab, "datosPoliza", "primaActualRenovacion", null))), 'RT:SCA2 Datos Cabecera.polizaAcuerdo': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "acuerdo", null)), null, tostring(index(pv!cab, "datosPoliza", "acuerdo", null))), 'RT:SCA2 Datos Cabecera.polizaClaveproduccion': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "claveProduccion", null)), null, tostring(index(pv!cab, "datosPoliza", "claveProduccion", null))), 'RT:SCA2 Datos Cabecera.polizaTipoproductor': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "tipoProductor", null)), null, tostring(index(pv!cab, "datosPoliza", "tipoProductor", null))), 'RT:SCA2 Datos Cabecera.polizaSiniestrosanoactual': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "siniestrosAnoActual", null)), null, tostring(index(pv!cab, "datosPoliza", "siniestrosAnoActual", null))), 'RT:SCA2 Datos Cabecera.polizaFechaultimosiniestro': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "fechaUltimoSiniestro", null)), null, tostring(index(pv!cab, "datosPoliza", "fechaUltimoSiniestro", null))), 'RT:SCA2 Datos Cabecera.polizaDtointegralidadpoliza': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "dtoIntegralidadPoliza", null)), null, tostring(index(pv!cab, "datosPoliza", "dtoIntegralidadPoliza", null))), 'RT:SCA2 Datos Cabecera.polizaRamo': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "ramo", null)), null, tostring(index(pv!cab, "datosPoliza", "ramo", null))), 'RT:SCA2 Datos Cabecera.polizaCesionderechos': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "cesionDeDerechos", null)), null, tostring(index(pv!cab, "datosPoliza", "cesionDeDerechos", null))), 'RT:SCA2 Datos Cabecera.polizaRevalorizacion': if(a!isNullOrEmpty(index(pv!cab, "datosPoliza", "revalorizacion", null)), null, tostring(index(pv!cab, "datosPoliza", "revalorizacion", null))), 'RT:SCA2 Datos Cabecera.contactoVia': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "via", null)), null, tostring(index(pv!cab, "datosContacto", "via", null))), 'RT:SCA2 Datos Cabecera.contactoDomicilio': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "domicilio", null)), null, tostring(index(pv!cab, "datosContacto", "domicilio", null))), 'RT:SCA2 Datos Cabecera.contactoNumero': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "numero", null)), null, tostring(index(pv!cab, "datosContacto", "numero", null))), 'RT:SCA2 Datos Cabecera.contactoProvincia': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "provincia", null)), null, tostring(index(pv!cab, "datosContacto", "provincia", null))), 'RT:SCA2 Datos Cabecera.contactoLocalidad': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "localidad", null)), null, tostring(index(pv!cab, "datosContacto", "localidad", null))), 'RT:SCA2 Datos Cabecera.contactoCodpostal': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "codPostal", null)), null, tostring(index(pv!cab, "datosContacto", "codPostal", null))), 'RT:SCA2 Datos Cabecera.contactoTelmovil': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "telMovil", null)), null, tostring(index(pv!cab, "datosContacto", "telMovil", null))), 'RT:SCA2 Datos Cabecera.contactoTelfijo': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "telFijo", null)), null, tostring(index(pv!cab, "datosContacto", "telFijo", null))), 'RT:SCA2 Datos Cabecera.contactoCorreo': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "correo", null)), null, tostring(index(pv!cab, "datosContacto", "correo", null))), 'RT:SCA2 Datos Cabecera.contactoPiso': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "piso", null)), null, tostring(index(pv!cab, "datosContacto", "piso", null))), 'RT:SCA2 Datos Cabecera.contactoPuerta': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "puerta", null)), null, tostring(index(pv!cab, "datosContacto", "puerta", null))), 'RT:SCA2 Datos Cabecera.contactoEscalera': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "escalera", null)), null, tostring(index(pv!cab, "datosContacto", "escalera", null))), 'RT:SCA2 Datos Cabecera.contactoPais': if(a!isNullOrEmpty(index(pv!cab, "datosContacto", "pais", null)), null, tostring(index(pv!cab, "datosContacto", "pais", null))), 'RT:SCA2 Datos Cabecera.tipoPoliza': rule!SCA2_obtenerTipoPoliza(numPoliza: pv!numPoliza), 'RT:SCA2 Datos Cabecera.clienteCodint': if(rule!SCA2_obtenerTipoPoliza(numPoliza: pv!numPoliza) = cons!SCA2_TXT_VIDA_RIESGO, null, if(a!isNullOrEmpty(index(pv!datosContexto,"datosCod","codInt",null)), null, tostring(index(pv!datosContexto,"datosCod","codInt",null)))), 'RT:SCA2 Datos Cabecera.fechaCache': now(), 'RT:SCA2 Datos Cabecera.validaHasta': rule!SCA2_calcularValidaHastaCache(fechaHoraCarga: now(), hora: cons!SCA2_HORA_CADUCIDAD_CACHE_CABECERA), 'RT:SCA2 Datos Cabecera.origenCache': "CACHE" ), 'RT:SCA2 Datos Cabecera'('RT:SCA2 Datos Cabecera.id': rule!SCA2_obtenerIdFilaCacheCabecera(idSolicitud: pv!idSolicitud), 'RT:SCA2 Datos Cabecera.idSolicitud': pv!idSolicitud, 'RT:SCA2 Datos Cabecera.clienteNombre': index(pv!cab,"datosCliente","nombre",null), 'RT:SCA2 Datos Cabecera.clienteApellidos': index(pv!cab,"datosCliente","apellidos",null), 'RT:SCA2 Datos Cabecera.clienteNif': index(pv!cab,"datosCliente","nif",null), 'RT:SCA2 Datos Cabecera.polizaNumeropoliza': index(pv!cab,"datosPoliza","numeroPoliza",null), 'RT:SCA2 Datos Cabecera.polizaNombreproducto': index(pv!cab,"datosPoliza","nombreProducto",null), 'RT:SCA2 Datos Cabecera.polizaFechavencimiento': index(pv!cab,"datosPoliza","fechaVencimiento",null), 'RT:SCA2 Datos Cabecera.polizaLineanegocio': index(pv!cab,"datosPoliza","lineaNegocio",null), 'RT:SCA2 Datos Cabecera.polizaFormapago': index(pv!cab,"datosPoliza","formaPago",null)))}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N204 (encadenada) | Llamadas: `SCA2_calcularValidaHastaCache`, `SCA2_consultarSolicitudes`, `SCA2_esCoreNoDisponible`, `SCA2_obtenerIdFilaCacheCabecera`, `SCA2_obtenerTipoPoliza`<br>Integraciones: `SCA2_consultarSolicitudesIntegracion`, `SCA2_pBuscarPolizaIntegracion`<br>R: `sca2_datos_cabecera`<br>W: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_niveles_cobertura_autos`, `sca2_otras_solicitudes_cabecera`, `sca2_trazabilidad_cliente` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N9 Write Solicitud**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(index(a!queryRecordType( recordType: 'RT:SCA2 Solicitud', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Solicitud.idSolicitud', operator:"=", value: if(a!isNotNullOrEmpty(pv!idSolicitudExistente), tostring(pv!idSolicitudExistente), pv!idSolicitud))}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: false), "data", {}),1,null),'RT:SCA2 Solicitud.id',null), 'RT:SCA2 Solicitud.idSolicitud': pv!idSolicitud, 'RT:SCA2 Solicitud.numPoliza': pv!numPoliza, 'RT:SCA2 Solicitud.estadoSolicitud': "ALTA", 'RT:SCA2 Solicitud.nivelIntervencion': 1, 'RT:SCA2 Solicitud.fecInicioNivel': now(), 'RT:SCA2 Solicitud.caducidadTarea': rule!SCA2_calcularCaducidadAccion(fechaVencimiento: rule!SCA2_textoAFecha(texto: index(index(pv!cab,"datosPoliza",null),"fechaVencimiento",null))), 'RT:SCA2 Solicitud.origenPoliza': pv!origenPoliza, 'RT:SCA2 Solicitud.lineaNegocio': pv!lineaNegocio, 'RT:SCA2 Solicitud.canal': pv!canal, 'RT:SCA2 Solicitud.idioma': pv!idioma, 'RT:SCA2 Solicitud.rol': pv!rol, 'RT:SCA2 Solicitud.usuario': a!defaultValue(pv!usuario, tostring(pp!initiator)), 'RT:SCA2 Solicitud.isPolizaPrra': a!defaultValue(pv!isPolizaPRRA,false), 'RT:SCA2 Solicitud.grupoAsignacion': index(index(pv!datosContexto,"infoUsuarios",null),"codPerfil",null), 'RT:SCA2 Solicitud.version': 1, 'RT:SCA2 Solicitud.createdAt': a!defaultValue(index(index(index(a!queryRecordType( recordType: 'RT:SCA2 Solicitud', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Solicitud.idSolicitud', operator:"=", value: if(a!isNotNullOrEmpty(pv!idSolicitudExistente), tostring(pv!idSolicitudExistente), pv!idSolicitud))}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: false), "data", {}),1,null),'RT:SCA2 Solicitud.createdAt',null), now()), 'RT:SCA2 Solicitud.createdBy': a!defaultValue(index(index(index(a!queryRecordType( recordType: 'RT:SCA2 Solicitud', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Solicitud.idSolicitud', operator:"=", value: if(a!isNotNullOrEmpty(pv!idSolicitudExistente), tostring(pv!idSolicitudExistente), pv!idSolicitud))}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: false), "data", {}),1,null),'RT:SCA2 Solicitud.createdBy',null), pp!initiator), 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Alta", 'RT:SCA2 Transicion.estadoOrigen': "", 'RT:SCA2 Transicion.estadoDestino': "ALTA", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Alta", idSolicitud: pv!idSolicitud, version: 1), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N202 (encadenada) | Llamadas: `SCA2_calcularCaducidadAccion`, `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_textoAFecha`<br>R: `sca2_solicitud`<br>W: `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N10 Poliza PRRA y NSE?**<br>XOR · `core.4` | — | — | C1 → N11 · PRRA: `and(a!defaultValue(pv!isPolizaPRRA,false), or(pv!origenPoliza="NSE-Autos",pv!origenPoliza="NSE-Hogar"))`<br>→ N12 · D (encadenada) | — | No verificado |
| **N11 Write Motivos reales**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Datos Solicitud'('RT:SCA2 Datos Solicitud.id': index(index(index(a!queryRecordType( recordType: 'RT:SCA2 Datos Solicitud', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Datos Solicitud.idSolicitud', operator:"=", value: pv!idSolicitud)}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: false), "data", {}),1,null),'RT:SCA2 Datos Solicitud.id',null), 'RT:SCA2 Datos Solicitud.codmotivo': if(pv!origenPoliza="NSE-Hogar",pv!motivoReal,"3"), 'RT:SCA2 Datos Solicitud.coddetalle': if(pv!origenPoliza="NSE-Hogar",pv!detalleReal,"8"), 'RT:SCA2 Datos Solicitud.codcausa': if(pv!origenPoliza="NSE-Hogar",pv!causaReal,"19"), 'RT:SCA2 Datos Solicitud.idcompania': pv!idCompania, 'RT:SCA2 Datos Solicitud.rsvprima': pv!rsvPrima, 'RT:SCA2 Datos Solicitud.mcarsvprima': pv!mcaRsvPrima)}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N200 (encadenada) | R: `sca2_datos_solicitud`<br>W: `sca2_datos_solicitud` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N12 Start Decidir**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_DECIDIR`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N13 Construir Contexto**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `ctx` `=a!defaultValue(pv!datosContexto, rule!SCA2_construirContextoAlta( numPoliza: pv!numPoliza, motivo: pv!motivoReal, detalle: pv!detalleReal, causa: pv!causaReal, catalogacion: null, canalEntrada: pv!canal, lineaNegocio: pv!lineaNegocio, idGestionSGC: pv!gestionSGC, fecAnulacion: null, observaciones: null, idioma: pv!idioma, usuario: pv!usuario))` → `datosContexto` | — | → N3 (encadenada) | Llamadas: `SCA2_construirContextoAlta`<br>Integraciones: `SCA2_APIClients_search`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_APIClients_contactMethod`, `SCA2_consultaClaveVida`, `SCA2_consultarPolizasIntegracion`, `SCA2_consultaEstructuraComercialVida`, `SCA2_consultarPolizaVidaRiesgoIntegracion`, `SCA2_consultaClaveIntegracion`<br>Expansión no verificada: `CMP_APIUsuarios_ObtenerRoles`, `CMP_obtenerNuuma`, `SCA_CMP_APIClients_Perfil` | No verificado |
| **N14 ¿Reanudar?**<br>XOR · `core.4` | — | — | C1 → N15 · Reanudar: `and(not(a!isNullOrEmpty(pv!idSolicitudExistente)), left(tostring(pv!idSolicitudExistente), 5) <> "PDTE-")`<br>→ N4 · D (encadenada) | — | No verificado |
| **N15 Reanudar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `pv!idSolicitudExistente` → `idSolicitud`<br>`true` → `success`<br>`a!map(success: true, error: null, result: a!map(codRetorno: null, estMecanizacion: null, estSolicitud: null, idSolicitud: pv!idSolicitudExistente, txtRetorno: null))` → `generar` | → N7 (encadenada) | — | `true` → `success` |
| **N200 ¿Falló la escritura de los motivos reales?**<br>XOR · `core.4` | — | — | C1 → N201 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N12 · D (encadenada) | — | No verificado |
| **N201 Capturar error de escritura de los motivos reales**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Motivos reales"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N6 (encadenada) | — | No verificado |
| **N202 ¿Falló la escritura de la solicitud?**<br>XOR · `core.4` | — | — | C1 → N203 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N10 · D (encadenada) | — | No verificado |
| **N203 Capturar error de escritura de la solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Solicitud"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N6 (encadenada) | — | No verificado |
| **N204 ¿Falló la escritura de los datos de la solicitud?**<br>XOR · `core.4` | — | — | C1 → N205 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N9 · D (encadenada) | — | No verificado |
| **N205 Capturar error de escritura de los datos de la solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Datos"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N6 (encadenada) | — | No verificado |
| **N206 Guardar solicitud con error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(index(a!queryRecordType( recordType: 'RT:SCA2 Solicitud', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Solicitud.idSolicitud', operator:"=", value: if(a!isNotNullOrEmpty(pv!idSolicitudExistente), tostring(pv!idSolicitudExistente), pv!idSolicitud))}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: false), "data", {}),1,null),'RT:SCA2 Solicitud.id',null), 'RT:SCA2 Solicitud.idSolicitud': pv!idSolicitud, 'RT:SCA2 Solicitud.numPoliza': pv!numPoliza, 'RT:SCA2 Solicitud.estadoSolicitud': "ALTA", 'RT:SCA2 Solicitud.nivelIntervencion': 1, 'RT:SCA2 Solicitud.origenPoliza': pv!origenPoliza, 'RT:SCA2 Solicitud.lineaNegocio': pv!lineaNegocio, 'RT:SCA2 Solicitud.canal': pv!canal, 'RT:SCA2 Solicitud.idioma': pv!idioma, 'RT:SCA2 Solicitud.rol': pv!rol, 'RT:SCA2 Solicitud.usuario': a!defaultValue(pv!usuario, tostring(pp!initiator)), 'RT:SCA2 Solicitud.isPolizaPrra': a!defaultValue(pv!isPolizaPRRA,false), 'RT:SCA2 Solicitud.grupoAsignacion': index(index(pv!datosContexto,"infoUsuarios",null),"codPerfil",null), 'RT:SCA2 Solicitud.version': 1, 'RT:SCA2 Solicitud.createdAt': a!defaultValue(index(index(index(a!queryRecordType( recordType: 'RT:SCA2 Solicitud', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Solicitud.idSolicitud', operator:"=", value: if(a!isNotNullOrEmpty(pv!idSolicitudExistente), tostring(pv!idSolicitudExistente), pv!idSolicitud))}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: false), "data", {}),1,null),'RT:SCA2 Solicitud.createdAt',null), now()), 'RT:SCA2 Solicitud.createdBy': a!defaultValue(index(index(index(a!queryRecordType( recordType: 'RT:SCA2 Solicitud', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Solicitud.idSolicitud', operator:"=", value: if(a!isNotNullOrEmpty(pv!idSolicitudExistente), tostring(pv!idSolicitudExistente), pv!idSolicitud))}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: false), "data", {}),1,null),'RT:SCA2 Solicitud.createdBy',null), pp!initiator), 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator)}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N6 (encadenada) | R: `sca2_solicitud`<br>W: `sca2_solicitud` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N207 Registrar llamada generarStudAnul**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD Alta", 'RT:SCA2 Llamada Servicio.nodo': "generarStudAnul", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_generarStudAnul", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N5 (encadenada) | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N6 · Registrar error | `SCA2 Error.codigo = a!defaultValue(pv!wrCodigo, "ALTA_ERROR")`<br>`SCA2 Error.estado = "PENDIENTE"` |
| N8 · Write Datos | `SCA2 Datos Solicitud.estadosolicitud = "ALTA"` |
| N9 · Write Solicitud | `SCA2 Solicitud.estadoSolicitud = "ALTA"`<br>`SCA2 Transicion.estadoOrigen = ""`<br>`SCA2 Transicion.estadoDestino = "ALTA"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Alta", idSolicitud: pv!idSolicitud, version: 1)`<br>`SCA2 Transicion.resultado = "OK"` |
| N201 · Capturar error de escritura de los motivos reales | `wrCodigo ← "WRITE_FAIL"` |
| N203 · Capturar error de escritura de la solicitud | `wrCodigo ← "WRITE_FAIL"` |
| N205 · Capturar error de escritura de los datos de la solicitud | `wrCodigo ← "WRITE_FAIL"` |
| N206 · Guardar solicitud con error | `SCA2 Solicitud.estadoSolicitud = "ALTA"` |
| N207 · Registrar llamada generarStudAnul | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |

## SCA2 CMD Mecanizar {#sca2-cmd-mecanizar}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-4cfc-8000-66d3-7f0000014e7a` / `53.0` |
| Constante(s) | `SCA2_PM_CMD_MECANIZAR` |
| Arranque desde PM | SCA2 CMD MarcarErrorRelanzado N14 (asíncrono) |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 24, `INITIATOR` × 3 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `contacto` | Map | Variable | No expuesto | Consumida por ¿Inducir Verti?; usos: N331; Asignada por Cargar solicitud; destinos: N16 |
| `err` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N12; Asignada por Crear Autorización; destinos: N10, N8, N305 |
| `flagVerti` | Boolean | Variable | No expuesto | Asignada por Cargar solicitud; destinos: N16 |
| `guardarMecanizacion` | Map | Variable | No expuesto | Asignada por Guardar Mecanización; destinos: N8 |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Write Éxito; usos: N13, N12, N8, N7, N5, N3, N16, N300, N301, N303, N306, N308, N309, N325, N320, N322, N326, N331, N340, N332, N333, N334, N342, N343, N344 |
| `idTarea` | Text | Parámetro opcional | No expuesto | Consumida por Write Éxito; usos: N13, N5, N306, N320, N334 |
| `nodoError` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N12, N306, N320; Asignada por Guardar Mecanización; destinos: N8, N305, N306, N312, N315, N320, N340 |
| `numGestion` | Text | Variable | No expuesto | Consumida por ANL Alta; usos: N301; Asignada por Guardar Mecanización; destinos: N8 |
| `sol` | Map | Variable | No expuesto | Consumida por Write Éxito; usos: N13, N12, N10, N9, N8, N7, N6, N5, N4, N3, N16, N301, N306, N308, N309, N324, N320, N326, N332, N334; Asignada por Preparar actualización; destinos: N308, N325 |
| `success` | Boolean | Variable | No expuesto | Consumida por Success Autoriz?; usos: N11, N9, N310; Asignada por Crear Autorización; destinos: N10, N8, N305 |
| `resultBody` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N12, N315; Asignada por Crear Autorización; destinos: N10, N8, N305 |
| `verti` | Boolean | Parámetro opcional | No expuesto | Consumida por Inducción VERTI?; usos: N6 |
| `wrErr` | Boolean | Variable | No expuesto | Consumida por ¿Falló la escritura del resultado de mecanización?; usos: N200, N202, N204, N313, N321; Asignada por Write Éxito; destinos: N13, N5, N306, N320, N333 |
| `wrErrMsg` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N12; Asignada por Write Éxito; destinos: N13, N5, N306, N312, N315, N320, N333 |
| `wrCodigo` | Text | Variable | No expuesto | Consumida por Write Éxito; usos: N13, N12, N5, N306, N320, N333; Asignada por Write Éxito; destinos: N13, N5, N306, N312, N315, N320, N333 |
| `wrNodo` | Text | Variable | No expuesto | Consumida por Write Éxito; usos: N13, N5, N306, N320, N333; Asignada por Write Éxito; destinos: N13, N5, N306, N312, N315, N320, N333 |
| `rolNse` | Text | Parámetro opcional | No expuesto | Consumida por Guardar tarea de Verti; usos: N7, N301 |
| `mcaReservaPrima` | Text | Parámetro opcional | No expuesto | Consumida por Guardar tarea de Verti; usos: N7, N301, N340 |
| `importeRsvPrima` | Text | Parámetro opcional | No expuesto | Consumida por Guardar tarea de Verti; usos: N7, N301 |
| `observaciones` | Text | Parámetro opcional | No expuesto | Consumida por Success Mecanización?; usos: N9, N7, N301, N308, N324 |
| `desbloqueoAnulacion` | Text | Variable | No expuesto | Consumida por ¿ANL desbloqueada?; usos: N304; Asignada por Consultar ANL; destinos: N303 |
| `estadoAnl` | Text | Variable | No expuesto | Consumida por ¿ANL desbloqueada?; usos: N304; Asignada por Consultar ANL; destinos: N303 |
| `contadorAnl` | Number (Integer) | Variable | No expuesto | Consumida por Consultar ANL; usos: N303; Asignada por Consultar ANL; destinos: N303 |
| `polizaVigente` | Text | Variable | No expuesto | Consumida por Construir consulta mecanización; usos: N309; Asignada por Preparar actualización; destinos: N308 |
| `numSituacion` | Text | Variable | No expuesto | Consumida por Construir consulta mecanización; usos: N309; Asignada por Preparar actualización; destinos: N308 |
| `centroEmisor` | Text | Variable | No expuesto | Consumida por Construir consulta mecanización; usos: N309; Asignada por Preparar actualización; destinos: N308 |
| `consultaMecanizacion` | Map | Variable | No expuesto | Consumida por Actualizar Mecanización; usos: N305; Asignada por Construir consulta mecanización; destinos: N309 |
| `contadorActualizar` | Number (Integer) | Variable | No expuesto | Consumida por ¿Actualizar mecanización OK?; usos: N310, N311; Asignada por Preparar actualización; destinos: N308, N311 |
| `sgcFinRes` | Any Type | Variable | No expuesto | Asignada por Finalizar gestión SGC; destinos: N326 |
| `inducirVerti` | Boolean | Parámetro opcional | No expuesto | No se identificó uso en expresiones serializadas |
| `bloqueoCentral` | Any Type | Variable | No expuesto | Asignada por Bloquear póliza en Central (NEW); destinos: N340 |
| `concluidaAnl` | Boolean | Variable | No expuesto | Consumida por ¿ANL desbloqueada?; usos: N304; Asignada por Consultar ANL; destinos: N303 |
| `contadorRespuestaAnl` | Number (Integer) | Variable | No expuesto | Consumida por Consultar ANL; usos: N303, N304; Asignada por Consultar ANL; destinos: N303 |
| `guardarAutorizacion` | Text | Variable | No expuesto | Asignada por Preparar actualización; destinos: N308 |
| `induccionProcessId` | Number (Integer) | Variable | No expuesto | Consumida por Write cierre Tarea INDUCCION; usos: N333; Asignada por Inducción Verti (CMP) [SUB encadenado]; destinos: N334 |
| `llamadaInicio` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N342, N343, N344; Asignada por Crear Autorización; destinos: N10, N8, N305 |
| `llamadaFin` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N342, N343, N344; Asignada por Crear Autorización; destinos: N10, N8, N305 |
| `llamadaOk` | Boolean | Variable | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N342, N343, N344; Asignada por Crear Autorización; destinos: N10, N8, N305 |
| `llamadaHttp` | Number (Integer) | Variable | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N342, N343, N344; Asignada por Crear Autorización; destinos: N10, N8, N305 |
| `llamadaMsg` | Text | Variable | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N342, N343, N344; Asignada por Crear Autorización; destinos: N10, N8, N305 |
| `llamadaWrErr` | Boolean | Variable | No expuesto | Asignada por Registrar llamada Crear Autorización; destinos: N342, N343, N344 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n16
    n2(["N2 · End"])
    n3{"N3 · ¿Ya ejecutado?"}
    %% N3 C1 → N2: and(index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0, tostring(a!defaultValue(index(index(pv!sol, "estado", null), "interfazActiva", null), "")) <> "VERTI")
    n3 -->|"C1 · Sí"| n2
    n3 -->|"D"| n4
    n4{"N4 · ¿Caducada?"}
    %% N4 C1 → N5: now() >= a!defaultValue(index(index(pv!sol,"estado",null),"caducidadTarea",null), a!defaultValue(index(index(pv!sol,"estado",null),"fechaDietario",null), adddays(now(),1)))
    n4 -->|"C1 · Caducada"| n5
    n4 -->|"D"| n6
    n5["N5 · Write Caducada"]
    n5 -->  n204
    n6{"N6 · Inducción VERTI?"}
    %% N6 C1 → N7: and(a!defaultValue(pv!verti, false), tostring(a!defaultValue(index(index(pv!sol, "estado", null), "interfazActiva", null), "")) <> "VERTI")
    n6 -->|"C1 · VERTI"| n7
    n6 -->|"D"| n8
    n7["N7 · Guardar tarea de Verti"]
    n7 -->  n202
    n8["N8 · Guardar Mecanización"]
    n8 -->  n343
    n9{"N9 · Success Mecanización?"}
    %% N9 C1 → N340: and(a!defaultValue(pv!success, false) = true, tostring(a!defaultValue(index(index(pv!sol,"estado",null),"origenPoliza",null), "")) = "wAutemis", or(tostring(a!defaultValue(pv!observaciones, "")) = "00000005", tostring(a!defaultValue(pv!observaciones, "")) = "00000006"))
    n9 -->|"C1 · Sí: wAutemis pdte. aceptar → Autorización"| n340
    %% N9 C2 → N13: a!defaultValue(pv!success, false) = true
    n9 -->|"C2 · Sí · a!defaultValue(pv!success, false) = true"| n13
    n9 -->|"D"| n12
    n10["N10 · Crear Autorización"]
    n10 -->  n342
    n11{"N11 · Success Autoriz?"}
    %% N11 C1 → N13: pv!success
    n11 -->|"C1 · Sí · pv!success"| n13
    n11 -->|"D"| n12
    n12["N12 · Registrar error"]
    n12 -->  n2
    n13["N13 · Write Éxito"]
    n13 -->  n200
    n16["N16 · Cargar solicitud"]
    n16 -->  n3
    n200{"N200 · ¿Falló la escritura del resultado de mecanización?"}
    %% N200 C1 → N12: a!defaultValue(pv!wrErr, false)
    n200 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n12
    n200 -->|"D"| n300
    n202{"N202 · ¿Falló la escritura de la tarea de Verti?"}
    %% N202 C1 → N12: a!defaultValue(pv!wrErr, false)
    n202 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n12
    n202 -->|"D"| n2
    n204{"N204 · ¿Falló la escritura del estado caducado?"}
    %% N204 C1 → N12: a!defaultValue(pv!wrErr, false)
    n204 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n12
    n204 -->|"D"| n2
    n300{"N300 · ¿ANL ya creada?"}
    %% N300 C1 → N331: a!isNotNullOrEmpty(index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null))
    n300 -->|"C1 · Sí"| n331
    n300 -->|"D"| n301
    n301["N301 · ANL Alta"]
    n301 -->  n331
    n302["N302 · Esperar ANL"]
    n302 -->  n303
    n303["N303 · Consultar ANL"]
    n303 -->  n304
    n304{"N304 · ¿ANL desbloqueada?"}
    %% N304 C1 → N308: and( or(a!isNotNullOrEmpty(pv!desbloqueoAnulacion), a!isNotNullOrEmpty(pv!estadoAnl)), a!defaultValue(pv!concluidaAnl, false) = true )
    n304 -->|"C1 · Sí (concluida)"| n308
    %% N304 C2 → N308: and( a!isNotNullOrEmpty(pv!estadoAnl), tostring(pv!estadoAnl) <> "1" )
    n304 -->|"C2 · Rechazada"| n308
    %% N304 C3 → N302: a!defaultValue(pv!contadorRespuestaAnl, 0) < 288
    n304 -->|"C3 · Reintentar"| n302
    n304 -->|"D"| n312
    n305["N305 · Actualizar Mecanización"]
    n305 -->  n344
    n306["N306 · Guardar mecanización correcta"]
    n306 -->  n313
    n308["N308 · Preparar actualización"]
    n308 -->  n309
    n309["N309 · Construir consulta mecanización"]
    n309 -->  n305
    n310{"N310 · ¿Actualizar mecanización OK?"}
    %% N310 C1 → N306: a!defaultValue(pv!success, false)
    n310 -->|"C1 · Sí · a!defaultValue(pv!success, false)"| n306
    %% N310 C2 → N311: a!defaultValue(pv!contadorActualizar, 0) < 3
    n310 -->|"C2 · Reintentar · a!defaultValue(pv!contadorActualizar, 0) #60; 3"| n311
    n310 -->|"D"| n315
    n311["N311 · Reintentar actualización"]
    n311 -->  n305
    n312["N312 · Error timeout ANL"]
    n312 -->  n12
    n313{"N313 · ¿Write mecanización fail?"}
    %% N313 C1 → N12: a!defaultValue(pv!wrErr, false)
    n313 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n12
    n313 -->|"D"| n325
    n315["N315 · Error actualización mecanización"]
    n315 -->  n12
    n320["N320 · Write Cambio nivel"]
    n320 -->  n321
    n321{"N321 · ¿Write cambio nivel fail?"}
    %% N321 C1 → N12: a!defaultValue(pv!wrErr, false)
    n321 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n12
    n321 -->|"D"| n322
    n322["N322 · Start CrearAccion"]
    n322 -->  n2
    n324{"N324 · ¿wAutemis pdte. aceptar?"}
    %% N324 C1 → N302: and(tostring(index(index(pv!sol,"estado",null),"origenPoliza",null)) = "wAutemis", or(tostring(pv!observaciones) = "00000005", tostring(pv!observaciones) = "00000006"))
    n324 -->|"C1 · Sí: esperar ANL"| n302
    n324 -->|"D"| n325
    n325["N325 · Recargar solicitud"]
    n325 -->  n326
    n326["N326 · Finalizar gestión SGC"]
    n326 -->  n320
    n331{"N331 · ¿Inducir Verti?"}
    %% N331 C1 → N332: and(not(rule!SCA2_vieneDeAccionAdministrativa(idSolicitud: pv!idSolicitud)), a!localVariables( local!lista: a!defaultValue(index(pv!contacto, "listaContactos", {}), {}), if( a!isNullOrEmpty(local!lista), false, or( a!forEach( items: local!lista, expression: or( tostring(index(fv!item, "codContacto", "")) = "VERTI", tostring(index(fv!item, "codContacto", "")) = "VENCIMIENTO" ) ) ) ) ))
    n331 -->|"C1 · Sí (contacto VERTI/VENCIMIENTO)"| n332
    n331 -->|"D"| n324
    n332["N332 · Guardar tarea de inducción"]
    n332 -->  n334
    n332 -->  n324
    n333["N333 · Write cierre Tarea INDUCCION"]
    n333 -->  n341
    n334["N334 · Inducción Verti (CMP) [SUB encadenado]"]
    n334 -->  n333
    n340["N340 · Bloquear póliza en Central (NEW)"]
    n340 -->  n10
    n341(["N341 · End Inducción"])
    n342["N342 · Registrar llamada Crear Autorización"]
    n342 -->  n11
    n343["N343 · Registrar llamada Guardar Mecanización"]
    n343 -->  n9
    n344["N344 · Registrar llamada Actualizar Mecanización"]
    n344 -->  n310
```

![Grafo de SCA2 CMD Mecanizar](img/89-bpm-sca2-cmd-mecanizar.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N16 (encadenada) | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 ¿Ya ejecutado?**<br>XOR · `core.4` | — | — | C1 → N2 · Sí: `and(index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0, tostring(a!defaultValue(index(index(pv!sol, "estado", null), "interfazActiva", null), "")) <> "VERTI")`<br>→ N4 · D (encadenada) | Llamadas: `SCA2_claveIdempotencia`<br>R: `sca2_transicion` | C1 → N2 · Sí |
| **N4 ¿Caducada?**<br>XOR · `core.4` | — | — | C1 → N5 · Caducada: `now() >= a!defaultValue(index(index(pv!sol,"estado",null),"caducidadTarea",null), a!defaultValue(index(index(pv!sol,"estado",null),"fechaDietario",null), adddays(now(),1)))`<br>→ N6 · D (encadenada) | — | C1 → N5 · Caducada |
| **N5 Write Caducada**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "CADUCADA", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.procesoActivo': "MECANIZAR"), if(a!isNotNullOrEmpty(pv!idTarea), 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "FINALIZADA", 'RT:SCA2 Tarea.fechaCierre': now()), {}), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "CADUCADA", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud)}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Caducada", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N204 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N6 Inducción VERTI?**<br>XOR · `core.4` | — | — | C1 → N7 · VERTI: `and(a!defaultValue(pv!verti, false), tostring(a!defaultValue(index(index(pv!sol, "estado", null), "interfazActiva", null), "")) <> "VERTI")`<br>→ N8 · D (encadenada) | — | No verificado |
| **N7 Guardar tarea de Verti**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': rule!SCA2_obtenerIdTareaPendiente(idSolicitud: pv!idSolicitud, tipo: "VERTI"), 'RT:SCA2 Tarea.idSolicitud': pv!idSolicitud, 'RT:SCA2 Tarea.numPoliza': index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null), 'RT:SCA2 Tarea.nombreTarea': "Gestión VERTI/Vencimiento", 'RT:SCA2 Tarea.tipo': "VERTI", 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.asignadoA': if(and(tointeger(index(index(pv!sol,"estado",null),"nivelIntervencion",null)) <> 1,index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null) = "CE_MF_SI24_EXPERTO"),null, index(index(pv!sol,"estado",null),"usuario",null)), 'RT:SCA2 Tarea.propietario': index(index(pv!sol,"estado",null),"usuario",null), 'RT:SCA2 Tarea.grupo': "SCA2 Users", 'RT:SCA2 Tarea.prioridad': "MEDIA", 'RT:SCA2 Tarea.fechaCreacion': now(), 'RT:SCA2 Tarea.fechaCaducidad': a!defaultValue(index(index(pv!sol,"estado",null),"caducidadTarea",null), adddays(now(), 7)), 'RT:SCA2 Tarea.tokenTarea': left("MEC:" & a!defaultValue(pv!observaciones, "") & "&#124;" & a!defaultValue(pv!rolNse, "") & "&#124;" & a!defaultValue(pv!mcaReservaPrima, "") & "&#124;" & a!defaultValue(pv!importeRsvPrima, ""), 64)), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "EN_ACCION", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.interfazActiva': "VERTI", 'RT:SCA2 Solicitud.procesoActivo': "MECANIZAR")}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N202 | Llamadas: `SCA2_obtenerIdTareaPendiente`<br>R: `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N8 Guardar Mecanización**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `0c4d5c72-4b1d-4834-9ebd-73500bee7a55`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `=cons!SCAC_TXT_CORE7_ENDPOINT`<br>`consulta` `= 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}guardarMecanizacion'(MSEGuardarMecanizacion: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mSEGuardarMecanizacionDTO'(idSolicitud: index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"idsolicitud",null), idGestionSGC: index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"idgestionsgc",null), nivelIntervencion: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null),1), infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(codCiaUsuario: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null), nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null))))`<br>`inicioLlamada` `=now()` | `Success` → `success`<br>`Result` (sin destino expuesto)<br>`Error` → `err`<br>`ConnectedSystem` (sin destino expuesto)<br>`if(ac!Success, rule!SCA2_mapSalidaRespuestaMecanizar(body: ac!Result.body, success: ac!Success), a!map(success: false, error: tostring(ac!Error)))` → `guardarMecanizacion`<br>`a!localVariables( local!gestiones: a!defaultValue(rule!SCA2_consultarUltimaGestionREST(nuuma: index(index(pv!sol, "datosPerfilesPca", null), "nuuma", null)), {}), local!pos: if( a!isNullOrEmpty(local!gestiones), {}, wherecontains( tostring(pv!idSolicitud), touniformstring(a!forEach(items: local!gestiones, expression: tostring(index(fv!item, "numSolicitud", "")))) ) ), tostring( if( a!isNullOrEmpty(local!pos), index(index(local!gestiones, 1, null), "numGestion", ""), index(index(local!gestiones, index(local!pos, count(local!pos), null), null), "numGestion", "") ) ) )` → `numGestion`<br>`"Guardar Mecanización"` → `nodoError`<br>`ac!Result.body` → `resultBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N343 (encadenada) | Llamadas: `SCA2_consultarUltimaGestionREST`, `SCA2_mapSalidaRespuestaMecanizar`<br>Integraciones: `SCA2_guardarMecanizacionIntegracion`, `SCA2_consultarUltimaGestionIntegracion` | `Success` → `success`<br>`Error` → `err`<br>`"Guardar Mecanización"` → `nodoError` |
| **N9 Success Mecanización?**<br>XOR · `core.4` | — | — | C1 → N340 · Sí: wAutemis pdte. aceptar → Autorización: `and(a!defaultValue(pv!success, false) = true, tostring(a!defaultValue(index(index(pv!sol,"estado",null),"origenPoliza",null), "")) = "wAutemis", or(tostring(a!defaultValue(pv!observaciones, "")) = "00000005", tostring(a!defaultValue(pv!observaciones, "")) = "00000006"))`<br>C2 → N13 · Sí: `a!defaultValue(pv!success, false) = true`<br>→ N12 · D | — | No verificado |
| **N10 Crear Autorización**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `66abbc83-fb77-44ab-b506-92177ff3d292`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGestionarAutorizacionesPCA"`<br>`consulta` `= 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}crearAutorizacion'(MSECrearAutorizacion: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mSECrearAutorizacionDTO'(codSolicitud: index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"idsolicitud",null), codPca: "", descPca: "", mcaAutorizada: "", nivelIntervencion: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null),1), numSgo: "", fecAnulAutorizada: "", infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(codCiaUsuario: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null), nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null)), codEstado: "", codGestion: "", tipoAutorizacion: "", codCentroEmisor: "", codEquipoEmis: ""))`<br>`inicioLlamada` `=now()` | `Success` → `success`<br>`Result` (sin destino expuesto)<br>`Error` → `err`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Result.body` → `resultBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N342 (encadenada) | Integraciones: `SCA2_crearAutorizacionIntegracion` | `Success` → `success`<br>`Error` → `err` |
| **N11 Success Autoriz?**<br>XOR · `core.4` | — | — | C1 → N13 · Sí: `pv!success`<br>→ N12 · D | — | No verificado |
| **N12 Registrar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Mecanizar", nodo: pv!nodoError, codigo: a!defaultValue(pv!wrCodigo, "MECANIZAR_ERROR")), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Error.nodo': pv!nodoError, 'RT:SCA2 Error.codigo': a!defaultValue(pv!wrCodigo, "MECANIZAR_ERROR"), 'RT:SCA2 Error.mensaje': a!defaultValue(pv!wrErrMsg, joinarray(tostring(pv!err), " ")), 'RT:SCA2 Error.payload': a!defaultValue(if(search("<faultstring>", tostring(pv!resultBody))>0,index(split(index(split(tostring(pv!resultBody),"<faultstring>"),2,""),"</faultstring>"),1,""),null), a!defaultValue(tostring(pv!resultBody), a!defaultValue(if(search("<faultstring>", tostring(pv!resultBody))>0,index(split(index(split(tostring(pv!resultBody),"<faultstring>"),2,""),"</faultstring>"),1,""),null), a!defaultValue(tostring(pv!resultBody), a!defaultValue(if(search("<faultstring>", tostring(pv!resultBody))>0,index(split(index(split(tostring(pv!resultBody),"<faultstring>"),2,""),"</faultstring>"),1,""),null),a!defaultValue(tostring(pv!resultBody), joinarray(tostring(pv!err), " &#124; "))))))), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Mecanizar", nodo: pv!nodoError, codigo: a!defaultValue(pv!wrCodigo, "MECANIZAR_ERROR")), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now()), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "ERROR", 'RT:SCA2 Solicitud.nodoRelanzar': pv!nodoError, 'RT:SCA2 Solicitud.error': a!defaultValue(tostring(pv!resultBody), a!defaultValue(tostring(pv!resultBody), a!defaultValue(tostring(pv!resultBody), joinarray(tostring(pv!err), " &#124; ")))), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), if(index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))),a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"ERROR")}), pagingInfo: a!pagingInfo(startIndex:1,batchSize:1), fetchTotalCount:true),"totalCount",0)=0, 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "ERROR", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), 'RT:SCA2 Transicion.resultado': "ERROR", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), {})}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`, `sca2_transicion`<br>W: `sca2_error`, `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N13 Write Éxito**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "MECANIZADA", 'RT:SCA2 Solicitud.mecanizacionRealizada': false, 'RT:SCA2 Solicitud.procesoActivo': "ANL", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), if(a!isNotNullOrEmpty(pv!idTarea), 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "PENDIENTE"), {}), a!forEach(items: if(tostring(a!defaultValue(index(index(pv!sol,"estado",null),"interfazActiva",null),""))="VERTI", index(a!queryRecordType(recordType: 'RT:SCA2 Tarea', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'RT:SCA2 Tarea.idSolicitud', operator:"=", value: pv!idSolicitud), a!queryFilter(field:'RT:SCA2 Tarea.id', operator:"<>", value: tointeger(pv!idTarea)), a!queryFilter(field:'RT:SCA2 Tarea.tipo', operator:"=", value:"MECANIZAR"), a!queryFilter(field:'RT:SCA2 Tarea.estado', operator:"=", value:"PENDIENTE")}), fields: {'RT:SCA2 Tarea.id'}, pagingInfo: a!pagingInfo(startIndex:1, batchSize:10), fetchTotalCount:false),"data",{}), {}), expression: 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': fv!item['RT:SCA2 Tarea.id'], 'RT:SCA2 Tarea.estado': "COMPLETADA", 'RT:SCA2 Tarea.fechaCierre': now())), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "MECANIZADA", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)) & if(tostring(a!defaultValue(index(index(pv!sol,"estado",null),"interfazActiva",null),""))="VERTI","&#124;VERTI",""), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud)}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Éxito", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N200 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`, `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N16 Cargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `sol` `= rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol` | `rule!SCA2_flagVerti(nuuma: index(index(ac!sol,"datosPerfilesPca",null),"nuuma",null), codCia: index(index(ac!sol,"datosPerfilesPca",null),"codcompania",null))` → `flagVerti`<br>`rule!SCA2_determinarContacto(numPoliza: index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null), codCia: index(index(ac!sol,"datosPerfilesPca",null),"codcompania",null), canalEntrada: a!defaultValue(index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"canalentrada",null), index(index(ac!sol,"estado",null),"canal",null)), lineaNegocio: a!defaultValue(index(index(ac!sol,"datosPoliza",null),"lineadenegocio",null), index(index(ac!sol,"estado",null),"lineaNegocio",null)), claveProduccion: a!defaultValue(index(index(ac!sol,"datosPolizaAutos",null),"claveproduccion",null), a!defaultValue(index(index(ac!sol,"datosPolizaHogar",null),"claveproduccion",null), a!defaultValue(index(index(ac!sol,"datosPoliza",null),"claveproduccion",null), ""))), codigoCatalogacion: tointeger(index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"catalogacion",null)), codigoMotivoAnulacion: tointeger(index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"codmotivo",null)), codigoCausaAnulacion: tointeger(index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"codcausa",null)), fechaAnulacion: if(a!isNullOrEmpty(index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"fecanulacion",null)), "", datetext(todate(index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"fecanulacion",null)), "yyyy-MM-dd")), codDetalleAnulacion: tostring(a!defaultValue(index(index(index(ac!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"coddetalle",null), "")), codSolicitud: pv!idSolicitud, nuuma: index(index(ac!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(ac!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(ac!sol,"datosPerfilesPca",null),"codsubperfil",null), anulaTecnico: a!defaultValue(index(index(ac!sol,"datosProductor",null),"anulatecnicos",null), false), anulaExperto: a!defaultValue(index(index(ac!sol,"datosProductor",null),"anulaexpertos",null), false))` → `contacto` | → N3 (encadenada) | Llamadas: `SCA2_cargarSolicitud`, `SCA2_determinarContacto`, `SCA2_flagVerti`<br>Integraciones: `SCA2_guardarContactoIntegracion`, `SCA2_determinarContactoREST`, `SCA2_obtenerEstComNuumaIntegracion`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N200 ¿Falló la escritura del resultado de mecanización?**<br>XOR · `core.4` | — | — | C1 → N12 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N300 · D (encadenada) | — | No verificado |
| **N202 ¿Falló la escritura de la tarea de Verti?**<br>XOR · `core.4` | — | — | C1 → N12 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D | — | No verificado |
| **N204 ¿Falló la escritura del estado caducado?**<br>XOR · `core.4` | — | — | C1 → N12 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D | — | No verificado |
| **N300 ¿ANL ya creada?**<br>XOR · `core.4` | — | — | C1 → N331 · Sí: `a!isNotNullOrEmpty(index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null))`<br>→ N301 · D (encadenada) | Llamadas: `ANL_getAnulacionByFilter_qr`<br>Expansión no verificada: `ANL_getAnulacionByFilter_qr` | No verificado |
| **N301 ANL Alta**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`actualizarMecanizacion` `null()`<br>`catalogacion` `index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"catalogacion",null)`<br>`codCompania` `index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null)`<br>`codDivision`<br>`codPerfil` `index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null)`<br>`codProceso`<br>`codSubPerfil` `index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null)`<br>`codSubProceso`<br>`fechaAnulacion` `a!localVariables( local!cabR53: rule!SCA2_consultarCabeceraSolicitud(codSolicitud: pv!idSolicitud), local!fecCore: index(local!cabR53, "MSSConsultarCabecera", "fecAnulacion", null), if(rule!SCA2_esCoreNoDisponible(local!cabR53), xpathsnippet(null, "/*/soapenv:Body/*"), if(a!isNullOrEmpty(local!fecCore), index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosSolicitud",null),"fecanulacion",null), left(tostring(local!fecCore), 10))))`<br>`fechaVencimiento` `if(index(index(pv!sol,"estado",null),"origenPoliza",null) = "NSE-Hogar", index(index(pv!sol,"datosPolizaHogar",null),"fechadevencimiento",null), if(or(index(index(pv!sol,"estado",null),"origenPoliza",null) = "NSE-Autos", index(index(pv!sol,"estado",null),"origenPoliza",null) = "wAutemis", index(index(pv!sol,"estado",null),"origenPoliza",null) = "wAutemisM"), index(index(pv!sol,"datosPolizaAutos",null),"fechadevencimiento",null), null()))`<br>`idSolicitud` `pv!idSolicitud`<br>`importeReservaPrima` `if(a!isNullOrEmpty(pv!importeRsvPrima), "0", pv!importeRsvPrima)`<br>`indPaso`<br>`matricula` `index(index(index(rule!SCA2_construirSolicitudAnulacionAnl(idSolicitud: pv!idSolicitud),"datosPolizaAutos",null),"vehiculo",null),"matricula",null)`<br>`mcaReservaPrima` `if(a!isNullOrEmpty(pv!mcaReservaPrima), "N", pv!mcaReservaPrima)`<br>`motivoSGO` `if(pv!mcaReservaPrima = "S", "1", "11")`<br>`nifTomador` `a!defaultValue(index(index(pv!sol,"datosPoliza",null),"nifTomador",null), index(index(pv!sol,"datosPoliza",null),"niftomador",null))`<br>`nivelIntervencion` `index(index(pv!sol,"estado",null),"nivelIntervencion",null)`<br>`numGestion` `pv!numGestion`<br>`numPoliza` `index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null)`<br>`observaciones` `pv!observaciones`<br>`origenPoliza` `index(index(pv!sol,"estado",null),"origenPoliza",null)`<br>`rolNse` `pv!rolNse`<br>`rolNuuma` `pv!rolNse`<br>`solicitudAnulacion` `rule!SCA2_construirSolicitudAnulacionAnlTraducida(idSolicitud: pv!idSolicitud)`<br>`solicitudContexto` `rule!SCA2_construirContextoSolicitudAnl(idSolicitud: pv!idSolicitud)`<br>`tipoSolicitud` `pv!sol.estado.procesoActivo`<br>`pmUUID` `0002ea90-3244-8000-afaa-7f0000014e7a`<br>`isAsynchronous` `1`<br>`isTransparent` `1`<br>`inheritSecurity` `1`<br>`chainsInto` `0` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N331 (encadenada) | Llamadas: `SCA2_construirContextoSolicitudAnl`, `SCA2_construirSolicitudAnulacionAnl`, `SCA2_construirSolicitudAnulacionAnlTraducida`, `SCA2_consultarCabeceraSolicitud`, `SCA2_esCoreNoDisponible`<br>Integraciones: `SCA2_consultarCabeceraIntegracion`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N302 Esperar ANL**<br>Intermediate Consuming Event · `event.timer` | `delayFor` `5`<br>`delayUnit` `MINUTES` | — | → N303 (encadenada, override asignación) | — | No verificado |
| **N303 Consultar ANL**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `index(index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null), 'RT:ANL Anulacion.DESBLOQUEO_ANULACION', null)` → `desbloqueoAnulacion`<br>`index(index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null), 'RT:ANL Anulacion.ESTADO', null)` → `estadoAnl`<br>`a!defaultValue(pv!contadorAnl, 0) + 1` → `contadorAnl`<br>`a!defaultValue(index(index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null), 'RT:ANL Anulacion.CONCLUIDA', null), false)` → `concluidaAnl`<br>`a!localVariables( local!anl: index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null), if( or(a!isNotNullOrEmpty(index(local!anl, 'RT:ANL Anulacion.ESTADO', null)), a!isNotNullOrEmpty(index(local!anl, 'RT:ANL Anulacion.DESBLOQUEO_ANULACION', null))), a!defaultValue(pv!contadorRespuestaAnl, 0) + 1, 0 ) )` → `contadorRespuestaAnl` | → N304 | Llamadas: `ANL_getAnulacionByFilter_qr`<br>Expansión no verificada: `ANL_getAnulacionByFilter_qr` | No verificado |
| **N304 ¿ANL desbloqueada?**<br>XOR · `core.4` | — | — | C1 → N308 · Sí (concluida): `and( or(a!isNotNullOrEmpty(pv!desbloqueoAnulacion), a!isNotNullOrEmpty(pv!estadoAnl)), a!defaultValue(pv!concluidaAnl, false) = true )`<br>C2 → N308 · Rechazada: `and( a!isNotNullOrEmpty(pv!estadoAnl), tostring(pv!estadoAnl) <> "1" )`<br>C3 → N302 · Reintentar: `a!defaultValue(pv!contadorRespuestaAnl, 0) < 288`<br>→ N312 · D | — | No verificado |
| **N305 Actualizar Mecanización**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `8e4d4641-0604-4d23-95d6-41cec62fc1f1`<br>`endpoint` `=cons!SCAC_TXT_CORE7_ENDPOINT`<br>`consulta` `=pv!consultaMecanizacion`<br>`inicioLlamada` `=now()` | `Success` → `success`<br>`Result` (sin destino expuesto)<br>`Error` → `err`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Success` → `success`<br>`ac!Result.body` → `resultBody`<br>`"Actualizar Mecanización"` → `nodoError`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N344 | Integraciones: `SCA2_actualizarMecanizacionIntegracion` | `Success` → `success`<br>`Error` → `err`<br>`ac!Success` → `success`<br>`"Actualizar Mecanización"` → `nodoError` |
| **N306 Guardar mecanización correcta**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={ 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.mecanizacionRealizada': true, 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), if(a!isNotNullOrEmpty(pv!idTarea), 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "FINALIZADA", 'RT:SCA2 Tarea.fechaCierre': now()), {}), a!forEach(items: index(a!queryRecordType(recordType: 'RT:SCA2 Tarea', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'RT:SCA2 Tarea.idSolicitud', operator:"=", value: pv!idSolicitud), a!queryFilter(field:'RT:SCA2 Tarea.tipo', operator:"in", value:{"VERTI","MECANIZAR"}), a!queryFilter(field:'RT:SCA2 Tarea.estado', operator:"=", value:"PENDIENTE"), a!queryFilter(field:'RT:SCA2 Tarea.id', operator:"<>", value: a!defaultValue(tointeger(pv!idTarea), -1))}), fields: {'RT:SCA2 Tarea.id'}, pagingInfo: a!pagingInfo(startIndex:1, batchSize:10), fetchTotalCount:false),"data",{}), expression: 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': fv!item['RT:SCA2 Tarea.id'], 'RT:SCA2 Tarea.estado': "FINALIZADA", 'RT:SCA2 Tarea.fechaCierre': now())), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "MECANIZACION_OK", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()) , rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud) }`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Actualizar Mecanización", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Actualizar Mecanización", pv!nodoError)` → `nodoError`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "MECANIZACION_UPDATE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N313 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`, `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Actualizar Mecanización", pv!nodoError)` → `nodoError` |
| **N308 Preparar actualización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol`<br>`rule!SCA2_polizaVigente(numPoliza: index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null))` → `polizaVigente`<br>`index(rule!SCA2_obtenerAnulacion(idSolicitud: pv!idSolicitud), 'RT:ANL Anulacion.NUMERO_SUPLEMENTO', null)` → `numSituacion`<br>`index(index(rule!SCA2_consultarEquipos(codNuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null)), "MSSConsultarEquipos", null), "centro_emisor", null)` → `centroEmisor`<br>`1` → `contadorActualizar`<br>`a!localVariables( local!s: rule!SCA2_cargarSolicitud(pv!idSolicitud), local!polizaVigente: rule!SCA2_polizaVigente(numPoliza: index(index(index(local!s, "datosCompletosSolicitud", null), "datosBasicosSolicitud", null), "numpoliza", null)), local!dp: index(local!s, "datosPerfilesPca", null), if( and( tostring(a!defaultValue(index(index(local!s, "estado", null), "origenPoliza", null), "")) = "wAutemis", or(tostring(a!defaultValue(pv!observaciones, "")) = "00000005", tostring(a!defaultValue(pv!observaciones, "")) = "00000006") ), tostring(index(rule!SCA2_guardarAutorizacion(mseGuardarAutorizacionDTO: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mSEGuardarAutorizacionDTO'( codSolicitud: pv!idSolicitud, codPca: "", descPca: "", mcaAutorizada: if(local!polizaVigente = "A", "S", "N"), nivelIntervencion: a!defaultValue(index(index(local!s, "estado", null), "nivelIntervencion", null), 1), numSgo: "", fecAnulAutorizada: text(now(), "dd/MM/yyyy HH:mm:ss"), infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'( codCiaUsuario: index(local!dp, "codcompania", null), nuuma: index(local!dp, "nuuma", null), codPerfil: index(local!dp, "codperfil", null), codSubPerfil: index(local!dp, "codsubperfil", null) ), codEstado: if(local!polizaVigente = "A", "2", "3"), codGestion: "", tipoAutorizacion: "" )), "result", null)), "NO_APLICA" ) )` → `guardarAutorizacion` | → N309 | Llamadas: `SCA2_cargarSolicitud`, `SCA2_consultarEquipos`, `SCA2_guardarAutorizacion`, `SCA2_obtenerAnulacion`, `SCA2_polizaVigente`<br>Integraciones: `SCA2_consultarEquiposIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_consultarPolizasIntegracion`, `SCA2_guardarAutorizacionIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N309 Construir consulta mecanización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_construirConsultaActualizarMecanizacion(idSolicitud: pv!idSolicitud, polizaVigente: pv!polizaVigente, numSituacion: pv!numSituacion, centroEmisor: pv!centroEmisor, nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null), codCompania: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null))` → `consultaMecanizacion` | → N305 | Llamadas: `SCA2_construirConsultaActualizarMecanizacion` | No verificado |
| **N310 ¿Actualizar mecanización OK?**<br>XOR · `core.4` | — | — | C1 → N306 · Sí: `a!defaultValue(pv!success, false)`<br>C2 → N311 · Reintentar: `a!defaultValue(pv!contadorActualizar, 0) < 3`<br>→ N315 · D | — | No verificado |
| **N311 Reintentar actualización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `a!defaultValue(pv!contadorActualizar, 0) + 1` → `contadorActualizar` | → N305 | — | No verificado |
| **N312 Error timeout ANL**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Esperar ANL"` → `wrNodo`<br>`"Esperar ANL"` → `nodoError`<br>`"ANL_TIMEOUT"` → `wrCodigo`<br>`"ANL no ha concluido el ciclo (Central/NEW/SGO) en 24 h desde la respuesta de autorización/rechazo"` → `wrErrMsg` | → N12 | — | `"Esperar ANL"` → `nodoError` |
| **N313 ¿Write mecanización fail?**<br>XOR · `core.4` | — | — | C1 → N12 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N325 · D | — | No verificado |
| **N315 Error actualización mecanización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Actualizar Mecanización"` → `wrNodo`<br>`"Actualizar Mecanización"` → `nodoError`<br>`"MECANIZACION_UPDATE_FAIL"` → `wrCodigo`<br>`if(a!isNotNullOrEmpty(pv!resultBody), tostring(pv!resultBody), "La integración de mecanización falló tras 3 intentos.")` → `wrErrMsg` | → N12 | — | `"Actualizar Mecanización"` → `nodoError` |
| **N320 Write Cambio nivel**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.mecanizacionRealizada': true, 'RT:SCA2 Solicitud.procesoActivo': if(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))>=3,"FIN PROCESO","IR A NIVEL "&tostring(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))+1)), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), if(a!isNotNullOrEmpty(pv!idTarea), 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "FINALIZADA", 'RT:SCA2 Tarea.fechaCierre': now()), {}), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': if(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))>=3,"FIN PROCESO","IR A NIVEL "&tostring(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))+1)), 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar/CambioNivel", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Cambio nivel", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Cambio nivel", pv!nodoError)` → `nodoError`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_CAMBIO_NIVEL_FAIL", pv!wrCodigo)` → `wrCodigo` | → N321 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Cambio nivel", pv!nodoError)` → `nodoError` |
| **N321 ¿Write cambio nivel fail?**<br>XOR · `core.4` | — | — | C1 → N12 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N322 · D (encadenada) | — | No verificado |
| **N322 Start CrearAccion**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_CREAR_ACCION`<br>`ProcessParameters` `={idSolicitud: pv!idSolicitud}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N324 ¿wAutemis pdte. aceptar?**<br>XOR · `core.4` | — | — | C1 → N302 · Sí: esperar ANL: `and(tostring(index(index(pv!sol,"estado",null),"origenPoliza",null)) = "wAutemis", or(tostring(pv!observaciones) = "00000005", tostring(pv!observaciones) = "00000006"))`<br>→ N325 · D (encadenada) | — | No verificado |
| **N325 Recargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol` | → N326 (encadenada) | Llamadas: `SCA2_cargarSolicitud`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N326 Finalizar gestión SGC**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_finalizarGestionSGC(idSolicitud: pv!idSolicitud, sol: pv!sol, soloPayload: false)` → `sgcFinRes` | → N320 (encadenada) | Llamadas: `SCA2_finalizarGestionSGC`<br>Integraciones: `SCA2_refrescarCacheCabeceraIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`, `SCA2_consultarSolicitudesIntegracion`, `SCA2_APIClients_search`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_insertarNotificacionExternaIntegracion`, `SCA2_CargaGestionPCAIntegration`, `SCA2_consultaReservaPrima`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_visualizarDatosSolicitudIntegracion`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_Benefits`, `SCA2_consultaClaveVida`, `SCA2_consultarPolizasIntegracion`, `SCA2_consultaPropiedadClaveIntegracion`, `SCA2_APIClients_Address`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultaEstructuraComercialVida`, `SCA2_consultaDetalleSolicitudIntegracion`, `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion`, `SCA2_consultaClaveIntegracion`, `SCA2_comprobarPropietarioIntegracion`<br>Expansión no verificada: `CMP_APIClients_integralityDiscountPercent_POST`, `CMP_APIUsuarios_ObtenerRoles`, `CMP_obtenerNuuma`, `SCA_CMP_APIClients_Perfil`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N331 ¿Inducir Verti?**<br>XOR · `core.4` | — | — | C1 → N332 · Sí (contacto VERTI/VENCIMIENTO): `and(not(rule!SCA2_vieneDeAccionAdministrativa(idSolicitud: pv!idSolicitud)), a!localVariables( local!lista: a!defaultValue(index(pv!contacto, "listaContactos", {}), {}), if( a!isNullOrEmpty(local!lista), false, or( a!forEach( items: local!lista, expression: or( tostring(index(fv!item, "codContacto", "")) = "VERTI", tostring(index(fv!item, "codContacto", "")) = "VENCIMIENTO" ) ) ) ) ))`<br>→ N324 · D (encadenada) | Llamadas: `SCA2_vieneDeAccionAdministrativa`<br>Integraciones: `SCA2_consultaGestionIntegracion` | No verificado |
| **N332 Guardar tarea de inducción**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': rule!SCA2_obtenerIdTareaPendiente(idSolicitud: pv!idSolicitud, tipo: "INDUCCION"), 'RT:SCA2 Tarea.idSolicitud': pv!idSolicitud, 'RT:SCA2 Tarea.numPoliza': index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null), 'RT:SCA2 Tarea.nombreTarea': "Inducción Verti/Vencimiento (componente)", 'RT:SCA2 Tarea.tipo': "INDUCCION", 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.asignadoA': index(index(pv!sol,"estado",null),"usuario",null), 'RT:SCA2 Tarea.propietario': index(index(pv!sol,"estado",null),"usuario",null), 'RT:SCA2 Tarea.fechaCreacion': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N334 (encadenada)<br>→ N324 | Llamadas: `SCA2_obtenerIdTareaPendiente`<br>R: `sca2_tarea`<br>W: `sca2_tarea` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N333 Write cierre Tarea INDUCCION**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables(local!t: index(index(a!queryRecordType(recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Tarea.tipo', operator: "=", value: "INDUCCION"), a!queryFilter(field: 'RT:SCA2 Tarea.estado', operator: "=", value: "PENDIENTE")}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: a!sortInfo(field: 'RT:SCA2 Tarea.id', ascending: false)), fetchTotalCount: false), "data", {}), 1, null), if(a!isNullOrEmpty(local!t), {}, {'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': index(local!t, 'RT:SCA2 Tarea.id', null), 'RT:SCA2 Tarea.estado': "COMPLETADA", 'RT:SCA2 Tarea.fechaCierre': now(), 'RT:SCA2 Tarea.proceso': tostring(pv!induccionProcessId))}))`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write cierre Tarea INDUCCION", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N341 (encadenada) | R: `sca2_tarea`<br>W: `sca2_tarea` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N334 Inducción Verti (CMP) [SUB encadenado]**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`aplicacion` `"SCA"`<br>`cliente` `a!map(idCliente: index(index(rule!SCA_obtenerDatosCabecera(numPoliza: index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null), idSolicitud: pv!idSolicitud),"datosCliente",null),"idCliente",null))`<br>`codCia` `a!defaultValue(index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null), "41")`<br>`entidad` `"00"`<br>`inducirA` `1`<br>`nPoliza` `index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null)`<br>`numPresupuesto`<br>`nuuma` `index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null)`<br>`perfilSi24` `or(index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null) = "CE_MF_SI24", index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null) = "CE_MF_BK")`<br>`poliza41`<br>`producto` `index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"codproducto",null)`<br>`registroReintento`<br>`tipoInduccion` `a!localVariables( local!tokenTareaMec: if( a!isNullOrEmpty(pv!idTarea), "", tostring( index( index( index( a!queryRecordType( recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.tokenTarea'}, filters: a!queryFilter( field: 'RT:SCA2 Tarea.id', operator: "=", value: tointeger(pv!idTarea) ), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: false ), "data", {} ), 1, null ), 'RT:SCA2 Tarea.tokenTarea', "" ) ) ), local!opcion: if( and(left(local!tokenTareaMec, 6) = "VERTI:", len(local!tokenTareaMec) > 6), upper(trim(right(local!tokenTareaMec, len(local!tokenTareaMec) - 6))), "" ), if( local!opcion = "VERTI VENCIMIENTO", "A", if(local!opcion = "VENCIMIENTO", "V", if(local!opcion = "VERTI", "I", "I")) ) )`<br>`usuarioAppian` `user(pp!initiator, "username")`<br>`pmUUID` `0002ea05-adcc-8000-8c7a-7f0000014e7a`<br>`isAsynchronous` `0`<br>`isTransparent` `1`<br>`inheritSecurity` `0`<br>`chainsInto` `1` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto)<br>`ac!subProcessID` → `induccionProcessId` | → N333 (encadenada) | Llamadas: `SCA_obtenerDatosCabecera`<br>Expansión no verificada: `SCA_obtenerDatosCabecera`<br>R: `sca2_tarea` | No verificado |
| **N340 Bloquear póliza en Central (NEW)**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `a!localVariables(local!t: rule!SCA2_construirSolicitudAnulacionAnlTraducida(idSolicitud: pv!idSolicitud), local!ds: index(index(local!t,"datosCompletosSolicitud",null),"datosSolicitud",null), local!dp: index(local!t,"datosPerfilesPca",null), rule!SCA2_bloquearPolizaEnCentralIntegracion(host: cons!SCA2_WEBSERVICES_URL, endpoint: "RecubrirNew_be-web/ws/GestionarAnulacionesPolizasAutosNew", consulta: 'type!{http://ws.recubrirnew.gaia.mapfre.com/}bloquearPolizaEnCentral'(MSEBloquearPolizaEnCentral: 'type!{http://ws.recubrirnew.gaia.mapfre.com/}mseBloquearPolizaEnCentral'(numPoliza: index(index(index(local!t,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numPoliza",null), perfilUsr: index(local!dp,"codPerfil",null), nuuma: index(local!dp,"nuuma",null), reservaPrima: if( or(tostring(a!defaultValue(pv!mcaReservaPrima, "")) = "Sí", tostring(a!defaultValue(pv!mcaReservaPrima, "")) = "S"), "S", "N"), codMotivo: index(local!ds,"codMotivo",null), codDetalle: index(local!ds,"codDetalle",null), codCausa: index(local!ds,"codCausa",null), fechaAnulacion: index(local!ds,"fecAnulacion",null), codSolicitud: ""))))` → `bloqueoCentral`<br>`"Bloquear póliza en Central"` → `nodoError` | → N10 (encadenada) | Llamadas: `SCA2_bloquearPolizaEnCentralIntegracion`, `SCA2_construirSolicitudAnulacionAnlTraducida`<br>Integraciones: `SCA2_consultarCabeceraIntegracion`, `SCA2_bloquearPolizaEnCentralIntegracion`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | `"Bloquear póliza en Central"` → `nodoError` |
| **N341 End Inducción**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N342 Registrar llamada Crear Autorización**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Llamada Servicio.nodo': "Crear Autorización", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_crearAutorizacionIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N11 (encadenada) | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N343 Registrar llamada Guardar Mecanización**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Llamada Servicio.nodo': "Guardar Mecanización", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_guardarMecanizacionIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N9 (encadenada) | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N344 Registrar llamada Actualizar Mecanización**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Llamada Servicio.nodo': "Actualizar Mecanización", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_actualizarMecanizacionIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N310 | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N5 · Write Caducada | `SCA2 Solicitud.estadoSolicitud = "CADUCADA"`<br>`SCA2 Tarea.estado = "FINALIZADA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "CADUCADA"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N7 · Guardar tarea de Verti | `SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Solicitud.estadoSolicitud = "EN_ACCION"` |
| N12 · Registrar error | `SCA2 Error.codigo = a!defaultValue(pv!wrCodigo, "MECANIZAR_ERROR")`<br>`SCA2 Error.estado = "PENDIENTE"`<br>`SCA2 Solicitud.estadoSolicitud = "ERROR"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "ERROR"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))`<br>`SCA2 Transicion.resultado = "ERROR"` |
| N13 · Write Éxito | `SCA2 Solicitud.estadoSolicitud = "MECANIZADA"`<br>`SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Tarea.estado = "COMPLETADA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "MECANIZADA"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)) & if(tostring(a!defaultValue(index(index(pv!sol,"estado",null),"interfazActiva",null),""))="VERTI","&#124;VERTI","")`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N306 · Guardar mecanización correcta | `SCA2 Tarea.estado = "FINALIZADA"`<br>`SCA2 Tarea.estado = "FINALIZADA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "MECANIZACION_OK"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "MECANIZACION_UPDATE_FAIL", pv!wrCodigo)` |
| N312 · Error timeout ANL | `wrCodigo ← "ANL_TIMEOUT"` |
| N315 · Error actualización mecanización | `wrCodigo ← "MECANIZACION_UPDATE_FAIL"` |
| N320 · Write Cambio nivel | `SCA2 Tarea.estado = "FINALIZADA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = if(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))>=3,"FIN PROCESO","IR A NIVEL "&tostring(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))+1))`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar/CambioNivel", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_CAMBIO_NIVEL_FAIL", pv!wrCodigo)` |
| N332 · Guardar tarea de inducción | `SCA2 Tarea.estado = "PENDIENTE"` |
| N333 · Write cierre Tarea INDUCCION | `SCA2 Tarea.estado = "COMPLETADA"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N342 · Registrar llamada Crear Autorización | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |
| N343 · Registrar llamada Guardar Mecanización | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |
| N344 · Registrar llamada Actualizar Mecanización | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |

## SCA2 CMD Caducar {#sca2-cmd-caducar}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-4f07-8000-670d-7f0000014e7a` / `13.0` |
| Constante(s) | `SCA2_PM_CMD_CADUCAR` |
| Arranque desde PM | SCA2 CMD MarcarErrorRelanzado N15 (asíncrono); SCA2 CMD Caducar TM N6 (síncrono) |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | SCA2 CMD Caducar TM (Nodo > "Caducar solicitud" > Entrada de nodo > "pmID") |
| Timer / TM / API | N3 reconoce claves terminales de formato nuevo y anterior para resultados OK/SKIP; N5 y N6 usan la clave terminal estable `SCA2 CMD Caducar|idSolicitud#nivelIntervencion`. Se separa de la clave de ERROR. Se llama primero a CORE cuando corresponde; no se escribe CADUCADA por el mero arranque del proceso. |
| runAs | `DESIGNER` × 8 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `err` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N9; Asignada por Finalizar Solicitud; destinos: N7 |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Registrar error; usos: N9, N6, N5, N3, N11, N204 |
| `nodoError` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N9; Asignada por Finalizar Solicitud; destinos: N7 |
| `sol` | Map | Variable | No expuesto | Consumida por Registrar error; usos: N9, N7, N6, N5, N4, N3 |
| `success` | Boolean | Variable | No expuesto | Consumida por ¿Se finalizó la solicitud?; usos: N8; Asignada por Finalizar Solicitud; destinos: N7 |
| `resultBody` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N9; Asignada por Finalizar Solicitud; destinos: N7 |
| `wrErr` | Boolean | Variable | No expuesto | Consumida por ¿Falló la escritura del estado caducado?; usos: N200, N202; Asignada por Write Caducada; destinos: N6, N5 |
| `wrErrMsg` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N9; Asignada por Write Caducada; destinos: N6, N5 |
| `wrCodigo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N9; Asignada por Capturar error de escritura del estado caducado; destinos: N201, N203 |
| `wrNodo` | Text | Variable | No expuesto | Asignada por Capturar error de escritura del estado caducado; destinos: N201, N203 |
| `llamadaInicio` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada Finalizar Solicitud; usos: N204; Asignada por Finalizar Solicitud; destinos: N7 |
| `llamadaFin` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada Finalizar Solicitud; usos: N204; Asignada por Finalizar Solicitud; destinos: N7 |
| `llamadaOk` | Boolean | Variable | No expuesto | Consumida por Registrar llamada Finalizar Solicitud; usos: N204; Asignada por Finalizar Solicitud; destinos: N7 |
| `llamadaHttp` | Number (Integer) | Variable | No expuesto | Consumida por Registrar llamada Finalizar Solicitud; usos: N204; Asignada por Finalizar Solicitud; destinos: N7 |
| `llamadaMsg` | Text | Variable | No expuesto | Consumida por Registrar llamada Finalizar Solicitud; usos: N204; Asignada por Finalizar Solicitud; destinos: N7 |
| `llamadaWrErr` | Boolean | Variable | No expuesto | Asignada por Registrar llamada Finalizar Solicitud; destinos: N204 |
| `idTarea` | Text | Parámetro opcional | No expuesto | Consumida por Write Caducada; usos: N6 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n11
    n2(["N2 · End"])
    n3{"N3 · ¿Ya ejecutado?"}
    %% N3 C1 → N2: index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"in", value: {rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Caducar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), "SCA2 CMD Caducar|" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))}), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"in", value:{"OK","SKIP"})}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0
    n3 -->|"C1 · Sí"| n2
    n3 -->|"D"| n4
    n4{"N4 · ¿Caducada?"}
    %% N4 C1 → N7: now() >= a!defaultValue(index(index(pv!sol,"estado",null),"caducidadTarea",null), a!defaultValue(index(index(pv!sol,"estado",null),"fechaDietario",null), adddays(now(),1)))
    n4 -->|"C1 · Caducada"| n7
    n4 -->|"D"| n5
    n5["N5 · Write Skip"]
    n5 -->  n202
    n6["N6 · Write Caducada"]
    n6 -->  n200
    n7["N7 · Finalizar Solicitud"]
    n7 -->  n204
    n8{"N8 · ¿Se finalizó la solicitud?"}
    %% N8 C1 → N6: pv!success
    n8 -->|"C1 · Sí · pv!success"| n6
    n8 -->|"D"| n9
    n9["N9 · Registrar error"]
    n9 -->  n2
    n11["N11 · Cargar solicitud"]
    n11 -->  n3
    n200{"N200 · ¿Falló la escritura del estado caducado?"}
    %% N200 C1 → N201: a!defaultValue(pv!wrErr, false)
    n200 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n201
    n200 -->|"D"| n2
    n201["N201 · Capturar error de escritura del estado caducado"]
    n201 -->  n9
    n202{"N202 · ¿Falló la escritura del resultado omitido?"}
    %% N202 C1 → N203: a!defaultValue(pv!wrErr, false)
    n202 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n203
    n202 -->|"D"| n2
    n203["N203 · Capturar error de escritura del resultado omitido"]
    n203 -->  n9
    n204["N204 · Registrar llamada Finalizar Solicitud"]
    n204 -->  n8
```

![Grafo de SCA2 CMD Caducar](img/89-bpm-sca2-cmd-caducar.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N11 | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 ¿Ya ejecutado?**<br>XOR · `core.4` | — | — | C1 → N2 · Sí: `index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"in", value: {rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Caducar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), "SCA2 CMD Caducar&#124;" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))}), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"in", value:{"OK","SKIP"})}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0`<br>→ N4 · D | Llamadas: `SCA2_claveIdempotencia`<br>R: `sca2_transicion` | C1 → N2 · Sí |
| **N4 ¿Caducada?**<br>XOR · `core.4` | — | — | C1 → N7 · Caducada: `now() >= a!defaultValue(index(index(pv!sol,"estado",null),"caducidadTarea",null), a!defaultValue(index(index(pv!sol,"estado",null),"fechaDietario",null), adddays(now(),1)))`<br>→ N5 · D | — | C1 → N7 · Caducada |
| **N5 Write Skip**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={if(index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"in", value: {rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Caducar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), "SCA2 CMD Caducar&#124;" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))}),a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"SKIP")}), pagingInfo: a!pagingInfo(startIndex:1,batchSize:1), fetchTotalCount:true),"totalCount",0)=0, 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Caducar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "SKIP", 'RT:SCA2 Transicion.claveIdempotencia': "SCA2 CMD Caducar&#124;" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), 'RT:SCA2 Transicion.resultado': "SKIP", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), {})}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N202 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>R: `sca2_transicion`<br>W: `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N6 Write Caducada**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables( local!tarea: index(index(a!queryRecordType( recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.id'}, filters: a!queryLogicalExpression( operator: "AND", filters: { a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Tarea.estado', operator: "=", value: "PENDIENTE"), a!queryFilter(field: 'RT:SCA2 Tarea.id', operator: "=", value: tointeger(pv!idTarea), applyWhen: a!isNotNullOrEmpty(pv!idTarea)) } ), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: a!sortInfo(field: 'RT:SCA2 Tarea.id', ascending: false)) ).data, 1, null), 'RT:SCA2 Tarea.id', null), {if(a!isNullOrEmpty(local!tarea), {}, 'RT:SCA2 Tarea'( 'RT:SCA2 Tarea.id': local!tarea, 'RT:SCA2 Tarea.estado': "COMPLETADA", 'RT:SCA2 Tarea.fechaCierre': now() )), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "CADUCADA", 'RT:SCA2 Solicitud.estadoTarea': "COMPLETADA", 'RT:SCA2 Solicitud.procesoActivo': null(), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Caducar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "CADUCADA", 'RT:SCA2 Transicion.claveIdempotencia': "SCA2 CMD Caducar&#124;" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud)} )`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N200 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`, `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N7 Finalizar Solicitud**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `71a92ce6-69ef-4731-b519-358a052e6996`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGenerarContraAnul"`<br>`consulta` `=a!localVariables( local!datosBasicos: index(index(pv!sol, "datosCompletosSolicitud", null), "datosBasicosSolicitud", null), local!perfil: index(pv!sol, "datosPerfilesPca", null), 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}finalizarSolicitud'( MSEFinalizarSolicitud: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mseFinalizarSolicitudDTO'( idSolicitud: index(local!datosBasicos, "idsolicitud", null), infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'( codCiaUsuario: "", nuuma: index(local!perfil, "nuuma", null), codPerfil: index(local!perfil, "codperfil", null), codSubPerfil: index(local!perfil, "codsubperfil", null) ) ) ) )`<br>`inicioLlamada` `=now()` | `Success` → `success`<br>`Result` (sin destino expuesto)<br>`Error` → `err`<br>`ConnectedSystem` (sin destino expuesto)<br>`"Finalizar Solicitud"` → `nodoError`<br>`ac!Result.body` → `resultBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N204 | Integraciones: `SCA2_finalizarSolicitudIntegracion` | `Success` → `success`<br>`Error` → `err`<br>`"Finalizar Solicitud"` → `nodoError` |
| **N8 ¿Se finalizó la solicitud?**<br>XOR · `core.4` | — | — | C1 → N6 · Sí: `pv!success`<br>→ N9 · D | — | No verificado |
| **N9 Registrar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Caducar", nodo: pv!nodoError, codigo: a!defaultValue(pv!wrCodigo, "CADUCAR_ERROR")), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': "SCA2 CMD Caducar", 'RT:SCA2 Error.nodo': pv!nodoError, 'RT:SCA2 Error.codigo': a!defaultValue(pv!wrCodigo, "CADUCAR_ERROR"), 'RT:SCA2 Error.mensaje': a!defaultValue(pv!wrErrMsg, joinarray(tostring(pv!err), " ")), 'RT:SCA2 Error.payload': a!defaultValue(if(search("<faultstring>", tostring(pv!resultBody))>0,index(split(index(split(tostring(pv!resultBody),"<faultstring>"),2,""),"</faultstring>"),1,""),null), a!defaultValue(tostring(pv!resultBody), a!defaultValue(if(search("<faultstring>", tostring(pv!resultBody))>0,index(split(index(split(tostring(pv!resultBody),"<faultstring>"),2,""),"</faultstring>"),1,""),null),a!defaultValue(tostring(pv!resultBody), joinarray(tostring(pv!err), " &#124; "))))), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD Caducar", nodo: pv!nodoError, codigo: a!defaultValue(pv!wrCodigo, "CADUCAR_ERROR")), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now()), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "ERROR", 'RT:SCA2 Solicitud.nodoRelanzar': pv!nodoError, 'RT:SCA2 Solicitud.error': a!defaultValue(tostring(pv!resultBody), a!defaultValue(tostring(pv!resultBody), joinarray(tostring(pv!err), " &#124; "))), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), if(index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Caducar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))),a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"ERROR")}), pagingInfo: a!pagingInfo(startIndex:1,batchSize:1), fetchTotalCount:true),"totalCount",0)=0, 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Caducar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "ERROR", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Caducar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), 'RT:SCA2 Transicion.resultado': "ERROR", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), {})}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`, `sca2_transicion`<br>W: `sca2_error`, `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N11 Cargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `sol` `= rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol` | — | → N3 | Llamadas: `SCA2_cargarSolicitud`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N200 ¿Falló la escritura del estado caducado?**<br>XOR · `core.4` | — | — | C1 → N201 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D | — | No verificado |
| **N201 Capturar error de escritura del estado caducado**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Caducada"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N9 | — | No verificado |
| **N202 ¿Falló la escritura del resultado omitido?**<br>XOR · `core.4` | — | — | C1 → N203 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D | — | No verificado |
| **N203 Capturar error de escritura del resultado omitido**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Skip"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N9 | — | No verificado |
| **N204 Registrar llamada Finalizar Solicitud**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD Caducar", 'RT:SCA2 Llamada Servicio.nodo': "Finalizar Solicitud", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_finalizarSolicitudIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N8 | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N5 · Write Skip | `SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "SKIP"`<br>`SCA2 Transicion.claveIdempotencia = "SCA2 CMD Caducar&#124;" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))`<br>`SCA2 Transicion.resultado = "SKIP"` |
| N6 · Write Caducada | `SCA2 Tarea.estado = "COMPLETADA"`<br>`SCA2 Solicitud.estadoSolicitud = "CADUCADA"`<br>`SCA2 Solicitud.estadoTarea = "COMPLETADA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "CADUCADA"`<br>`SCA2 Transicion.claveIdempotencia = "SCA2 CMD Caducar&#124;" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))`<br>`SCA2 Transicion.resultado = "OK"` |
| N9 · Registrar error | `SCA2 Error.codigo = a!defaultValue(pv!wrCodigo, "CADUCAR_ERROR")`<br>`SCA2 Error.estado = "PENDIENTE"`<br>`SCA2 Solicitud.estadoSolicitud = "ERROR"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "ERROR"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Caducar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))`<br>`SCA2 Transicion.resultado = "ERROR"` |
| N201 · Capturar error de escritura del estado caducado | `wrCodigo ← "WRITE_FAIL"` |
| N203 · Capturar error de escritura del resultado omitido | `wrCodigo ← "WRITE_FAIL"` |
| N204 · Registrar llamada Finalizar Solicitud | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |

## SCA2 CMD BarridoCaducidad {#sca2-cmd-barridocaducidad}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-4f69-8000-671e-7f0000014e7a` / `11.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Temporizador de arranque diario 01:00 Europe/Madrid según [81](81-caducidad-nocturna-transaction-manager-sca2.md); no verificado por MCP. |
| runAs | `DESIGNER` × 1 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

No hay variables de proceso en la respuesta publicada.

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n9
    n2(["N2 · End"])
    n9["N9 · Encolar candidatas en Transaction Manager"]
    n9 -->  n2
```

![Grafo de SCA2 CMD BarridoCaducidad](img/89-bpm-sca2-cmd-barridocaducidad.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N9 | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N9 Encolar candidatas en Transaction Manager**<br>SUB_PROC · `internal.38`<br>runAs `DESIGNER` | `Instructions`<br>`idSolicitudes`<br>`pmUUID` `0001f0c3-9a3e-8000-dc95-7f0000014e7a`<br>`isAsynchronous` `0`<br>`isTransparent` `1`<br>`inheritSecurity` `0`<br>`chainsInto` `0` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N2 | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD Posponer {#sca2-cmd-posponer}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-8a47-8000-6751-7f0000014e7a` / `22.0` |
| Constante(s) | `SCA2_PM_CMD_POSPONER` |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | `SCA2_AccionesAdministrativasPrincipal`, `SCA2_AnulacionFueraNormaPrincipal`, `SCA2_ContraAnulacionOpciones`, `SCA2_INBOX38_AccionesAdministrativasPrueba` |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 7 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `fechaDietario` | Date | Parámetro opcional | No expuesto | Consumida por Write Posponer; usos: N5 |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Write Posponer; usos: N5, N4, N3, N199, N7, N8 |
| `idTarea` | Text | Parámetro opcional | No expuesto | Consumida por Write Posponer; usos: N5 |
| `motivo` | Text | Parámetro opcional | No expuesto | Consumida por Write Posponer; usos: N5, N7 |
| `sol` | Map | Variable | No expuesto | Consumida por Write Posponer; usos: N5, N4, N6, N7, N8 |
| `wrErr` | Boolean | Variable | No expuesto | Consumida por ¿Falló la escritura del aplazamiento?; usos: N200; Asignada por Write Posponer; destinos: N5 |
| `wrErrMsg` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N199, N6, N7, N8; Asignada por Alta gestión SGC; destinos: N6, N7, N8 |
| `wrCodigo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N199, N6, N7, N8; Asignada por Capturar error escritura; destinos: N201, N6, N7, N8 |
| `wrNodo` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N199, N6, N7, N8; Asignada por Capturar error escritura; destinos: N201, N6, N7, N8 |
| `tipoAccion` | Text | Parámetro opcional | No expuesto | Consumida por Alta gestión SGC; usos: N6, N8 |
| `detalleOficina` | Map | Parámetro opcional | No expuesto | Consumida por Write Posponer; usos: N5, N6 |
| `fecDispoVeh` | Text | Parámetro opcional | No expuesto | Consumida por Alta gestión SGC; usos: N6 |
| `datosAutorizacion` | Map | Parámetro opcional | No expuesto | Consumida por Alta gestión SGC; usos: N6 |
| `tipoGestionObs` | Text | Parámetro opcional | No expuesto | Consumida por Observación CORE; usos: N7 |
| `sgcRes` | Map | Variable | No expuesto | Asignada por Alta gestión SGC; destinos: N6 |
| `idGestionSGC` | Text | Variable | No expuesto | Consumida por Write Posponer; usos: N5, N6; Asignada por Alta gestión SGC; destinos: N6 |
| `sgcErr` | Boolean | Variable | No expuesto | Consumida por ¿Error SGC/Obs/Docs?; usos: N202; Asignada por Alta gestión SGC; destinos: N6 |
| `obsRes` | Any Type | Variable | No expuesto | Asignada por Observación CORE; destinos: N7 |
| `obsErr` | Boolean | Variable | No expuesto | Consumida por ¿Error SGC/Obs/Docs?; usos: N202; Asignada por Observación CORE; destinos: N7 |
| `listaNombreDocs` | Text [lista] | Parámetro opcional | No expuesto | Consumida por Subir documentos GD; usos: N8 |
| `nuuma` | Text | Parámetro opcional | No expuesto | Consumida por Subir documentos GD; usos: N8 |
| `docsRes` | Any Type | Variable | No expuesto | Asignada por Subir documentos GD; destinos: N8 |
| `docsErr` | Boolean | Variable | No expuesto | Consumida por ¿Error SGC/Obs/Docs?; usos: N202; Asignada por Subir documentos GD; destinos: N8 |
| `idCompania` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Write Posponer; usos: N5 |
| `catalogacion` | Text | Parámetro opcional | No expuesto | Consumida por Write Posponer; usos: N5 |
| `fecAnulacion` | Text | Parámetro opcional | No expuesto | Consumida por Write Posponer; usos: N5 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n3
    n2(["N2 · End"])
    n3["N3 · Cargar solicitud"]
    n3 -->  n4
    n4{"N4 · ¿Ya ejecutado?"}
    %% N4 C1 → N2: index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Posponer", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0
    n4 -->|"C1 · Sí"| n2
    n4 -->|"D"| n6
    n5["N5 · Write Posponer"]
    n5 -->  n200
    n6["N6 · Alta gestión SGC"]
    n6 -->  n7
    n7["N7 · Observación CORE"]
    n7 -->  n8
    n8["N8 · Subir documentos GD"]
    n8 -->  n5
    n199["N199 · Registrar error"]
    n199 -->  n2
    n200{"N200 · ¿Falló la escritura del aplazamiento?"}
    %% N200 C1 → N201: a!defaultValue(pv!wrErr, false)
    n200 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n201
    n200 -->|"D"| n202
    n201["N201 · Capturar error escritura"]
    n201 -->  n199
    n202{"N202 · ¿Error SGC/Obs/Docs?"}
    %% N202 C1 → N199: or(a!defaultValue(pv!sgcErr,false), a!defaultValue(pv!obsErr,false), a!defaultValue(pv!docsErr,false))
    n202 -->|"C1 · Sí"| n199
    n202 -->|"D"| n2
```

![Grafo de SCA2 CMD Posponer](img/89-bpm-sca2-cmd-posponer.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N3 (encadenada) | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 Cargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `sol` `= rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol` | — | → N4 (encadenada) | Llamadas: `SCA2_cargarSolicitud`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N4 ¿Ya ejecutado?**<br>XOR · `core.4` | — | — | C1 → N2 · Sí: `index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Posponer", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0`<br>→ N6 · D (encadenada) | Llamadas: `SCA2_claveIdempotencia`<br>R: `sca2_transicion` | C1 → N2 · Sí |
| **N5 Write Posponer**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.caducidadTarea': rule!SCA2_calcularCaducidadAccion(posponer: true(), fechaVencimiento: rule!SCA2_textoAFecha(texto: a!defaultValue(index(index(pv!sol,"datosCabecera",null),"polizaFechavencimiento",null), index(index(pv!sol,"datosPoliza",null),"fechadevencimiento",null)))), 'RT:SCA2 Solicitud.fechaDietario': pv!fechaDietario, 'RT:SCA2 Solicitud.contadorPosponer': a!defaultValue(index(index(pv!sol,"estado",null),"contadorPosponer",null), 0) + 1, 'RT:SCA2 Solicitud.estadoTarea': "PENDIENTE", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), if(and(a!isNotNullOrEmpty(pv!idGestionSGC), pv!idGestionSGC<>tostring(a!defaultValue(index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"idgestionsgc",null),"")), a!isNotNullOrEmpty(index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"id",null))), 'RT:SCA2 Datos Basicos Solicitud'('RT:SCA2 Datos Basicos Solicitud.id': index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"id",null), 'RT:SCA2 Datos Basicos Solicitud.idgestionsgc': pv!idGestionSGC), {}), if(a!isNotNullOrEmpty(pv!idTarea), if(a!isNotNullOrEmpty(pv!detalleOficina), 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.asignadoA': null, 'RT:SCA2 Tarea.fechaCaducidad': pv!fechaDietario, 'RT:SCA2 Tarea.tokenTarea': "OFICINA:" & tostring(a!defaultValue(index(pv!detalleOficina, "OFICINA_DIRECTA", ""), "")) & "&#124;" & tostring(a!defaultValue(index(pv!detalleOficina, "DESC_OFICINA", ""), ""))), 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.asignadoA': null, 'RT:SCA2 Tarea.fechaCaducidad': pv!fechaDietario)), {}), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': if(cons!SCA2_USAR_OBSERVABILIDAD, "SCA2 CMD Posponer", pp!name), 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "PENDIENTE", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: pp!name, idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), if(or(and(a!isNullOrEmpty(pv!motivo), a!isNullOrEmpty(pv!idCompania)), a!isNullOrEmpty(index(index(pv!sol,"datos",null),"id",null))), {}, 'RT:SCA2 Datos Solicitud'('RT:SCA2 Datos Solicitud.id': index(index(pv!sol,"datos",null),"id",null), 'RT:SCA2 Datos Solicitud.fecimpresion': if(a!isNullOrEmpty(pv!motivo), index(index(pv!sol,"datos",null),"fecimpresion",null), left(tostring(pv!motivo), 255)), 'RT:SCA2 Datos Solicitud.idcompania': if(a!isNullOrEmpty(pv!idCompania), index(index(pv!sol,"datos",null),"idcompania",null), pv!idCompania), 'RT:SCA2 Datos Solicitud.catalogacion': if(a!isNullOrEmpty(pv!catalogacion), index(index(pv!sol,"datos",null),"catalogacion",null), pv!catalogacion), 'RT:SCA2 Datos Solicitud.fecanulacion': if(a!isNullOrEmpty(pv!fecAnulacion), index(index(pv!sol,"datos",null),"fecanulacion",null), pv!fecAnulacion)))}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` (sin destino expuesto) | → N200 (encadenada) | Llamadas: `SCA2_calcularCaducidadAccion`, `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_textoAFecha`<br>W: `sca2_datos_basicos_solicitud`, `sca2_datos_solicitud`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` (sin destino expuesto) |
| **N6 Alta gestión SGC**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `resp` `=a!localVariables( local!idExistente: tostring(a!defaultValue(index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"idgestionsgc",null),"")), local!codPerfil: tostring(a!defaultValue(index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null),"")), if( or(and(a!isNotNullOrEmpty(local!idExistente), local!idExistente<>"0"), local!codPerfil<>"CE_RM"), a!map(codigo: 0, idGestionSGC: if(local!idExistente="0", null, local!idExistente), omitido: true), rule!SCA2_posponerGestionSGC(sol: pv!sol, tipoAccion: a!defaultValue(pv!tipoAccion,"ACCADM"), detalleOficina: pv!detalleOficina, fecDispoVeh: pv!fecDispoVeh, datosAutorizacion: pv!datosAutorizacion, soloPayload: false) ) )` | `ac!resp` → `sgcRes`<br>`if(a!isNullOrEmpty(index(ac!resp,"idGestionSGC",null)), pv!idGestionSGC, tostring(index(ac!resp,"idGestionSGC",null)))` → `idGestionSGC`<br>`a!defaultValue(tointeger(index(ac!resp,"codigo",10)),10)<>0` → `sgcErr`<br>`if(a!defaultValue(tointeger(index(ac!resp,"codigo",10)),10)<>0, "Alta gestión SGC", pv!wrNodo)` → `wrNodo`<br>`if(a!defaultValue(tointeger(index(ac!resp,"codigo",10)),10)<>0, "SGC_POSPONER", pv!wrCodigo)` → `wrCodigo`<br>`if(a!defaultValue(tointeger(index(ac!resp,"codigo",10)),10)<>0, "SCA2_posponerGestionSGC codigo="&tostring(index(ac!resp,"codigo",null))&" idGestionSGC="&tostring(index(ac!resp,"idGestionSGC",null)), pv!wrErrMsg)` → `wrErrMsg` | → N7 (encadenada) | Llamadas: `SCA2_posponerGestionSGC`<br>Integraciones: `SCA2_insertarNotificacionExternaIntegracion`, `SCA2_finalizarContraAnulPcaIntegracion`, `SCA2_CargaGestionPCAIntegration`, `SCA2_consultarAccAdmIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_searchDocumentosIntegracion`, `SCA2_consultarDocumentosIntegracion`, `SCA2_guardarAccAdmIntegracion`, `SCA2_guardarAutorizacionIntegracion`, `SCA2_actualizarSolicitudIntegracion` | No verificado |
| **N7 Observación CORE**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `obs` `=if(a!isNullOrEmpty(pv!motivo), a!map(success: true, omitido: true), rule!SCA2_insertarObservaciones(nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codSolicitud: pv!idSolicitud, txtObservaciones: pv!motivo, tipoGestion: a!defaultValue(pv!tipoGestionObs,"")))` | `ac!obs` → `obsRes`<br>`not(toboolean(a!defaultValue(index(ac!obs,"success",null),false)))` → `obsErr`<br>`if(toboolean(a!defaultValue(index(ac!obs,"success",null),false)), pv!wrNodo, "Observación CORE")` → `wrNodo`<br>`if(toboolean(a!defaultValue(index(ac!obs,"success",null),false)), pv!wrCodigo, "CORE_OBSERVACIONES")` → `wrCodigo`<br>`if(toboolean(a!defaultValue(index(ac!obs,"success",null),false)), pv!wrErrMsg, "SCA2_insertarObservaciones success=false")` → `wrErrMsg` | → N8 (encadenada) | Llamadas: `SCA2_insertarObservaciones`<br>Integraciones: `SCA2_insertarObservacionesIntegracion` | No verificado |
| **N8 Subir documentos GD**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `docs` `=a!localVariables( local!docs: reject(fn!isnull, a!defaultValue(pv!listaNombreDocs, {})), if( a!isNullOrEmpty(local!docs), a!map(success: true, omitido: true, numDocumentos: 0), rule!SCA2_subirDocumentosGD(codSolicitud: pv!idSolicitud, listaNombreDocs: local!docs, tipoGestion: a!defaultValue(pv!tipoAccion,"ACCADM"), nuuma: a!defaultValue(pv!nuuma, index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null))) ) )` | `ac!docs` → `docsRes`<br>`not(toboolean(a!defaultValue(index(ac!docs,"success",true),true)))` → `docsErr`<br>`if(toboolean(a!defaultValue(index(ac!docs,"success",true),true)), pv!wrNodo, "Subir documentos GD")` → `wrNodo`<br>`if(toboolean(a!defaultValue(index(ac!docs,"success",true),true)), pv!wrCodigo, "DOC_GD_FAIL")` → `wrCodigo`<br>`if(toboolean(a!defaultValue(index(ac!docs,"success",true),true)), pv!wrErrMsg, a!defaultValue(tostring(index(ac!docs,"mensaje",null)),"Error subiendo documentos"))` → `wrErrMsg` | → N5 (encadenada) | Llamadas: `SCA2_subirDocumentosGD`<br>Integraciones: `SCA2_searchDocumentosIntegracion`, `SCA2_consultarDocumentosIntegracion`, `SCA2_modificarCrearDocumentosAdminIntegracion`, `SCA2_modificarCrearDocumentoDniIntegracion`, `SCA2_modificarCrearDocumentoCartaIntegracion`, `SCA2_altaDocumentoIntegracion`<br>Expansión no verificada: `CMP_existeObjeto` | No verificado |
| **N199 Registrar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: pp!name, nodo: pv!wrNodo, codigo: pv!wrCodigo), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': pp!name, 'RT:SCA2 Error.nodo': pv!wrNodo, 'RT:SCA2 Error.codigo': pv!wrCodigo, 'RT:SCA2 Error.mensaje': pv!wrErrMsg, 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: pp!name, nodo: pv!wrNodo, codigo: pv!wrCodigo), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 (encadenada) | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N200 ¿Falló la escritura del aplazamiento?**<br>XOR · `core.4` | — | — | C1 → N201 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N202 · D (encadenada) | — | No verificado |
| **N201 Capturar error escritura**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Posponer"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N199 (encadenada) | — | No verificado |
| **N202 ¿Error SGC/Obs/Docs?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `or(a!defaultValue(pv!sgcErr,false), a!defaultValue(pv!obsErr,false), a!defaultValue(pv!docsErr,false))`<br>→ N2 · D (encadenada) | — | No verificado |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N5 · Write Posponer | `SCA2 Solicitud.estadoTarea = "PENDIENTE"`<br>`SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "PENDIENTE"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: pp!name, idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"` |
| N6 · Alta gestión SGC | `wrCodigo ← if(a!defaultValue(tointeger(index(ac!resp,"codigo",10)),10)<>0, "SGC_POSPONER", pv!wrCodigo)` |
| N7 · Observación CORE | `wrCodigo ← if(toboolean(a!defaultValue(index(ac!obs,"success",null),false)), pv!wrCodigo, "CORE_OBSERVACIONES")` |
| N8 · Subir documentos GD | `wrCodigo ← if(toboolean(a!defaultValue(index(ac!docs,"success",true),true)), pv!wrCodigo, "DOC_GD_FAIL")` |
| N199 · Registrar error | `SCA2 Error.codigo = pv!wrCodigo`<br>`SCA2 Error.estado = "PENDIENTE"` |
| N201 · Capturar error escritura | `wrCodigo ← "WRITE_FAIL"` |

## SCA2 CMD ObtenerDocumentoGD {#sca2-cmd-obtenerdocumentogd}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-c12b-8000-67ae-7f0000014e7a` / `6.0` |
| Constante(s) | `SCA2_PM_OBTENER_DOCUMENTO_GD` |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | `SCA2_AccionesAdministrativasDocumentacion`, `SCA2_DetalleSolicitud`, `SCA2_DetalleSolicitud_HistPiloto` |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 3, `INITIATOR` × 1 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `contador` | Number (Integer) | Variable | No expuesto | Consumida por contador++; usos: N13, N14; Asignada por contador++; destinos: N13 |
| `documentumId` | Text | Parámetro opcional | No expuesto | Consumida por Write Error; usos: N200, N12 |
| `success` | Boolean | Variable | No expuesto | Consumida por success?; usos: N14; Asignada por consultaDocumento; destinos: N12 |
| `gdError` | Text | Variable | No expuesto | Consumida por Write Error; usos: N200 |
| `gdErrorObj` | Any Type | Variable | No expuesto | Consumida por Write Error; usos: N200; Asignada por consultaDocumento; destinos: N12 |
| `documentId` | Number (Integer) | Variable | No expuesto | Asignada por consultaDocumento; destinos: N12 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start Node"])
    n1 -->  n15
    n2(["N2 · End Node"])
    n12["N12 · consultaDocumento"]
    n12 -->  n14
    n13["N13 · contador++"]
    n13 -->  n12
    n14{"N14 · success?"}
    %% N14 C1 → N2: a!defaultValue(pv!success, false)
    n14 -->|"C1 · Sí · a!defaultValue(pv!success, false)"| n2
    %% N14 C2 → N13: a!defaultValue(pv!contador, 0) < 3
    n14 -->|"C2 · Reintentar · a!defaultValue(pv!contador, 0) #60; 3"| n13
    n14 -->|"D"| n200
    n15["N15 · Modify Process Security"]
    n15 -->  n12
    n200["N200 · Write Error"]
    n200 -->  n2
```

![Grafo de SCA2 CMD ObtenerDocumentoGD](img/89-bpm-sca2-cmd-obtenerdocumentogd.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start Node**<br>Start Node · `core.0` | — | — | → N15 (encadenada, override asignación) | — | No verificado |
| **N2 End Node**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N12 consultaDocumento**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `7d2c028d-ef9d-4b8f-b74c-e076409cf338`<br>`documentId` `=pv!documentumId` | `Success` → `success`<br>`Result` (sin destino expuesto)<br>`Error` → `gdErrorObj`<br>`ConnectedSystem` (sin destino expuesto)<br>`if(a!defaultValue(ac!Success, false), tointeger(ac!Result.body), null)` → `documentId` | → N14 (encadenada, override asignación) | Integraciones: `SCA2_consultaDocumentoIntegracion` | `Success` → `success`<br>`Error` → `gdErrorObj` |
| **N13 contador++**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!defaultValue(pv!contador, 0)+1` → `contador` | → N12 (encadenada, override asignación) | — | No verificado |
| **N14 success?**<br>XOR · `core.4` | — | — | C1 → N2 · Sí: `a!defaultValue(pv!success, false)`<br>C2 → N13 · Reintentar: `a!defaultValue(pv!contador, 0) < 3`<br>→ N200 · D (encadenada, override asignación) | — | No verificado |
| **N15 Modify Process Security**<br>ModifySecurity · `internal.45`<br>runAs `DESIGNER` | `Administrators` `=cons!SCA2_GRP_ADMINISTRADORES`<br>`Editors` `=cons!SCA2_GRP_USUARIOS`<br>`Viewers`<br>`Initiators`<br>`Managers`<br>`Explicit Non Viewers` | — | → N12 (encadenada, override asignación) | — | No verificado |
| **N200 Write Error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!documentumId, comando: "SCA2 CMD ObtenerDocumentoGD", nodo: "consultaDocumento", codigo: "GD_ERROR"), "id", null), 'RT:SCA2 Error.idSolicitud': pv!documentumId, 'RT:SCA2 Error.comando': "SCA2 CMD ObtenerDocumentoGD", 'RT:SCA2 Error.nodo': "consultaDocumento", 'RT:SCA2 Error.codigo': "GD_ERROR", 'RT:SCA2 Error.mensaje': if(a!isNullOrEmpty(pv!gdErrorObj), a!defaultValue(pv!gdError, "consultaDocumento GD falló tras los reintentos"), joinarray(pv!gdErrorObj, " &#124; ")), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!documentumId, comando: "SCA2 CMD ObtenerDocumentoGD", nodo: "consultaDocumento", codigo: "GD_ERROR"), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 (encadenada, override asignación) | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N200 · Write Error | `SCA2 Error.codigo = "GD_ERROR"`<br>`SCA2 Error.estado = "PENDIENTE"` |

## SCA2 CMD GenerarPdf {#sca2-cmd-generarpdf}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f06f-c1d7-8000-67b4-7f0000014e7a` / `4.0` |
| Constante(s) | `SCA2_PM_DOCXPDF` |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | `SCA2_AccionesAdministrativasDocumentacion` |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 6 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `anho` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `apellido1` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17 |
| `apellido2` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17 |
| `codigoPostal` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `dia` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `domicilio` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `fecAnulacion` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `idTipoVia` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `localidad` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `localidadOficina` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `mcaFisicaJuridico` | Text | Parámetro opcional | No expuesto | Consumida por mcaFisicoJuridico?; usos: N16 |
| `mes` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `nombre` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17 |
| `nombreVia` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `nuevoDocumentoPdf` | Document | Variable | No expuesto | Asignada por PDF From DOCX; destinos: N33, N22 |
| `nuevoDocumentoWord` | Document | Variable | No expuesto | Consumida por PDF From DOCX; usos: N33, N22, N14; Asignada por Solicitud Física; destinos: N17, N13 |
| `numPoliza` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13, N33, N22 |
| `numero` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `numeroDomicilio` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `provincia` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `razonSocial` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Jurídica; usos: N13 |
| `tlfFijo` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |
| `tlfMovil` | Text | Parámetro opcional | No expuesto | Consumida por Solicitud Física; usos: N17, N13 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start Node"])
    n1 -->  n12
    n2(["N2 · End Node"])
    n12["N12 · Modify Process Security"]
    n12 -->  n16
    n13["N13 · Solicitud Jurídica"]
    n13 -->  n33
    n14["N14 · Delete Document"]
    n14 -->  n2
    n16{"N16 · mcaFisicoJuridico?"}
    %% N16 C1 → N17: pv!mcaFisicaJuridico = "F"
    n16 -->|"C1 · Sí · pv!mcaFisicaJuridico = #34;F#34;"| n17
    n16 -->|"D"| n13
    n17["N17 · Solicitud Física"]
    n17 -->  n22
    n22["N22 · PDF From DOCX"]
    n22 -->  n14
    n33["N33 · PDF From DOCX"]
    n33 -->  n14
```

![Grafo de SCA2 CMD GenerarPdf](img/89-bpm-sca2-cmd-generarpdf.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start Node**<br>Start Node · `core.0` | — | — | → N12 (encadenada, override asignación) | — | No verificado |
| **N2 End Node**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N12 Modify Process Security**<br>ModifySecurity · `internal.45`<br>runAs `DESIGNER` | `Administrators` `=cons!SCA2_GRP_ADMINISTRADORES`<br>`Editors` `=cons!SCA2_GRP_USUARIOS`<br>`Viewers`<br>`Initiators`<br>`Managers`<br>`Explicit Non Viewers` | — | → N16 (encadenada, override asignación) | — | No verificado |
| **N13 Solicitud Jurídica**<br>Generate Docx · `internal.docxtemplatemerge`<br>runAs `DESIGNER` | `BodyTemplate` `_a-0000ec31-13b0-8000-9c78-011c48011c48_14170443`<br>`CreateNewDoc` `1`<br>`NewDocName` `=concat("SCA_SOLICITUD_JURIDICA_",pv!numPoliza)`<br>`NewDocDesc`<br>`SaveInFolder` `=cons!SCA2_FLD_DOCUMENTOS`<br>`DocToReplace` `_a-0000ec31-13b0-8000-9c78-011c48011c48_14175253`<br>`RuntimeBodyTemplate`<br>`ae-key-</w:t></w:r><w:r w:rsidR="00E22081" w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_NUMERO</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!numero`<br>`ae-key-</w:t></w:r><w:r w:rsidR="00E22081" w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_RAZONSOCIAL</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!razonSocial`<br>`ae-key-</w:t></w:r><w:r w:rsidR="00E22081" w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_NUMPOLIZA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!numPoliza`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00C565F7"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_MES</w:t></w:r><w:r w:rsidR="002D3BA2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!mes`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00C565F7"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_DIA</w:t></w:r><w:r w:rsidR="002D3BA2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!dia`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00C565F7"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_</w:t></w:r><w:r w:rsidRPr="00C565F7"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/><w:lang w:val="es-ES_tradnl"/></w:rPr><w:t>ANHO</w:t></w:r><w:r w:rsidR="002D3BA2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/><w:lang w:val="es-ES_tradnl"/></w:rPr><w:t>` `=pv!anho`<br>`ae-key-</w:t></w:r><w:r w:rsidR="00E22081" w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_IDTIPOVIA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!idTipoVia`<br>`ae-key-</w:t></w:r><w:r w:rsidR="00E22081" w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_FECHAANULACION</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!fecAnulacion`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00C565F7"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_LOCALIDAD</w:t></w:r><w:r w:rsidR="002D3BA2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!localidad`<br>`ae-key-</w:t></w:r><w:r w:rsidR="00E22081" w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_NOMBREVIA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!nombreVia`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00C565F7"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_</w:t></w:r><w:r w:rsidRPr="00C565F7"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/><w:lang w:val="es-ES_tradnl"/></w:rPr><w:t>ANHO</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/><w:lang w:val="es-ES_tradnl"/></w:rPr><w:t>` `=pv!anho`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00C565F7"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_MES</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!mes`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_RAZONSOCIAL</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!razonSocial`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_NUMPOLIZA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!numPoliza`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_NUMERO</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!numero`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00C565F7"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_LOCALIDAD</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!localidad`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_IDTIPOVIA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!idTipoVia`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_FECHAANULACION</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!fecAnulacion`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00C565F7"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_DIA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!dia`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00576E74"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_NOMBREVIA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!nombreVia`<br>`ae-key-PCA_DOMICILIO` `=pv!domicilio`<br>`ae-key-PCA_PROVINCIA` `=pv!provincia`<br>`ae-key-PCA_LOCALIDAD_OFI` `=pv!localidadOficina`<br>`ae-key-PCA_NUMERO` `=pv!numeroDomicilio`<br>`ae-key-PCA_CP` `=pv!codigoPostal`<br>`ae-key-PCA_TLF_MOVIL` `=pv!tlfMovil`<br>`ae-key-PCA_TLF_FIJO</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Century Gothic" w:hAnsi="Century Gothic" w:cs="David"/><w:sz w:val="16"/><w:lang w:bidi="he-IL"/></w:rPr><w:t>` `=pv!tlfFijo` | `NewDocument` → `nuevoDocumentoWord` | → N33 (encadenada, override asignación) | — | No verificado |
| **N14 Delete Document**<br>DeleteDocument · `internal2.deletedocument`<br>runAs `DESIGNER` | `Content` `=pv!nuevoDocumentoWord`<br>`ContentType` `document` | — | → N2 (encadenada, override asignación) | — | No verificado |
| **N16 mcaFisicoJuridico?**<br>XOR · `core.4` | — | — | C1 → N17 · Sí: `pv!mcaFisicaJuridico = "F"`<br>→ N13 · D (encadenada, override asignación) | — | No verificado |
| **N17 Solicitud Física**<br>Generate Docx · `internal.docxtemplatemerge`<br>runAs `DESIGNER` | `BodyTemplate` `_a-0000ec31-13b0-8000-9c78-011c48011c48_14170436`<br>`CreateNewDoc` `1`<br>`NewDocName` `=concat("SCA_SOLICITUD_FISICA_",pv!numPoliza)`<br>`NewDocDesc`<br>`SaveInFolder` `=cons!SCA2_FLD_DOCUMENTOS`<br>`DocToReplace` `_a-0000ec31-13b0-8000-9c78-011c48011c48_14175246`<br>`RuntimeBodyTemplate`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_NOMBRE</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!nombre`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_APELLIDO2</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!apellido2`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_NUMPOLIZA</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!numPoliza`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00B02BE2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_LOCALIDAD</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!localidad`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_FECHAANULACION</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!fecAnulacion`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00B02BE2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_</w:t></w:r><w:r w:rsidRPr="00B02BE2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/><w:lang w:val="es-ES_tradnl"/></w:rPr><w:t>ANHO</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/><w:lang w:val="es-ES_tradnl"/></w:rPr><w:t>` `=pv!anho`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_APELLIDO1</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!apellido1`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_IDTIPOVIA</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!idTipoVia`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_NUMERO</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!numero`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_NOMBREVIA</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!nombreVia`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00B02BE2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_DIA</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!dia`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00B02BE2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_MES</w:t></w:r><w:r w:rsidR="00A70A8D"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!mes`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_IDTIPOVIA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!idTipoVia`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_APELLIDO2</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!apellido2`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_NUMERO</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!numero`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00B02BE2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_LOCALIDAD</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!localidad`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00B02BE2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_</w:t></w:r><w:r w:rsidRPr="00B02BE2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/><w:lang w:val="es-ES_tradnl"/></w:rPr><w:t>ANHO</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/><w:lang w:val="es-ES_tradnl"/></w:rPr><w:t>` `=pv!anho`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_FECHAANULACION</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!fecAnulacion`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_APELLIDO1</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!apellido1`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00B02BE2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_MES</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!mes`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00B02BE2"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_DIA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!dia`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>PCA_NOMBREVIA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!nombreVia`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_NOMBRE</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!nombre`<br>`ae-key-</w:t></w:r><w:r w:rsidRPr="00727FFC"><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>PCA_NUMPOLIZA</w:t></w:r><w:r><w:rPr><w:rFonts w:ascii="Arial" w:hAnsi="Arial" w:cs="Arial"/><w:b/><w:bCs/><w:color w:val="000000"/></w:rPr><w:t>` `=pv!numPoliza`<br>`ae-key-PCA_DOMICILIO` `=pv!domicilio`<br>`ae-key-PCA_PROVINCIA` `=pv!provincia`<br>`ae-key-PCA_LOCALIDAD_OFI` `=pv!localidadOficina`<br>`ae-key-PCA_NUMERO` `=pv!numeroDomicilio`<br>`ae-key-PCA_CP` `=pv!codigoPostal`<br>`ae-key-PCA_TLF_MOVIL` `=pv!tlfMovil`<br>`ae-key-PCA_TLF_FIJO</w:t></w:r><w:r w:rsidR="00C219F9"><w:rPr><w:rFonts w:ascii="Century Gothic" w:hAnsi="Century Gothic" w:cs="David"/><w:sz w:val="16"/><w:lang w:bidi="he-IL"/></w:rPr><w:t>` `=pv!tlfFijo` | `NewDocument` → `nuevoDocumentoWord` | → N22 (encadenada, override asignación) | — | No verificado |
| **N22 PDF From DOCX**<br>PDF From DOCX · `documentFromDynamicTemplate.PDFfromDOCX`<br>runAs `DESIGNER` | `DocxFile` `=pv!nuevoDocumentoWord`<br>`PDFOptions` `{"typeRef":{"id":97}}`<br>`CreateNewDocument` `1`<br>`NewDocumentName` `= concat("SCA_SOLICITUD_FISICA_", pv!numPoliza)`<br>`NewDocumentDesc`<br>`SaveInFolder` `=cons!SCA2_FLD_DOCUMENTOS`<br>`ExistingDocument` `=concat("SCA_SOLICITUD_FISICA_",pv!numPoliza)` | `Success` (sin destino expuesto)<br>`ErrorMessage` (sin destino expuesto)<br>`NewDocumentCreated` → `nuevoDocumentoPdf` | → N14 (encadenada, override asignación) | — | `Success` (sin destino expuesto)<br>`ErrorMessage` (sin destino expuesto) |
| **N33 PDF From DOCX**<br>PDF From DOCX · `documentFromDynamicTemplate.PDFfromDOCX`<br>runAs `DESIGNER` | `DocxFile` `=pv!nuevoDocumentoWord`<br>`PDFOptions` `{"typeRef":{"id":97}}`<br>`CreateNewDocument` `1`<br>`NewDocumentName` `= concat("SCA_SOLICITUD_JURIDICA_", pv!numPoliza)`<br>`NewDocumentDesc`<br>`SaveInFolder` `=cons!SCA2_FLD_DOCUMENTOS`<br>`ExistingDocument` `=concat("SCA_SOLICITUD_JURIDICA_",pv!numPoliza)` | `Success` (sin destino expuesto)<br>`ErrorMessage` (sin destino expuesto)<br>`NewDocumentCreated` → `nuevoDocumentoPdf` | → N14 (encadenada, override asignación) | — | `Success` (sin destino expuesto)<br>`ErrorMessage` (sin destino expuesto) |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD MarcarErrorRelanzado {#sca2-cmd-marcarerrorrelanzado}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f073-49f2-8000-d0e7-7f0000014e7a` / `39.0` |
| Constante(s) | `SCA2_PM_CMD_MARCAR_ERROR_RELANZADO` |
| Arranque desde PM | SCA2 CMD ProcesarLoteErrores N34 (síncrono); SCA2 CMD ProcesarLoteErrores Candidato INBOX38 N34 (síncrono) |
| Interfaces (arranques estáticos) | `SCA2_BandejaErrores`, `SCA2_DetalleErrores`, `SCA2_DetalleErrores_HistPiloto` |
| Índice de dependientes adicional | SCA2 CMD ProcesarLoteErrores Candidato INBOX38 (Nodo > "Relanzar error" > Entrada de nodo > "pmID"); SCA2 CMD ProcesarLoteErrores (Nodo > "Relanzar error" > Entrada de nodo > "pmID") |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 4, `INITIATOR` × 8 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `idError` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Marcar error RELANZADO; usos: N3, N20, N21, N22, N24 |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Start Decidir; usos: N10, N11, N12, N13, N14, N15, N3, N4, N20, N17, N22 |
| `idTarea` | Text | Parámetro opcional | No expuesto | Consumida por Start Decidir; usos: N10, N11, N12, N13, N14, N15 |
| `comando` | Text | Parámetro opcional | No expuesto | Consumida por Marcar error RELANZADO; usos: N3, N4, N20, N21 |
| `params` | Any Type | Variable | No expuesto | Consumida por Start CompletarAccion; usos: N12, N16; Asignada por Cargar parámetros relanzamiento; destinos: N20 |
| `comandoBase` | Text | Variable | No expuesto | Consumida por Comando?; usos: N4; Asignada por Cargar parámetros relanzamiento; destinos: N20 |
| `resultadoReservaFin` | Text | Variable | No expuesto | Consumida por Resultado de reserva; usos: N23; Asignada por Reservar relanzamiento; destinos: N22 |
| `errorSyncReservaFin` | Text | Variable | No expuesto | Consumida por ¿Marca sincronizada?; usos: N26; Asignada por Sincronizar marca de relanzamiento; destinos: N24 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n21
    n2(["N2 · End"])
    n3["N3 · Marcar error RELANZADO"]
    n3 -->  n20
    n4{"N4 · Comando?"}
    %% N4 C1 → N10: and(a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Decidir", not(and(index(split(a!defaultValue(pv!comando, ""), " - "), 1, "") = "SCA2 CMD Decidir", a!defaultValue(tostring(index(index(rule!SCA2_cargarSolicitud(pv!idSolicitud), "estado", null), "estadoSolicitud", null)), "") <> "ERROR_DECISION")))
    n4 -->|"C1 · Decidir"| n10
    %% N4 C2 → N11: a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD CrearAccion"
    n4 -->|"C2 · CrearAccion"| n11
    %% N4 C3 → N12: a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD CompletarAccion"
    n4 -->|"C3 · CompletarAccion"| n12
    %% N4 C4 → N13: a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Finalizar"
    n4 -->|"C4 · Finalizar"| n13
    %% N4 C5 → N14: a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Mecanizar"
    n4 -->|"C5 · Mecanizar"| n14
    %% N4 C6 → N15: a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Caducar"
    n4 -->|"C6 · Caducar"| n15
    %% N4 C7 → N16: a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Alta"
    n4 -->|"C7 · Alta"| n16
    %% N4 C8 → N17: a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD MecanizarNSE"
    n4 -->|"C8 · MecanizarNSE"| n17
    n4 -->|"D · Otro"| n2
    n10["N10 · Start Decidir"]
    n10 -->  n2
    n11["N11 · Start CrearAccion"]
    n11 -->  n2
    n12["N12 · Start CompletarAccion"]
    n12 -->  n2
    n13["N13 · Start Finalizar"]
    n13 -->  n2
    n14["N14 · Start Mecanizar"]
    n14 -->  n2
    n15["N15 · Start Caducar"]
    n15 -->  n2
    n16["N16 · Start Alta"]
    n16 -->  n2
    n17["N17 · Start MecanizarNSE"]
    n17 -->  n2
    n20["N20 · Cargar parámetros relanzamiento"]
    n20 -->  n4
    n21{"N21 · ¿Reserva de finalización habilitada?"}
    %% N21 C1 → N22: if(a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false()), and(a!isNotNullOrEmpty(pv!idError), index(split(a!defaultValue(pv!comando, ""), " - "), 1, "") = "SCA2 CMD Finalizar"), false())
    n21 -->|"C1 · Sí"| n22
    n21 -->|"D · Otro"| n3
    n22["N22 · Reservar relanzamiento"]
    n22 -->  n23
    n23{"N23 · Resultado de reserva"}
    %% N23 C1 → N3: pv!resultadoReservaFin = "NORMAL"
    n23 -->|"C1 · Flujo manual habitual · pv!resultadoReservaFin = #34;NORMAL#34;"| n3
    %% N23 C2 → N24: pv!resultadoReservaFin = "LANZAR"
    n23 -->|"C2 · Reserva concedida · pv!resultadoReservaFin = #34;LANZAR#34;"| n24
    %% N23 C3 → N2: pv!resultadoReservaFin = "OMITIR"
    n23 -->|"C3 · Cierre ya reservado · pv!resultadoReservaFin = #34;OMITIR#34;"| n2
    n23 -->|"D · Otro"| n25
    n24["N24 · Sincronizar marca de relanzamiento"]
    n24 -->  n26
    n25(["N25 · Fin sin relanzar: error técnico de reserva"])
    n26{"N26 · ¿Marca sincronizada?"}
    %% N26 C1 → N20: a!isNullOrEmpty(pv!errorSyncReservaFin)
    n26 -->|"C1 · Sí · a!isNullOrEmpty(pv!errorSyncReservaFin)"| n20
    n26 -->|"D · Otro"| n25
```

![Grafo de SCA2 CMD MarcarErrorRelanzado](img/89-bpm-sca2-cmd-marcarerrorrelanzado.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N21 | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 Marcar error RELANZADO**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={if(a!isNullOrEmpty(pv!idError), {},'RT:SCA2 Error'('RT:SCA2 Error.id': pv!idError, 'RT:SCA2 Error.estado': if( and(index(split(a!defaultValue(pv!comando, ""), " - "), 1, "") = "SCA2 CMD Decidir", a!defaultValue(tostring(index(index(rule!SCA2_cargarSolicitud(pv!idSolicitud), "estado", null), "estadoSolicitud", null)), "") <> "ERROR_DECISION"), "DESCARTADO", "RELANZADO"), 'RT:SCA2 Error.resueltoPor': pp!initiator, 'RT:SCA2 Error.fechaResolucion': now()))}`<br>`PauseOnError` `1`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N20 | Llamadas: `SCA2_cargarSolicitud`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud`<br>W: `sca2_error` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N4 Comando?**<br>XOR · `core.4` | — | — | C1 → N10 · Decidir: `and(a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Decidir", not(and(index(split(a!defaultValue(pv!comando, ""), " - "), 1, "") = "SCA2 CMD Decidir", a!defaultValue(tostring(index(index(rule!SCA2_cargarSolicitud(pv!idSolicitud), "estado", null), "estadoSolicitud", null)), "") <> "ERROR_DECISION")))`<br>C2 → N11 · CrearAccion: `a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD CrearAccion"`<br>C3 → N12 · CompletarAccion: `a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD CompletarAccion"`<br>C4 → N13 · Finalizar: `a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Finalizar"`<br>C5 → N14 · Mecanizar: `a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Mecanizar"`<br>C6 → N15 · Caducar: `a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Caducar"`<br>C7 → N16 · Alta: `a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Alta"`<br>C8 → N17 · MecanizarNSE: `a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD MecanizarNSE"`<br>→ N2 · D · Otro | Llamadas: `SCA2_cargarSolicitud`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | C1 → N10 · Decidir |
| **N10 Start Decidir**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_DECIDIR`<br>`ProcessParameters` `={idSolicitud: pv!idSolicitud, idTarea: pv!idTarea}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |
| **N11 Start CrearAccion**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_CREAR_ACCION`<br>`ProcessParameters` `={idSolicitud: pv!idSolicitud, idTarea: pv!idTarea}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |
| **N12 Start CompletarAccion**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_COMPLETAR_ACCION`<br>`ProcessParameters` `={idSolicitud: a!defaultValue(tostring(index(pv!params, "idSolicitud", null)), pv!idSolicitud), idTarea: tointeger(a!defaultValue(index(pv!params, "idTarea", null), pv!idTarea)), resultado: index(pv!params, "resultado", null), relanzado: true}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |
| **N13 Start Finalizar**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_FINALIZAR`<br>`ProcessParameters` `={idSolicitud: pv!idSolicitud, idTarea: pv!idTarea}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |
| **N14 Start Mecanizar**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_MECANIZAR`<br>`ProcessParameters` `={idSolicitud: pv!idSolicitud, idTarea: pv!idTarea}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |
| **N15 Start Caducar**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_CADUCAR`<br>`ProcessParameters` `={idSolicitud: pv!idSolicitud, idTarea: pv!idTarea}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |
| **N16 Start Alta**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_ALTA`<br>`ProcessParameters` `=pv!params`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |
| **N17 Start MecanizarNSE**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_MECANIZAR_NSE`<br>`ProcessParameters` `={idSolicitud: pv!idSolicitud, relanzado: true}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |
| **N20 Cargar parámetros relanzamiento**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `index(split(a!defaultValue(pv!comando, ""), " - "), 1, a!defaultValue(pv!comando, ""))` → `comandoBase`<br>`a!match(value: index(split(a!defaultValue(pv!comando, ""), " - "), 1, ""), equals: "SCA2 CMD CompletarAccion", then: rule!SCA2_parametrosRelanzarCompletarAccion(idError: pv!idError, idSolicitud: pv!idSolicitud), equals: "SCA2 CMD Alta", then: rule!SCA2_parametrosRelanzarAlta(error: a!queryRecordByIdentifier(recordType: 'RT:SCA2 Error', identifier: pv!idError, fields: {'RT:SCA2 Error.id', 'RT:SCA2 Error.idSolicitud', 'RT:SCA2 Error.payload'})), default: null)` → `params` | → N4 | Llamadas: `SCA2_parametrosRelanzarAlta`, `SCA2_parametrosRelanzarCompletarAccion`<br>R: `sca2_error` | No verificado |
| **N21 ¿Reserva de finalización habilitada?**<br>XOR · `core.4` | — | — | C1 → N22 · Sí: `if(a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false()), and(a!isNotNullOrEmpty(pv!idError), index(split(a!defaultValue(pv!comando, ""), " - "), 1, "") = "SCA2 CMD Finalizar"), false())`<br>→ N3 · D · Otro | — | C1 → N22 · Sí |
| **N22 Reservar relanzamiento**<br>Execute Stored Procedure · `internal3.execute_stored_procedure`<br>runAs `DESIGNER` | `DataSource` `=cons!SCA2_CS_BD_AWS`<br>`ProcedureName` `="sca2_anulaciones.sca2_pm_reservar_manual_fin"`<br>`StoredProcedurePauseOnError` `=true()`<br>`RunValidation` `=true()`<br>`ProcedureTimeout`<br>`AutoCommit` `=true()`<br>`id_error` `=pv!idError`<br>`id_solicitud` `=pv!idSolicitud`<br>`usuario` `=tostring(pp!initiator)` | `ErrorMessage` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`ResultSets` (sin destino expuesto)<br>`Parameters` (sin destino expuesto)<br>`ac!parameters.salida` → `resultadoReservaFin` | → N23 | SQL → `sca2_pm_reservar_manual_fin` | `StoredProcedurePauseOnError` `=true()`<br>`ProcedureTimeout`<br>`ErrorMessage` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto) |
| **N23 Resultado de reserva**<br>XOR · `core.4` | — | — | C1 → N3 · Flujo manual habitual: `pv!resultadoReservaFin = "NORMAL"`<br>C2 → N24 · Reserva concedida: `pv!resultadoReservaFin = "LANZAR"`<br>C3 → N2 · Cierre ya reservado: `pv!resultadoReservaFin = "OMITIR"`<br>→ N25 · D · Otro | — | No verificado |
| **N24 Sincronizar marca de relanzamiento**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `DESIGNER` | `RecordType` `='RT:SCA2 Error'`<br>`Identifiers` `={pv!idError}` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSyncReservaFin` | → N26 | S: `sca2_error` | `QueryError` → `errorSyncReservaFin` |
| **N25 Fin sin relanzar: error técnico de reserva**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N26 ¿Marca sincronizada?**<br>XOR · `core.4` | — | — | C1 → N20 · Sí: `a!isNullOrEmpty(pv!errorSyncReservaFin)`<br>→ N25 · D · Otro | — | C1 → N20 · Sí |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N3 · Marcar error RELANZADO | `SCA2 Error.estado = if( and(index(split(a!defaultValue(pv!comando, ""), " - "), 1, "") = "SCA2 CMD Decidir", a!defaultValue(tostring(index(index(rule!SCA2_cargarSolicitud(pv!idSolicitud), "estado", null), "estadoSolicitud", null)), "") <> "ERROR_DECISION"), "DESCARTADO", "RELANZADO")` |

## SCA2 CMD MecanizarNSE {#sca2-cmd-mecanizarnse}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f095-7c8e-8000-d60a-7f0000014e7a` / `11.0` |
| Constante(s) | `SCA2_PM_CMD_MECANIZAR_NSE` |
| Arranque desde PM | SCA2 CMD MarcarErrorRelanzado N17 (asíncrono); SCA2 Batch Mecanizacion NSE N6 (asíncrono) |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 19, `INITIATOR` × 1 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Cargar solicitud; usos: N3, N4, N10, N20, N21, N32, N33, N36, N99, N100, N101, N102 |
| `relanzado` | Boolean | Parámetro opcional | No expuesto | Consumida por ¿Aplica?; usos: N4 |
| `idTarea` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Guardar paso al nivel siguiente para póliza vigente; usos: N32 |
| `sol` | Map | Variable | No expuesto | Consumida por ¿Aplica?; usos: N4, N5, N10, N20, N21, N32, N33, N90; Asignada por Cargar solicitud; destinos: N3 |
| `anl` | Any Type | Variable | No expuesto | Consumida por Consultar póliza; usos: N5, N23, N30; Asignada por Cargar solicitud; destinos: N3 |
| `polizaVigente` | Text | Variable | No expuesto | Consumida por ¿Vigente / Anulada?; usos: N6, N90, N99; Asignada por Consultar póliza; destinos: N5 |
| `numSituacion` | Any Type | Variable | No expuesto | Consumida por Preparar vigente (mec 4 + aut rechazada); usos: N10, N20; Asignada por Consultar póliza; destinos: N5 |
| `centroEmisor` | Any Type | Variable | No expuesto | Consumida por Preparar vigente (mec 4 + aut rechazada); usos: N10, N20; Asignada por Consultar póliza; destinos: N5 |
| `consultaMecanizacion` | Any Type | Variable | No expuesto | Consumida por Actualizar Mecanización; usos: N11; Asignada por Preparar vigente (mec 4 + aut rechazada); destinos: N10, N20 |
| `consultaAutorizacion` | Any Type | Variable | No expuesto | Consumida por Crear Autorización; usos: N13; Asignada por Preparar vigente (mec 4 + aut rechazada); destinos: N10, N20 |
| `esAnulada` | Boolean | Variable | No expuesto | Consumida por ¿Anulada?; usos: N15, N31; Asignada por Preparar vigente (mec 4 + aut rechazada); destinos: N10, N20 |
| `mecSuccess` | Boolean | Variable | No expuesto | Consumida por ¿Mecanización OK?; usos: N12; Asignada por Actualizar Mecanización; destinos: N11 |
| `mecErr` | Any Type | Variable | No expuesto | Consumida por ¿Mecanización OK?; usos: N12, N91, N99; Asignada por Actualizar Mecanización; destinos: N11 |
| `mecBody` | Any Type | Variable | No expuesto | Consumida por ¿Mecanización OK?; usos: N12, N91, N99; Asignada por Actualizar Mecanización; destinos: N11 |
| `autSuccess` | Boolean | Variable | No expuesto | Consumida por ¿Autorización OK?; usos: N14; Asignada por Crear Autorización; destinos: N13 |
| `autErr` | Any Type | Variable | No expuesto | Consumida por ¿Autorización OK?; usos: N14, N92, N99; Asignada por Crear Autorización; destinos: N13 |
| `autBody` | Any Type | Variable | No expuesto | Consumida por ¿Autorización OK?; usos: N14, N92, N99; Asignada por Crear Autorización; destinos: N13 |
| `fsSuccess` | Boolean | Variable | No expuesto | Consumida por ¿Finalizar OK?; usos: N22; Asignada por Finalizar Solicitud CORE; destinos: N21 |
| `fsErr` | Any Type | Variable | No expuesto | Consumida por ¿Finalizar OK?; usos: N22, N93, N99; Asignada por Finalizar Solicitud CORE; destinos: N21 |
| `fsBody` | Any Type | Variable | No expuesto | Consumida por ¿Finalizar OK?; usos: N22, N93, N99; Asignada por Finalizar Solicitud CORE; destinos: N21 |
| `wrErr` | Boolean | Variable | No expuesto | Consumida por ¿Falló la escritura del nivel siguiente de la póliza vigente?; usos: N34, N35; Asignada por Guardar paso al nivel siguiente para póliza vigente; destinos: N32, N33, N90, N91, N92, N93 |
| `wrErrMsg` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N99; Asignada por Guardar paso al nivel siguiente para póliza vigente; destinos: N32, N33, N90, N91, N92, N93 |
| `wrCodigo` | Text | Variable | No expuesto | Consumida por Guardar paso al nivel siguiente para póliza vigente; usos: N32, N33, N99; Asignada por Guardar paso al nivel siguiente para póliza vigente; destinos: N32, N33, N90, N91, N92, N93 |
| `wrNodo` | Text | Variable | No expuesto | Consumida por Guardar paso al nivel siguiente para póliza vigente; usos: N32, N33, N99; Asignada por Guardar paso al nivel siguiente para póliza vigente; destinos: N32, N33, N90, N91, N92, N93 |
| `llamadaInicio` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada Actualizar Mecanización; usos: N100, N101, N102; Asignada por Actualizar Mecanización; destinos: N11, N13, N21 |
| `llamadaFin` | Date and Time | Variable | No expuesto | Consumida por Registrar llamada Actualizar Mecanización; usos: N100, N101, N102; Asignada por Actualizar Mecanización; destinos: N11, N13, N21 |
| `llamadaOk` | Boolean | Variable | No expuesto | Consumida por Registrar llamada Actualizar Mecanización; usos: N100, N101, N102; Asignada por Actualizar Mecanización; destinos: N11, N13, N21 |
| `llamadaHttp` | Number (Integer) | Variable | No expuesto | Consumida por Registrar llamada Actualizar Mecanización; usos: N100, N101, N102; Asignada por Actualizar Mecanización; destinos: N11, N13, N21 |
| `llamadaMsg` | Text | Variable | No expuesto | Consumida por Registrar llamada Actualizar Mecanización; usos: N100, N101, N102; Asignada por Actualizar Mecanización; destinos: N11, N13, N21 |
| `llamadaWrErr` | Boolean | Variable | No expuesto | Asignada por Registrar llamada Actualizar Mecanización; destinos: N100, N101, N102 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n3
    n2(["N2 · End"])
    n3["N3 · Cargar solicitud"]
    n3 -->  n4
    n4{"N4 · ¿Aplica?"}
    %% N4 C1 → N2: and(not(a!defaultValue(pv!relanzado, false)), index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD MecanizarNSE", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0)
    n4 -->|"C1 · Ya ejecutado"| n2
    %% N4 C2 → N2: not(and(a!defaultValue(index(index(pv!sol,"estado",null),"estadoSolicitud",null),"") = "MECANIZADA", a!defaultValue(index(index(pv!sol,"estado",null),"procesoActivo",null),"") = "ANL", contains({cons!SCA2_TXT_NSE_AUTOS, cons!SCA2_TXT_NSE_HOGAR}, a!defaultValue(index(index(pv!sol,"estado",null),"origenPoliza",null),"")), rule!SCA2_obtenerTipoPoliza(a!defaultValue(index(index(pv!sol,"estado",null),"numPoliza",null),"")) <> cons!SCA2_TXT_WAUTEMIS))
    n4 -->|"C2 · No aplica (no MECANIZADA/ANL/NSE)"| n2
    n4 -->|"D"| n5
    n5["N5 · Consultar póliza"]
    n5 -->  n6
    n6{"N6 · ¿Vigente / Anulada?"}
    %% N6 C1 → N10: a!defaultValue(pv!polizaVigente,"") = "V"
    n6 -->|"C1 · Vigente · a!defaultValue(pv!polizaVigente,#34;#34;) = #34;V#34;"| n10
    %% N6 C2 → N20: a!defaultValue(pv!polizaVigente,"") = "A"
    n6 -->|"C2 · Anulada · a!defaultValue(pv!polizaVigente,#34;#34;) = #34;A#34;"| n20
    n6 -->|"D"| n90
    n10["N10 · Preparar vigente (mec 4 + aut rechazada)"]
    n10 -->  n11
    n11["N11 · Actualizar Mecanización"]
    n11 -->  n100
    n12{"N12 · ¿Mecanización OK?"}
    %% N12 C1 → N91: or(a!defaultValue(pv!mecSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!mecBody, ""))) > 0, search("<faultcode>", tostring(a!defaultValue(pv!mecBody, ""))) > 0, a!isNotNullOrEmpty(pv!mecErr))
    n12 -->|"C1 · Error"| n91
    n12 -->|"D"| n13
    n13["N13 · Crear Autorización"]
    n13 -->  n101
    n14{"N14 · ¿Autorización OK?"}
    %% N14 C1 → N92: or(a!defaultValue(pv!autSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!autBody, ""))) > 0, search("<faultcode>", tostring(a!defaultValue(pv!autBody, ""))) > 0, a!isNotNullOrEmpty(pv!autErr))
    n14 -->|"C1 · Error"| n92
    n14 -->|"D"| n15
    n15{"N15 · ¿Anulada?"}
    %% N15 C1 → N21: a!defaultValue(pv!esAnulada,false)
    n15 -->|"C1 · Sí · a!defaultValue(pv!esAnulada,false)"| n21
    n15 -->|"D"| n30
    n20["N20 · Preparar anulada (mec 4 + aut aceptada)"]
    n20 -->  n11
    n21["N21 · Finalizar Solicitud CORE"]
    n21 -->  n102
    n22{"N22 · ¿Finalizar OK?"}
    %% N22 C1 → N93: or(a!defaultValue(pv!fsSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, search("<faultcode>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, a!isNotNullOrEmpty(pv!fsErr))
    n22 -->|"C1 · Error"| n93
    n22 -->|"D"| n23
    n23["N23 · Observaciones post-anulación (ANL)"]
    n23 -->  n30
    n30["N30 · Cerrar instancia ANL"]
    n30 -->  n31
    n31{"N31 · ¿Transición?"}
    %% N31 C1 → N33: a!defaultValue(pv!esAnulada,false)
    n31 -->|"C1 · Anulada → FINALIZADA · a!defaultValue(pv!esAnulada,false)"| n33
    n31 -->|"D"| n32
    n32["N32 · Guardar paso al nivel siguiente para póliza vigente"]
    n32 -->  n34
    n33["N33 · Guardar estado finalizado para póliza anulada"]
    n33 -->  n35
    n34{"N34 · ¿Falló la escritura del nivel siguiente de la póliza vigente?"}
    %% N34 C1 → N99: a!defaultValue(pv!wrErr, false)
    n34 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n99
    n34 -->|"D"| n36
    n35{"N35 · ¿Falló la escritura del estado finalizado de la póliza anulada?"}
    %% N35 C1 → N99: a!defaultValue(pv!wrErr, false)
    n35 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n99
    n35 -->|"D"| n2
    n36["N36 · Start CrearAccion"]
    n36 -->  n2
    n90["N90 · Capturar estado póliza desconocido"]
    n90 -->  n99
    n91["N91 · Capturar error mecanización"]
    n91 -->  n99
    n92["N92 · Capturar error autorización"]
    n92 -->  n99
    n93["N93 · Capturar error finalizar"]
    n93 -->  n99
    n99["N99 · Registrar error"]
    n99 -->  n2
    n100["N100 · Registrar llamada Actualizar Mecanización"]
    n100 -->  n12
    n101["N101 · Registrar llamada Crear Autorización"]
    n101 -->  n14
    n102["N102 · Registrar llamada Finalizar Solicitud CORE"]
    n102 -->  n22
```

![Grafo de SCA2 CMD MecanizarNSE](img/89-bpm-sca2-cmd-mecanizarnse.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N3 | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 Cargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol`<br>`index(rule!SCA2_obtenerAnulacion(idSolicitud: pv!idSolicitud), 1, null)` → `anl` | → N4 | Llamadas: `SCA2_cargarSolicitud`, `SCA2_obtenerAnulacion`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N4 ¿Aplica?**<br>XOR · `core.4` | — | — | C1 → N2 · Ya ejecutado: `and(not(a!defaultValue(pv!relanzado, false)), index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD MecanizarNSE", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0)`<br>C2 → N2 · No aplica (no MECANIZADA/ANL/NSE): `not(and(a!defaultValue(index(index(pv!sol,"estado",null),"estadoSolicitud",null),"") = "MECANIZADA", a!defaultValue(index(index(pv!sol,"estado",null),"procesoActivo",null),"") = "ANL", contains({cons!SCA2_TXT_NSE_AUTOS, cons!SCA2_TXT_NSE_HOGAR}, a!defaultValue(index(index(pv!sol,"estado",null),"origenPoliza",null),"")), rule!SCA2_obtenerTipoPoliza(a!defaultValue(index(index(pv!sol,"estado",null),"numPoliza",null),"")) <> cons!SCA2_TXT_WAUTEMIS))`<br>→ N5 · D | Llamadas: `SCA2_claveIdempotencia`, `SCA2_obtenerTipoPoliza`<br>Integraciones: `SCA2_pBuscarPolizaIntegracion`<br>R: `sca2_transicion` | C1 → N2 · Ya ejecutado |
| **N5 Consultar póliza**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_polizaVigente(numPoliza: a!defaultValue(index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null), index(index(pv!sol,"estado",null),"numPoliza",null)))` → `polizaVigente`<br>`index(pv!anl, 'RT:ANL Anulacion.NUMERO_SUPLEMENTO', null)` → `numSituacion`<br>`index(index(rule!SCA2_consultarEquipos(codNuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null)), "MSSConsultarEquipos", null), "centro_emisor", null)` → `centroEmisor` | → N6 | Llamadas: `SCA2_consultarEquipos`, `SCA2_polizaVigente`<br>Integraciones: `SCA2_consultarEquiposIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_consultarPolizasIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion` | No verificado |
| **N6 ¿Vigente / Anulada?**<br>XOR · `core.4` | — | — | C1 → N10 · Vigente: `a!defaultValue(pv!polizaVigente,"") = "V"`<br>C2 → N20 · Anulada: `a!defaultValue(pv!polizaVigente,"") = "A"`<br>→ N90 · D | — | No verificado |
| **N10 Preparar vigente (mec 4 + aut rechazada)**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_construirConsultaActualizarMecanizacion(idSolicitud: pv!idSolicitud, polizaVigente: "V", numSituacion: pv!numSituacion, centroEmisor: pv!centroEmisor, nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null), codCompania: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null))` → `consultaMecanizacion`<br>`'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}crearAutorizacion'(MSECrearAutorizacion: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mSECrearAutorizacionDTO'(codSolicitud: pv!idSolicitud, codPca: "N", descPca: "N", mcaAutorizada: "N", nivelIntervencion: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null),1), numSgo: "N", fecAnulAutorizada: "", infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(codCiaUsuario: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null), nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null)), codEstado: "3", codGestion: "", tipoAutorizacion: ""))` → `consultaAutorizacion`<br>`false` → `esAnulada` | → N11 | Llamadas: `SCA2_construirConsultaActualizarMecanizacion` | No verificado |
| **N11 Actualizar Mecanización**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `8e4d4641-0604-4d23-95d6-41cec62fc1f1`<br>`endpoint` `=cons!SCAC_TXT_CORE7_ENDPOINT`<br>`consulta` `=pv!consultaMecanizacion`<br>`inicioLlamada` `=now()` | `Success` → `mecSuccess`<br>`Result` (sin destino expuesto)<br>`Error` → `mecErr`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Result.body` → `mecBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N100 | Integraciones: `SCA2_actualizarMecanizacionIntegracion` | `Success` → `mecSuccess`<br>`Error` → `mecErr` |
| **N12 ¿Mecanización OK?**<br>XOR · `core.4` | — | — | C1 → N91 · Error: `or(a!defaultValue(pv!mecSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!mecBody, ""))) > 0, search("<faultcode>", tostring(a!defaultValue(pv!mecBody, ""))) > 0, a!isNotNullOrEmpty(pv!mecErr))`<br>→ N13 · D | — | C1 → N91 · Error |
| **N13 Crear Autorización**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `66abbc83-fb77-44ab-b506-92177ff3d292`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGestionarAutorizacionesPCA"`<br>`consulta` `=pv!consultaAutorizacion`<br>`inicioLlamada` `=now()` | `Success` → `autSuccess`<br>`Result` (sin destino expuesto)<br>`Error` → `autErr`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Result.body` → `autBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N101 | Integraciones: `SCA2_crearAutorizacionIntegracion` | `Success` → `autSuccess`<br>`Error` → `autErr` |
| **N14 ¿Autorización OK?**<br>XOR · `core.4` | — | — | C1 → N92 · Error: `or(a!defaultValue(pv!autSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!autBody, ""))) > 0, search("<faultcode>", tostring(a!defaultValue(pv!autBody, ""))) > 0, a!isNotNullOrEmpty(pv!autErr))`<br>→ N15 · D | — | C1 → N92 · Error |
| **N15 ¿Anulada?**<br>XOR · `core.4` | — | — | C1 → N21 · Sí: `a!defaultValue(pv!esAnulada,false)`<br>→ N30 · D | — | No verificado |
| **N20 Preparar anulada (mec 4 + aut aceptada)**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_construirConsultaActualizarMecanizacion(idSolicitud: pv!idSolicitud, polizaVigente: "A", numSituacion: pv!numSituacion, centroEmisor: pv!centroEmisor, nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null), codCompania: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null))` → `consultaMecanizacion`<br>`'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}crearAutorizacion'(MSECrearAutorizacion: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mSECrearAutorizacionDTO'(codSolicitud: pv!idSolicitud, codPca: "N", descPca: "N", mcaAutorizada: "S", nivelIntervencion: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null),1), numSgo: "N", fecAnulAutorizada: tostring(today()), infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(codCiaUsuario: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null), nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null)), codEstado: "2", codGestion: "", tipoAutorizacion: ""))` → `consultaAutorizacion`<br>`true` → `esAnulada` | → N11 | Llamadas: `SCA2_construirConsultaActualizarMecanizacion` | No verificado |
| **N21 Finalizar Solicitud CORE**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `71a92ce6-69ef-4731-b519-358a052e6996`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGenerarContraAnul"`<br>`consulta` `= 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}finalizarSolicitud'(MSEFinalizarSolicitud: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mseFinalizarSolicitudDTO'(idSolicitud: pv!idSolicitud, infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(codCiaUsuario: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null), nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null))))`<br>`inicioLlamada` `=now()` | `Success` → `fsSuccess`<br>`Result` (sin destino expuesto)<br>`Error` → `fsErr`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Result.body` → `fsBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N102 | Integraciones: `SCA2_finalizarSolicitudIntegracion` | `Success` → `fsSuccess`<br>`Error` → `fsErr` |
| **N22 ¿Finalizar OK?**<br>XOR · `core.4` | — | — | C1 → N93 · Error: `or(a!defaultValue(pv!fsSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, search("<faultcode>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, a!isNotNullOrEmpty(pv!fsErr))`<br>→ N23 · D | — | C1 → N93 · Error |
| **N23 Observaciones post-anulación (ANL)**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `DESIGNER` | `ProcessModel` `=cons!ANL_PM_INSERTAR_OBSERVACIONES`<br>`ProcessParameters` `={idAnulacion: index(pv!anl, 'RT:ANL Anulacion.ID_ANULACION', null), observaciones: rule!ANL_mapObservaciones_PostAnulacionNSE(idAnulacion: index(pv!anl, 'RT:ANL Anulacion.ID_ANULACION', null))}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N30 | Llamadas: `ANL_mapObservaciones_PostAnulacionNSE`<br>Expansión no verificada: `ANL_mapObservaciones_PostAnulacionNSE` | `Timeout` (sin destino expuesto) |
| **N30 Cerrar instancia ANL**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `DESIGNER` | `ProcessModel` `=cons!SCA2_PM_ANL_FINALIZAR_MECANIZACION`<br>`ProcessParameters` `={idAnulacion: index(pv!anl, 'RT:ANL Anulacion.ID_ANULACION', null)}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N31 | — | `Timeout` (sin destino expuesto) |
| **N31 ¿Transición?**<br>XOR · `core.4` | — | — | C1 → N33 · Anulada → FINALIZADA: `a!defaultValue(pv!esAnulada,false)`<br>→ N32 · D | — | No verificado |
| **N32 Guardar paso al nivel siguiente para póliza vigente**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.mecanizacionRealizada': true, 'RT:SCA2 Solicitud.procesoActivo': if(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))>=3,"FIN PROCESO","IR A NIVEL "&tostring(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))+1)), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), if(a!isNotNullOrEmpty(pv!idTarea), 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "FINALIZADA", 'RT:SCA2 Tarea.fechaCierre': now()), {}), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD MecanizarNSE", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': if(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))>=3,"FIN PROCESO","IR A NIVEL "&tostring(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))+1)), 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar/CambioNivel", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write nivel siguiente", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N34 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N33 Guardar estado finalizado para póliza anulada**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "FINALIZADA", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.interfazActiva': "FIN", 'RT:SCA2 Solicitud.estadoTarea': "COMPLETADA", 'RT:SCA2 Solicitud.procesoActivo': null(), 'RT:SCA2 Solicitud.nodoRelanzar': null(), 'RT:SCA2 Solicitud.error': null()), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD MecanizarNSE", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "FINALIZADA", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD MecanizarNSE", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write FINALIZADA", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N35 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>W: `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N34 ¿Falló la escritura del nivel siguiente de la póliza vigente?**<br>XOR · `core.4` | — | — | C1 → N99 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N36 · D | — | No verificado |
| **N35 ¿Falló la escritura del estado finalizado de la póliza anulada?**<br>XOR · `core.4` | — | — | C1 → N99 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D | — | No verificado |
| **N36 Start CrearAccion**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_CREAR_ACCION`<br>`ProcessParameters` `={idSolicitud: pv!idSolicitud}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |
| **N90 Capturar estado póliza desconocido**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Consultar póliza"` → `wrNodo`<br>`"POLIZA_ESTADO_DESCONOCIDO"` → `wrCodigo`<br>`"SCA2_polizaVigente no devolvió V/A para la póliza " & a!defaultValue(index(index(pv!sol,"estado",null),"numPoliza",null),"") & " (valor: " & a!defaultValue(pv!polizaVigente,"") & ")"` → `wrErrMsg`<br>`true` → `wrErr` | → N99 | — | No verificado |
| **N91 Capturar error mecanización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Actualizar Mecanización"` → `wrNodo`<br>`"MECANIZACION_FAIL"` → `wrCodigo`<br>`"Error actualizarMecanizacion: " & a!defaultValue(if(search("<faultstring>", tostring(a!defaultValue(pv!mecBody,"")))>0, index(split(index(split(tostring(pv!mecBody),"<faultstring>"),2,""),"</faultstring>"),1,""), null), a!defaultValue(tostring(pv!mecErr), "sin cuerpo de respuesta"))` → `wrErrMsg`<br>`true` → `wrErr` | → N99 | — | No verificado |
| **N92 Capturar error autorización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Crear Autorización"` → `wrNodo`<br>`"AUTORIZACION_FAIL"` → `wrCodigo`<br>`"Error crearAutorizacion: " & a!defaultValue(if(search("<faultstring>", tostring(a!defaultValue(pv!autBody,"")))>0, index(split(index(split(tostring(pv!autBody),"<faultstring>"),2,""),"</faultstring>"),1,""), null), a!defaultValue(tostring(pv!autErr), "sin cuerpo de respuesta"))` → `wrErrMsg`<br>`true` → `wrErr` | → N99 | — | No verificado |
| **N93 Capturar error finalizar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Finalizar Solicitud CORE"` → `wrNodo`<br>`"FINALIZAR_FAIL"` → `wrCodigo`<br>`"Error finalizarSolicitud: " & a!defaultValue(if(search("<faultstring>", tostring(a!defaultValue(pv!fsBody,"")))>0, index(split(index(split(tostring(pv!fsBody),"<faultstring>"),2,""),"</faultstring>"),1,""), null), a!defaultValue(tostring(pv!fsErr), "sin cuerpo de respuesta"))` → `wrErrMsg`<br>`true` → `wrErr` | → N99 | — | No verificado |
| **N99 Registrar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `='RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD MecanizarNSE", nodo: a!defaultValue(pv!wrNodo, "MecanizarNSE"), codigo: a!defaultValue(pv!wrCodigo, "MECANIZAR_NSE_ERROR")), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': "SCA2 CMD MecanizarNSE", 'RT:SCA2 Error.nodo': a!defaultValue(pv!wrNodo, "MecanizarNSE"), 'RT:SCA2 Error.codigo': a!defaultValue(pv!wrCodigo, "MECANIZAR_NSE_ERROR"), 'RT:SCA2 Error.mensaje': a!defaultValue(pv!wrErrMsg, "Error en SCA2 CMD MecanizarNSE"), 'RT:SCA2 Error.payload': a!toJson(a!map(nodo: pv!wrNodo, polizaVigente: pv!polizaVigente, respuestaMecanizacion: tostring(a!defaultValue(pv!mecBody, "")), errorMecanizacion: tostring(a!defaultValue(pv!mecErr, "")), respuestaAutorizacion: tostring(a!defaultValue(pv!autBody, "")), errorAutorizacion: tostring(a!defaultValue(pv!autErr, "")), respuestaFinalizarSolicitud: tostring(a!defaultValue(pv!fsBody, "")), errorFinalizarSolicitud: tostring(a!defaultValue(pv!fsErr, "")))), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: "SCA2 CMD MecanizarNSE", nodo: a!defaultValue(pv!wrNodo, "MecanizarNSE"), codigo: a!defaultValue(pv!wrCodigo, "MECANIZAR_NSE_ERROR")), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now())`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N100 Registrar llamada Actualizar Mecanización**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD MecanizarNSE", 'RT:SCA2 Llamada Servicio.nodo': "Actualizar Mecanización", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_actualizarMecanizacionIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N12 | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N101 Registrar llamada Crear Autorización**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD MecanizarNSE", 'RT:SCA2 Llamada Servicio.nodo': "Crear Autorización", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_crearAutorizacionIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N14 | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N102 Registrar llamada Finalizar Solicitud CORE**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD MecanizarNSE", 'RT:SCA2 Llamada Servicio.nodo': "Finalizar Solicitud CORE", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_finalizarSolicitudIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pp!id, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N22 | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N32 · Guardar paso al nivel siguiente para póliza vigente | `SCA2 Tarea.estado = "FINALIZADA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = if(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))>=3,"FIN PROCESO","IR A NIVEL "&tostring(tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))+1))`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar/CambioNivel", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N33 · Guardar estado finalizado para póliza anulada | `SCA2 Solicitud.estadoSolicitud = "FINALIZADA"`<br>`SCA2 Solicitud.estadoTarea = "COMPLETADA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "FINALIZADA"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD MecanizarNSE", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N90 · Capturar estado póliza desconocido | `wrCodigo ← "POLIZA_ESTADO_DESCONOCIDO"` |
| N91 · Capturar error mecanización | `wrCodigo ← "MECANIZACION_FAIL"` |
| N92 · Capturar error autorización | `wrCodigo ← "AUTORIZACION_FAIL"` |
| N93 · Capturar error finalizar | `wrCodigo ← "FINALIZAR_FAIL"` |
| N99 · Registrar error | `SCA2 Error.codigo = a!defaultValue(pv!wrCodigo, "MECANIZAR_NSE_ERROR")`<br>`SCA2 Error.estado = "PENDIENTE"` |
| N100 · Registrar llamada Actualizar Mecanización | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |
| N101 · Registrar llamada Crear Autorización | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |
| N102 · Registrar llamada Finalizar Solicitud CORE | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |

## SCA2 Batch Mecanizacion NSE {#sca2-batch-mecanizacion-nse}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f095-7c92-8000-d60c-7f0000014e7a` / `4.0` |
| Constante(s) | `SCA2_PM_BATCH_MECANIZACION_NSE` |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | SCA2 Ejecuciones Batch (Datos del informe > Contexto del informe) |
| Timer / TM / API | Equivalente preparado sin temporizador según [batch-sca2](batch-sca2.md); no se verificó la configuración de arranque en MCP. |
| runAs | `DESIGNER` × 3 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `solicitudes` | Text [lista] | Variable | No expuesto | Consumida por Siguiente solicitud; usos: N5; Asignada por Cargar solicitudes NSE pendientes; destinos: N3 |
| `indice` | Number (Integer) | Variable | No expuesto | Consumida por ¿Quedan solicitudes?; usos: N4, N5; Asignada por Cargar solicitudes NSE pendientes; destinos: N3, N5 |
| `total` | Number (Integer) | Variable | No expuesto | Consumida por ¿Quedan solicitudes?; usos: N4; Asignada por Cargar solicitudes NSE pendientes; destinos: N3 |
| `idActual` | Text | Variable | No expuesto | Consumida por Start SCA2 CMD MecanizarNSE; usos: N6; Asignada por Siguiente solicitud; destinos: N5 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n2
    n2{"N2 · ¿Batch activo? (SCA2_BOOL_BATCH_NSE)"}
    %% N2 C1 → N3: a!defaultValue(cons!SCA2_BOOL_BATCH_NSE, false) = true
    n2 -->|"C1 · Activo"| n3
    n2 -->|"D"| n9
    n3["N3 · Cargar solicitudes NSE pendientes"]
    n3 -->  n4
    n4{"N4 · ¿Quedan solicitudes?"}
    %% N4 C1 → N5: a!defaultValue(pv!indice,0) < a!defaultValue(pv!total,0)
    n4 -->|"C1 · Sí"| n5
    n4 -->|"D"| n9
    n5["N5 · Siguiente solicitud"]
    n5 -->  n6
    n6["N6 · Start SCA2 CMD MecanizarNSE"]
    n6 -->  n4
    n9(["N9 · End"])
```

![Grafo de SCA2 Batch Mecanizacion NSE](img/89-bpm-sca2-batch-mecanizacion-nse.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N2 | — | No verificado |
| **N2 ¿Batch activo? (SCA2_BOOL_BATCH_NSE)**<br>XOR · `core.4` | — | — | C1 → N3 · Activo: `a!defaultValue(cons!SCA2_BOOL_BATCH_NSE, false) = true`<br>→ N9 · D | — | No verificado |
| **N3 Cargar solicitudes NSE pendientes**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `a!forEach(items: index(a!queryRecordType(recordType: 'RT:SCA2 Solicitud', fields: {'RT:SCA2 Solicitud.idSolicitud'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Solicitud.estadoSolicitud', operator: "=", value: "MECANIZADA"), a!queryFilter(field: 'RT:SCA2 Solicitud.procesoActivo', operator: "=", value: "ANL"), a!queryFilter(field: 'RT:SCA2 Solicitud.origenPoliza', operator: "in", value: {cons!SCA2_TXT_NSE_AUTOS, cons!SCA2_TXT_NSE_HOGAR})}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500)), "data", {}), expression: tostring(index(fv!item, 'RT:SCA2 Solicitud.idSolicitud', null)))` → `solicitudes`<br>`0` → `indice`<br>`length(a!forEach(items: index(a!queryRecordType(recordType: 'RT:SCA2 Solicitud', fields: {'RT:SCA2 Solicitud.idSolicitud'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Solicitud.estadoSolicitud', operator: "=", value: "MECANIZADA"), a!queryFilter(field: 'RT:SCA2 Solicitud.procesoActivo', operator: "=", value: "ANL"), a!queryFilter(field: 'RT:SCA2 Solicitud.origenPoliza', operator: "in", value: {cons!SCA2_TXT_NSE_AUTOS, cons!SCA2_TXT_NSE_HOGAR})}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500)), "data", {}), expression: tostring(index(fv!item, 'RT:SCA2 Solicitud.idSolicitud', null))))` → `total` | → N4 | R: `sca2_solicitud` | No verificado |
| **N4 ¿Quedan solicitudes?**<br>XOR · `core.4` | — | — | C1 → N5 · Sí: `a!defaultValue(pv!indice,0) < a!defaultValue(pv!total,0)`<br>→ N9 · D | — | No verificado |
| **N5 Siguiente solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `a!defaultValue(pv!indice,0) + 1` → `indice`<br>`index(pv!solicitudes, a!defaultValue(pv!indice,0) + 1, null)` → `idActual` | → N6 | — | No verificado |
| **N6 Start SCA2 CMD MecanizarNSE**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `DESIGNER` | `ProcessModel` `=cons!SCA2_PM_CMD_MECANIZAR_NSE`<br>`ProcessParameters` `={idSolicitud: pv!idActual}`<br>`IsSynchronous` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N4 | — | `Timeout` (sin destino expuesto) |
| **N9 End**<br>End Node · `core.1` | — | — | — | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD RefrescarCacheCabecera {#sca2-cmd-refrescarcachecabecera}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0000f095-81a8-8000-d613-7f0000014e7a` / `8.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Renovación diaria a las 07:05 según la descripción del modelo; temporizador no verificado. La Web API privada POST `sca2-cache-cabecera` existe en TEST; el MCP no devolvió su expresión y no confirma que arranque este PM. |
| runAs | `DESIGNER` × 7 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `ahora` | Date and Time | Variable | No expuesto | Consumida por Actualizar fila caché; usos: N6; Asignada por Cargar cabecera en vivo; destinos: N4 |
| `cabecera` | Any Type | Variable | No expuesto | Consumida por ¿Cabecera válida?; usos: N5, N6, N7, N12; Asignada por Siguiente; destinos: N8, N4 |
| `errorEscritura` | Text | Variable | No expuesto | Consumida por Anotar error de la fila; usos: N7, N12; Asignada por Actualizar fila caché; destinos: N6, N8 |
| `errores` | Text [lista] | Variable | No expuesto | Consumida por Anotar error de la fila; usos: N7; Asignada por Anotar error de la fila; destinos: N7 |
| `filas` | {urn:com:appian:recordtype:datatype}04f597de-5acd-45b2-9ab3-277713cd00a6 [lista] | Variable | No expuesto | Consumida por ¿Quedan filas?; usos: N3, N6, N7, N12, N4; Asignada por Seleccionar filas caducadas; destinos: N2 |
| `huboErrorEscritura` | Boolean | Variable | No expuesto | Consumida por Registrar en SCA2 Error; usos: N12, N10; Asignada por Actualizar fila caché; destinos: N6, N8 |
| `indice` | Number (Integer) | Variable | `0` | Consumida por ¿Quedan filas?; usos: N3, N6, N7, N12, N8, N4; Asignada por Siguiente; destinos: N8 |
| `procesadas` | Number (Integer) | Variable | `0` | Consumida por Contar renovada; usos: N11; Asignada por Contar renovada; destinos: N11 |
| `excesosCache` | Text [lista] | Variable | No expuesto | Consumida por Registrar en SCA2 Error; usos: N12, N13; Asignada por Actualizar fila caché; destinos: N6, N8 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio 07:05"])
    n1 -->  n2
    n2["N2 · Seleccionar filas caducadas"]
    n2 -->  n8
    n3{"N3 · ¿Quedan filas?"}
    %% N3 C1 → N4: and(a!isNotNullOrEmpty(pv!filas), pv!indice <= length(pv!filas))
    n3 -->|"C1 · Sí"| n4
    n3 -->|"D"| n9
    n4["N4 · Cargar cabecera en vivo"]
    n4 -->  n5
    n4 -. "Excepción" .-> n7
    n5{"N5 · ¿Cabecera válida?"}
    %% N5 C1 → N6: a!isNotNullOrEmpty(pv!cabecera)
    n5 -->|"C1 · Sí · a!isNotNullOrEmpty(pv!cabecera)"| n6
    n5 -->|"D"| n7
    n6["N6 · Actualizar fila caché"]
    n6 -->  n10
    n7["N7 · Anotar error de la fila"]
    n7 -->  n12
    n8["N8 · Siguiente"]
    n8 -->  n3
    n9(["N9 · Fin"])
    n10{"N10 · ¿Escritura correcta?"}
    %% N10 C1 → N11: not(a!defaultValue(pv!huboErrorEscritura, false))
    n10 -->|"C1 · Sí"| n11
    n10 -->|"D"| n7
    n11["N11 · Contar renovada"]
    n11 -->  n13
    n12["N12 · Registrar en SCA2 Error"]
    n12 -->  n8
    n13{"N13 · ¿Hubo recorte?"}
    %% N13 C1 → N12: a!isNotNullOrEmpty(pv!excesosCache)
    n13 -->|"C1 · Sí · a!isNotNullOrEmpty(pv!excesosCache)"| n12
    n13 -->|"D"| n8
```

![Grafo de SCA2 CMD RefrescarCacheCabecera](img/89-bpm-sca2-cmd-refrescarcachecabecera.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio 07:05**<br>Start Node · `core.0` | — | — | → N2 | — | No verificado |
| **N2 Seleccionar filas caducadas**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `=a!localVariables( local!abiertas: a!queryRecordType( recordType: 'RT:SCA2 Solicitud', fields: 'RT:SCA2 Solicitud.idSolicitud', filters: a!queryFilter( field: 'RT:SCA2 Solicitud.estadoSolicitud', operator: "not in", value: {"FINALIZADA", "FINALIZADA_POSITIVO", "CANCELADA", "CADUCADA"} ), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000), fetchTotalCount: false ).data['RT:SCA2 Solicitud.idSolicitud'], a!queryRecordType( recordType: 'RT:SCA2 Datos Cabecera', fields: {'RT:SCA2 Datos Cabecera.id', 'RT:SCA2 Datos Cabecera.idSolicitud', 'RT:SCA2 Datos Cabecera.polizaNumeropoliza', 'RT:SCA2 Datos Cabecera.validaHasta'}, filters: a!queryLogicalExpression( operator: "AND", filters: { a!queryFilter(field: 'RT:SCA2 Datos Cabecera.origenCache', operator: "=", value: "CACHE"), a!queryFilter(field: 'RT:SCA2 Datos Cabecera.validaHasta', operator: "<=", value: now()), a!queryFilter(field: 'RT:SCA2 Datos Cabecera.idSolicitud', operator: "in", value: a!defaultValue(touniformstring(local!abiertas), {"-"})) } ), pagingInfo: a!pagingInfo( startIndex: 1, batchSize: cons!SCA2_CACHE_REFRESCO_BATCH, sort: a!sortInfo(field: 'RT:SCA2 Datos Cabecera.validaHasta', ascending: true) ), fetchTotalCount: false ).data )` → `filas` | → N8 (override asignación) | R: `sca2_datos_cabecera`, `sca2_solicitud` | No verificado |
| **N3 ¿Quedan filas?**<br>XOR · `core.4` | — | — | C1 → N4 · Sí: `and(a!isNotNullOrEmpty(pv!filas), pv!indice <= length(pv!filas))`<br>→ N9 · D | — | No verificado |
| **N4 Cargar cabecera en vivo**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `=now()` → `ahora`<br>`=rule!SCA2_obtenerDatosCabeceraLive(numPoliza: pv!filas[pv!indice]['RT:SCA2 Datos Cabecera.polizaNumeropoliza'], idSolicitud: pv!filas[pv!indice]['RT:SCA2 Datos Cabecera.idSolicitud'])` → `cabecera` | → N5<br>Excepción → N7: `{"targetNodeId":7,"delay":{"delayFor":2,"delayUnit":"MINUTES"}}` | Llamadas: `SCA2_obtenerDatosCabeceraLive`<br>Integraciones: `SCA2_consultarSiniestrosAutosIntegracion`, `SCA2_consultarSolicitudesIntegracion`, `SCA2_APIClients_search`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_consultaReservaPrima`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_Benefits`, `SCA2_consultaClaveVida`, `SCA2_consultarPolizasIntegracion`, `SCA2_APIClients_Address`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultaEstructuraComercialVida`, `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion`, `SCA2_consultaClaveIntegracion`<br>Expansión no verificada: `CMP_APIClients_integralityDiscountPercent_POST`, `CMP_APIUsuarios_ObtenerRoles`, `CMP_obtenerNuuma`, `SCA_CMP_APIClients_Perfil` | Excepción → N7 |
| **N5 ¿Cabecera válida?**<br>XOR · `core.4` | — | — | C1 → N6 · Sí: `a!isNotNullOrEmpty(pv!cabecera)`<br>→ N7 · D | — | No verificado |
| **N6 Actualizar fila caché**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(cons!SCA2_RECORTAR_FILA_CACHE_CABECERA, rule!SCA2_ajustarFilaCacheCabecera(fila: rule!SCA2_construirFilaCacheCabecera(cabecera: pv!cabecera, filaActual: pv!filas[pv!indice], ahora: pv!ahora)).fila, rule!SCA2_construirFilaCacheCabecera(cabecera: pv!cabecera, filaActual: pv!filas[pv!indice], ahora: pv!ahora))`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `huboErrorEscritura`<br>`Error` → `errorEscritura`<br>`=if(cons!SCA2_RECORTAR_FILA_CACHE_CABECERA, rule!SCA2_ajustarFilaCacheCabecera(fila: rule!SCA2_construirFilaCacheCabecera(cabecera: pv!cabecera, filaActual: pv!filas[pv!indice], ahora: pv!ahora)).excesos, {})` → `excesosCache` | → N10 | Llamadas: `SCA2_ajustarFilaCacheCabecera`, `SCA2_construirFilaCacheCabecera`<br>W: `sca2_datos_cabecera` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `huboErrorEscritura`<br>`Error` → `errorEscritura` |
| **N7 Anotar error de la fila**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `=append(pv!errores, "idSolicitud " & pv!filas[pv!indice]['RT:SCA2 Datos Cabecera.idSolicitud'] & ": " & if(a!isNullOrEmpty(pv!cabecera), "la carga en vivo no devolvió cabecera (o superó el tiempo máximo)", a!defaultValue(pv!errorEscritura, "error al actualizar la fila de caché")))` → `errores` | → N12 | — | `=append(pv!errores, "idSolicitud " & pv!filas[pv!indice]['RT:SCA2 Datos Cabecera.idSolicitud'] & ": " & if(a!isNullOrEmpty(pv!cabecera), "la carga en vivo no devolvió cabecera (o superó el tiempo máximo)", a!defaultValue(pv!errorEscritura, "error al actualizar la fila de caché")))` → `errores` |
| **N8 Siguiente**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `=pv!indice + 1` → `indice`<br>`=null` → `cabecera`<br>`=null` → `errorEscritura`<br>`=false()` → `huboErrorEscritura`<br>`=null` → `excesosCache` | → N3 | — | `=null` → `errorEscritura`<br>`=false()` → `huboErrorEscritura` |
| **N9 Fin**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N10 ¿Escritura correcta?**<br>XOR · `core.4` | — | — | C1 → N11 · Sí: `not(a!defaultValue(pv!huboErrorEscritura, false))`<br>→ N7 · D | — | C1 → N11 · Sí |
| **N11 Contar renovada**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `=pv!procesadas + 1` → `procesadas` | → N13 | — | No verificado |
| **N12 Registrar en SCA2 Error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Error'( 'RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!filas[pv!indice]['RT:SCA2 Datos Cabecera.idSolicitud'], comando: "SCA2 CMD RefrescarCacheCabecera", nodo: if(a!isNullOrEmpty(pv!cabecera), "Cargar cabecera en vivo", "Actualizar fila caché"), codigo: if(and(a!isNotNullOrEmpty(pv!cabecera), not(a!defaultValue(pv!huboErrorEscritura, false())), a!isNotNullOrEmpty(pv!excesosCache)), "REFRESCO_CACHE_RECORTE", "REFRESCO_CACHE_ERROR")), "id", null), 'RT:SCA2 Error.idSolicitud': pv!filas[pv!indice]['RT:SCA2 Datos Cabecera.idSolicitud'], 'RT:SCA2 Error.comando': "SCA2 CMD RefrescarCacheCabecera", 'RT:SCA2 Error.nodo': if(a!isNullOrEmpty(pv!cabecera), "Cargar cabecera en vivo", "Actualizar fila caché"), 'RT:SCA2 Error.codigo': if(and(a!isNotNullOrEmpty(pv!cabecera), not(a!defaultValue(pv!huboErrorEscritura, false())), a!isNotNullOrEmpty(pv!excesosCache)), "REFRESCO_CACHE_RECORTE", "REFRESCO_CACHE_ERROR"), 'RT:SCA2 Error.mensaje': if(a!isNullOrEmpty(pv!cabecera), "la carga en vivo no devolvió cabecera (o superó el tiempo máximo)", if(and(a!isNotNullOrEmpty(pv!excesosCache), not(a!defaultValue(pv!huboErrorEscritura, false()))), left("Campos recortados al límite de su columna: " & joinarray(pv!excesosCache, "; "), 4000), a!defaultValue(pv!errorEscritura, "error al actualizar la fila de caché"))), 'RT:SCA2 Error.payload': "numPoliza=" & pv!filas[pv!indice]['RT:SCA2 Datos Cabecera.polizaNumeropoliza'] & "; idFilaCache=" & pv!filas[pv!indice]['RT:SCA2 Datos Cabecera.id'], 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!filas[pv!indice]['RT:SCA2 Datos Cabecera.idSolicitud'], comando: "SCA2 CMD RefrescarCacheCabecera", nodo: if(a!isNullOrEmpty(pv!cabecera), "Cargar cabecera en vivo", "Actualizar fila caché"), codigo: if(and(a!isNotNullOrEmpty(pv!cabecera), not(a!defaultValue(pv!huboErrorEscritura, false())), a!isNotNullOrEmpty(pv!excesosCache)), "REFRESCO_CACHE_RECORTE", "REFRESCO_CACHE_ERROR")), "intentos", 0), 0) + 1, 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N8 | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N13 ¿Hubo recorte?**<br>XOR · `core.4` | — | — | C1 → N12 · Sí: `a!isNotNullOrEmpty(pv!excesosCache)`<br>→ N8 · D | — | No verificado |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N12 · Registrar en SCA2 Error | `SCA2 Error.codigo = if(and(a!isNotNullOrEmpty(pv!cabecera), not(a!defaultValue(pv!huboErrorEscritura, false())), a!isNotNullOrEmpty(pv!excesosCache)), "REFRESCO_CACHE_RECORTE", "REFRESCO_CACHE_ERROR")`<br>`SCA2 Error.estado = "PENDIENTE"` |

## SCA2 CMD ProcesarLoteErrores {#sca2-cmd-procesarloteerrores}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0ba-bbae-8000-da82-7f0000014e7a` / `8.0` |
| Constante(s) | `SCA2_PM_CMD_PROCESAR_LOTE_ERRORES` |
| Arranque desde PM | SCA2 CMD ProcesarLoteErrores N43 (asíncrono) |
| Interfaces (arranques estáticos) | `SCA2_BandejaErrores` |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 4, `INITIATOR` × 2 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `ids` | Number (Integer) [lista] | Parámetro opcional | No expuesto | Consumida por Leer estado del primer error; usos: N32, N33, N34, N35, N37, N43 |
| `solicitudes` | Text [lista] | Parámetro opcional | No expuesto | Consumida por Relanzar error; usos: N34, N37, N43 |
| `comandos` | Text [lista] | Parámetro opcional | No expuesto | Consumida por Relanzar error; usos: N34, N37, N43 |
| `accion` | Text | Parámetro opcional | No expuesto | Consumida por ¿Terminar, omitir, relanzar o descartar el error?; usos: N33, N37, N43, N40 |
| `idLote` | Text | Parámetro opcional | No expuesto | Consumida por Registrar en histórico; usos: N37, N43, N40 |
| `procesados` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Iniciar siguiente error del lote; usos: N43, N40 |
| `omitidos` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Iniciar siguiente error del lote; usos: N43, N40 |
| `estadoActual` | Text | Variable | No expuesto | Consumida por ¿Terminar, omitir, relanzar o descartar el error?; usos: N33, N43; Asignada por Leer estado del primer error; destinos: N32 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n32
    n2(["N2 · End"])
    n32["N32 · Leer estado del primer error"]
    n32 -->  n33
    n33{"N33 · ¿Terminar, omitir, relanzar o descartar el error?"}
    %% N33 C1 → N40: length(pv!ids) = 0
    n33 -->|"C1 · Lote terminado · length(pv!ids) = 0"| n40
    %% N33 C2 → N43: not(pv!estadoActual = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE)
    n33 -->|"C2 · No pendiente"| n43
    %% N33 C3 → N34: pv!accion = "RELANZAR"
    n33 -->|"C3 · Relanzar · pv!accion = #34;RELANZAR#34;"| n34
    %% N33 C4 → N35: pv!accion = "DESCARTAR"
    n33 -->|"C4 · Descartar · pv!accion = #34;DESCARTAR#34;"| n35
    n33 -->|"D · No pendiente"| n43
    n34["N34 · Relanzar error"]
    n34 -->  n37
    n35["N35 · Descartar error"]
    n35 -->  n37
    n37["N37 · Registrar en histórico"]
    n37 -->  n39
    n39["N39 · Esperar 10 s"]
    n39 -->  n43
    n40["N40 · Registrar fin de lote"]
    n40 -->  n41
    n41(["N41 · Fin de lote"])
    n43["N43 · Iniciar siguiente error del lote"]
    n43 -->  n2
```

![Grafo de SCA2 CMD ProcesarLoteErrores](img/89-bpm-sca2-cmd-procesarloteerrores.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N32 | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N32 Leer estado del primer error**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `if(length(pv!ids) = 0, "", a!defaultValue(tostring(index(a!queryRecordByIdentifier(recordType: 'RT:SCA2 Error', identifier: index(pv!ids, 1, null), fields: {'RT:SCA2 Error.estado'}), 'RT:SCA2 Error.estado', null)), ""))` → `estadoActual` | → N33 | R: `sca2_error` | No verificado |
| **N33 ¿Terminar, omitir, relanzar o descartar el error?**<br>XOR · `core.4` | — | — | C1 → N40 · Lote terminado: `length(pv!ids) = 0`<br>C2 → N43 · No pendiente: `not(pv!estadoActual = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE)`<br>C3 → N34 · Relanzar: `pv!accion = "RELANZAR"`<br>C4 → N35 · Descartar: `pv!accion = "DESCARTAR"`<br>→ N43 · D · No pendiente | — | No verificado |
| **N34 Relanzar error**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`idError` `index(pv!ids, 1, null)`<br>`idSolicitud` `tostring(index(pv!solicitudes, 1, null))`<br>`idTarea`<br>`comando` `tostring(index(pv!comandos, 1, null))`<br>`pmUUID` `0000f073-49f2-8000-d0e7-7f0000014e7a`<br>`isAsynchronous` `0`<br>`isTransparent` `0`<br>`inheritSecurity` `0`<br>`chainsInto` `0` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N37 | — | No verificado |
| **N35 Descartar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `='RT:SCA2 Error'('RT:SCA2 Error.id': index(pv!ids, 1, null), 'RT:SCA2 Error.estado': "DESCARTADO", 'RT:SCA2 Error.resueltoPor': pp!initiator, 'RT:SCA2 Error.fechaResolucion': now())`<br>`PauseOnError` `1`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N37 | W: `sca2_error` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N37 Registrar en histórico**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `='RT:SCA2 Transicion'('RT:SCA2 Transicion.idSolicitud': tostring(index(pv!solicitudes, 1, null)), 'RT:SCA2 Transicion.comando': "SCA2 Lote Errores", 'RT:SCA2 Transicion.estadoOrigen': cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE, 'RT:SCA2 Transicion.estadoDestino': if(pv!accion = "RELANZAR", "RELANZADO", "DESCARTADO"), 'RT:SCA2 Transicion.claveIdempotencia': pv!idLote & "-" & index(pv!ids, 1, null), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.detalle': left("Lote " & pv!idLote & ": " & if(pv!accion = "RELANZAR", "relanzado", "descartado") & " el error " & index(pv!ids, 1, null) & " (" & tostring(index(pv!comandos, 1, null)) & ") por " & pp!initiator, 255), 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())`<br>`PauseOnError` `1`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N39 | W: `sca2_transicion` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N39 Esperar 10 s**<br>Intermediate Consuming Event · `event.timer` | `delayUntil` `now() + intervalds(0, 0, 10)` | — | → N43 | — | No verificado |
| **N40 Registrar fin de lote**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `='RT:SCA2 Transicion'('RT:SCA2 Transicion.idSolicitud': "LOTE", 'RT:SCA2 Transicion.comando': "SCA2 Lote Errores", 'RT:SCA2 Transicion.estadoOrigen': pv!accion, 'RT:SCA2 Transicion.estadoDestino': "FIN", 'RT:SCA2 Transicion.claveIdempotencia': pv!idLote & "-FIN", 'RT:SCA2 Transicion.resultado': "FIN", 'RT:SCA2 Transicion.detalle': left("Lote " & pv!idLote & " terminado: " & a!defaultValue(pv!procesados, 0) & " tratados, " & a!defaultValue(pv!omitidos, 0) & " omitidos por no estar PENDIENTE", 255), 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())`<br>`PauseOnError` `1`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N41 | W: `sca2_transicion` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N41 Fin de lote**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N43 Iniciar siguiente error del lote**<br>Start Process · `appian.system.smart-services.start-process-6`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_PROCESAR_LOTE_ERRORES`<br>`ProcessParameters` `=a!map( ids: ldrop(pv!ids, 1), solicitudes: ldrop(pv!solicitudes, 1), comandos: ldrop(pv!comandos, 1), accion: pv!accion, idLote: pv!idLote, procesados: a!defaultValue(pv!procesados, 0) + if(pv!estadoActual = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE, 1, 0), omitidos: a!defaultValue(pv!omitidos, 0) + if(pv!estadoActual = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE, 0, 1) )`<br>`IsSynchronous` `0`<br>`ChainIntoChild` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N35 · Descartar error | `SCA2 Error.estado = "DESCARTADO"` |
| N37 · Registrar en histórico | `SCA2 Transicion.estadoOrigen = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE`<br>`SCA2 Transicion.estadoDestino = if(pv!accion = "RELANZAR", "RELANZADO", "DESCARTADO")`<br>`SCA2 Transicion.claveIdempotencia = pv!idLote & "-" & index(pv!ids, 1, null)`<br>`SCA2 Transicion.resultado = "OK"` |
| N40 · Registrar fin de lote | `SCA2 Transicion.estadoOrigen = pv!accion`<br>`SCA2 Transicion.estadoDestino = "FIN"`<br>`SCA2 Transicion.claveIdempotencia = pv!idLote & "-FIN"`<br>`SCA2 Transicion.resultado = "FIN"` |

## SCA2 Batch Reserva Prima {#sca2-batch-reserva-prima}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c0-dcb4-8000-db76-7f0000014e7a` / `4.0` |
| Constante(s) | `SCA2_PM_BATCH_RESERVA_PRIMA` |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Batch preparado para el traspaso; programación, productor y activación efectiva no verificados por MCP. Véase [batch-sca2](batch-sca2.md). |
| runAs | `DESIGNER` × 1, `INITIATOR` × 5 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `countReservas` | Number (Integer) | Variable | No expuesto | Asignada por Get Reservas Prima; destinos: N104 |
| `numReservas` | Number (Integer) | Variable | No expuesto | Consumida por reservas = 0?; usos: N102; Asignada por Get Reservas Prima; destinos: N104 |
| `reservasPrima` | {urn:com:appian:recordtype:datatype}731137c0-0e74-4f8e-ab0d-870e2980e9e8 [lista] | Variable | No expuesto | Consumida por Procesamiento  Batch Rsva Prima SGO; usos: N118 |
| `transaction` | TM_Transaction | Parámetro opcional | No expuesto | Consumida por Subprocess - TM Mark Transaction as Complete; usos: N106 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio"])
    n1 -->  n2
    n2(["N2 · Fin"])
    n50{"N50 · ¿Reserva Prima SCA2 habilitada?"}
    %% N50 C1 → N103: a!defaultValue(cons!SCA2_BOOL_BATCH_RESERVA_PRIMA, false) = true
    n50 -->|"C1 · Habilitado"| n103
    n50 -->|"D"| n2
    n102{"N102 · reservas = 0?"}
    %% N102 C1 → N107: pv!numReservas = 0
    n102 -->|"C1 · Sin reservas · pv!numReservas = 0"| n107
    n102 -->|"D"| n118
    n103["N103 · Modify Process Security"]
    n103 -->  n104
    n104["N104 · Get Reservas Prima"]
    n104 -->  n102
    n105["N105 · Subprocess - TM Add Transactions to Job Type"]
    n105 -->  n106
    n106["N106 · Subprocess - TM Mark Transaction as Complete"]
    n106 -->  n2
    n107["N107 · Enviar Reporte"]
    n107 -->  n106
    n118["N118 · Procesamiento  Batch Rsva Prima SGO"]
    n118 -->  n105
```

![Grafo de SCA2 Batch Reserva Prima](img/89-bpm-sca2-batch-reserva-prima.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio**<br>Start Node · `core.0` | — | — | → N2 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N50 ¿Reserva Prima SCA2 habilitada?**<br>XOR · `core.4` | — | — | C1 → N103 · Habilitado: `a!defaultValue(cons!SCA2_BOOL_BATCH_RESERVA_PRIMA, false) = true`<br>→ N2 · D | — | No verificado |
| **N102 reservas = 0?**<br>XOR · `core.4` | — | — | C1 → N107 · Sin reservas: `pv!numReservas = 0`<br>→ N118 · D | — | No verificado |
| **N103 Modify Process Security**<br>ModifySecurity · `internal.45`<br>runAs `DESIGNER` | `Administrators` `=cons!SCA2_GRP_ALERTAS`<br>`Editors`<br>`Viewers` `=cons!SCA2_GRP_USUARIOS`<br>`Initiators`<br>`Managers`<br>`Explicit Non Viewers` | — | → N104 | — | No verificado |
| **N104 Get Reservas Prima**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | `reservasPrima` `=rule!SCA2_buscarReservasPrimaPendientes()` → `reservasPrima` | `length(ac!reservasPrima)` → `numReservas`<br>`1` → `countReservas` | → N102 | Llamadas: `SCA2_buscarReservasPrimaPendientes`<br>R: `sca2_cola_reserva_prima` | No verificado |
| **N105 Subprocess - TM Add Transactions to Job Type**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`transactions` `'type!{urn:com:appian:types:TM}TM_QueueTransaction'( modelUuid: cons!SCA2_PM_BATCH_RESERVA_PRIMA, context: {}, scheduled: addminutes(now(), 10) )`<br>`pmUUID` `0002e3ab-560e-8000-855d-014d98014d98`<br>`isAsynchronous` `0`<br>`isTransparent` `1`<br>`inheritSecurity` `0`<br>`chainsInto` `0` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N106 | — | No verificado |
| **N106 Subprocess - TM Mark Transaction as Complete**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`transaction` `pv!transaction`<br>`pmUUID` `0002e398-aab5-8000-855d-014d98014d98`<br>`isAsynchronous` `0`<br>`isTransparent` `1`<br>`inheritSecurity` `0`<br>`chainsInto` `0` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N2 | — | No verificado |
| **N107 Enviar Reporte**<br>Send E-Mail · `internal3.sendemail3`<br>runAs `INITIATOR` | `From` `process`<br>`FromEmailValue` `=getProcessEmail(pp!id)`<br>`To` `= toemailaddress( cons!SCA_BUZON_MAPFRE, cons!SCA_BUZON_JOSPENA)`<br>`Cc`<br>`Bcc`<br>`SendErrorsTo`<br>`SendErrorsToEmailValue`<br>`ReplyTo`<br>`Subject` `="Reporte Reserva de Prima " & today()`<br>`Attachments`<br>`Priority` `3`<br>`IsHTML` `1`<br>`BodyTemplate`<br>`RuntimeBodyTemplate`<br>`BodyHTML` `=a!localVariables(local!resumen: rule!SCA2_resumenReservasPrimaDia(), {"<p>Reporte diario de reservas de prima gestionadas:</p><p><br /></p><p>Hoy, día ",today()," se ha gestionado un total de ",index(local!resumen, "ejecutadas", null)," reservas de prima.</p><p><br /></p><p>Solicitudes:</p><p>",a!localVariables( local!solicitudes: index(local!resumen, "solicitudes", null), if( a!isNullOrEmpty(local!solicitudes), "No se ha gestionado ninguna solicitud.", local!solicitudes ) ),"<br /></p>"})`<br>`HeaderTemplate`<br>`FooterTemplate`<br>`Email Sender Display Name` | `UsersWithMissingAddresses` (sin destino expuesto)<br>`InvalidAddresses` (sin destino expuesto)<br>`ToValidAddresses` (sin destino expuesto)<br>`CcValidAddresses` (sin destino expuesto)<br>`BccValidAddresses` (sin destino expuesto) | → N106 | Llamadas: `SCA2_resumenReservasPrimaDia`<br>R: `sca2_cola_reserva_prima` | No verificado |
| **N118 Procesamiento  Batch Rsva Prima SGO**<br>Start Process · `appian.system.smart-services.start-process-6`<br>runAs `INITIATOR` | `ProcessModel` `0001f0c0-dd7c-8000-db79-7f0000014e7a`<br>`ProcessParameters` `={reservaPrima: pv!reservasPrima[tp!instanceindex]}`<br>`IsSynchronous` `0`<br>`ChainIntoChild` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N105<br>MNI: `{"instances":"PROCESS_VARIABLE_ITEM_COUNT","value":"reservasPrima","onlyNewItems":false,"parallel":true,"continueOn":"ALL_INSTANCES","allowBatching":false}` | — | `Timeout` (sin destino expuesto) |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD Procesar Reserva Prima {#sca2-cmd-procesar-reserva-prima}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c0-dd7c-8000-db79-7f0000014e7a` / `4.0` |
| Constante(s) | `SCA2_PM_CMD_PROCESAR_RESERVA_PRIMA` |
| Arranque desde PM | SCA2 Batch Reserva Prima N118 (asíncrono) |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | SCA2 Batch Reserva Prima (Nodo > "Procesamiento  Batch Rsva Prima SGO" > Entrada de nodo > "ProcessModel") |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 1, `INITIATOR` × 12 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `anulacion` | {urn:com:appian:recordtype:datatype}5d975d44-07f7-435f-9ffc-947cfdff459d | Variable | No expuesto | Consumida por Write Anulacion; usos: N102; Asignada por Write Anulacion; destinos: N102, N121 |
| `codAnulacion` | Text | Variable | No expuesto | No se identificó uso en expresiones serializadas |
| `contador` | Number (Integer) | Variable | No expuesto | Consumida por contador++; usos: N103, N105; Asignada por contador++; destinos: N103 |
| `datosContraAnulacion` | Map | Variable | No expuesto | Consumida por Write ejecutado; usos: N110, N112, N121; Asignada por Reserva Actual; destinos: N104 |
| `idReserva` | Number (Integer) | Variable | No expuesto | Consumida por Delete Records; usos: N111; Asignada por Dummy; destinos: N107 |
| `idSolicitud` | Text | Variable | No expuesto | Consumida por Start Process; usos: N108; Asignada por Set codAnulacion; destinos: N121 |
| `importeReserva` | Text | Variable | No expuesto | Consumida por Set codAnulacion; usos: N121 |
| `numDocCorreo` | Text | Variable | No expuesto | Consumida por Send E-Mail; usos: N117; Asignada por Mandar correo; destinos: N115 |
| `numPolizaCorreo` | Text | Variable | No expuesto | Consumida por Send E-Mail; usos: N117; Asignada por Mandar correo; destinos: N115 |
| `polizaAnulada` | Boolean | Variable | No expuesto | Consumida por Comprobar codPerfil y Anul; usos: N112; Asignada por polizaAnulada?; destinos: N109 |
| `reservaPrima` | {urn:com:appian:recordtype:datatype}731137c0-0e74-4f8e-ab0d-870e2980e9e8 | Parámetro opcional | No expuesto | Consumida por Dummy; usos: N107, N104, N106, N110, N121; Asignada por Write ejecutado; destinos: N110 |
| `solicitudAnulacion` | Map | Variable | No expuesto | Consumida por Mandar correo; usos: N115, N106, N110, N121, N109; Asignada por Reserva Actual; destinos: N104 |
| `success` | Boolean | Variable | No expuesto | Consumida por success?; usos: N105; Asignada por Insertar Observaciones; destinos: N106 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio"])
    n1 -->  n50
    n2(["N2 · Fin"])
    n50{"N50 · ¿Reserva Prima SCA2 habilitada?"}
    %% N50 C1 → N113: a!defaultValue(cons!SCA2_BOOL_BATCH_RESERVA_PRIMA, false) = true
    n50 -->|"C1 · Habilitado"| n113
    n50 -->|"D · Desactivado"| n2
    n102["N102 · Write Anulacion"]
    n102 -->  n108
    n103["N103 · contador++"]
    n103 -->  n106
    n104["N104 · Reserva Actual"]
    n104 -->  n106
    n105{"N105 · success?"}
    %% N105 C1 → N109: pv!success
    n105 -->|"C1 · Observaciones registradas · pv!success"| n109
    %% N105 C2 → N103: and( pv!success = false, pv!contador < 3)
    n105 -->|"C2 · Reintentar · and( pv!success = false, pv!contador #60; 3)"| n103
    n105 -->|"D · Observaciones registradas"| n109
    n106["N106 · Insertar Observaciones"]
    n106 -->  n105
    n107["N107 · Dummy"]
    n107 -->  n111
    n108["N108 · Start Process"]
    n108 -->  n107
    n109["N109 · polizaAnulada?"]
    n109 -->  n112
    n110["N110 · Write ejecutado"]
    n110 -->  n2
    n111["N111 · Delete Records"]
    n111 -->  n110
    n112{"N112 · Comprobar codPerfil y Anul"}
    %% N112 C1 → N115: and( index(pv!datosContraAnulacion, "codPerfil", null) = "CE_MF_SI24", not(pv!polizaAnulada))
    n112 -->|"C1 · CE_MF_SI24 y vigente"| n115
    %% N112 C2 → N121: and( index(pv!datosContraAnulacion, "codPerfil", null) = "CE_RM", not(pv!polizaAnulada))
    n112 -->|"C2 · CE_RM y vigente"| n121
    n112 -->|"D · Otro caso"| n107
    n113["N113 · Modify Process Security"]
    n113 -->  n104
    n115["N115 · Mandar correo"]
    n115 -->  n117
    n117["N117 · Send E-Mail"]
    n117 -->  n107
    n121["N121 · Set codAnulacion"]
    n121 -->  n102
```

![Grafo de SCA2 CMD Procesar Reserva Prima](img/89-bpm-sca2-cmd-procesar-reserva-prima.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio**<br>Start Node · `core.0` | — | — | → N50 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N50 ¿Reserva Prima SCA2 habilitada?**<br>XOR · `core.4` | — | — | C1 → N113 · Habilitado: `a!defaultValue(cons!SCA2_BOOL_BATCH_RESERVA_PRIMA, false) = true`<br>→ N2 · D · Desactivado | — | No verificado |
| **N102 Write Anulacion**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `INITIATOR` | `Records` `={pv!anulacion}`<br>`PauseOnError` `1`<br>`RecordType` `='RT:ANL Anulacion'`<br>`CaptureEvents` `1`<br>`EventType` `1`<br>`User` `null()`<br>`Timestamp` `now()`<br>`AutomationType_uuid_` `a!automationId("NONE")`<br>`comment_uuid_` | `RecordsUpdated` → `anulacion`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N108 (override asignación) | W: `ANL Anulacion (tabla no verificada)` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N103 contador++**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!contador+1` → `contador` | → N106 | — | No verificado |
| **N104 Reserva Actual**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!fromJson(pv!reservaPrima['RT:SCA2 Cola Reserva Prima.datosContraanulacion'])` → `datosContraAnulacion`<br>`a!fromJson(pv!reservaPrima['RT:SCA2 Cola Reserva Prima.solicitudAnulacion'])` → `solicitudAnulacion` | → N106 (override asignación) | — | No verificado |
| **N105 success?**<br>XOR · `core.4` | — | — | C1 → N109 · Observaciones registradas: `pv!success`<br>C2 → N103 · Reintentar: `and( pv!success = false, pv!contador < 3)`<br>→ N109 · D · Observaciones registradas (override asignación) | — | No verificado |
| **N106 Insertar Observaciones**<br>Call Integration · `internal3.integration`<br>runAs `INITIATOR` | `Integration` `a9fcea95-60c0-4676-9c30-4613701d81b9`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGenerarContraAnul"`<br>`consulta` `= a!localVariables( local!infoUsuarioDTO: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'( codCiaUsuario: index( pv!solicitudAnulacion, "codCompania", null ), nuuma: index(pv!solicitudAnulacion, "nuuma", null), codPerfil: index(pv!solicitudAnulacion, "codPerfil", null), codSubPerfil: index( pv!solicitudAnulacion, "codSubPerfil", null ), ), local!mseInsertarObservaciones: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mseInsertarObservaciones'( codSolicitud: index( pv!solicitudAnulacion, "idSolicitud", null ), infoUsuario: local!infoUsuarioDTO, codGestion: pv!reservaPrima['RT:SCA2 Cola Reserva Prima.codGestion'], txtObservaciones: "Se inicia Reserva Prima" & pv!reservaPrima['RT:SCA2 Cola Reserva Prima.tipoAccion'] & "en fecha " & now(), tipoGestion: "2" ), local!insertarObservaciones: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}insertarObservaciones'( MSEInsertarObservaciones: local!mseInsertarObservaciones ), local!insertarObservaciones)` | `Success` → `success`<br>`Result` (sin destino expuesto)<br>`Error` (sin destino expuesto)<br>`ConnectedSystem` (sin destino expuesto) | → N105 | Integraciones: `a9fcea95-60c0-4676-9c30-4613701d81b9 (no verificado)` | `Success` → `success`<br>`Error` (sin destino expuesto) |
| **N107 Dummy**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `text(now(),"dd/mm/yyyy")` → `reservaPrima['recordType!{731137c0-0e74-4f8e-ab0d-870e2980e9e8}SCA2 Cola Reserva Prima.fields.{14b36308-17b3-45f9-9c7f-0b193df8ff5c}ejecutado']`<br>`pv!reservaPrima['RT:SCA2 Cola Reserva Prima.id']` → `idReserva` | → N111 (override asignación) | — | No verificado |
| **N108 Start Process**<br>Start Process · `appian.system.smart-services.start-process-6`<br>runAs `INITIATOR` | `ProcessModel` `0002eaaa-9908-8000-b535-7f0000014e7a`<br>`ProcessParameters` `= { idAnulacion: rule!ANL_getDetalleById(idAnulacion: pv!idSolicitud)['RT:ANL Anulacion.ID_ANULACION'], ExclusivaRsva: "S", dataIA:false}`<br>`IsSynchronous` `0`<br>`ChainIntoChild` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N107 (override asignación) | Llamadas: `ANL_getDetalleById`<br>Expansión no verificada: `ANL_getDetalleById` | `Timeout` (sin destino expuesto) |
| **N109 polizaAnulada?**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `if( rule!SCA2_obtenerEstadoPoliza( numPoliza: index(pv!solicitudAnulacion, "numPoliza", null) ) = "A", true, false )` → `polizaAnulada` | → N112 (override asignación) | Llamadas: `SCA2_obtenerEstadoPoliza`<br>Integraciones: `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_consultarPolizasIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion` | No verificado |
| **N110 Write ejecutado**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `INITIATOR` | `Records` `={'RT:SCA2 Cola Reserva Prima'( 'RT:SCA2 Cola Reserva Prima.solicitudAnulacion': a!toJson(pv!solicitudAnulacion), 'RT:SCA2 Cola Reserva Prima.codGestion': pv!reservaPrima['RT:SCA2 Cola Reserva Prima.codGestion'], 'RT:SCA2 Cola Reserva Prima.tipoGestion': pv!reservaPrima['RT:SCA2 Cola Reserva Prima.tipoGestion'], 'RT:SCA2 Cola Reserva Prima.tipoAccion': pv!reservaPrima['RT:SCA2 Cola Reserva Prima.tipoAccion'], 'RT:SCA2 Cola Reserva Prima.codAnulacion': pv!reservaPrima['RT:SCA2 Cola Reserva Prima.codAnulacion'], 'RT:SCA2 Cola Reserva Prima.nif': pv!reservaPrima['RT:SCA2 Cola Reserva Prima.nif'], 'RT:SCA2 Cola Reserva Prima.nivelIntervencion': pv!reservaPrima['RT:SCA2 Cola Reserva Prima.nivelIntervencion'], 'RT:SCA2 Cola Reserva Prima.datosContraanulacion': a!toJson(pv!datosContraAnulacion), 'RT:SCA2 Cola Reserva Prima.fechaEjecucion':pv!reservaPrima['RT:SCA2 Cola Reserva Prima.fechaEjecucion'], 'RT:SCA2 Cola Reserva Prima.id': null, 'RT:SCA2 Cola Reserva Prima.ejecutado': text(now(),"dd/mm/yyyy") )}`<br>`PauseOnError` `1`<br>`RecordType` `={'RT:SCA2 Cola Reserva Prima'}`<br>`CaptureEvents` `0` | `RecordsUpdated` → `reservaPrima`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 (override asignación) | W: `sca2_cola_reserva_prima` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N111 Delete Records**<br>Delete Records and Related Records · `internal3.delete_records_from_source_23r4`<br>runAs `INITIATOR` | `Records` `='RT:SCA2 Cola Reserva Prima'( 'RT:SCA2 Cola Reserva Prima.id': pv!idReserva)`<br>`PauseOnError` `1`<br>`Version` `6` | `CountOfRecordsDeleted` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N110 (override asignación) | D: `sca2_cola_reserva_prima` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N112 Comprobar codPerfil y Anul**<br>XOR · `core.4` | — | — | C1 → N115 · CE_MF_SI24 y vigente: `and( index(pv!datosContraAnulacion, "codPerfil", null) = "CE_MF_SI24", not(pv!polizaAnulada))`<br>C2 → N121 · CE_RM y vigente: `and( index(pv!datosContraAnulacion, "codPerfil", null) = "CE_RM", not(pv!polizaAnulada))`<br>→ N107 · D · Otro caso (override asignación) | — | No verificado |
| **N113 Modify Process Security**<br>ModifySecurity · `internal.45`<br>runAs `DESIGNER` | `Administrators` `=cons!SCA2_GRP_ALERTAS`<br>`Editors`<br>`Viewers` `=cons!SCA2_GRP_USUARIOS`<br>`Initiators`<br>`Managers`<br>`Explicit Non Viewers` | — | → N104 (override asignación) | — | No verificado |
| **N115 Mandar correo**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `index(pv!solicitudAnulacion, "numPoliza", null)` → `numPolizaCorreo`<br>`if( index(pv!solicitudAnulacion, "origenPoliza", null) = "NSE-Autos", { index(pv!solicitudAnulacion, "numDocumento", null), }, if( index(pv!solicitudAnulacion, "origenPoliza", null) = "NSE-Hogar", { index(pv!solicitudAnulacion, "numDocumento", null), }, if( index(pv!solicitudAnulacion, "origenPoliza", null) = "wAutemis", { index(pv!solicitudAnulacion, "nifTomador", null), }, "" ) ) )` → `numDocCorreo` | → N117 (override asignación) | — | No verificado |
| **N117 Send E-Mail**<br>Send E-Mail · `internal3.sendemail3`<br>runAs `INITIATOR` | `From` `process`<br>`FromEmailValue` `=getProcessEmail(pp!id)`<br>`To` `=toemailaddress(cons!SCA_BUZON_CCR)`<br>`Cc`<br>`Bcc`<br>`SendErrorsTo`<br>`SendErrorsToEmailValue`<br>`ReplyTo`<br>`Subject` `Tarea exclusiva con origen SCA para RSVA`<br>`Attachments`<br>`Priority` `3`<br>`IsHTML` `0`<br>`BodyTemplate` `_a-0000ec13-1536-8000-9c71-011c48011c48_13690816`<br>`RuntimeBodyTemplate`<br>`BodyHTML`<br>`HeaderTemplate`<br>`FooterTemplate`<br>`Email Sender Display Name`<br>`ae-key-numPoliza` `=pv!numPolizaCorreo`<br>`ae-key-nif` `=pv!numDocCorreo` | `UsersWithMissingAddresses` (sin destino expuesto)<br>`InvalidAddresses` (sin destino expuesto)<br>`ToValidAddresses` (sin destino expuesto)<br>`CcValidAddresses` (sin destino expuesto)<br>`BccValidAddresses` (sin destino expuesto) | → N107 (override asignación) | — | No verificado |
| **N121 Set codAnulacion**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | `importeReserva` `=index(index(rule!SCA2_consultarReservaPrima( poliza: index(pv!solicitudAnulacion, "numPoliza", null), numDocumento: index(pv!solicitudAnulacion,"numDocumento",null)),"reservaPrimaCovid"),"impRpr")` → `importeReserva`<br>`codAnulacion` `= a!localVariables( local!idSolicitud: index( pv!datosContraAnulacion, "codSolicitud", null ), local!len: len(local!idSolicitud), local!zeros: 10 - local!len, local!codAnul: "GPC55-" & rept("0", local!zeros) & local!idSolicitud & "-1", local!codAnul)` → `codAnulacion` | `index(pv!datosContraAnulacion, "codSolicitud", null)` → `idSolicitud`<br>`'RT:ANL Anulacion'( 'RT:ANL Anulacion.ID_ANULACION': null, 'RT:ANL Anulacion.CODIGO_ANULACION': ac!codAnulacion, 'RT:ANL Anulacion.NUM_POLIZA': index(pv!solicitudAnulacion, "numPoliza", null), 'RT:ANL Anulacion.NIF_TOMADOR': index(pv!solicitudAnulacion, "nifTomador", null), 'RT:ANL Anulacion.COD_CAUSA': text(index(pv!solicitudAnulacion, "codCausa", null),"0000000"), 'RT:ANL Anulacion.COD_DETALLE': text(index(pv!solicitudAnulacion, "codDetalle", null),"0000000"), 'RT:ANL Anulacion.COD_MOTIVO': text(index(pv!solicitudAnulacion, "codMotivo", null),"0000000"), 'RT:ANL Anulacion.NUUMA': index(pv!solicitudAnulacion, "nuuma", null), 'RT:ANL Anulacion.IMPORTE': ac!importeReserva, 'RT:ANL Anulacion.MCA_RESERVA_PRIMA': if(pv!importeReserva<>"0","S","N"), 'RT:ANL Anulacion.OBSERVACIONES': index(pv!datosContraAnulacion, "observaciones", null), 'RT:ANL Anulacion.REDIRIGIR_NEW': if(pv!reservaPrima['RT:SCA2 Cola Reserva Prima.nivelIntervencion']="1", "true", pv!reservaPrima['RT:SCA2 Cola Reserva Prima.nivelIntervencion']="2", "true2", pv!reservaPrima['RT:SCA2 Cola Reserva Prima.nivelIntervencion']="3", "true3", "true"), 'RT:ANL Anulacion.CATALOGACION': index(pv!solicitudAnulacion, "catalogacion", null), 'RT:ANL Anulacion.TIPO_ANULACION': if(index(pv!solicitudAnulacion, "catalogacion", null) ="3", "2", index(pv!solicitudAnulacion, "catalogacion", null)="4", "3", index(pv!solicitudAnulacion, "catalogacion", null)), 'RT:ANL Anulacion.COD_ACUERDO': index(pv!solicitudAnulacion, "acuerdo", null), 'RT:ANL Anulacion.CLAVE_PRODUCCION': index(pv!solicitudAnulacion, "codProducto", null), 'RT:ANL Anulacion.PERFIL_USUARIO': index(pv!solicitudAnulacion, "codPerfil", null), 'RT:ANL Anulacion.FECHA_SUPLEMENTO': index(pv!solicitudAnulacion, "fecAnulacion", null), 'RT:ANL Anulacion.COD_DIVISION': "1", 'RT:ANL Anulacion.COD_PROCESO': "5003" , 'RT:ANL Anulacion.COD_SUBPROCESO': "5022", 'RT:ANL Anulacion.MOTIVO_SGO': if(pv!importeReserva<>"0","1","11"), 'RT:ANL Anulacion.ID_SOLICITUD': index(pv!datosContraAnulacion, "codSolicitud", null), 'RT:ANL Anulacion.CREACION': now() )` → `anulacion` | → N102 (override asignación) | Llamadas: `SCA2_consultarReservaPrima`<br>Integraciones: `SCA2_consultaReservaPrima` | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 Batch Reintentar Finalizaciones {#sca2-batch-reintentar-finalizaciones}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c0-e046-8000-db86-7f0000014e7a` / `11.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | El modelo recupera escritura local de cierres confirmados; no equivale a volver a llamar a CORE. `SCA2_REINTENTO_FIN_ACTIVO=1` en TEST; guarda SQL y programación efectiva no verificadas. La descripción del modelo indica «sin programación activa en TEST». |
| runAs | `DESIGNER` × 6 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `salida` | Text | Variable | No expuesto | Consumida por Extraer claves confirmadas; usos: N5; Asignada por Recuperar escrituras locales; destinos: N3 |
| `solicitudes` | Number (Integer) [lista] | Variable | No expuesto | Consumida por ¿Hay recuperaciones?; usos: N6, N7; Asignada por Extraer claves confirmadas; destinos: N5 |
| `errores` | Number (Integer) [lista] | Variable | No expuesto | Consumida por Sincronizar errores; usos: N8; Asignada por Extraer claves confirmadas; destinos: N5 |
| `transiciones` | Number (Integer) [lista] | Variable | No expuesto | Consumida por Sincronizar transiciones; usos: N9; Asignada por Extraer claves confirmadas; destinos: N5 |
| `cache` | Number (Integer) [lista] | Variable | No expuesto | Consumida por ¿Hay caché caducada?; usos: N10, N11; Asignada por Extraer claves confirmadas; destinos: N5 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio manual; timer desactivado"])
    n1 -->  n4
    n2(["N2 · Fin"])
    n3["N3 · Recuperar escrituras locales"]
    n3 -->  n5
    n4{"N4 · ¿Reintento habilitado?"}
    %% N4 C1 → N3: a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false())
    n4 -->|"C1 · Sí"| n3
    n4 -->|"D · No"| n2
    n5["N5 · Extraer claves confirmadas"]
    n5 -->  n6
    n6{"N6 · ¿Hay recuperaciones?"}
    %% N6 C1 → N7: a!isNotNullOrEmpty(pv!solicitudes)
    n6 -->|"C1 · Sí · a!isNotNullOrEmpty(pv!solicitudes)"| n7
    n6 -->|"D · No"| n2
    n7["N7 · Sincronizar solicitudes"]
    n7 -->  n8
    n8["N8 · Sincronizar errores"]
    n8 -->  n9
    n9["N9 · Sincronizar transiciones"]
    n9 -->  n10
    n10{"N10 · ¿Hay caché caducada?"}
    %% N10 C1 → N11: a!isNotNullOrEmpty(pv!cache)
    n10 -->|"C1 · Sí · a!isNotNullOrEmpty(pv!cache)"| n11
    n10 -->|"D · No"| n2
    n11["N11 · Sincronizar cabeceras"]
    n11 -->  n2
```

![Grafo de SCA2 Batch Reintentar Finalizaciones](img/89-bpm-sca2-batch-reintentar-finalizaciones.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio manual; timer desactivado**<br>Start Node · `core.0` | — | — | → N4 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N3 Recuperar escrituras locales**<br>Execute Stored Procedure · `internal3.execute_stored_procedure`<br>runAs `DESIGNER` | `DataSource` `=cons!SCA2_CS_BD_AWS`<br>`ProcedureName` `="sca2_anulaciones.sca2_pm_ejecutar_reintento_fin"`<br>`StoredProcedurePauseOnError` `=true()`<br>`RunValidation` `=true()`<br>`ProcedureTimeout`<br>`AutoCommit` `=true()`<br>`usuario` `=tostring(pp!initiator)`<br>`proceso` `=pp!id`<br>`invalidar_cache` `=a!defaultValue(cons!SCA2_USAR_CACHE_CABECERA, false)` | `ErrorMessage` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`ResultSets` (sin destino expuesto)<br>`Parameters` (sin destino expuesto)<br>`ac!parameters.salida` → `salida` | → N5 | SQL → `sca2_pm_ejecutar_reintento_fin` | `StoredProcedurePauseOnError` `=true()`<br>`ProcedureTimeout`<br>`ErrorMessage` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto) |
| **N4 ¿Reintento habilitado?**<br>XOR · `core.4` | — | — | C1 → N3 · Sí: `a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false())`<br>→ N2 · D · No | — | C1 → N3 · Sí |
| **N5 Extraer claves confirmadas**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `tointeger(a!flatten(index(a!fromJson(pv!salida), "solicitud", {})))` → `solicitudes`<br>`tointeger(a!flatten(index(a!fromJson(pv!salida), "error", {})))` → `errores`<br>`tointeger(a!flatten(index(a!fromJson(pv!salida), "transicion", {})))` → `transiciones`<br>`tointeger(a!flatten(index(a!fromJson(pv!salida), "cache", {})))` → `cache` | → N6 | — | `tointeger(a!flatten(index(a!fromJson(pv!salida), "error", {})))` → `errores` |
| **N6 ¿Hay recuperaciones?**<br>XOR · `core.4` | — | — | C1 → N7 · Sí: `a!isNotNullOrEmpty(pv!solicitudes)`<br>→ N2 · D · No | — | No verificado |
| **N7 Sincronizar solicitudes**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `DESIGNER` | `RecordType` `='RT:SCA2 Solicitud'`<br>`Identifiers` `=pv!solicitudes` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` (sin destino expuesto) | → N8 | S: `sca2_solicitud` | `QueryError` (sin destino expuesto) |
| **N8 Sincronizar errores**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `DESIGNER` | `RecordType` `='RT:SCA2 Error'`<br>`Identifiers` `=pv!errores` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` (sin destino expuesto) | → N9 | S: `sca2_error` | `QueryError` (sin destino expuesto) |
| **N9 Sincronizar transiciones**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `DESIGNER` | `RecordType` `='RT:SCA2 Transicion'`<br>`Identifiers` `=pv!transiciones` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` (sin destino expuesto) | → N10 | S: `sca2_transicion` | `QueryError` (sin destino expuesto) |
| **N10 ¿Hay caché caducada?**<br>XOR · `core.4` | — | — | C1 → N11 · Sí: `a!isNotNullOrEmpty(pv!cache)`<br>→ N2 · D · No | — | No verificado |
| **N11 Sincronizar cabeceras**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `DESIGNER` | `RecordType` `='RT:SCA2 Datos Cabecera'`<br>`Identifiers` `=pv!cache` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` (sin destino expuesto) | → N2 | S: `sca2_datos_cabecera` | `QueryError` (sin destino expuesto) |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD SimularArchivoHistorico {#sca2-cmd-simulararchivohistorico}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c0-fab0-8000-dbb7-7f0000014e7a` / `9.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | No tomar la descripción («solo consultas») como garantía: el grafo publicado contiene un subproceso de archivo. Temporizador diario a las 04:30 Europe/Madrid según [71](71-diseno-tablas-vivas-historicas-sca2.md); no verificado por MCP. |
| runAs | `INITIATOR` × 5 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `cursor` | Number (Integer) | Variable | `0` | Consumida por Leer y clasificar página; usos: N4; Asignada por Acumular y avanzar; destinos: N7, N8 |
| `maximo` | Number (Integer) | Variable | `0` | Consumida por Leer y clasificar página; usos: N4; Asignada por Fijar corte y límite superior; destinos: N3, N8 |
| `total` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `estadoNoElegible` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `cierreNoVerificable` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `cierreReciente` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `tareaPendiente` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `errorPendiente` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `llamadaSinFin` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `reapertura` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `dependenciaNoAcreditada` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `candidatos` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `corte` | Date and Time | Variable | No expuesto | Consumida por Leer y clasificar página; usos: N4; Asignada por Fijar corte y límite superior; destinos: N3 |
| `resumenPagina` | Map | Variable | No expuesto | Consumida por ¿Hay solicitudes?; usos: N5, N7; Asignada por Leer y clasificar página; destinos: N4, N8 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio manual"])
    n1 -->  n3
    n2(["N2 · Fin"])
    n3["N3 · Fijar corte y límite superior"]
    n3 -->  n4
    n4["N4 · Leer y clasificar página"]
    n4 -->  n5
    n5{"N5 · ¿Hay solicitudes?"}
    %% N5 C1 → N7: index(pv!resumenPagina, "total", 0) > 0
    n5 -->|"C1 · Sí: contar y avanzar · index(pv!resumenPagina, #34;total#34;, 0) #62; 0"| n7
    n5 -->|"D · No: terminar"| n8
    n7["N7 · Acumular y avanzar"]
    n7 -->  n4
    n8["N8 · Descartar datos de trabajo"]
    n8 -->  n9
    n9["N9 · Acreditar y archivar lote nocturno"]
    n9 -->  n2
```

![Grafo de SCA2 CMD SimularArchivoHistorico](img/89-bpm-sca2-cmd-simulararchivohistorico.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio manual**<br>Start Node · `core.0` | — | — | → N3 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N3 Fijar corte y límite superior**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!localVariables( local!zona: "Europe/Madrid", local!madrid: local(pp!starttime, local!zona), local!mesPrevio: eomonth(todate(local!madrid), -1), local!corteLocal: datetime(year(local!mesPrevio), month(local!mesPrevio), min(day(local!madrid), day(local!mesPrevio)), hour(local!madrid), minute(local!madrid), second(local!madrid)), gmt(local!corteLocal, local!zona) )` → `corte`<br>`index(index(a!queryRecordType(recordType: 'RT:SCA2 Solicitud',fields: {'RT:SCA2 Solicitud.id'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: ">", value: 0)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: {a!sortInfo(field: 'RT:SCA2 Solicitud.id', ascending: false)}),fetchTotalCount: false).data, 'RT:SCA2 Solicitud.id', {}),1,0)` → `maximo` | → N4 | R: `sca2_solicitud` | No verificado |
| **N4 Leer y clasificar página**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!localVariables( local!pagina: a!queryRecordType(recordType: 'RT:SCA2 Solicitud',fields: {'RT:SCA2 Solicitud.id','RT:SCA2 Solicitud.idSolicitud','RT:SCA2 Solicitud.estadoSolicitud'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: ">", value: pv!cursor),a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: "<=", value: pv!maximo)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 25, sort: {a!sortInfo(field: 'RT:SCA2 Solicitud.id', ascending: true)}),fetchTotalCount: false).data, local!categorias: a!forEach( items: local!pagina, expression: a!localVariables( local!estado: upper(a!defaultValue(index(fv!item, 'RT:SCA2 Solicitud.estadoSolicitud', null), "")), local!clave: index(fv!item, 'RT:SCA2 Solicitud.idSolicitud', null), if(not(contains({"FINALIZADA","FINALIZADA_POSITIVO","CANCELADA","CADUCADA"}, local!estado)), "estadoNoElegible", if(or(a!isNullOrEmpty(local!clave), local!clave = "0"), "cierreNoVerificable", a!localVariables( local!transiciones: a!queryRecordType(recordType: 'RT:SCA2 Transicion',fields: {'RT:SCA2 Transicion.id','RT:SCA2 Transicion.estadoOrigen','RT:SCA2 Transicion.estadoDestino','RT:SCA2 Transicion.resultado','RT:SCA2 Transicion.fecha'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Transicion.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Transicion.fecha', ascending: false),a!sortInfo(field: 'RT:SCA2 Transicion.id', ascending: false)}),fetchTotalCount: false).data, local!cambios: a!forEach(items: local!transiciones, expression: a!localVariables( local!origen: index(fv!item, 'RT:SCA2 Transicion.estadoOrigen', null), local!destino: index(fv!item, 'RT:SCA2 Transicion.estadoDestino', null), and(index(fv!item, 'RT:SCA2 Transicion.resultado', null) = "OK", not(a!isNullOrEmpty(local!origen)), not(a!isNullOrEmpty(local!destino)), local!origen <> local!destino) )), local!ultPos: index(where(local!cambios), 1, 0), local!ultimo: if(local!ultPos = 0, null, index(local!transiciones, local!ultPos, null)), local!fecha: index(local!ultimo, 'RT:SCA2 Transicion.fecha', null), if(or(count(local!transiciones) >= 5000, a!isNullOrEmpty(local!fecha), not(index(local!ultimo, 'RT:SCA2 Transicion.estadoDestino', null) = local!estado)), "cierreNoVerificable", if(local!fecha >= pv!corte, "cierreReciente", if(a!localVariables( local!filas: a!queryRecordType(recordType: 'RT:SCA2 Tarea',fields: {'RT:SCA2 Tarea.id','RT:SCA2 Tarea.estado','RT:SCA2 Tarea.fechaCierre'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Tarea.id', ascending: true)}),fetchTotalCount: false).data, if(a!isNullOrEmpty(local!filas), false, or(count(local!filas) >= 5000, contains(a!forEach(items: local!filas, expression: or( not(contains({"COMPLETADA","FINALIZADA","CANCELADA"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Tarea.estado', null), "")))), a!isNullOrEmpty(index(fv!item, 'RT:SCA2 Tarea.fechaCierre', null)) )), true))) ), "tareaPendiente", if(a!localVariables( local!filas: a!queryRecordType(recordType: 'RT:SCA2 Error',fields: {'RT:SCA2 Error.id','RT:SCA2 Error.estado','RT:SCA2 Error.fechaResolucion'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Error.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Error.id', ascending: true)}),fetchTotalCount: false).data, if(a!isNullOrEmpty(local!filas), false, or(count(local!filas) >= 5000, contains(a!forEach(items: local!filas, expression: or( not(contains({"RESUELTO","DESCARTADO"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Error.estado', null), "")))), a!isNullOrEmpty(index(fv!item, 'RT:SCA2 Error.fechaResolucion', null)) )), true))) ), "errorPendiente", if(a!localVariables( local!filas: a!queryRecordType(recordType: 'RT:SCA2 Llamada Servicio',fields: {'RT:SCA2 Llamada Servicio.id','RT:SCA2 Llamada Servicio.fechaFin'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Llamada Servicio.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Llamada Servicio.id', ascending: true)}),fetchTotalCount: false).data, if(a!isNullOrEmpty(local!filas), false, or(count(local!filas) >= 5000, contains(a!forEach(items: local!filas, expression: a!isNullOrEmpty(index(fv!item, 'RT:SCA2 Llamada Servicio.fechaFin', null))), true))) ), "llamadaSinFin", if(contains(a!forEach(items: local!transiciones, expression: and( index(local!cambios, fv!index, false), contains({"FINALIZADA","FINALIZADA_POSITIVO","CANCELADA","CADUCADA"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Transicion.estadoOrigen', null), ""))), not(contains({"FINALIZADA","FINALIZADA_POSITIVO","CANCELADA","CADUCADA"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Transicion.estadoDestino', null), "")))) )), true), "reapertura", "dependenciaNoAcreditada") ) ) ) ) ) ) ) ) ) ), a!map( siguiente: if(a!isNullOrEmpty(local!pagina), 0, max(index(local!pagina, 'RT:SCA2 Solicitud.id', {}))), total: count(local!pagina), categorias: local!categorias ) )` → `resumenPagina` | → N5 | R: `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | No verificado |
| **N5 ¿Hay solicitudes?**<br>XOR · `core.4` | — | — | C1 → N7 · Sí: contar y avanzar: `index(pv!resumenPagina, "total", 0) > 0`<br>→ N8 · D · No: terminar | — | No verificado |
| **N7 Acumular y avanzar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `index(pv!resumenPagina, "siguiente", 0)` → `cursor`<br>`pv!total + index(pv!resumenPagina, "total", 0)` → `total`<br>`pv!estadoNoElegible + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "estadoNoElegible", 1, 0)))` → `estadoNoElegible`<br>`pv!cierreNoVerificable + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "cierreNoVerificable", 1, 0)))` → `cierreNoVerificable`<br>`pv!cierreReciente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "cierreReciente", 1, 0)))` → `cierreReciente`<br>`pv!tareaPendiente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "tareaPendiente", 1, 0)))` → `tareaPendiente`<br>`pv!errorPendiente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "errorPendiente", 1, 0)))` → `errorPendiente`<br>`pv!llamadaSinFin + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "llamadaSinFin", 1, 0)))` → `llamadaSinFin`<br>`pv!reapertura + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "reapertura", 1, 0)))` → `reapertura`<br>`pv!dependenciaNoAcreditada + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "dependenciaNoAcreditada", 1, 0)))` → `dependenciaNoAcreditada`<br>`pv!candidatos + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "candidatos", 1, 0)))` → `candidatos` | → N4 | — | `pv!errorPendiente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "errorPendiente", 1, 0)))` → `errorPendiente` |
| **N8 Descartar datos de trabajo**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `null` → `resumenPagina`<br>`0` → `cursor`<br>`0` → `maximo` | → N9 | — | No verificado |
| **N9 Acreditar y archivar lote nocturno**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`pmUUID` `"0001f0c1-8304-8000-dbf6-7f0000014e7a"`<br>`isAsynchronous` `false()`<br>`isTransparent` `false()`<br>`inheritSecurity` `false()`<br>`chainsInto` `false()` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N2 | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD TraspasarArchivoHistorico {#sca2-cmd-traspasararchivohistorico}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c0-fddc-8000-dbc9-7f0000014e7a` / `11.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | SCA2 CMD ArchivoHistoricoNocturno N12 (síncrono) |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | La descripción piloto no refleja la versión revisada: el grafo publicado contiene `sca2_pm_traspasar_historico`, ramas de resultado, sincronizaciones y alerta. El procedimiento del repositorio no prueba qué versión SQL está instalada en TEST. |
| runAs | `INITIATOR` × 97 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `idsPermitidos` | Text [lista] | Parámetro opcional | No expuesto | Consumida por ¿Hay IDs permitidos?; usos: N3, N4, N13 |
| `idsDependenciasAcreditadas` | Text [lista] | Parámetro opcional | No expuesto | Consumida por Traspasar lote en una transacción; usos: N4 |
| `resumen` | Text | Variable | No expuesto | Consumida por Leer manifiesto de claves borradas; usos: N6; Asignada por Traspasar lote en una transacción; destinos: N4, N5 |
| `contratoSync` | Map | Variable | No expuesto | Consumida por ¿El manifiesto coincide con el resumen?; usos: N7, N8, N21, N22, N23, N28, N29, N30, N35, N36, N37, N42, N43, N44, N49, N50, N51, N56, N57, N58, N63, N64, N65, N70, N71, N72, N77, N78, N79, N84, N85, N86, N91, N92, N93, N98, N99, N100, N105, N106, N107, N112, N113, N114, N119, N120, N121; Asignada por Leer manifiesto de claves borradas; destinos: N6 |
| `cursorSync` | Number (Integer) | Variable | `1` | Consumida por ¿Quedan claves de SCA2 Solicitud?; usos: N21, N22, N23, N25, N28, N29, N30, N32, N35, N36, N37, N39, N42, N43, N44, N46, N49, N50, N51, N53, N56, N57, N58, N60, N63, N64, N65, N67, N70, N71, N72, N74, N77, N78, N79, N81, N84, N85, N86, N88, N91, N92, N93, N95, N98, N99, N100, N102, N105, N106, N107, N109, N112, N113, N114, N116, N119, N120, N121, N123; Asignada por Preparar SCA2 Solicitud; destinos: N20, N25, N27, N32, N34, N39, N41, N46, N48, N53, N55, N60, N62, N67, N69, N74, N76, N81, N83, N88, N90, N95, N97, N102, N104, N109, N111, N116, N118, N123 |
| `errorSync` | Text | Variable | No expuesto | Consumida por ¿Sync correcto para SCA2 Solicitud?; usos: N24, N31, N38, N45, N52, N59, N66, N73, N80, N87, N94, N101, N108, N115, N122; Asignada por Sincronizar SCA2 Solicitud; destinos: N22, N29, N36, N43, N50, N57, N64, N71, N78, N85, N92, N99, N106, N113, N120 |
| `aunVisible` | Boolean | Variable | No expuesto | Consumida por ¿Sync correcto para SCA2 Solicitud?; usos: N24, N31, N38, N45, N52, N59, N66, N73, N80, N87, N94, N101, N108, N115, N122; Asignada por Verificar ausencia: SCA2 Solicitud; destinos: N23, N30, N37, N44, N51, N58, N65, N72, N79, N86, N93, N100, N107, N114, N121 |
| `estadoSync` | Text | Variable | No expuesto | Consumida por Notificar a SCA2 Alertas; usos: N126; Asignada por Resumir lote vacío; destinos: N5, N9, N10, N11, N26, N33, N40, N47, N54, N61, N68, N75, N82, N89, N96, N103, N110, N117, N124 |
| `errorJDBC` | Boolean | Variable | No expuesto | Consumida por ¿Procedimiento sin error?; usos: N12; Asignada por Traspasar lote en una transacción; destinos: N4 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio manual"])
    n1 -->  n3
    n2(["N2 · Fin"])
    n3{"N3 · ¿Hay IDs permitidos?"}
    %% N3 C1 → N13: not(a!isNullOrEmpty(pv!idsPermitidos))
    n3 -->|"C1 · Sí · not(a!isNullOrEmpty(pv!idsPermitidos))"| n13
    n3 -->|"D · No"| n5
    n4["N4 · Traspasar lote en una transacción"]
    n4 -->  n12
    n5["N5 · Resumir lote vacío"]
    n5 -->  n2
    n6["N6 · Leer manifiesto de claves borradas"]
    n6 -->  n7
    n7{"N7 · ¿El manifiesto coincide con el resumen?"}
    %% N7 C1 → N8: and(tointeger(index(pv!contratoSync,"versionRutina",-1)) = 3, and(a!isNotNullOrEmpty(index(pv!contratoSync,"archivados",null)), if(a!isNullOrEmpty(cast(typeof({"a","b"}), index(pv!contratoSync, "idsArchivados", {}))), 0, count(cast(typeof({"a","b"}), index(pv!contratoSync, "idsArchivados", {})))) = tointeger(index(pv!contratoSync,"archivados",-1)), if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {})))) = if(a!isNullOrEmpty(cast(typeof({"a","b"}), index(pv!contratoSync, "idsArchivados", {}))), 0, count(cast(typeof({"a","b"}), index(pv!contratoSync, "idsArchivados", {})))), sum({if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {}))))}) = tointeger(index(pv!contratoSync,"filas",-1))))
    n7 -->|"C1 · Sí"| n8
    n7 -->|"D · No"| n11
    n8{"N8 · ¿Se archivó alguna solicitud?"}
    %% N8 C1 → N20: a!isNotNullOrEmpty(cast(typeof({"a","b"}), index(pv!contratoSync, "idsArchivados", {})))
    n8 -->|"C1 · Sí"| n20
    n8 -->|"D · No"| n9
    n9["N9 · Sin traslados para sincronizar"]
    n9 -->  n2
    n10["N10 · Sincronización verificada"]
    n10 -->  n2
    n11["N11 · ERROR: retenidas, JDBC o manifiesto de sincronización inválido"]
    n11 -->  n126
    n12{"N12 · ¿Procedimiento sin error?"}
    %% N12 C1 → N6: pv!errorJDBC = false()
    n12 -->|"C1 · Sí · pv!errorJDBC = false()"| n6
    n12 -->|"D · No"| n11
    n13{"N13 · ¿Sin expedientes retenidos?"}
    %% N13 C1 → N4: a!isNullOrEmpty(intersection(touniformstring(pv!idsPermitidos), touniformstring({"15787863","15787869","15787871","15787872","15787875","15787877","15787910","15787956","15787997","15788001","15788109","15788111","15788120","15788141","15788153","15788156","15788160","15788220","15788223","15788234","15788258","15788259","15788261","15788262","15788263","15788264","15788277","15788302","15788303","15788304","15788305","15788307","15788309","15788311"})))
    n13 -->|"C1 · Sí"| n4
    n13 -->|"D · No"| n11
    n20["N20 · Preparar SCA2 Solicitud"]
    n20 -->  n130
    n21{"N21 · ¿Quedan claves de SCA2 Solicitud?"}
    %% N21 C1 → N22: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {}))))
    n21 -->|"C1 · Sí"| n22
    n21 -->|"D · No"| n27
    n22["N22 · Sincronizar SCA2 Solicitud"]
    n22 -->  n23
    n23["N23 · Verificar ausencia: SCA2 Solicitud"]
    n23 -->  n24
    n24{"N24 · ¿Sync correcto para SCA2 Solicitud?"}
    %% N24 C1 → N25: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n24 -->|"C1 · Sí"| n25
    n24 -->|"D · No"| n26
    n25["N25 · Siguiente página: SCA2 Solicitud"]
    n25 -->  n130
    n26["N26 · ERROR de sincronización: SCA2 Solicitud"]
    n26 -->  n126
    n27["N27 · Preparar SCA2 Datos Solicitud"]
    n27 -->  n131
    n28{"N28 · ¿Quedan claves de SCA2 Datos Solicitud?"}
    %% N28 C1 → N29: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {}))))
    n28 -->|"C1 · Sí"| n29
    n28 -->|"D · No"| n34
    n29["N29 · Sincronizar SCA2 Datos Solicitud"]
    n29 -->  n30
    n30["N30 · Verificar ausencia: SCA2 Datos Solicitud"]
    n30 -->  n31
    n31{"N31 · ¿Sync correcto para SCA2 Datos Solicitud?"}
    %% N31 C1 → N32: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n31 -->|"C1 · Sí"| n32
    n31 -->|"D · No"| n33
    n32["N32 · Siguiente página: SCA2 Datos Solicitud"]
    n32 -->  n131
    n33["N33 · ERROR de sincronización: SCA2 Datos Solicitud"]
    n33 -->  n126
    n34["N34 · Preparar SCA2 Datos Cabecera"]
    n34 -->  n132
    n35{"N35 · ¿Quedan claves de SCA2 Datos Cabecera?"}
    %% N35 C1 → N36: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {}))))
    n35 -->|"C1 · Sí"| n36
    n35 -->|"D · No"| n41
    n36["N36 · Sincronizar SCA2 Datos Cabecera"]
    n36 -->  n37
    n37["N37 · Verificar ausencia: SCA2 Datos Cabecera"]
    n37 -->  n38
    n38{"N38 · ¿Sync correcto para SCA2 Datos Cabecera?"}
    %% N38 C1 → N39: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n38 -->|"C1 · Sí"| n39
    n38 -->|"D · No"| n40
    n39["N39 · Siguiente página: SCA2 Datos Cabecera"]
    n39 -->  n132
    n40["N40 · ERROR de sincronización: SCA2 Datos Cabecera"]
    n40 -->  n126
    n41["N41 · Preparar SCA2 Datos Basicos Solicitud"]
    n41 -->  n133
    n42{"N42 · ¿Quedan claves de SCA2 Datos Basicos Solicitud?"}
    %% N42 C1 → N43: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {}))))
    n42 -->|"C1 · Sí"| n43
    n42 -->|"D · No"| n48
    n43["N43 · Sincronizar SCA2 Datos Basicos Solicitud"]
    n43 -->  n44
    n44["N44 · Verificar ausencia: SCA2 Datos Basicos Solicitud"]
    n44 -->  n45
    n45{"N45 · ¿Sync correcto para SCA2 Datos Basicos Solicitud?"}
    %% N45 C1 → N46: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n45 -->|"C1 · Sí"| n46
    n45 -->|"D · No"| n47
    n46["N46 · Siguiente página: SCA2 Datos Basicos Solicitud"]
    n46 -->  n133
    n47["N47 · ERROR de sincronización: SCA2 Datos Basicos Solicitud"]
    n47 -->  n126
    n48["N48 · Preparar SCA2 Otras Solicitudes Cabecera"]
    n48 -->  n134
    n49{"N49 · ¿Quedan claves de SCA2 Otras Solicitudes Cabecera?"}
    %% N49 C1 → N50: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {}))))
    n49 -->|"C1 · Sí"| n50
    n49 -->|"D · No"| n55
    n50["N50 · Sincronizar SCA2 Otras Solicitudes Cabecera"]
    n50 -->  n51
    n51["N51 · Verificar ausencia: SCA2 Otras Solicitudes Cabecera"]
    n51 -->  n52
    n52{"N52 · ¿Sync correcto para SCA2 Otras Solicitudes Cabecera?"}
    %% N52 C1 → N53: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n52 -->|"C1 · Sí"| n53
    n52 -->|"D · No"| n54
    n53["N53 · Siguiente página: SCA2 Otras Solicitudes Cabecera"]
    n53 -->  n134
    n54["N54 · ERROR de sincronización: SCA2 Otras Solicitudes Cabecera"]
    n54 -->  n126
    n55["N55 · Preparar SCA2 Niveles Cobertura Autos"]
    n55 -->  n135
    n56{"N56 · ¿Quedan claves de SCA2 Niveles Cobertura Autos?"}
    %% N56 C1 → N57: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {}))))
    n56 -->|"C1 · Sí"| n57
    n56 -->|"D · No"| n62
    n57["N57 · Sincronizar SCA2 Niveles Cobertura Autos"]
    n57 -->  n58
    n58["N58 · Verificar ausencia: SCA2 Niveles Cobertura Autos"]
    n58 -->  n59
    n59{"N59 · ¿Sync correcto para SCA2 Niveles Cobertura Autos?"}
    %% N59 C1 → N60: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n59 -->|"C1 · Sí"| n60
    n59 -->|"D · No"| n61
    n60["N60 · Siguiente página: SCA2 Niveles Cobertura Autos"]
    n60 -->  n135
    n61["N61 · ERROR de sincronización: SCA2 Niveles Cobertura Autos"]
    n61 -->  n126
    n62["N62 · Preparar SCA2 Datos Poliza Autos"]
    n62 -->  n136
    n63{"N63 · ¿Quedan claves de SCA2 Datos Poliza Autos?"}
    %% N63 C1 → N64: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {}))))
    n63 -->|"C1 · Sí"| n64
    n63 -->|"D · No"| n69
    n64["N64 · Sincronizar SCA2 Datos Poliza Autos"]
    n64 -->  n65
    n65["N65 · Verificar ausencia: SCA2 Datos Poliza Autos"]
    n65 -->  n66
    n66{"N66 · ¿Sync correcto para SCA2 Datos Poliza Autos?"}
    %% N66 C1 → N67: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n66 -->|"C1 · Sí"| n67
    n66 -->|"D · No"| n68
    n67["N67 · Siguiente página: SCA2 Datos Poliza Autos"]
    n67 -->  n136
    n68["N68 · ERROR de sincronización: SCA2 Datos Poliza Autos"]
    n68 -->  n126
    n69["N69 · Preparar SCA2 Tarea"]
    n69 -->  n137
    n70{"N70 · ¿Quedan claves de SCA2 Tarea?"}
    %% N70 C1 → N71: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {}))))
    n70 -->|"C1 · Sí"| n71
    n70 -->|"D · No"| n76
    n71["N71 · Sincronizar SCA2 Tarea"]
    n71 -->  n72
    n72["N72 · Verificar ausencia: SCA2 Tarea"]
    n72 -->  n73
    n73{"N73 · ¿Sync correcto para SCA2 Tarea?"}
    %% N73 C1 → N74: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n73 -->|"C1 · Sí"| n74
    n73 -->|"D · No"| n75
    n74["N74 · Siguiente página: SCA2 Tarea"]
    n74 -->  n137
    n75["N75 · ERROR de sincronización: SCA2 Tarea"]
    n75 -->  n126
    n76["N76 · Preparar SCA2 Error"]
    n76 -->  n138
    n77{"N77 · ¿Quedan claves de SCA2 Error?"}
    %% N77 C1 → N78: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {}))))
    n77 -->|"C1 · Sí"| n78
    n77 -->|"D · No"| n83
    n78["N78 · Sincronizar SCA2 Error"]
    n78 -->  n79
    n79["N79 · Verificar ausencia: SCA2 Error"]
    n79 -->  n80
    n80{"N80 · ¿Sync correcto para SCA2 Error?"}
    %% N80 C1 → N81: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n80 -->|"C1 · Sí"| n81
    n80 -->|"D · No"| n82
    n81["N81 · Siguiente página: SCA2 Error"]
    n81 -->  n138
    n82["N82 · ERROR de sincronización: SCA2 Error"]
    n82 -->  n126
    n83["N83 · Preparar SCA2 Datos Poliza Vida"]
    n83 -->  n139
    n84{"N84 · ¿Quedan claves de SCA2 Datos Poliza Vida?"}
    %% N84 C1 → N85: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {}))))
    n84 -->|"C1 · Sí"| n85
    n84 -->|"D · No"| n90
    n85["N85 · Sincronizar SCA2 Datos Poliza Vida"]
    n85 -->  n86
    n86["N86 · Verificar ausencia: SCA2 Datos Poliza Vida"]
    n86 -->  n87
    n87{"N87 · ¿Sync correcto para SCA2 Datos Poliza Vida?"}
    %% N87 C1 → N88: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n87 -->|"C1 · Sí"| n88
    n87 -->|"D · No"| n89
    n88["N88 · Siguiente página: SCA2 Datos Poliza Vida"]
    n88 -->  n139
    n89["N89 · ERROR de sincronización: SCA2 Datos Poliza Vida"]
    n89 -->  n126
    n90["N90 · Preparar SCA2 Transicion"]
    n90 -->  n140
    n91{"N91 · ¿Quedan claves de SCA2 Transicion?"}
    %% N91 C1 → N92: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {}))))
    n91 -->|"C1 · Sí"| n92
    n91 -->|"D · No"| n97
    n92["N92 · Sincronizar SCA2 Transicion"]
    n92 -->  n93
    n93["N93 · Verificar ausencia: SCA2 Transicion"]
    n93 -->  n94
    n94{"N94 · ¿Sync correcto para SCA2 Transicion?"}
    %% N94 C1 → N95: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n94 -->|"C1 · Sí"| n95
    n94 -->|"D · No"| n96
    n95["N95 · Siguiente página: SCA2 Transicion"]
    n95 -->  n140
    n96["N96 · ERROR de sincronización: SCA2 Transicion"]
    n96 -->  n126
    n97["N97 · Preparar SCA2 Llamada Servicio"]
    n97 -->  n141
    n98{"N98 · ¿Quedan claves de SCA2 Llamada Servicio?"}
    %% N98 C1 → N99: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {}))))
    n98 -->|"C1 · Sí"| n99
    n98 -->|"D · No"| n104
    n99["N99 · Sincronizar SCA2 Llamada Servicio"]
    n99 -->  n100
    n100["N100 · Verificar ausencia: SCA2 Llamada Servicio"]
    n100 -->  n101
    n101{"N101 · ¿Sync correcto para SCA2 Llamada Servicio?"}
    %% N101 C1 → N102: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n101 -->|"C1 · Sí"| n102
    n101 -->|"D · No"| n103
    n102["N102 · Siguiente página: SCA2 Llamada Servicio"]
    n102 -->  n141
    n103["N103 · ERROR de sincronización: SCA2 Llamada Servicio"]
    n103 -->  n126
    n104["N104 · Preparar SCA2 Datos Perfiles Pca"]
    n104 -->  n142
    n105{"N105 · ¿Quedan claves de SCA2 Datos Perfiles Pca?"}
    %% N105 C1 → N106: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {}))))
    n105 -->|"C1 · Sí"| n106
    n105 -->|"D · No"| n111
    n106["N106 · Sincronizar SCA2 Datos Perfiles Pca"]
    n106 -->  n107
    n107["N107 · Verificar ausencia: SCA2 Datos Perfiles Pca"]
    n107 -->  n108
    n108{"N108 · ¿Sync correcto para SCA2 Datos Perfiles Pca?"}
    %% N108 C1 → N109: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n108 -->|"C1 · Sí"| n109
    n108 -->|"D · No"| n110
    n109["N109 · Siguiente página: SCA2 Datos Perfiles Pca"]
    n109 -->  n142
    n110["N110 · ERROR de sincronización: SCA2 Datos Perfiles Pca"]
    n110 -->  n126
    n111["N111 · Preparar SCA2 Datos Poliza Hogar"]
    n111 -->  n143
    n112{"N112 · ¿Quedan claves de SCA2 Datos Poliza Hogar?"}
    %% N112 C1 → N113: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {}))))
    n112 -->|"C1 · Sí"| n113
    n112 -->|"D · No"| n118
    n113["N113 · Sincronizar SCA2 Datos Poliza Hogar"]
    n113 -->  n114
    n114["N114 · Verificar ausencia: SCA2 Datos Poliza Hogar"]
    n114 -->  n115
    n115{"N115 · ¿Sync correcto para SCA2 Datos Poliza Hogar?"}
    %% N115 C1 → N116: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n115 -->|"C1 · Sí"| n116
    n115 -->|"D · No"| n117
    n116["N116 · Siguiente página: SCA2 Datos Poliza Hogar"]
    n116 -->  n143
    n117["N117 · ERROR de sincronización: SCA2 Datos Poliza Hogar"]
    n117 -->  n126
    n118["N118 · Preparar SCA2 Datos Productor"]
    n118 -->  n144
    n119{"N119 · ¿Quedan claves de SCA2 Datos Productor?"}
    %% N119 C1 → N120: pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {}))))
    n119 -->|"C1 · Sí"| n120
    n119 -->|"D · No"| n10
    n120["N120 · Sincronizar SCA2 Datos Productor"]
    n120 -->  n121
    n121["N121 · Verificar ausencia: SCA2 Datos Productor"]
    n121 -->  n122
    n122{"N122 · ¿Sync correcto para SCA2 Datos Productor?"}
    %% N122 C1 → N123: and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))
    n122 -->|"C1 · Sí"| n123
    n122 -->|"D · No"| n124
    n123["N123 · Siguiente página: SCA2 Datos Productor"]
    n123 -->  n144
    n124["N124 · ERROR de sincronización: SCA2 Datos Productor"]
    n124 -->  n126
    n126["N126 · Notificar a SCA2 Alertas"]
    n126 -->  n2
    n130["N130 · Control de páginas: SCA2 Solicitud"]
    n130 -->  n21
    n131["N131 · Control de páginas: SCA2 Datos Solicitud"]
    n131 -->  n28
    n132["N132 · Control de páginas: SCA2 Datos Cabecera"]
    n132 -->  n35
    n133["N133 · Control de páginas: SCA2 Datos Basicos Solicitud"]
    n133 -->  n42
    n134["N134 · Control de páginas: SCA2 Otras Solicitudes Cabecera"]
    n134 -->  n49
    n135["N135 · Control de páginas: SCA2 Niveles Cobertura Autos"]
    n135 -->  n56
    n136["N136 · Control de páginas: SCA2 Datos Poliza Autos"]
    n136 -->  n63
    n137["N137 · Control de páginas: SCA2 Tarea"]
    n137 -->  n70
    n138["N138 · Control de páginas: SCA2 Error"]
    n138 -->  n77
    n139["N139 · Control de páginas: SCA2 Datos Poliza Vida"]
    n139 -->  n84
    n140["N140 · Control de páginas: SCA2 Transicion"]
    n140 -->  n91
    n141["N141 · Control de páginas: SCA2 Llamada Servicio"]
    n141 -->  n98
    n142["N142 · Control de páginas: SCA2 Datos Perfiles Pca"]
    n142 -->  n105
    n143["N143 · Control de páginas: SCA2 Datos Poliza Hogar"]
    n143 -->  n112
    n144["N144 · Control de páginas: SCA2 Datos Productor"]
    n144 -->  n119
```

![Grafo de SCA2 CMD TraspasarArchivoHistorico](img/89-bpm-sca2-cmd-traspasararchivohistorico.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio manual**<br>Start Node · `core.0` | — | — | → N3 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N3 ¿Hay IDs permitidos?**<br>XOR · `core.4` | — | — | C1 → N13 · Sí: `not(a!isNullOrEmpty(pv!idsPermitidos))`<br>→ N5 · D · No | — | No verificado |
| **N4 Traspasar lote en una transacción**<br>Execute Stored Procedure · `internal3.execute_stored_procedure`<br>runAs `INITIATOR` | `DataSource` `cons!SCA2_CS_BD_AWS`<br>`ProcedureName` `"sca2_anulaciones.sca2_pm_traspasar_historico"`<br>`StoredProcedurePauseOnError` `true()`<br>`RunValidation` `true()`<br>`ProcedureTimeout`<br>`AutoCommit` `true()`<br>`p_ids_permitidos` `a!toJson(pv!idsPermitidos)`<br>`p_ids_dependencias_acreditadas` `if(a!isNullOrEmpty(pv!idsDependenciasAcreditadas), "[]", a!toJson(pv!idsDependenciasAcreditadas))` | `ErrorMessage` (sin destino expuesto)<br>`ErrorOccurred` → `errorJDBC`<br>`ResultSets` (sin destino expuesto)<br>`Parameters` (sin destino expuesto)<br>`ac!parameters.p_resumen` → `resumen` | → N12 | SQL → `sca2_pm_traspasar_historico` | `StoredProcedurePauseOnError` `true()`<br>`ProcedureTimeout`<br>`ErrorMessage` (sin destino expuesto)<br>`ErrorOccurred` → `errorJDBC` |
| **N5 Resumir lote vacío**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"{""solicitados"":0,""archivados"":0,""repetidos"":0,""excluidos"":0,""conflictos"":0,""filas"":0,""idsArchivados"":[],""clavesSync"":{}}"` → `resumen`<br>`"SIN_TRASLADO"` → `estadoSync` | → N2 | — | No verificado |
| **N6 Leer manifiesto de claves borradas**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!fromJson(pv!resumen)` → `contratoSync` | → N7 | — | No verificado |
| **N7 ¿El manifiesto coincide con el resumen?**<br>XOR · `core.4` | — | — | C1 → N8 · Sí: `and(tointeger(index(pv!contratoSync,"versionRutina",-1)) = 3, and(a!isNotNullOrEmpty(index(pv!contratoSync,"archivados",null)), if(a!isNullOrEmpty(cast(typeof({"a","b"}), index(pv!contratoSync, "idsArchivados", {}))), 0, count(cast(typeof({"a","b"}), index(pv!contratoSync, "idsArchivados", {})))) = tointeger(index(pv!contratoSync,"archivados",-1)), if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {})))) = if(a!isNullOrEmpty(cast(typeof({"a","b"}), index(pv!contratoSync, "idsArchivados", {}))), 0, count(cast(typeof({"a","b"}), index(pv!contratoSync, "idsArchivados", {})))), sum({if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {})))),if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {}))))}) = tointeger(index(pv!contratoSync,"filas",-1))))`<br>→ N11 · D · No | — | C1 → N8 · Sí |
| **N8 ¿Se archivó alguna solicitud?**<br>XOR · `core.4` | — | — | C1 → N20 · Sí: `a!isNotNullOrEmpty(cast(typeof({"a","b"}), index(pv!contratoSync, "idsArchivados", {})))`<br>→ N9 · D · No | — | No verificado |
| **N9 Sin traslados para sincronizar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"SIN_TRASLADO"` → `estadoSync` | → N2 | — | No verificado |
| **N10 Sincronización verificada**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"VERIFICADA"` → `estadoSync` | → N2 | — | No verificado |
| **N11 ERROR: retenidas, JDBC o manifiesto de sincronización inválido**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR: retenidas, JDBC o manifiesto de sincronización inválido"` → `estadoSync` | → N126 | — | No verificado |
| **N12 ¿Procedimiento sin error?**<br>XOR · `core.4` | — | — | C1 → N6 · Sí: `pv!errorJDBC = false()`<br>→ N11 · D · No | — | C1 → N6 · Sí |
| **N13 ¿Sin expedientes retenidos?**<br>XOR · `core.4` | — | — | C1 → N4 · Sí: `a!isNullOrEmpty(intersection(touniformstring(pv!idsPermitidos), touniformstring({"15787863","15787869","15787871","15787872","15787875","15787877","15787910","15787956","15787997","15788001","15788109","15788111","15788120","15788141","15788153","15788156","15788160","15788220","15788223","15788234","15788258","15788259","15788261","15788262","15788263","15788264","15788277","15788302","15788303","15788304","15788305","15788307","15788309","15788311"})))`<br>→ N11 · D · No | — | No verificado |
| **N20 Preparar SCA2 Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N130 | — | No verificado |
| **N21 ¿Quedan claves de SCA2 Solicitud?**<br>XOR · `core.4` | — | — | C1 → N22 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {}))))`<br>→ N27 · D · No | — | No verificado |
| **N22 Sincronizar SCA2 Solicitud**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Solicitud'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N23 | S: `sca2_solicitud` | `QueryError` → `errorSync` |
| **N23 Verificar ausencia: SCA2 Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Solicitud', fields: {'RT:SCA2 Solicitud.id'}, filters: a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_solicitud", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N24 | R: `sca2_solicitud` | No verificado |
| **N24 ¿Sync correcto para SCA2 Solicitud?**<br>XOR · `core.4` | — | — | C1 → N25 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N26 · D · No | — | C1 → N25 · Sí |
| **N25 Siguiente página: SCA2 Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N130 | — | No verificado |
| **N26 ERROR de sincronización: SCA2 Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Solicitud"` → `estadoSync` | → N126 | — | No verificado |
| **N27 Preparar SCA2 Datos Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N131 | — | No verificado |
| **N28 ¿Quedan claves de SCA2 Datos Solicitud?**<br>XOR · `core.4` | — | — | C1 → N29 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {}))))`<br>→ N34 · D · No | — | No verificado |
| **N29 Sincronizar SCA2 Datos Solicitud**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Datos Solicitud'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N30 | S: `sca2_datos_solicitud` | `QueryError` → `errorSync` |
| **N30 Verificar ausencia: SCA2 Datos Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Datos Solicitud', fields: {'RT:SCA2 Datos Solicitud.id'}, filters: a!queryFilter(field: 'RT:SCA2 Datos Solicitud.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_solicitud", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N31 | R: `sca2_datos_solicitud` | No verificado |
| **N31 ¿Sync correcto para SCA2 Datos Solicitud?**<br>XOR · `core.4` | — | — | C1 → N32 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N33 · D · No | — | C1 → N32 · Sí |
| **N32 Siguiente página: SCA2 Datos Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N131 | — | No verificado |
| **N33 ERROR de sincronización: SCA2 Datos Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Datos Solicitud"` → `estadoSync` | → N126 | — | No verificado |
| **N34 Preparar SCA2 Datos Cabecera**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N132 | — | No verificado |
| **N35 ¿Quedan claves de SCA2 Datos Cabecera?**<br>XOR · `core.4` | — | — | C1 → N36 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {}))))`<br>→ N41 · D · No | — | No verificado |
| **N36 Sincronizar SCA2 Datos Cabecera**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Datos Cabecera'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N37 | S: `sca2_datos_cabecera` | `QueryError` → `errorSync` |
| **N37 Verificar ausencia: SCA2 Datos Cabecera**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Datos Cabecera', fields: {'RT:SCA2 Datos Cabecera.id'}, filters: a!queryFilter(field: 'RT:SCA2 Datos Cabecera.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_cabecera", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N38 | R: `sca2_datos_cabecera` | No verificado |
| **N38 ¿Sync correcto para SCA2 Datos Cabecera?**<br>XOR · `core.4` | — | — | C1 → N39 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N40 · D · No | — | C1 → N39 · Sí |
| **N39 Siguiente página: SCA2 Datos Cabecera**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N132 | — | No verificado |
| **N40 ERROR de sincronización: SCA2 Datos Cabecera**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Datos Cabecera"` → `estadoSync` | → N126 | — | No verificado |
| **N41 Preparar SCA2 Datos Basicos Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N133 | — | No verificado |
| **N42 ¿Quedan claves de SCA2 Datos Basicos Solicitud?**<br>XOR · `core.4` | — | — | C1 → N43 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {}))))`<br>→ N48 · D · No | — | No verificado |
| **N43 Sincronizar SCA2 Datos Basicos Solicitud**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Datos Basicos Solicitud'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N44 | S: `sca2_datos_basicos_solicitud` | `QueryError` → `errorSync` |
| **N44 Verificar ausencia: SCA2 Datos Basicos Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Datos Basicos Solicitud', fields: {'RT:SCA2 Datos Basicos Solicitud.id'}, filters: a!queryFilter(field: 'RT:SCA2 Datos Basicos Solicitud.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_basicos_solicitud", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N45 | R: `sca2_datos_basicos_solicitud` | No verificado |
| **N45 ¿Sync correcto para SCA2 Datos Basicos Solicitud?**<br>XOR · `core.4` | — | — | C1 → N46 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N47 · D · No | — | C1 → N46 · Sí |
| **N46 Siguiente página: SCA2 Datos Basicos Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N133 | — | No verificado |
| **N47 ERROR de sincronización: SCA2 Datos Basicos Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Datos Basicos Solicitud"` → `estadoSync` | → N126 | — | No verificado |
| **N48 Preparar SCA2 Otras Solicitudes Cabecera**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N134 | — | No verificado |
| **N49 ¿Quedan claves de SCA2 Otras Solicitudes Cabecera?**<br>XOR · `core.4` | — | — | C1 → N50 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {}))))`<br>→ N55 · D · No | — | No verificado |
| **N50 Sincronizar SCA2 Otras Solicitudes Cabecera**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Otras Solicitudes Cabecera'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N51 | S: `sca2_otras_solicitudes_cabecera` | `QueryError` → `errorSync` |
| **N51 Verificar ausencia: SCA2 Otras Solicitudes Cabecera**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Otras Solicitudes Cabecera', fields: {'RT:SCA2 Otras Solicitudes Cabecera.id'}, filters: a!queryFilter(field: 'RT:SCA2 Otras Solicitudes Cabecera.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_otras_solicitudes_cabecera", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N52 | R: `sca2_otras_solicitudes_cabecera` | No verificado |
| **N52 ¿Sync correcto para SCA2 Otras Solicitudes Cabecera?**<br>XOR · `core.4` | — | — | C1 → N53 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N54 · D · No | — | C1 → N53 · Sí |
| **N53 Siguiente página: SCA2 Otras Solicitudes Cabecera**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N134 | — | No verificado |
| **N54 ERROR de sincronización: SCA2 Otras Solicitudes Cabecera**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Otras Solicitudes Cabecera"` → `estadoSync` | → N126 | — | No verificado |
| **N55 Preparar SCA2 Niveles Cobertura Autos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N135 | — | No verificado |
| **N56 ¿Quedan claves de SCA2 Niveles Cobertura Autos?**<br>XOR · `core.4` | — | — | C1 → N57 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {}))))`<br>→ N62 · D · No | — | No verificado |
| **N57 Sincronizar SCA2 Niveles Cobertura Autos**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Niveles Cobertura Autos'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N58 | S: `sca2_niveles_cobertura_autos` | `QueryError` → `errorSync` |
| **N58 Verificar ausencia: SCA2 Niveles Cobertura Autos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Niveles Cobertura Autos', fields: {'RT:SCA2 Niveles Cobertura Autos.id'}, filters: a!queryFilter(field: 'RT:SCA2 Niveles Cobertura Autos.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_niveles_cobertura_autos", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N59 | R: `sca2_niveles_cobertura_autos` | No verificado |
| **N59 ¿Sync correcto para SCA2 Niveles Cobertura Autos?**<br>XOR · `core.4` | — | — | C1 → N60 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N61 · D · No | — | C1 → N60 · Sí |
| **N60 Siguiente página: SCA2 Niveles Cobertura Autos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N135 | — | No verificado |
| **N61 ERROR de sincronización: SCA2 Niveles Cobertura Autos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Niveles Cobertura Autos"` → `estadoSync` | → N126 | — | No verificado |
| **N62 Preparar SCA2 Datos Poliza Autos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N136 | — | No verificado |
| **N63 ¿Quedan claves de SCA2 Datos Poliza Autos?**<br>XOR · `core.4` | — | — | C1 → N64 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {}))))`<br>→ N69 · D · No | — | No verificado |
| **N64 Sincronizar SCA2 Datos Poliza Autos**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Datos Poliza Autos'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N65 | S: `sca2_datos_poliza_autos` | `QueryError` → `errorSync` |
| **N65 Verificar ausencia: SCA2 Datos Poliza Autos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Datos Poliza Autos', fields: {'RT:SCA2 Datos Poliza Autos.id'}, filters: a!queryFilter(field: 'RT:SCA2 Datos Poliza Autos.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_autos", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N66 | R: `sca2_datos_poliza_autos` | No verificado |
| **N66 ¿Sync correcto para SCA2 Datos Poliza Autos?**<br>XOR · `core.4` | — | — | C1 → N67 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N68 · D · No | — | C1 → N67 · Sí |
| **N67 Siguiente página: SCA2 Datos Poliza Autos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N136 | — | No verificado |
| **N68 ERROR de sincronización: SCA2 Datos Poliza Autos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Datos Poliza Autos"` → `estadoSync` | → N126 | — | No verificado |
| **N69 Preparar SCA2 Tarea**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N137 | — | No verificado |
| **N70 ¿Quedan claves de SCA2 Tarea?**<br>XOR · `core.4` | — | — | C1 → N71 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {}))))`<br>→ N76 · D · No | — | No verificado |
| **N71 Sincronizar SCA2 Tarea**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Tarea'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N72 | S: `sca2_tarea` | `QueryError` → `errorSync` |
| **N72 Verificar ausencia: SCA2 Tarea**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.id'}, filters: a!queryFilter(field: 'RT:SCA2 Tarea.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_tarea", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N73 | R: `sca2_tarea` | No verificado |
| **N73 ¿Sync correcto para SCA2 Tarea?**<br>XOR · `core.4` | — | — | C1 → N74 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N75 · D · No | — | C1 → N74 · Sí |
| **N74 Siguiente página: SCA2 Tarea**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N137 | — | No verificado |
| **N75 ERROR de sincronización: SCA2 Tarea**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Tarea"` → `estadoSync` | → N126 | — | No verificado |
| **N76 Preparar SCA2 Error**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N138 | — | No verificado |
| **N77 ¿Quedan claves de SCA2 Error?**<br>XOR · `core.4` | — | — | C1 → N78 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {}))))`<br>→ N83 · D · No | — | C1 → N78 · Sí |
| **N78 Sincronizar SCA2 Error**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Error'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N79 | S: `sca2_error` | `QueryError` → `errorSync` |
| **N79 Verificar ausencia: SCA2 Error**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Error', fields: {'RT:SCA2 Error.id'}, filters: a!queryFilter(field: 'RT:SCA2 Error.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_error", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N80 | R: `sca2_error` | No verificado |
| **N80 ¿Sync correcto para SCA2 Error?**<br>XOR · `core.4` | — | — | C1 → N81 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N82 · D · No | — | C1 → N81 · Sí |
| **N81 Siguiente página: SCA2 Error**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N138 | — | No verificado |
| **N82 ERROR de sincronización: SCA2 Error**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Error"` → `estadoSync` | → N126 | — | No verificado |
| **N83 Preparar SCA2 Datos Poliza Vida**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N139 | — | No verificado |
| **N84 ¿Quedan claves de SCA2 Datos Poliza Vida?**<br>XOR · `core.4` | — | — | C1 → N85 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {}))))`<br>→ N90 · D · No | — | No verificado |
| **N85 Sincronizar SCA2 Datos Poliza Vida**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Datos Poliza Vida'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N86 | S: `sca2_datos_poliza_vida` | `QueryError` → `errorSync` |
| **N86 Verificar ausencia: SCA2 Datos Poliza Vida**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Datos Poliza Vida', fields: {'RT:SCA2 Datos Poliza Vida.id'}, filters: a!queryFilter(field: 'RT:SCA2 Datos Poliza Vida.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_vida", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N87 | R: `sca2_datos_poliza_vida` | No verificado |
| **N87 ¿Sync correcto para SCA2 Datos Poliza Vida?**<br>XOR · `core.4` | — | — | C1 → N88 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N89 · D · No | — | C1 → N88 · Sí |
| **N88 Siguiente página: SCA2 Datos Poliza Vida**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N139 | — | No verificado |
| **N89 ERROR de sincronización: SCA2 Datos Poliza Vida**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Datos Poliza Vida"` → `estadoSync` | → N126 | — | No verificado |
| **N90 Preparar SCA2 Transicion**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N140 | — | No verificado |
| **N91 ¿Quedan claves de SCA2 Transicion?**<br>XOR · `core.4` | — | — | C1 → N92 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {}))))`<br>→ N97 · D · No | — | No verificado |
| **N92 Sincronizar SCA2 Transicion**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Transicion'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N93 | S: `sca2_transicion` | `QueryError` → `errorSync` |
| **N93 Verificar ausencia: SCA2 Transicion**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Transicion', fields: {'RT:SCA2 Transicion.id'}, filters: a!queryFilter(field: 'RT:SCA2 Transicion.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_transicion", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N94 | R: `sca2_transicion` | No verificado |
| **N94 ¿Sync correcto para SCA2 Transicion?**<br>XOR · `core.4` | — | — | C1 → N95 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N96 · D · No | — | C1 → N95 · Sí |
| **N95 Siguiente página: SCA2 Transicion**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N140 | — | No verificado |
| **N96 ERROR de sincronización: SCA2 Transicion**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Transicion"` → `estadoSync` | → N126 | — | No verificado |
| **N97 Preparar SCA2 Llamada Servicio**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N141 | — | No verificado |
| **N98 ¿Quedan claves de SCA2 Llamada Servicio?**<br>XOR · `core.4` | — | — | C1 → N99 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {}))))`<br>→ N104 · D · No | — | No verificado |
| **N99 Sincronizar SCA2 Llamada Servicio**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Llamada Servicio'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N100 | S: `sca2_llamada_servicio` | `QueryError` → `errorSync` |
| **N100 Verificar ausencia: SCA2 Llamada Servicio**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Llamada Servicio', fields: {'RT:SCA2 Llamada Servicio.id'}, filters: a!queryFilter(field: 'RT:SCA2 Llamada Servicio.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_llamada_servicio", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N101 | R: `sca2_llamada_servicio` | No verificado |
| **N101 ¿Sync correcto para SCA2 Llamada Servicio?**<br>XOR · `core.4` | — | — | C1 → N102 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N103 · D · No | — | C1 → N102 · Sí |
| **N102 Siguiente página: SCA2 Llamada Servicio**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N141 | — | No verificado |
| **N103 ERROR de sincronización: SCA2 Llamada Servicio**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Llamada Servicio"` → `estadoSync` | → N126 | — | No verificado |
| **N104 Preparar SCA2 Datos Perfiles Pca**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N142 | — | No verificado |
| **N105 ¿Quedan claves de SCA2 Datos Perfiles Pca?**<br>XOR · `core.4` | — | — | C1 → N106 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {}))))`<br>→ N111 · D · No | — | No verificado |
| **N106 Sincronizar SCA2 Datos Perfiles Pca**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Datos Perfiles Pca'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N107 | S: `sca2_datos_perfiles_pca` | `QueryError` → `errorSync` |
| **N107 Verificar ausencia: SCA2 Datos Perfiles Pca**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Datos Perfiles Pca', fields: {'RT:SCA2 Datos Perfiles Pca.id'}, filters: a!queryFilter(field: 'RT:SCA2 Datos Perfiles Pca.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_perfiles_pca", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N108 | R: `sca2_datos_perfiles_pca` | No verificado |
| **N108 ¿Sync correcto para SCA2 Datos Perfiles Pca?**<br>XOR · `core.4` | — | — | C1 → N109 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N110 · D · No | — | C1 → N109 · Sí |
| **N109 Siguiente página: SCA2 Datos Perfiles Pca**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N142 | — | No verificado |
| **N110 ERROR de sincronización: SCA2 Datos Perfiles Pca**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Datos Perfiles Pca"` → `estadoSync` | → N126 | — | No verificado |
| **N111 Preparar SCA2 Datos Poliza Hogar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N143 | — | No verificado |
| **N112 ¿Quedan claves de SCA2 Datos Poliza Hogar?**<br>XOR · `core.4` | — | — | C1 → N113 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {}))))`<br>→ N118 · D · No | — | No verificado |
| **N113 Sincronizar SCA2 Datos Poliza Hogar**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Datos Poliza Hogar'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N114 | S: `sca2_datos_poliza_hogar` | `QueryError` → `errorSync` |
| **N114 Verificar ausencia: SCA2 Datos Poliza Hogar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Datos Poliza Hogar', fields: {'RT:SCA2 Datos Poliza Hogar.id'}, filters: a!queryFilter(field: 'RT:SCA2 Datos Poliza Hogar.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_poliza_hogar", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N115 | R: `sca2_datos_poliza_hogar` | No verificado |
| **N115 ¿Sync correcto para SCA2 Datos Poliza Hogar?**<br>XOR · `core.4` | — | — | C1 → N116 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N117 · D · No | — | C1 → N116 · Sí |
| **N116 Siguiente página: SCA2 Datos Poliza Hogar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N143 | — | No verificado |
| **N117 ERROR de sincronización: SCA2 Datos Poliza Hogar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Datos Poliza Hogar"` → `estadoSync` | → N126 | — | No verificado |
| **N118 Preparar SCA2 Datos Productor**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `1` → `cursorSync` | → N144 | — | No verificado |
| **N119 ¿Quedan claves de SCA2 Datos Productor?**<br>XOR · `core.4` | — | — | C1 → N120 · Sí: `pv!cursorSync <= if(a!isNullOrEmpty(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {}))), 0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {}))))`<br>→ N10 · D · No | — | No verificado |
| **N120 Sincronizar SCA2 Datos Productor**<br>Sync Records · `internal3.sync_records_from_source`<br>runAs `INITIATOR` | `RecordType` `'RT:SCA2 Datos Productor'`<br>`Identifiers` `index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {}))) - pv!cursorSync + 1))), {})` | `RecordsUpdated` (sin destino expuesto)<br>`QueryError` → `errorSync` | → N121 | S: `sca2_datos_productor` | `QueryError` → `errorSync` |
| **N121 Verificar ausencia: SCA2 Datos Productor**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!isNotNullOrEmpty(a!queryRecordType(recordType: 'RT:SCA2 Datos Productor', fields: {'RT:SCA2 Datos Productor.id'}, filters: a!queryFilter(field: 'RT:SCA2 Datos Productor.id', operator: "in", value: index(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {})), pv!cursorSync + enumerate(min(1000, max(0, count(cast(typeof({1,2}), index(index(pv!contratoSync, "clavesSync", {}), "sca2_datos_productor", {}))) - pv!cursorSync + 1))), {})), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)).data)` → `aunVisible` | → N122 | R: `sca2_datos_productor` | No verificado |
| **N122 ¿Sync correcto para SCA2 Datos Productor?**<br>XOR · `core.4` | — | — | C1 → N123 · Sí: `and(a!isNullOrEmpty(pv!errorSync), not(pv!aunVisible))`<br>→ N124 · D · No | — | C1 → N123 · Sí |
| **N123 Siguiente página: SCA2 Datos Productor**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `pv!cursorSync + 1000` → `cursorSync` | → N144 | — | No verificado |
| **N124 ERROR de sincronización: SCA2 Datos Productor**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR de sincronización: SCA2 Datos Productor"` → `estadoSync` | → N126 | — | No verificado |
| **N126 Notificar a SCA2 Alertas**<br>Send Alert · `internal.28`<br>runAs `INITIATOR` | `Users and Groups` `{togroup(1553)}`<br>`Message` `pv!estadoSync & " &#124; instancia " & pp!id`<br>`Subject` `"SCA2 TEST - Error de traspaso histórico"` | — | → N2 | — | No verificado |
| **N130 Control de páginas: SCA2 Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N21 | — | No verificado |
| **N131 Control de páginas: SCA2 Datos Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N28 | — | No verificado |
| **N132 Control de páginas: SCA2 Datos Cabecera**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N35 | — | No verificado |
| **N133 Control de páginas: SCA2 Datos Basicos Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N42 | — | No verificado |
| **N134 Control de páginas: SCA2 Otras Solicitudes Cabecera**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N49 | — | No verificado |
| **N135 Control de páginas: SCA2 Niveles Cobertura Autos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N56 | — | No verificado |
| **N136 Control de páginas: SCA2 Datos Poliza Autos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N63 | — | No verificado |
| **N137 Control de páginas: SCA2 Tarea**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N70 | — | No verificado |
| **N138 Control de páginas: SCA2 Error**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N77 | — | No verificado |
| **N139 Control de páginas: SCA2 Datos Poliza Vida**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N84 | — | No verificado |
| **N140 Control de páginas: SCA2 Transicion**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N91 | — | No verificado |
| **N141 Control de páginas: SCA2 Llamada Servicio**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N98 | — | No verificado |
| **N142 Control de páginas: SCA2 Datos Perfiles Pca**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N105 | — | No verificado |
| **N143 Control de páginas: SCA2 Datos Poliza Hogar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N112 | — | No verificado |
| **N144 Control de páginas: SCA2 Datos Productor**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | — | → N119 | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD SimularArchivoHistorico_HistPiloto {#sca2-cmd-simulararchivohistorico-histpiloto}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c1-2afa-8000-dbd2-7f0000014e7a` / `3.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `INITIATOR` × 4 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `cursor` | Number (Integer) | Variable | `0` | Consumida por Leer y clasificar página; usos: N4; Asignada por Acumular y avanzar; destinos: N7, N8 |
| `maximo` | Number (Integer) | Variable | `0` | Consumida por Leer y clasificar página; usos: N4; Asignada por Fijar corte y límite superior; destinos: N3, N8 |
| `total` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `estadoNoElegible` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `cierreNoVerificable` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `cierreReciente` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `tareaPendiente` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `errorPendiente` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `llamadaSinFin` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `reapertura` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `dependenciaNoAcreditada` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `candidatos` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `corte` | Date and Time | Variable | No expuesto | Consumida por Leer y clasificar página; usos: N4; Asignada por Fijar corte y límite superior; destinos: N3 |
| `resumenPagina` | Map | Variable | No expuesto | Consumida por ¿Hay solicitudes?; usos: N5, N7; Asignada por Leer y clasificar página; destinos: N4, N8 |
| `idsAcreditadosExternamente` | Text [lista] | Parámetro opcional | No expuesto | Consumida por Leer y clasificar página; usos: N4 |
| `idsRetenidos` | Text [lista] | Parámetro opcional | No expuesto | Consumida por Leer y clasificar página; usos: N4 |
| `idsPermitidos` | Text [lista] | Variable | No expuesto | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `idsDependenciasAcreditadas` | Text [lista] | Variable | No expuesto | Asignada por Acumular y avanzar; destinos: N7 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio manual"])
    n1 -->  n3
    n2(["N2 · Fin"])
    n3["N3 · Fijar corte y límite superior"]
    n3 -->  n4
    n4["N4 · Leer y clasificar página"]
    n4 -->  n5
    n5{"N5 · ¿Hay solicitudes?"}
    %% N5 C1 → N7: index(pv!resumenPagina, "total", 0) > 0
    n5 -->|"C1 · Sí: contar y avanzar · index(pv!resumenPagina, #34;total#34;, 0) #62; 0"| n7
    n5 -->|"D · No: terminar"| n8
    n7["N7 · Acumular y avanzar"]
    n7 -->  n4
    n8["N8 · Descartar datos de trabajo"]
    n8 -->  n2
```

![Grafo de SCA2 CMD SimularArchivoHistorico_HistPiloto](img/89-bpm-sca2-cmd-simulararchivohistorico-histpiloto.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio manual**<br>Start Node · `core.0` | — | — | → N3 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N3 Fijar corte y límite superior**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!localVariables( local!zona: "Europe/Madrid", local!madrid: local(pp!starttime, local!zona), local!mesPrevio: eomonth(todate(local!madrid), -1), local!corteLocal: datetime(year(local!mesPrevio), month(local!mesPrevio), min(day(local!madrid), day(local!mesPrevio)), hour(local!madrid), minute(local!madrid), second(local!madrid)), gmt(local!corteLocal, local!zona) )` → `corte`<br>`index(index(a!queryRecordType(recordType: 'RT:SCA2 Solicitud',fields: {'RT:SCA2 Solicitud.id'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: ">", value: 0)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: {a!sortInfo(field: 'RT:SCA2 Solicitud.id', ascending: false)}),fetchTotalCount: false).data, 'RT:SCA2 Solicitud.id', {}),1,0)` → `maximo` | → N4 | R: `sca2_solicitud` | No verificado |
| **N4 Leer y clasificar página**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!localVariables( local!pagina: a!queryRecordType(recordType: 'RT:SCA2 Solicitud',fields: {'RT:SCA2 Solicitud.id','RT:SCA2 Solicitud.idSolicitud','RT:SCA2 Solicitud.estadoSolicitud','RT:SCA2 Solicitud.procesoActivo','RT:SCA2 Solicitud.nodoRelanzar'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: ">", value: pv!cursor),a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: "<=", value: pv!maximo)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 25, sort: {a!sortInfo(field: 'RT:SCA2 Solicitud.id', ascending: true)}),fetchTotalCount: false).data, local!categorias: a!forEach( items: local!pagina, expression: a!localVariables( local!estado: upper(a!defaultValue(index(fv!item, 'RT:SCA2 Solicitud.estadoSolicitud', null), "")), local!clave: index(fv!item, 'RT:SCA2 Solicitud.idSolicitud', null), if(not(contains({"FINALIZADA","FINALIZADA_POSITIVO","CANCELADA","CADUCADA"}, local!estado)), "estadoNoElegible", if(or(a!isNullOrEmpty(local!clave), local!clave = "0"), "cierreNoVerificable", a!localVariables( local!transiciones: a!queryRecordType(recordType: 'RT:SCA2 Transicion',fields: {'RT:SCA2 Transicion.id','RT:SCA2 Transicion.estadoOrigen','RT:SCA2 Transicion.estadoDestino','RT:SCA2 Transicion.resultado','RT:SCA2 Transicion.fecha'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Transicion.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Transicion.fecha', ascending: false),a!sortInfo(field: 'RT:SCA2 Transicion.id', ascending: false)}),fetchTotalCount: false).data, local!cambios: a!forEach(items: local!transiciones, expression: a!localVariables( local!origen: index(fv!item, 'RT:SCA2 Transicion.estadoOrigen', null), local!destino: index(fv!item, 'RT:SCA2 Transicion.estadoDestino', null), and(index(fv!item, 'RT:SCA2 Transicion.resultado', null) = "OK", not(a!isNullOrEmpty(local!origen)), not(a!isNullOrEmpty(local!destino)), local!origen <> local!destino) )), local!ultPos: index(where(local!cambios), 1, 0), local!ultimo: if(local!ultPos = 0, null, index(local!transiciones, local!ultPos, null)), local!fecha: index(local!ultimo, 'RT:SCA2 Transicion.fecha', null), if(or(count(local!transiciones) >= 5000, a!isNullOrEmpty(local!fecha), not(index(local!ultimo, 'RT:SCA2 Transicion.estadoDestino', null) = local!estado)), "cierreNoVerificable", if(local!fecha >= pv!corte, "cierreReciente", if(a!localVariables( local!filas: a!queryRecordType(recordType: 'RT:SCA2 Tarea',fields: {'RT:SCA2 Tarea.id','RT:SCA2 Tarea.estado','RT:SCA2 Tarea.fechaCierre'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Tarea.id', ascending: true)}),fetchTotalCount: false).data, if(a!isNullOrEmpty(local!filas), false, or(count(local!filas) >= 5000, contains(a!forEach(items: local!filas, expression: or( not(contains({"COMPLETADA","FINALIZADA","CANCELADA"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Tarea.estado', null), "")))), a!isNullOrEmpty(index(fv!item, 'RT:SCA2 Tarea.fechaCierre', null)) )), true))) ), "tareaPendiente", if(a!localVariables( local!filas: a!queryRecordType(recordType: 'RT:SCA2 Error',fields: {'RT:SCA2 Error.id','RT:SCA2 Error.estado','RT:SCA2 Error.fechaResolucion'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Error.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Error.id', ascending: true)}),fetchTotalCount: false).data, if(a!isNullOrEmpty(local!filas), false, or(count(local!filas) >= 5000, contains(a!forEach(items: local!filas, expression: or( not(contains({"RESUELTO","DESCARTADO"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Error.estado', null), "")))), a!isNullOrEmpty(index(fv!item, 'RT:SCA2 Error.fechaResolucion', null)) )), true))) ), "errorPendiente", if(a!localVariables( local!filas: a!queryRecordType(recordType: 'RT:SCA2 Llamada Servicio',fields: {'RT:SCA2 Llamada Servicio.id','RT:SCA2 Llamada Servicio.fechaFin'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Llamada Servicio.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Llamada Servicio.id', ascending: true)}),fetchTotalCount: false).data, if(a!isNullOrEmpty(local!filas), false, or(count(local!filas) >= 5000, contains(a!forEach(items: local!filas, expression: a!isNullOrEmpty(index(fv!item, 'RT:SCA2 Llamada Servicio.fechaFin', null))), true))) ), "llamadaSinFin", if(contains(a!forEach(items: local!transiciones, expression: and( index(local!cambios, fv!index, false), contains({"FINALIZADA","FINALIZADA_POSITIVO","CANCELADA","CADUCADA"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Transicion.estadoOrigen', null), ""))), not(contains({"FINALIZADA","FINALIZADA_POSITIVO","CANCELADA","CADUCADA"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Transicion.estadoDestino', null), "")))) )), true), "reapertura", if(and( count(pv!idsRetenidos) = 34, contains(touniformstring(a!defaultValue(pv!idsAcreditadosExternamente, {})), tostring(local!clave)), not(contains(touniformstring(a!defaultValue(pv!idsRetenidos, {})), tostring(local!clave))), len(trim(tostring(a!defaultValue(index(fv!item, 'RT:SCA2 Solicitud.procesoActivo', null), "")))) = 0, len(trim(tostring(a!defaultValue(index(fv!item, 'RT:SCA2 Solicitud.nodoRelanzar', null), "")))) = 0 ), "candidatos", "dependenciaNoAcreditada")) ) ) ) ) ) ) ) ) ) ), a!map( siguiente: if(a!isNullOrEmpty(local!pagina), 0, max(index(local!pagina, 'RT:SCA2 Solicitud.id', {}))), total: count(local!pagina), categorias: local!categorias, ids: a!localVariables( local!seleccion: wherecontains("candidatos", touniformstring(local!categorias)), if(a!isNullOrEmpty(local!seleccion), {}, index(index(local!pagina, 'RT:SCA2 Solicitud.idSolicitud', {}), local!seleccion, {})) ) ) )` → `resumenPagina` | → N5 | R: `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | No verificado |
| **N5 ¿Hay solicitudes?**<br>XOR · `core.4` | — | — | C1 → N7 · Sí: contar y avanzar: `index(pv!resumenPagina, "total", 0) > 0`<br>→ N8 · D · No: terminar | — | No verificado |
| **N7 Acumular y avanzar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `index(pv!resumenPagina, "siguiente", 0)` → `cursor`<br>`pv!total + index(pv!resumenPagina, "total", 0)` → `total`<br>`pv!estadoNoElegible + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "estadoNoElegible", 1, 0)))` → `estadoNoElegible`<br>`pv!cierreNoVerificable + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "cierreNoVerificable", 1, 0)))` → `cierreNoVerificable`<br>`pv!cierreReciente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "cierreReciente", 1, 0)))` → `cierreReciente`<br>`pv!tareaPendiente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "tareaPendiente", 1, 0)))` → `tareaPendiente`<br>`pv!errorPendiente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "errorPendiente", 1, 0)))` → `errorPendiente`<br>`pv!llamadaSinFin + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "llamadaSinFin", 1, 0)))` → `llamadaSinFin`<br>`pv!reapertura + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "reapertura", 1, 0)))` → `reapertura`<br>`pv!dependenciaNoAcreditada + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "dependenciaNoAcreditada", 1, 0)))` → `dependenciaNoAcreditada`<br>`pv!candidatos + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "candidatos", 1, 0)))` → `candidatos`<br>`a!localVariables( local!anteriores: touniformstring(a!defaultValue(pv!idsPermitidos, {})), local!pagina: touniformstring(a!defaultValue(index(pv!resumenPagina, "ids", {}), {})), local!combinados: union(local!anteriores, local!pagina), if(a!isNullOrEmpty(local!combinados), {}, index(local!combinados, 1 + enumerate(min(10, count(local!combinados))), {})) )` → `idsPermitidos`<br>`a!localVariables( local!anteriores: touniformstring(a!defaultValue(pv!idsPermitidos, {})), local!pagina: touniformstring(a!defaultValue(index(pv!resumenPagina, "ids", {}), {})), local!combinados: union(local!anteriores, local!pagina), if(a!isNullOrEmpty(local!combinados), {}, index(local!combinados, 1 + enumerate(min(10, count(local!combinados))), {})) )` → `idsDependenciasAcreditadas` | → N4 | — | `pv!errorPendiente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "errorPendiente", 1, 0)))` → `errorPendiente` |
| **N8 Descartar datos de trabajo**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `null` → `resumenPagina`<br>`0` → `cursor`<br>`0` → `maximo` | → N2 | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD ArchivoHistoricoNocturno {#sca2-cmd-archivohistoriconocturno}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c1-8304-8000-dbf6-7f0000014e7a` / `6.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | SCA2 CMD SimularArchivoHistorico N9 (síncrono) |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | SCA2 CMD SimularArchivoHistorico (Nodo > "Acreditar y archivar lote nocturno" > Entrada de nodo > "pmID") |
| Timer / TM / API | Arranque desde el simulador; sin temporizador propio según [71](71-diseno-tablas-vivas-historicas-sca2.md) (configuración no verificada por MCP). El nodo 12 referencia el ID Designer 6329, que corresponde a TraspasarArchivoHistorico. |
| runAs | `INITIATOR` × 11 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `cursor` | Number (Integer) | Variable | `0` | Consumida por Leer y clasificar página; usos: N4; Asignada por Acumular y avanzar; destinos: N7, N8 |
| `maximo` | Number (Integer) | Variable | `0` | Consumida por Leer y clasificar página; usos: N4; Asignada por Fijar corte y límite superior; destinos: N3, N8 |
| `total` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `estadoNoElegible` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `cierreNoVerificable` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `cierreReciente` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `tareaPendiente` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `errorPendiente` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `llamadaSinFin` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `reapertura` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `dependenciaNoAcreditada` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `candidatos` | Number (Integer) | Variable | `0` | Consumida por Acumular y avanzar; usos: N7; Asignada por Acumular y avanzar; destinos: N7 |
| `corte` | Date and Time | Variable | No expuesto | Consumida por Leer y clasificar página; usos: N4; Asignada por Fijar corte y límite superior; destinos: N3 |
| `resumenPagina` | Map | Variable | No expuesto | Consumida por ¿Hay solicitudes?; usos: N5, N7; Asignada por Leer y clasificar página; destinos: N4, N8 |
| `idsRetenidos` | Text [lista] | Variable | `{"15787863","15787869","15787871","15787872","15787875","15787877","15787910","15787956","15787997","15788001","15788109","15788111","15788120","15788141","15788153","15788156","15788160","15788220","15788223","15788234","15788258","15788259","15788261","15788262","15788263","15788264","15788277","15788302","15788303","15788304","15788305","15788307","15788309","15788311"}` | Consumida por Leer y clasificar página; usos: N4, N8, N9, N11 |
| `idsPermitidos` | Text [lista] | Variable | No expuesto | Consumida por Acumular y avanzar; usos: N7, N8, N10, N11, N12; Asignada por Acumular y avanzar; destinos: N7 |
| `idsDependenciasAcreditadas` | Text [lista] | Variable | No expuesto | Consumida por Descartar datos de trabajo; usos: N8, N11, N12; Asignada por Acumular y avanzar; destinos: N7 |
| `infoTraspaso` | ProcessInfo | Variable | No expuesto | Consumida por ¿Terminó sin timeout?; usos: N13; Asignada por Traspasar y verificar Sync; destinos: N12 |
| `timeoutTraspaso` | Boolean | Variable | No expuesto | Consumida por ¿Terminó sin timeout?; usos: N13; Asignada por Traspasar y verificar Sync; destinos: N12 |
| `errorDisparo` | Text | Variable | No expuesto | Consumida por Notificar a SCA2 Alertas; usos: N17; Asignada por Registrar ERROR: exclusión, acreditación o timeout; destinos: N14, N20 |
| `informeInstancias` | Map | Variable | No expuesto | Consumida por Leer y clasificar página; usos: N4, N16; Asignada por Leer informe de instancias; destinos: N15 |
| `identidadNocturna` | Text | Variable | No expuesto | Consumida por ¿Informe completo e IDs acreditados?; usos: N16; Asignada por Leer informe de instancias; destinos: N15 |
| `retenidasFuera` | Number (Integer) | Variable | `0` | Asignada por Descartar datos de trabajo; destinos: N8 |
| `sinTraspasosAbiertos` | Boolean | Variable | No expuesto | Consumida por ¿Puede comenzar un traspaso nuevo?; usos: N19; Asignada por Comprobar traspasos sin cerrar; destinos: N18 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio manual"])
    n1 -->  n9
    n2(["N2 · Fin"])
    n3["N3 · Fijar corte y límite superior"]
    n3 -->  n4
    n4["N4 · Leer y clasificar página"]
    n4 -->  n5
    n5{"N5 · ¿Hay solicitudes?"}
    %% N5 C1 → N7: index(pv!resumenPagina, "total", 0) > 0
    n5 -->|"C1 · Sí: contar y avanzar · index(pv!resumenPagina, #34;total#34;, 0) #62; 0"| n7
    n5 -->|"D · No: terminar"| n8
    n7["N7 · Acumular y avanzar"]
    n7 -->  n4
    n8["N8 · Descartar datos de trabajo"]
    n8 -->  n10
    n9{"N9 · ¿Identidad autorizada y manifiesto de 34 retenidas?"}
    %% N9 C1 → N15: and(tostring(pp!initiator) = "devin", isusersystemadministrator(pp!initiator), isusersystemadministrator(loggedInUser()), and(count(touniformstring(a!defaultValue(pv!idsRetenidos, {}))) = 34, count(union(touniformstring(a!defaultValue(pv!idsRetenidos, {})), touniformstring(a!defaultValue(pv!idsRetenidos, {})))) = 34, not(contains(touniformstring(a!defaultValue(pv!idsRetenidos, {})), ""))))
    n9 -->|"C1 · Sí"| n15
    n9 -->|"D · No"| n14
    n10{"N10 · ¿Hay solicitudes permitidas?"}
    %% N10 C1 → N11: a!isNotNullOrEmpty(touniformstring(a!defaultValue(pv!idsPermitidos, {})))
    n10 -->|"C1 · Sí"| n11
    n10 -->|"D · No"| n2
    n11{"N11 · ¿Lote acreditado y sin retenidas?"}
    %% N11 C1 → N18: and(count(touniformstring(a!defaultValue(pv!idsPermitidos, {}))) <= 10, a!isNullOrEmpty(difference(touniformstring(a!defaultValue(pv!idsPermitidos, {})), touniformstring(a!defaultValue(pv!idsDependenciasAcreditadas, {})))), a!isNullOrEmpty(intersection(touniformstring(a!defaultValue(pv!idsPermitidos, {})), touniformstring(a!defaultValue(pv!idsRetenidos, {})))))
    n11 -->|"C1 · Sí"| n18
    n11 -->|"D · No"| n14
    n12["N12 · Traspasar y verificar Sync"]
    n12 -->  n13
    n13{"N13 · ¿Terminó sin timeout?"}
    %% N13 C1 → N2: and(pv!timeoutTraspaso = false(), a!isNotNullOrEmpty(pv!infoTraspaso.pp.endTime), a!defaultValue(pv!infoTraspaso.pp.errorCount, 1) = 0, contains({"SIN_TRASLADO","VERIFICADA"}, a!defaultValue(pv!infoTraspaso.pv.estadoSync, "ERROR")))
    n13 -->|"C1 · Sí"| n2
    n13 -->|"D · No"| n14
    n14["N14 · Registrar ERROR: exclusión, acreditación o timeout"]
    n14 -->  n17
    n15["N15 · Leer informe de instancias"]
    n15 -->  n16
    n16{"N16 · ¿Informe completo e IDs acreditados?"}
    %% N16 C1 → N3: and(isusersystemadministrator(touser(pv!identidadNocturna)), index(pv!informeInstancias,"valido",false()))
    n16 -->|"C1 · Sí"| n3
    n16 -->|"D · No"| n14
    n17["N17 · Notificar a SCA2 Alertas"]
    n17 -->  n2
    n18["N18 · Comprobar traspasos sin cerrar"]
    n18 -->  n19
    n19{"N19 · ¿Puede comenzar un traspaso nuevo?"}
    %% N19 C1 → N23: pv!sinTraspasosAbiertos = true()
    n19 -->|"C1 · Sí · pv!sinTraspasosAbiertos = true()"| n23
    n19 -->|"D · No"| n20
    n20["N20 · Registrar solape o consulta no fiable"]
    n20 -->  n17
    n22["N22 · Esperar el plazo de aviso"]
    n22 -->  n24
    n23{"N23 · Traspaso y vigilancia del plazo"}
    n23 -->  n12
    n23 -->  n22
    n24["N24 · Avisar a SCA2 Alertas: traspaso sin finalizar"]
    n24 -->  n2
```

![Grafo de SCA2 CMD ArchivoHistoricoNocturno](img/89-bpm-sca2-cmd-archivohistoriconocturno.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio manual**<br>Start Node · `core.0` | — | — | → N9 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N3 Fijar corte y límite superior**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!localVariables( local!zona: "Europe/Madrid", local!madrid: local(pp!starttime, local!zona), local!mesPrevio: eomonth(todate(local!madrid), -1), local!corteLocal: datetime(year(local!mesPrevio), month(local!mesPrevio), min(day(local!madrid), day(local!mesPrevio)), hour(local!madrid), minute(local!madrid), second(local!madrid)), gmt(local!corteLocal, local!zona) )` → `corte`<br>`index(index(a!queryRecordType(recordType: 'RT:SCA2 Solicitud',fields: {'RT:SCA2 Solicitud.id'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: ">", value: 0)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: {a!sortInfo(field: 'RT:SCA2 Solicitud.id', ascending: false)}),fetchTotalCount: false).data, 'RT:SCA2 Solicitud.id', {}),1,0)` → `maximo` | → N4 | R: `sca2_solicitud` | No verificado |
| **N4 Leer y clasificar página**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!localVariables( local!pagina: a!queryRecordType(recordType: 'RT:SCA2 Solicitud',fields: {'RT:SCA2 Solicitud.id','RT:SCA2 Solicitud.idSolicitud','RT:SCA2 Solicitud.estadoSolicitud','RT:SCA2 Solicitud.procesoActivo','RT:SCA2 Solicitud.nodoRelanzar'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: ">", value: pv!cursor),a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: "<=", value: pv!maximo)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 25, sort: {a!sortInfo(field: 'RT:SCA2 Solicitud.id', ascending: true)}),fetchTotalCount: false).data, local!categorias: a!forEach( items: local!pagina, expression: a!localVariables( local!estado: upper(a!defaultValue(index(fv!item, 'RT:SCA2 Solicitud.estadoSolicitud', null), "")), local!clave: index(fv!item, 'RT:SCA2 Solicitud.idSolicitud', null), if(not(contains({"FINALIZADA","FINALIZADA_POSITIVO","CANCELADA","CADUCADA"}, local!estado)), "estadoNoElegible", if(or(a!isNullOrEmpty(local!clave), local!clave = "0"), "cierreNoVerificable", a!localVariables( local!transiciones: a!queryRecordType(recordType: 'RT:SCA2 Transicion',fields: {'RT:SCA2 Transicion.id','RT:SCA2 Transicion.estadoOrigen','RT:SCA2 Transicion.estadoDestino','RT:SCA2 Transicion.resultado','RT:SCA2 Transicion.fecha'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Transicion.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Transicion.fecha', ascending: false),a!sortInfo(field: 'RT:SCA2 Transicion.id', ascending: false)}),fetchTotalCount: false).data, local!cambios: a!forEach(items: local!transiciones, expression: a!localVariables( local!origen: index(fv!item, 'RT:SCA2 Transicion.estadoOrigen', null), local!destino: index(fv!item, 'RT:SCA2 Transicion.estadoDestino', null), and(index(fv!item, 'RT:SCA2 Transicion.resultado', null) = "OK", not(a!isNullOrEmpty(local!origen)), not(a!isNullOrEmpty(local!destino)), local!origen <> local!destino) )), local!ultPos: index(where(local!cambios), 1, 0), local!ultimo: if(local!ultPos = 0, null, index(local!transiciones, local!ultPos, null)), local!fecha: index(local!ultimo, 'RT:SCA2 Transicion.fecha', null), if(or(count(local!transiciones) >= 5000, a!isNullOrEmpty(local!fecha), not(index(local!ultimo, 'RT:SCA2 Transicion.estadoDestino', null) = local!estado)), "cierreNoVerificable", if(local!fecha >= pv!corte, "cierreReciente", if(a!localVariables( local!filas: a!queryRecordType(recordType: 'RT:SCA2 Tarea',fields: {'RT:SCA2 Tarea.id','RT:SCA2 Tarea.estado','RT:SCA2 Tarea.fechaCierre'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Tarea.id', ascending: true)}),fetchTotalCount: false).data, if(a!isNullOrEmpty(local!filas), false, or(count(local!filas) >= 5000, contains(a!forEach(items: local!filas, expression: or( not(contains({"COMPLETADA","FINALIZADA","CANCELADA"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Tarea.estado', null), "")))), a!isNullOrEmpty(index(fv!item, 'RT:SCA2 Tarea.fechaCierre', null)) )), true))) ), "tareaPendiente", if(a!localVariables( local!filas: a!queryRecordType(recordType: 'RT:SCA2 Error',fields: {'RT:SCA2 Error.id','RT:SCA2 Error.estado','RT:SCA2 Error.fechaResolucion'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Error.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Error.id', ascending: true)}),fetchTotalCount: false).data, if(a!isNullOrEmpty(local!filas), false, or(count(local!filas) >= 5000, contains(a!forEach(items: local!filas, expression: or( not(contains({"RESUELTO","DESCARTADO"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Error.estado', null), "")))), a!isNullOrEmpty(index(fv!item, 'RT:SCA2 Error.fechaResolucion', null)) )), true))) ), "errorPendiente", if(a!localVariables( local!filas: a!queryRecordType(recordType: 'RT:SCA2 Llamada Servicio',fields: {'RT:SCA2 Llamada Servicio.id','RT:SCA2 Llamada Servicio.fechaFin'},filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Llamada Servicio.idSolicitud', operator: "=", value: local!clave)}),pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000, sort: {a!sortInfo(field: 'RT:SCA2 Llamada Servicio.id', ascending: true)}),fetchTotalCount: false).data, if(a!isNullOrEmpty(local!filas), false, or(count(local!filas) >= 5000, contains(a!forEach(items: local!filas, expression: a!isNullOrEmpty(index(fv!item, 'RT:SCA2 Llamada Servicio.fechaFin', null))), true))) ), "llamadaSinFin", if(contains(a!forEach(items: local!transiciones, expression: and( index(local!cambios, fv!index, false), contains({"FINALIZADA","FINALIZADA_POSITIVO","CANCELADA","CADUCADA"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Transicion.estadoOrigen', null), ""))), not(contains({"FINALIZADA","FINALIZADA_POSITIVO","CANCELADA","CADUCADA"}, upper(a!defaultValue(index(fv!item, 'RT:SCA2 Transicion.estadoDestino', null), "")))) )), true), "reapertura", if(and( count(pv!idsRetenidos) = 34, not(contains(touniformstring(a!defaultValue(index(pv!informeInstancias,"idsBloqueados",{}),{})), tostring(local!clave))), not(contains(touniformstring(a!defaultValue(pv!idsRetenidos, {})), tostring(local!clave))), len(trim(tostring(a!defaultValue(index(fv!item, 'RT:SCA2 Solicitud.procesoActivo', null), "")))) = 0, len(trim(tostring(a!defaultValue(index(fv!item, 'RT:SCA2 Solicitud.nodoRelanzar', null), "")))) = 0 ), "candidatos", "dependenciaNoAcreditada")) ) ) ) ) ) ) ) ) ) ), a!map( siguiente: if(a!isNullOrEmpty(local!pagina), 0, max(index(local!pagina, 'RT:SCA2 Solicitud.id', {}))), total: count(local!pagina), categorias: local!categorias, ids: a!localVariables( local!seleccion: wherecontains("candidatos", touniformstring(local!categorias)), if(a!isNullOrEmpty(local!seleccion), {}, index(index(local!pagina, 'RT:SCA2 Solicitud.idSolicitud', {}), local!seleccion, {})) ) ) )` → `resumenPagina` | → N5 | R: `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | No verificado |
| **N5 ¿Hay solicitudes?**<br>XOR · `core.4` | — | — | C1 → N7 · Sí: contar y avanzar: `index(pv!resumenPagina, "total", 0) > 0`<br>→ N8 · D · No: terminar | — | No verificado |
| **N7 Acumular y avanzar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `index(pv!resumenPagina, "siguiente", 0)` → `cursor`<br>`pv!total + index(pv!resumenPagina, "total", 0)` → `total`<br>`pv!estadoNoElegible + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "estadoNoElegible", 1, 0)))` → `estadoNoElegible`<br>`pv!cierreNoVerificable + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "cierreNoVerificable", 1, 0)))` → `cierreNoVerificable`<br>`pv!cierreReciente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "cierreReciente", 1, 0)))` → `cierreReciente`<br>`pv!tareaPendiente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "tareaPendiente", 1, 0)))` → `tareaPendiente`<br>`pv!errorPendiente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "errorPendiente", 1, 0)))` → `errorPendiente`<br>`pv!llamadaSinFin + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "llamadaSinFin", 1, 0)))` → `llamadaSinFin`<br>`pv!reapertura + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "reapertura", 1, 0)))` → `reapertura`<br>`pv!dependenciaNoAcreditada + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "dependenciaNoAcreditada", 1, 0)))` → `dependenciaNoAcreditada`<br>`pv!candidatos + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "candidatos", 1, 0)))` → `candidatos`<br>`a!localVariables( local!anteriores: touniformstring(a!defaultValue(pv!idsPermitidos, {})), local!pagina: touniformstring(a!defaultValue(index(pv!resumenPagina, "ids", {}), {})), local!combinados: union(local!anteriores, local!pagina), if(a!isNullOrEmpty(local!combinados), {}, index(local!combinados, 1 + enumerate(min(10, count(local!combinados))), {})) )` → `idsPermitidos`<br>`a!localVariables( local!anteriores: touniformstring(a!defaultValue(pv!idsPermitidos, {})), local!pagina: touniformstring(a!defaultValue(index(pv!resumenPagina, "ids", {}), {})), local!combinados: union(local!anteriores, local!pagina), if(a!isNullOrEmpty(local!combinados), {}, index(local!combinados, 1 + enumerate(min(10, count(local!combinados))), {})) )` → `idsDependenciasAcreditadas` | → N4 | — | `pv!errorPendiente + sum(a!forEach(items: index(pv!resumenPagina, "categorias", {}), expression: if(fv!item = "errorPendiente", 1, 0)))` → `errorPendiente` |
| **N8 Descartar datos de trabajo**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `null` → `resumenPagina`<br>`0` → `cursor`<br>`0` → `maximo`<br>`count(difference(pv!idsRetenidos, union(pv!idsPermitidos, pv!idsDependenciasAcreditadas)))` → `retenidasFuera` | → N10 | — | No verificado |
| **N9 ¿Identidad autorizada y manifiesto de 34 retenidas?**<br>XOR · `core.4` | — | — | C1 → N15 · Sí: `and(tostring(pp!initiator) = "devin", isusersystemadministrator(pp!initiator), isusersystemadministrator(loggedInUser()), and(count(touniformstring(a!defaultValue(pv!idsRetenidos, {}))) = 34, count(union(touniformstring(a!defaultValue(pv!idsRetenidos, {})), touniformstring(a!defaultValue(pv!idsRetenidos, {})))) = 34, not(contains(touniformstring(a!defaultValue(pv!idsRetenidos, {})), ""))))`<br>→ N14 · D · No | — | No verificado |
| **N10 ¿Hay solicitudes permitidas?**<br>XOR · `core.4` | — | — | C1 → N11 · Sí: `a!isNotNullOrEmpty(touniformstring(a!defaultValue(pv!idsPermitidos, {})))`<br>→ N2 · D · No | — | No verificado |
| **N11 ¿Lote acreditado y sin retenidas?**<br>XOR · `core.4` | — | — | C1 → N18 · Sí: `and(count(touniformstring(a!defaultValue(pv!idsPermitidos, {}))) <= 10, a!isNullOrEmpty(difference(touniformstring(a!defaultValue(pv!idsPermitidos, {})), touniformstring(a!defaultValue(pv!idsDependenciasAcreditadas, {})))), a!isNullOrEmpty(intersection(touniformstring(a!defaultValue(pv!idsPermitidos, {})), touniformstring(a!defaultValue(pv!idsRetenidos, {})))))`<br>→ N14 · D · No | — | No verificado |
| **N12 Traspasar y verificar Sync**<br>Start Process · `appian.system.smart-services.start-process-6`<br>runAs `INITIATOR` | `ProcessModel` `6329`<br>`ProcessParameters` `a!map(idsPermitidos: pv!idsPermitidos, idsDependenciasAcreditadas: pv!idsDependenciasAcreditadas)`<br>`IsSynchronous` `true()`<br>`ChainIntoChild` `false()` | `ProcessInfo` → `infoTraspaso`<br>`Timeout` → `timeoutTraspaso` | → N13 | — | `Timeout` → `timeoutTraspaso` |
| **N13 ¿Terminó sin timeout?**<br>XOR · `core.4` | — | — | C1 → N2 · Sí: `and(pv!timeoutTraspaso = false(), a!isNotNullOrEmpty(pv!infoTraspaso.pp.endTime), a!defaultValue(pv!infoTraspaso.pp.errorCount, 1) = 0, contains({"SIN_TRASLADO","VERIFICADA"}, a!defaultValue(pv!infoTraspaso.pv.estadoSync, "ERROR")))`<br>→ N14 · D · No | — | C1 → N2 · Sí |
| **N14 Registrar ERROR: exclusión, acreditación o timeout**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR: exclusión, acreditación o timeout"` → `errorDisparo` | → N17 | — | `"ERROR: exclusión, acreditación o timeout"` → `errorDisparo` |
| **N15 Leer informe de instancias**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!localVariables( if( or( a!isNullOrEmpty(590366), a!isNullOrEmpty({1177,1174,1178,1173,1181,1180,1182,1183,1184,1170,1169,1619,4196,4198,4204,5835,6075,6121,6132,6335}) ), a!map(valido: false(), idsBloqueados: {}, filas: 0, abiertas: 0), a!localVariables( local!informe: a!queryProcessAnalytics( report: 590366, contextProcessModels: {1177,1174,1178,1173,1181,1180,1182,1183,1184,1170,1169,1619,4196,4198,4204,5835,6075,6121,6132,6335}, query: a!query( pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500) ) ), local!columnas: index(local!informe, "columnConfigs", {}), local!campos: index(local!columnas, "field", {}), local!columnasId: wherecontains("ID solicitud para archivo", touniformstring(index(local!columnas, "label", {}))), local!campoId: index(local!campos, index(local!columnasId, 1, 0), ""), local!filas: a!defaultValue(index(local!informe, "data", {}), {}), local!estados: a!forEach( items: local!filas, expression: a!defaultValue(tointeger(index(fv!item, "c1", null)), -1) ), local!indicesActivos: wherecontains({0, 3, 4}, tointeger(local!estados)), local!filasActivas: if(a!isNullOrEmpty(local!indicesActivos), {}, index(local!filas, local!indicesActivos, {})), local!procesosBloqueados: touniformstring(a!forEach( items: local!filasActivas, expression: tostring(index(fv!item, local!campoId, "")) )), local!valido: not( or( a!isNotNullOrEmpty(index(local!informe, "errorMessage", null)), not(contains(touniformstring(local!campos), "c1")), count(local!columnasId) <> 1, a!isNullOrEmpty(local!campoId), a!defaultValue(index(local!informe, "totalCount", null), -1) <> count(local!filas), count(local!filas) >= 500, or(a!forEach( items: local!estados, expression: not(contains({0, 1, 2, 3, 4}, tointeger(fv!item))) )), contains(local!procesosBloqueados, ""), contains(local!procesosBloqueados, "0"), or(a!forEach( items: local!filasActivas, expression: or( count(index(fv!item, local!campoId, {})) <> 1, tostring(index(fv!item, local!campoId, "")) <> trim(tostring(index(fv!item, local!campoId, ""))) ) )) ) ), a!map( valido: local!valido, idsBloqueados: if(local!valido, union(local!procesosBloqueados, local!procesosBloqueados), {}), filas: count(local!filas), abiertas: count(local!filasActivas) ) ) ) )` → `informeInstancias`<br>`loggedInUser()` → `identidadNocturna` | → N16 | — | No verificado |
| **N16 ¿Informe completo e IDs acreditados?**<br>XOR · `core.4` | — | — | C1 → N3 · Sí: `and(isusersystemadministrator(touser(pv!identidadNocturna)), index(pv!informeInstancias,"valido",false()))`<br>→ N14 · D · No | — | No verificado |
| **N17 Notificar a SCA2 Alertas**<br>Send Alert · `internal.28`<br>runAs `INITIATOR` | `Users and Groups` `{togroup(1553)}`<br>`Message` `pv!errorDisparo & " &#124; instancia " & pp!id`<br>`Subject` `"SCA2 TEST - Error de archivo histórico nocturno"` | — | → N2 | — | No verificado |
| **N18 Comprobar traspasos sin cerrar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `a!localVariables( local!lectura: a!queryProcessAnalytics(report: 590366, contextProcessModels: {6329}, query: a!query(logicalExpression: a!queryLogicalExpression(operator: "OR", filters: {a!queryFilter(field: "c1", operator: "not in", value: {1,3}), a!queryFilter(field: "c1", operator: "is null")}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1))), local!columnas: index(local!lectura, "columnConfigs", {}), local!estado: wherecontains("c1", touniformstring(index(local!columnas, "field", {}))), and( a!isNullOrEmpty(index(local!lectura, "errorMessage", null)), count(local!estado) = 1, index(index(local!columnas, index(local!estado, 1, 0), null), "configuredFormatting", "") = "PROCESS_STATUS_ICON", a!defaultValue(index(local!lectura, "totalCount", null), -1) = 0, a!isNullOrEmpty(index(local!lectura, "data", {})) ) )` → `sinTraspasosAbiertos` | → N19 | — | No verificado |
| **N19 ¿Puede comenzar un traspaso nuevo?**<br>XOR · `core.4` | — | — | C1 → N23 · Sí: `pv!sinTraspasosAbiertos = true()`<br>→ N20 · D · No | — | No verificado |
| **N20 Registrar solape o consulta no fiable**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR: hay un traspaso abierto o no se pudo verificar su ausencia"` → `errorDisparo` | → N17 | — | `"ERROR: hay un traspaso abierto o no se pudo verificar su ausencia"` → `errorDisparo` |
| **N22 Esperar el plazo de aviso**<br>Intermediate Consuming Event · `event.timer` | `delayFor` `30`<br>`delayUnit` `MINUTES` | — | → N24 | — | No verificado |
| **N23 Traspaso y vigilancia del plazo**<br>AND · `core.2` | — | — | → N12<br>→ N22 | — | No verificado |
| **N24 Avisar a SCA2 Alertas: traspaso sin finalizar**<br>Send Alert · `internal.28`<br>runAs `INITIATOR` | `Users and Groups` `{togroup(1553)}`<br>`Message` `"El traspaso histórico supera los 30 minutos. No se ha cancelado ni reintentado. Instancia del lanzador: " & pp!id`<br>`Subject` `"SCA2 - Traspaso histórico sin finalizar"` | — | → N2 | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD ProcesarLoteErrores Candidato INBOX38 {#sca2-cmd-procesarloteerrores-candidato-inbox38}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c1-84b7-8000-dc08-7f0000014e7a` / `3.0` |
| Constante(s) | `SCA2_PM_CMD_PROCESAR_LOTE_ERRORES_CANDIDATO_INBOX38` |
| Arranque desde PM | SCA2 CMD ProcesarLoteErrores Candidato INBOX38 N42 (asíncrono) |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 4, `INITIATOR` × 2 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `ids` | Number (Integer) [lista] | Parámetro opcional | No expuesto | Consumida por Leer estado del primer error; usos: N32, N33, N34, N35, N37, N42 |
| `solicitudes` | Text [lista] | Parámetro opcional | No expuesto | Consumida por Relanzar error; usos: N34, N37, N42 |
| `comandos` | Text [lista] | Parámetro opcional | No expuesto | Consumida por Relanzar error; usos: N34, N37, N42 |
| `accion` | Text | Parámetro opcional | No expuesto | Consumida por ¿Terminar, omitir, relanzar o descartar el error?; usos: N33, N37, N42, N40 |
| `idLote` | Text | Parámetro opcional | No expuesto | Consumida por Registrar en histórico; usos: N37, N42, N40 |
| `procesados` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Iniciar siguiente error del lote; usos: N42, N40 |
| `omitidos` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Iniciar siguiente error del lote; usos: N42, N40 |
| `estadoActual` | Text | Variable | No expuesto | Consumida por ¿Terminar, omitir, relanzar o descartar el error?; usos: N33, N42; Asignada por Leer estado del primer error; destinos: N32 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n32
    n2(["N2 · End"])
    n32["N32 · Leer estado del primer error"]
    n32 -->  n33
    n33{"N33 · ¿Terminar, omitir, relanzar o descartar el error?"}
    %% N33 C1 → N40: length(pv!ids) = 0
    n33 -->|"C1 · Lote terminado · length(pv!ids) = 0"| n40
    %% N33 C2 → N42: not(pv!estadoActual = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE)
    n33 -->|"C2 · No pendiente"| n42
    %% N33 C3 → N34: pv!accion = "RELANZAR"
    n33 -->|"C3 · Relanzar · pv!accion = #34;RELANZAR#34;"| n34
    %% N33 C4 → N35: pv!accion = "DESCARTAR"
    n33 -->|"C4 · Descartar · pv!accion = #34;DESCARTAR#34;"| n35
    n33 -->|"D · No pendiente"| n42
    n34["N34 · Relanzar error"]
    n34 -->  n37
    n35["N35 · Descartar error"]
    n35 -->  n37
    n37["N37 · Registrar en histórico"]
    n37 -->  n39
    n39["N39 · Esperar 10 s"]
    n39 -->  n42
    n40["N40 · Registrar fin de lote"]
    n40 -->  n41
    n41(["N41 · Fin de lote"])
    n42["N42 · Iniciar siguiente error del lote"]
    n42 -->  n2
```

![Grafo de SCA2 CMD ProcesarLoteErrores Candidato INBOX38](img/89-bpm-sca2-cmd-procesarloteerrores-candidato-inbox38.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N32 | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N32 Leer estado del primer error**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `if(length(pv!ids) = 0, "", a!defaultValue(tostring(index(a!queryRecordByIdentifier(recordType: 'RT:SCA2 Error', identifier: index(pv!ids, 1, null), fields: {'RT:SCA2 Error.estado'}), 'RT:SCA2 Error.estado', null)), ""))` → `estadoActual` | → N33 | R: `sca2_error` | No verificado |
| **N33 ¿Terminar, omitir, relanzar o descartar el error?**<br>XOR · `core.4` | — | — | C1 → N40 · Lote terminado: `length(pv!ids) = 0`<br>C2 → N42 · No pendiente: `not(pv!estadoActual = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE)`<br>C3 → N34 · Relanzar: `pv!accion = "RELANZAR"`<br>C4 → N35 · Descartar: `pv!accion = "DESCARTAR"`<br>→ N42 · D · No pendiente | — | No verificado |
| **N34 Relanzar error**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`idError` `index(pv!ids, 1, null)`<br>`idSolicitud` `tostring(index(pv!solicitudes, 1, null))`<br>`idTarea`<br>`comando` `tostring(index(pv!comandos, 1, null))`<br>`pmUUID` `0000f073-49f2-8000-d0e7-7f0000014e7a`<br>`isAsynchronous` `0`<br>`isTransparent` `0`<br>`inheritSecurity` `0`<br>`chainsInto` `0` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N37 | — | No verificado |
| **N35 Descartar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `='RT:SCA2 Error'('RT:SCA2 Error.id': index(pv!ids, 1, null), 'RT:SCA2 Error.estado': "DESCARTADO", 'RT:SCA2 Error.resueltoPor': pp!initiator, 'RT:SCA2 Error.fechaResolucion': now())`<br>`PauseOnError` `1`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N37 | W: `sca2_error` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N37 Registrar en histórico**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `='RT:SCA2 Transicion'('RT:SCA2 Transicion.idSolicitud': tostring(index(pv!solicitudes, 1, null)), 'RT:SCA2 Transicion.comando': "SCA2 Lote Errores", 'RT:SCA2 Transicion.estadoOrigen': cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE, 'RT:SCA2 Transicion.estadoDestino': if(pv!accion = "RELANZAR", "RELANZADO", "DESCARTADO"), 'RT:SCA2 Transicion.claveIdempotencia': pv!idLote & "-" & index(pv!ids, 1, null), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.detalle': left("Lote " & pv!idLote & ": " & if(pv!accion = "RELANZAR", "relanzado", "descartado") & " el error " & index(pv!ids, 1, null) & " (" & tostring(index(pv!comandos, 1, null)) & ") por " & pp!initiator, 255), 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())`<br>`PauseOnError` `1`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N39 | W: `sca2_transicion` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N39 Esperar 10 s**<br>Intermediate Consuming Event · `event.timer` | `delayUntil` `now() + intervalds(0, 0, 10)` | — | → N42 | — | No verificado |
| **N40 Registrar fin de lote**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `='RT:SCA2 Transicion'('RT:SCA2 Transicion.idSolicitud': "LOTE", 'RT:SCA2 Transicion.comando': "SCA2 Lote Errores", 'RT:SCA2 Transicion.estadoOrigen': pv!accion, 'RT:SCA2 Transicion.estadoDestino': "FIN", 'RT:SCA2 Transicion.claveIdempotencia': pv!idLote & "-FIN", 'RT:SCA2 Transicion.resultado': "FIN", 'RT:SCA2 Transicion.detalle': left("Lote " & pv!idLote & " terminado: " & a!defaultValue(pv!procesados, 0) & " tratados, " & a!defaultValue(pv!omitidos, 0) & " omitidos por no estar PENDIENTE", 255), 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())`<br>`PauseOnError` `1`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N41 | W: `sca2_transicion` | `PauseOnError` `1`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N41 Fin de lote**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N42 Iniciar siguiente error del lote**<br>Start Process · `appian.system.smart-services.start-process-6`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_PROCESAR_LOTE_ERRORES_CANDIDATO_INBOX38`<br>`ProcessParameters` `=a!map( ids: ldrop(pv!ids, 1), solicitudes: ldrop(pv!solicitudes, 1), comandos: ldrop(pv!comandos, 1), accion: pv!accion, idLote: pv!idLote, procesados: a!defaultValue(pv!procesados, 0) + if(pv!estadoActual = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE, 1, 0), omitidos: a!defaultValue(pv!omitidos, 0) + if(pv!estadoActual = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE, 0, 1) )`<br>`IsSynchronous` `0`<br>`ChainIntoChild` `0` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 | — | `Timeout` (sin destino expuesto) |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N35 · Descartar error | `SCA2 Error.estado = "DESCARTADO"` |
| N37 · Registrar en histórico | `SCA2 Transicion.estadoOrigen = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE`<br>`SCA2 Transicion.estadoDestino = if(pv!accion = "RELANZAR", "RELANZADO", "DESCARTADO")`<br>`SCA2 Transicion.claveIdempotencia = pv!idLote & "-" & index(pv!ids, 1, null)`<br>`SCA2 Transicion.resultado = "OK"` |
| N40 · Registrar fin de lote | `SCA2 Transicion.estadoOrigen = pv!accion`<br>`SCA2 Transicion.estadoDestino = "FIN"`<br>`SCA2 Transicion.claveIdempotencia = pv!idLote & "-FIN"`<br>`SCA2 Transicion.resultado = "FIN"` |

## SCA2 SUB MecanizarNSE Crear y Registrar Autorización {#sca2-sub-mecanizarnse-crear-y-registrar-autorizacion}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0004f0c1-850d-8000-dc0a-7f0000014e7a` / `2.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | SCA2 CMD MecanizarNSE Designer Candidato (Nodo > "Crear y registrar autorización" > Entrada de nodo > "pmID") |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 2 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N101 |
| `consultaAutorizacion` | Any Type | Parámetro opcional | No expuesto | Consumida por Crear Autorización; usos: N13 |
| `autSuccess` | Boolean | Parámetro opcional | No expuesto | Asignada por Crear Autorización; destinos: N13 |
| `autErr` | Any Type | Parámetro opcional | No expuesto | Asignada por Crear Autorización; destinos: N13 |
| `autBody` | Any Type | Parámetro opcional | No expuesto | Asignada por Crear Autorización; destinos: N13 |
| `llamadaInicio` | Date and Time | Parámetro opcional | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N101; Asignada por Crear Autorización; destinos: N13 |
| `llamadaFin` | Date and Time | Parámetro opcional | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N101; Asignada por Crear Autorización; destinos: N13 |
| `llamadaOk` | Boolean | Parámetro opcional | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N101; Asignada por Crear Autorización; destinos: N13 |
| `llamadaHttp` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N101; Asignada por Crear Autorización; destinos: N13 |
| `llamadaMsg` | Text | Parámetro opcional | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N101; Asignada por Crear Autorización; destinos: N13 |
| `llamadaWrErr` | Boolean | Parámetro opcional | No expuesto | Asignada por Registrar llamada Crear Autorización; destinos: N101 |
| `idProcesoPadre` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Registrar llamada Crear Autorización; usos: N101 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio"])
    n1 -->  n13
    n2(["N2 · Fin"])
    n13["N13 · Crear Autorización"]
    n13 -->  n101
    n101["N101 · Registrar llamada Crear Autorización"]
    n101 -->  n2
```

![Grafo de SCA2 SUB MecanizarNSE Crear y Registrar Autorización](img/89-bpm-sca2-sub-mecanizarnse-crear-y-registrar-autorizacion.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio**<br>Start Node · `core.0` | — | — | → N13 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N13 Crear Autorización**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `66abbc83-fb77-44ab-b506-92177ff3d292`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGestionarAutorizacionesPCA"`<br>`consulta` `=pv!consultaAutorizacion`<br>`inicioLlamada` `=now()` | `Success` → `autSuccess`<br>`Result` (sin destino expuesto)<br>`Error` → `autErr`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Result.body` → `autBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N101 | Integraciones: `SCA2_crearAutorizacionIntegracion` | `Success` → `autSuccess`<br>`Error` → `autErr` |
| **N101 Registrar llamada Crear Autorización**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD MecanizarNSE", 'RT:SCA2 Llamada Servicio.nodo': "Crear Autorización", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_crearAutorizacionIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pv!idProcesoPadre, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N2 | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N101 · Registrar llamada Crear Autorización | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |

## SCA2 CMD MecanizarNSE Candidato INBOX38 {#sca2-cmd-mecanizarnse-candidato-inbox38}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c1-850d-8000-dc0a-7f0000014e7a` / `1.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | No se expuso asignación de nodo |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

No hay variables de proceso en la respuesta publicada.

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n2
    n2(["N2 · End"])
```

![Grafo de SCA2 CMD MecanizarNSE Candidato INBOX38](img/89-bpm-sca2-cmd-mecanizarnse-candidato-inbox38.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N2 | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 SUB CrearAccion Alta CORE y Registro de Acción {#sca2-sub-crearaccion-alta-core-y-registro-de-accion}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0004f0c1-8ce4-8000-dc1f-7f0000014e7a` / `3.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | SCA2 CMD CrearAccion Designer Candidato (Nodo > "CrearAccion Alta CORE y Registro de Acción" > Entrada de nodo > "pmID") |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 8, `INITIATOR` × 6 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `accionCalc` | Any Type | Parámetro opcional | No expuesto | Consumida por Accion?; usos: N5, N17, N18 |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Write Asignacion; usos: N16, N9, N7, N19 |
| `sol` | Map | Parámetro opcional | No expuesto | Consumida por Write Asignacion; usos: N16, N9, N7, N17, N19, N21 |
| `wrErr` | Boolean | Parámetro opcional | No expuesto | Consumida por ¿Falló la escritura de la asignación?; usos: N204, N206, N208, N18; Asignada por Write Asignacion; destinos: N16, N17 |
| `wrErrMsg` | Text | Parámetro opcional | No expuesto | Asignada por Write Asignacion; destinos: N16, N17, N21 |
| `wrCodigo` | Text | Parámetro opcional | No expuesto | Asignada por Capturar error de escritura de la asignación; destinos: N205, N207, N209, N17, N21 |
| `wrNodo` | Text | Parámetro opcional | No expuesto | Asignada por Capturar error de escritura de la asignación; destinos: N205, N207, N209, N17, N21 |
| `obsRes` | Any Type | Parámetro opcional | No expuesto | Asignada por Inicia Subproceso (obs CORE); destinos: N19 |
| `seleccionVerti` | Text | Parámetro opcional | No expuesto | Consumida por Guardar estado pendiente de mecanizar y tarea; usos: N9 |
| `idProcesoPadre` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Write Asignacion; usos: N16, N9, N7 |
| `iniciadorProcesoPadre` | User | Parámetro opcional | No expuesto | Consumida por Write Asignacion; usos: N16, N9, N7 |
| `inicioProcesoPadre` | Date and Time | Parámetro opcional | No expuesto | Consumida por Write Asignacion; usos: N16, N9, N7 |
| `destinoBloque` | Text | Parámetro opcional | No expuesto | Asignada por Devolver: fin; destinos: N9010, N9011, N9012, N9013, N9014 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio"])
    n1 -->  n5
    n2(["N2 · Fin"])
    n5{"N5 · Accion?"}
    %% N5 C1 → N17: or(or(pv!accionCalc="AUTORIZACION",pv!accionCalc="CONTRAANULAR"),pv!accionCalc="AUTORIZACION NIVEL 2",pv!accionCalc="AUTORIZACION NIVEL 3",pv!accionCalc="ACCIONES ADMINISTRATIVAS",pv!accionCalc="ACCIONES ADMINISTRATIVAS NIVEL 2",pv!accionCalc="ACCIONES ADMINISTRATIVAS NIVEL 3",pv!accionCalc="CONTRA ANULAR NIVEL 2",pv!accionCalc="CONTRA ANULAR NIVEL 3")
    n5 -->|"C1 · Humana"| n17
    %% N5 C2 → N17: or(pv!accionCalc="MECANIZAR",pv!accionCalc="MECANIZAR NIVEL 2",pv!accionCalc="MECANIZAR NIVEL 3")
    n5 -->|"C2 · Mecanizar (alta gestión CORE)"| n17
    %% N5 C3 → N9012: or(pv!accionCalc="IR A NIVEL 2",pv!accionCalc="IR A NIVEL 3")
    n5 -->|"C3 · Cambio nivel"| n9012
    %% N5 C4 → N9014: pv!accionCalc="NO_MECANIZAR"
    n5 -->|"C4 · No mecanizar → cambio nivel / fin (SCA: Nivel 3? → Cambio de nivel) · pv!accionCalc=#34;NO_MECANIZAR#34;"| n9014
    %% N5 C5 → N16: pv!accionCalc="CAMBIO ASIGNACION"
    n5 -->|"C5 · Cambio asignacion · pv!accionCalc=#34;CAMBIO ASIGNACION#34;"| n16
    %% N5 C6 → N9013: pv!accionCalc="FIN PROCESO"
    n5 -->|"C6 · Fin · pv!accionCalc=#34;FIN PROCESO#34;"| n9013
    %% N5 C7 → N21: pv!accionCalc="ERROR"
    n5 -->|"C7 · Error decisión · pv!accionCalc=#34;ERROR#34;"| n21
    n5 -->|"D · Acción no reconocida"| n9011
    n7["N7 · Write Tarea"]
    n7 -->  n208
    n9["N9 · Guardar estado pendiente de mecanizar y tarea"]
    n9 -->  n206
    n16["N16 · Write Asignacion"]
    n16 -->  n204
    n17["N17 · Alta gestion CORE"]
    n17 -->  n18
    n18{"N18 · ¿Alta CORE ok?"}
    %% N18 C1 → N9011: a!defaultValue(pv!wrErr, false)
    n18 -->|"C1 · Error · a!defaultValue(pv!wrErr, false)"| n9011
    %% N18 C2 → N19: left(a!defaultValue(pv!accionCalc,""),9)="MECANIZAR"
    n18 -->|"C2 · Mecanizar"| n19
    n18 -->|"D · Alta correcta: tarea humana"| n7
    n19["N19 · Inicia Subproceso (obs CORE)"]
    n19 -->  n9
    n21["N21 · Capturar error decisión"]
    n21 -->  n9011
    n204{"N204 · ¿Falló la escritura de la asignación?"}
    %% N204 C1 → N205: a!defaultValue(pv!wrErr, false)
    n204 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n205
    n204 -->|"D · Sin error"| n9010
    n205["N205 · Capturar error de escritura de la asignación"]
    n205 -->  n9011
    n206{"N206 · ¿Falló la escritura del estado pendiente de mecanizar y su tarea?"}
    %% N206 C1 → N207: a!defaultValue(pv!wrErr, false)
    n206 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n207
    n206 -->|"D · Sin error"| n9010
    n207["N207 · Capturar error de escritura del estado pendiente de mecanizar y su tarea"]
    n207 -->  n9011
    n208{"N208 · ¿Falló la escritura de la tarea?"}
    %% N208 C1 → N209: a!defaultValue(pv!wrErr, false)
    n208 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n209
    n208 -->|"D · Sin error"| n9010
    n209["N209 · Capturar error de escritura de la tarea"]
    n209 -->  n9011
    n9010["N9010 · Devolver: fin"]
    n9010 -->  n2
    n9011["N9011 · Devolver: error"]
    n9011 -->  n2
    n9012["N9012 · Devolver: cambio nivel"]
    n9012 -->  n2
    n9013["N9013 · Devolver: cierre"]
    n9013 -->  n2
    n9014["N9014 · Devolver: no mecanizar"]
    n9014 -->  n2
```

![Grafo de SCA2 SUB CrearAccion Alta CORE y Registro de Acción](img/89-bpm-sca2-sub-crearaccion-alta-core-y-registro-de-accion.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio**<br>Start Node · `core.0` | — | — | → N5 (encadenada) | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N5 Accion?**<br>XOR · `core.4` | — | — | C1 → N17 · Humana: `or(or(pv!accionCalc="AUTORIZACION",pv!accionCalc="CONTRAANULAR"),pv!accionCalc="AUTORIZACION NIVEL 2",pv!accionCalc="AUTORIZACION NIVEL 3",pv!accionCalc="ACCIONES ADMINISTRATIVAS",pv!accionCalc="ACCIONES ADMINISTRATIVAS NIVEL 2",pv!accionCalc="ACCIONES ADMINISTRATIVAS NIVEL 3",pv!accionCalc="CONTRA ANULAR NIVEL 2",pv!accionCalc="CONTRA ANULAR NIVEL 3")`<br>C2 → N17 · Mecanizar (alta gestión CORE): `or(pv!accionCalc="MECANIZAR",pv!accionCalc="MECANIZAR NIVEL 2",pv!accionCalc="MECANIZAR NIVEL 3")`<br>C3 → N9012 · Cambio nivel: `or(pv!accionCalc="IR A NIVEL 2",pv!accionCalc="IR A NIVEL 3")`<br>C4 → N9014 · No mecanizar → cambio nivel / fin (SCA: Nivel 3? → Cambio de nivel): `pv!accionCalc="NO_MECANIZAR"`<br>C5 → N16 · Cambio asignacion: `pv!accionCalc="CAMBIO ASIGNACION"`<br>C6 → N9013 · Fin: `pv!accionCalc="FIN PROCESO"`<br>C7 → N21 · Error decisión: `pv!accionCalc="ERROR"`<br>→ N9011 · D · Acción no reconocida (encadenada) | — | C7 → N21 · Error decisión |
| **N7 Write Tarea**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `INITIATOR` | `Records` `={'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': rule!SCA2_obtenerIdTareaPendiente(idSolicitud: pv!idSolicitud, tipo: index(index(pv!sol,"estado",null),"procesoActivo",null)), 'RT:SCA2 Tarea.idSolicitud': pv!idSolicitud, 'RT:SCA2 Tarea.numPoliza': index(index(pv!sol,"estado",null),"numPoliza",null), 'RT:SCA2 Tarea.nombreTarea': index(index(pv!sol,"estado",null),"procesoActivo",null), 'RT:SCA2 Tarea.tipo': index(index(pv!sol,"estado",null),"procesoActivo",null), 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.proceso': "SCA2 CMD CrearAccion", 'RT:SCA2 Tarea.asignadoA': if(and(tointeger(index(index(pv!sol,"estado",null),"nivelIntervencion",null)) <> 1,or(index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null) = "CE_MF_SI24_EXPERTO", a!defaultValue(index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), "") <> "CE_RM")),null, index(index(pv!sol,"estado",null),"usuario",null)), 'RT:SCA2 Tarea.propietario': index(index(pv!sol,"estado",null),"usuario",null), 'RT:SCA2 Tarea.grupo': index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), 'RT:SCA2 Tarea.prioridad': "NORMAL", 'RT:SCA2 Tarea.fechaCreacion': now(), 'RT:SCA2 Tarea.fechaCaducidad': rule!SCA2_obtenerCaducidadNivel(codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), mecanizar: false, fechaVencimiento: index(index(pv!sol,"datosPoliza",null),"fechaDeVencimiento",null), nivel: index(index(pv!sol,"estado",null),"nivelIntervencion",null)), 'RT:SCA2 Tarea.tokenTarea': "TK-" & tostring(pv!idProcesoPadre) & "-" & text(now(),"yyyyMMddHHmmss")), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.caducidadTarea': rule!SCA2_calcularCaducidadAccion(fechaVencimiento: rule!SCA2_textoAFecha(texto: a!defaultValue(index(index(pv!sol,"datosCabecera",null),"polizaFechavencimiento",null), index(index(pv!sol,"datosPoliza",null),"fechadevencimiento",null)))), 'RT:SCA2 Solicitud.estadoSolicitud': "EN_ACCION", 'RT:SCA2 Solicitud.estadoTarea': "PENDIENTE", 'RT:SCA2 Solicitud.interfazActiva': if(contains(index(index(pv!sol,"estado",null),"procesoActivo",null),"AUTORIZACION"),"AUTORIZACION",if(contains(index(index(pv!sol,"estado",null),"procesoActivo",null),"ACCIONES"),"ACC_ADM","CONTRA_ANULAR")), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pv!iniciadorProcesoPadre), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pv!inicioProcesoPadre), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CrearAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "EN_ACCION", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pv!idProcesoPadre, 'RT:SCA2 Transicion.usuario': pv!iniciadorProcesoPadre, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N208 (encadenada) | Llamadas: `SCA2_calcularCaducidadAccion`, `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_obtenerCaducidadNivel`, `SCA2_obtenerIdTareaPendiente`, `SCA2_textoAFecha`<br>R: `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N9 Guardar estado pendiente de mecanizar y tarea**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': rule!SCA2_obtenerIdTareaPendiente(idSolicitud: pv!idSolicitud, tipo: index(index(pv!sol,"estado",null),"procesoActivo",null)), 'RT:SCA2 Tarea.idSolicitud': pv!idSolicitud, 'RT:SCA2 Tarea.numPoliza': index(index(pv!sol,"estado",null),"numPoliza",null), 'RT:SCA2 Tarea.nombreTarea': index(index(pv!sol,"estado",null),"procesoActivo",null), 'RT:SCA2 Tarea.tipo': index(index(pv!sol,"estado",null),"procesoActivo",null), 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.proceso': "SCA2 CMD CrearAccion", 'RT:SCA2 Tarea.asignadoA': if(and(tointeger(index(index(pv!sol,"estado",null),"nivelIntervencion",null)) <> 1,or(index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null) = "CE_MF_SI24_EXPERTO", a!defaultValue(index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), "") <> "CE_RM")),null, index(index(pv!sol,"estado",null),"usuario",null)), 'RT:SCA2 Tarea.propietario': index(index(pv!sol,"estado",null),"usuario",null), 'RT:SCA2 Tarea.grupo': index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), 'RT:SCA2 Tarea.prioridad': "NORMAL", 'RT:SCA2 Tarea.fechaCreacion': now(), 'RT:SCA2 Tarea.fechaCaducidad': rule!SCA2_obtenerCaducidadNivel(codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), mecanizar: true, fechaVencimiento: index(index(pv!sol,"datosPoliza",null),"fechaDeVencimiento",null), nivel: index(index(pv!sol,"estado",null),"nivelIntervencion",null)), 'RT:SCA2 Tarea.tokenTarea': if(a!isNullOrEmpty(pv!seleccionVerti), "TK-" & tostring(pv!idProcesoPadre) & "-" & text(now(),"yyyyMMddHHmmss"), left("VERTI:" & pv!seleccionVerti, 64))), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.caducidadTarea': rule!SCA2_calcularCaducidadAccion(fechaVencimiento: rule!SCA2_textoAFecha(texto: a!defaultValue(index(index(pv!sol,"datosCabecera",null),"polizaFechavencimiento",null), index(index(pv!sol,"datosPoliza",null),"fechadevencimiento",null)))), 'RT:SCA2 Solicitud.estadoSolicitud': "PDTE_MECANIZAR", 'RT:SCA2 Solicitud.estadoTarea': "PENDIENTE", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pv!iniciadorProcesoPadre), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pv!inicioProcesoPadre), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CrearAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "PDTE_MECANIZAR", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pv!idProcesoPadre, 'RT:SCA2 Transicion.usuario': pv!iniciadorProcesoPadre, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N206 (encadenada) | Llamadas: `SCA2_calcularCaducidadAccion`, `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_obtenerCaducidadNivel`, `SCA2_obtenerIdTareaPendiente`, `SCA2_textoAFecha`<br>R: `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N16 Write Asignacion**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': index(index(index(a!queryRecordType(recordType: 'RT:SCA2 Tarea', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'RT:SCA2 Tarea.idSolicitud', operator:"=", value:pv!idSolicitud),a!queryFilter(field:'RT:SCA2 Tarea.estado', operator:"=", value:"PENDIENTE")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1)), "data", null),1,null),'RT:SCA2 Tarea.id',null), 'RT:SCA2 Tarea.grupo': index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), 'RT:SCA2 Tarea.asignadoA': if(and(tointeger(index(index(pv!sol,"estado",null),"nivelIntervencion",null)) <> 1,or(index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null) = "CE_MF_SI24_EXPERTO", a!defaultValue(index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), "") <> "CE_RM")),null, index(index(pv!sol,"estado",null),"usuario",null)), 'RT:SCA2 Tarea.propietario': index(index(pv!sol,"estado",null),"usuario",null)), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pv!inicioProcesoPadre), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CrearAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "CAMBIO_ASIGNACION", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pv!idProcesoPadre, 'RT:SCA2 Transicion.usuario': pv!iniciadorProcesoPadre, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N204 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>R: `sca2_tarea`<br>W: `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N17 Alta gestion CORE**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `resp` `=rule!SCA2_altaGestionCore(sol: pv!sol, accion: pv!accionCalc)` | `not(toboolean(a!defaultValue(index(ac!resp, "success", null), false)))` → `wrErr`<br>`if(toboolean(a!defaultValue(index(ac!resp, "success", null), false)), null, "Alta gestion CORE")` → `wrNodo`<br>`if(toboolean(a!defaultValue(index(ac!resp, "success", null), false)), null, "CORE_ALTA_GESTION")` → `wrCodigo`<br>`if(toboolean(a!defaultValue(index(ac!resp, "success", null), false)), null, tostring(index(ac!resp, "mensaje", "")))` → `wrErrMsg` | → N18 (encadenada) | Llamadas: `SCA2_altaGestionCore`<br>Integraciones: `SCA2_guardarMecanizacionIntegracion`, `SCA2_altaContraAnulIntegracion`, `SCA2_crearAutorizacionIntegracion`, `SCA2_altaAccAdmIntegracion` | No verificado |
| **N18 ¿Alta CORE ok?**<br>XOR · `core.4` | — | — | C1 → N9011 · Error: `a!defaultValue(pv!wrErr, false)`<br>C2 → N19 · Mecanizar: `left(a!defaultValue(pv!accionCalc,""),9)="MECANIZAR"`<br>→ N7 · D · Alta correcta: tarea humana (encadenada) | — | C1 → N9011 · Error |
| **N19 Inicia Subproceso (obs CORE)**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `resp` `=rule!SCA2_insertarObservacionesInfoUsuario(nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codSolicitud: tostring(pv!idSolicitud), txtObservaciones: "Inicia Subproceso Appian " & tostring(pv!idSolicitud) & " - " & tostring(index(index(pv!sol,"estado",null),"numPoliza",null)), tipoGestion: "5", codCiaUsuario: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null))` | `ac!resp` → `obsRes` | → N9 (encadenada) | Llamadas: `SCA2_insertarObservacionesInfoUsuario`<br>Integraciones: `SCA2_insertarObservacionesIntegracion` | No verificado |
| **N21 Capturar error decisión**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Accion?"` → `wrNodo`<br>`"DECISION_ERROR"` → `wrCodigo`<br>`a!defaultValue(index(index(pv!sol,"estado",null),"error",null), "El servicio de reglas devolvió ERROR")` → `wrErrMsg` | → N9011 (encadenada) | — | No verificado |
| **N204 ¿Falló la escritura de la asignación?**<br>XOR · `core.4` | — | — | C1 → N205 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N9010 · D · Sin error (encadenada) | — | → N9010 · D · Sin error (encadenada) |
| **N205 Capturar error de escritura de la asignación**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Asignacion"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N9011 (encadenada) | — | No verificado |
| **N206 ¿Falló la escritura del estado pendiente de mecanizar y su tarea?**<br>XOR · `core.4` | — | — | C1 → N207 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N9010 · D · Sin error (encadenada) | — | → N9010 · D · Sin error (encadenada) |
| **N207 Capturar error de escritura del estado pendiente de mecanizar y su tarea**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write PDTE_MECANIZAR"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N9011 (encadenada) | — | No verificado |
| **N208 ¿Falló la escritura de la tarea?**<br>XOR · `core.4` | — | — | C1 → N209 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N9010 · D · Sin error (encadenada) | — | → N9010 · D · Sin error (encadenada) |
| **N209 Capturar error de escritura de la tarea**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Write Tarea"` → `wrNodo`<br>`"WRITE_FAIL"` → `wrCodigo` | → N9011 (encadenada) | — | No verificado |
| **N9010 Devolver: fin**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"FIN"` → `destinoBloque` | → N2 (encadenada) | — | No verificado |
| **N9011 Devolver: error**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR"` → `destinoBloque` | → N2 (encadenada) | — | No verificado |
| **N9012 Devolver: cambio nivel**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"CAMBIO_NIVEL"` → `destinoBloque` | → N2 (encadenada) | — | No verificado |
| **N9013 Devolver: cierre**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"CIERRE"` → `destinoBloque` | → N2 (encadenada) | — | No verificado |
| **N9014 Devolver: no mecanizar**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"NO_MECANIZAR"` → `destinoBloque` | → N2 (encadenada) | — | No verificado |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N7 · Write Tarea | `SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Solicitud.estadoSolicitud = "EN_ACCION"`<br>`SCA2 Solicitud.estadoTarea = "PENDIENTE"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "EN_ACCION"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"` |
| N9 · Guardar estado pendiente de mecanizar y tarea | `SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Solicitud.estadoSolicitud = "PDTE_MECANIZAR"`<br>`SCA2 Solicitud.estadoTarea = "PENDIENTE"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "PDTE_MECANIZAR"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"` |
| N16 · Write Asignacion | `SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "CAMBIO_ASIGNACION"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"` |
| N17 · Alta gestion CORE | `wrCodigo ← if(toboolean(a!defaultValue(index(ac!resp, "success", null), false)), null, "CORE_ALTA_GESTION")` |
| N21 · Capturar error decisión | `wrCodigo ← "DECISION_ERROR"` |
| N205 · Capturar error de escritura de la asignación | `wrCodigo ← "WRITE_FAIL"` |
| N207 · Capturar error de escritura del estado pendiente de mecanizar y su tarea | `wrCodigo ← "WRITE_FAIL"` |
| N209 · Capturar error de escritura de la tarea | `wrCodigo ← "WRITE_FAIL"` |

## SCA2 CMD Guardar Variable de Aplicación {#sca2-cmd-guardar-variable-de-aplicacion}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c2-1412-8000-dc45-7f0000014e7a` / `6.0` |
| Constante(s) | `SCA2_PM_CMD_GUARDAR_VARIABLE_APLICACION` |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | `SCA2_GestionVariablesAplicacion` |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `INITIATOR` × 39 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `codigo` | Text | Parámetro obligatorio | No expuesto | Consumida por Validar valor y seleccionar constante; usos: N4, N10, N11, N12, N13, N14, N15, N16, N17, N18, N19, N20, N21, N22, N23, N24, N25, N26, N27, N28, N29, N30, N31, N32, N33, N34, N35, N36, N37, N38, N39, N40, N41, N42, N43, N44, N45, N46, N47, N48 |
| `nuevoValor` | Text | Parámetro obligatorio | No expuesto | Consumida por Validar valor y seleccionar constante; usos: N4, N10, N11, N12, N13, N14, N15, N16, N17, N18, N19, N20, N21, N22, N23, N24, N25, N26, N27, N28, N29, N30, N31, N32, N33, N34, N35, N36, N37, N38, N39, N40, N41, N42, N43, N44, N45, N46, N47, N48 |
| `guardado` | Boolean | Variable | `false()` | Asignada por USAR_CACHE_CABECERA; destinos: N10, N11, N12, N13, N14, N15, N16, N17, N18, N19, N20, N21, N22, N23, N24, N25, N26, N27, N28, N29, N30, N31, N32, N33, N34, N35, N36, N37, N38, N39, N40, N41, N42, N43, N44, N45, N46, N47, N48 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio"])
    n1 -->  n3
    n2(["N2 · Fin · constante actualizada"])
    n3{"N3 · ¿Administrador SCA2?"}
    %% N3 C1 → N4: a!isUserMemberOfGroup(pp!initiator, cons!SCA2_GRP_ADMINISTRADORES)
    n3 -->|"C1 · Condition"| n4
    n3 -->|"D · No"| n5
    n4{"N4 · Validar valor y seleccionar constante"}
    %% N4 C1 → N10: if(pv!codigo = "USAR_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C1 · Condition"| n10
    %% N4 C2 → N11: if(pv!codigo = "USAR_WEBAPI_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C2 · Condition"| n11
    %% N4 C3 → N12: if(pv!codigo = "HORA_CADUCIDAD_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C3 · Condition"| n12
    %% N4 C4 → N13: if(pv!codigo = "ZONA_HORARIA_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C4 · Condition"| n13
    %% N4 C5 → N14: if(pv!codigo = "CACHE_REFRESCO_BATCH", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C5 · Condition"| n14
    %% N4 C6 → N15: if(pv!codigo = "RECORTAR_FILA_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C6 · Condition"| n15
    %% N4 C7 → N16: if(pv!codigo = "USAR_TOKEN_CACHE_APICLIENTS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C7 · Condition"| n16
    %% N4 C8 → N17: if(pv!codigo = "USAR_PROPIETARIO_APPIAN", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C8 · Condition"| n17
    %% N4 C9 → N18: if(pv!codigo = "USAR_CATALOGOS_AURORA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C9 · Condition"| n18
    %% N4 C10 → N19: if(pv!codigo = "USAR_POLIZA_RENOVADA_UNICA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C10 · Condition"| n19
    %% N4 C11 → N20: if(pv!codigo = "USAR_GESTION_PRECARGADA_BUSCADOR", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C11 · Condition"| n20
    %% N4 C12 → N21: if(pv!codigo = "ESPERA_DECISION_INICIAL_SEGUNDOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C12 · Condition"| n21
    %% N4 C13 → N22: if(pv!codigo = "ESPERA_DECISION_SONDEO_SEGUNDOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C13 · Condition"| n22
    %% N4 C14 → N23: if(pv!codigo = "ESPERA_AGOTADA_SEGUNDOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C14 · Condition"| n23
    %% N4 C15 → N24: if(pv!codigo = "DIAS_CADUCIDAD_PROPIETARIO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C15 · Condition"| n24
    %% N4 C16 → N25: if(pv!codigo = "DIAS_CADUCIDAD_NO_PROPIETARIO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C16 · Condition"| n25
    %% N4 C17 → N26: if(pv!codigo = "DIAS_CADUCIDAD_POSPUESTA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C17 · Condition"| n26
    %% N4 C18 → N27: if(pv!codigo = "LIMITE_DOCUMENTO_BYTES", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C18 · Condition"| n27
    %% N4 C19 → N28: if(pv!codigo = "BATCH_NSE", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C19 · Condition"| n28
    %% N4 C20 → N29: if(pv!codigo = "BATCH_RESERVA_PRIMA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C20 · Condition"| n29
    %% N4 C21 → N30: if(pv!codigo = "REINTENTO_FIN_ACTIVO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C21 · Condition"| n30
    %% N4 C22 → N31: if(pv!codigo = "ESPERA_NSE_FINALIZAR_MAX_INTENTOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C22 · Condition"| n31
    %% N4 C23 → N32: if(pv!codigo = "USAR_OBSERVABILIDAD", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C23 · Condition"| n32
    %% N4 C24 → N33: if(pv!codigo = "FECHA_INICIO_DATOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C24 · Condition"| n33
    %% N4 C25 → N34: if(pv!codigo = "DNI_OBLIGATORIO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C25 · Condition"| n34
    %% N4 C26 → N35: if(pv!codigo = "FECHAULTIMOSINIESTRO_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C26 · Condition"| n35
    %% N4 C27 → N36: if(pv!codigo = "FICHAAMPLIADA_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C27 · Condition"| n36
    %% N4 C28 → N37: if(pv!codigo = "FORMAPAGO_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C28 · Condition"| n37
    %% N4 C29 → N38: if(pv!codigo = "NUMPOLIZAVIDA_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C29 · Condition"| n38
    %% N4 C30 → N39: if(pv!codigo = "NUMPOLIZA_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C30 · Condition"| n39
    %% N4 C31 → N40: if(pv!codigo = "PLANPAGO_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C31 · Condition"| n40
    %% N4 C32 → N41: if(pv!codigo = "TXT_LINK_GESVIDA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C32 · Condition"| n41
    %% N4 C33 → N42: if(pv!codigo = "TXT_LINK_GESVIDA_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C33 · Condition"| n42
    %% N4 C34 → N43: if(pv!codigo = "TXT_RUTAS_ARGUMENTOS_VAL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C34 · Condition"| n43
    %% N4 C35 → N44: if(pv!codigo = "TXT_URL_NSE_GUIADO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C35 · Condition"| n44
    %% N4 C36 → N45: if(pv!codigo = "TXT_URL_GESCOMWEB", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C36 · Condition"| n45
    %% N4 C37 → N46: if(pv!codigo = "TXT_URL_GESTIONCOMPETENCIAS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C37 · Condition"| n46
    %% N4 C38 → N47: if(pv!codigo = "TXT_URL_LOCALIZADOROFICINAS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C38 · Condition"| n47
    %% N4 C39 → N48: if(pv!codigo = "TXT_URL_NSE", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())
    n4 -->|"C39 · Condition"| n48
    n4 -->|"D · Código o valor rechazado / sin cambio"| n5
    n5(["N5 · Fin · sin escritura"])
    n10["N10 · USAR_CACHE_CABECERA"]
    n10 -->  n2
    n11["N11 · USAR_WEBAPI_CACHE_CABECERA"]
    n11 -->  n2
    n12["N12 · HORA_CADUCIDAD_CACHE_CABECERA"]
    n12 -->  n2
    n13["N13 · ZONA_HORARIA_CACHE_CABECERA"]
    n13 -->  n2
    n14["N14 · CACHE_REFRESCO_BATCH"]
    n14 -->  n2
    n15["N15 · RECORTAR_FILA_CACHE_CABECERA"]
    n15 -->  n2
    n16["N16 · USAR_TOKEN_CACHE_APICLIENTS"]
    n16 -->  n2
    n17["N17 · USAR_PROPIETARIO_APPIAN"]
    n17 -->  n2
    n18["N18 · USAR_CATALOGOS_AURORA"]
    n18 -->  n2
    n19["N19 · USAR_POLIZA_RENOVADA_UNICA"]
    n19 -->  n2
    n20["N20 · USAR_GESTION_PRECARGADA_BUSCADOR"]
    n20 -->  n2
    n21["N21 · ESPERA_DECISION_INICIAL_SEGUNDOS"]
    n21 -->  n2
    n22["N22 · ESPERA_DECISION_SONDEO_SEGUNDOS"]
    n22 -->  n2
    n23["N23 · ESPERA_AGOTADA_SEGUNDOS"]
    n23 -->  n2
    n24["N24 · DIAS_CADUCIDAD_PROPIETARIO"]
    n24 -->  n2
    n25["N25 · DIAS_CADUCIDAD_NO_PROPIETARIO"]
    n25 -->  n2
    n26["N26 · DIAS_CADUCIDAD_POSPUESTA"]
    n26 -->  n2
    n27["N27 · LIMITE_DOCUMENTO_BYTES"]
    n27 -->  n2
    n28["N28 · BATCH_NSE"]
    n28 -->  n2
    n29["N29 · BATCH_RESERVA_PRIMA"]
    n29 -->  n2
    n30["N30 · REINTENTO_FIN_ACTIVO"]
    n30 -->  n2
    n31["N31 · ESPERA_NSE_FINALIZAR_MAX_INTENTOS"]
    n31 -->  n2
    n32["N32 · USAR_OBSERVABILIDAD"]
    n32 -->  n2
    n33["N33 · FECHA_INICIO_DATOS"]
    n33 -->  n2
    n34["N34 · DNI_OBLIGATORIO"]
    n34 -->  n2
    n35["N35 · URL · Fecha del último siniestro"]
    n35 -->  n2
    n36["N36 · URL · Ficha ampliada de cliente"]
    n36 -->  n2
    n37["N37 · URL · Forma de pago"]
    n37 -->  n2
    n38["N38 · URL · Consulta de póliza de Vida"]
    n38 -->  n2
    n39["N39 · URL · Consulta de póliza"]
    n39 -->  n2
    n40["N40 · URL · Plan de pagos"]
    n40 -->  n2
    n41["N41 · URL · Gesvida · detalle de póliza"]
    n41 -->  n2
    n42["N42 · URL · Gesvida · recibos"]
    n42 -->  n2
    n43["N43 · URL · Rutas de argumentos"]
    n43 -->  n2
    n44["N44 · URL · NSE guiado"]
    n44 -->  n2
    n45["N45 · URL · Gescomweb"]
    n45 -->  n2
    n46["N46 · URL · Gestión de competencias"]
    n46 -->  n2
    n47["N47 · URL · Localizador de oficinas"]
    n47 -->  n2
    n48["N48 · URL · NSE"]
    n48 -->  n2
```

![Grafo de SCA2 CMD Guardar Variable de Aplicación](img/89-bpm-sca2-cmd-guardar-variable-de-aplicacion.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio**<br>Start Node · `core.0` | — | — | → N3 (encadenada) | — | No verificado |
| **N2 Fin · constante actualizada**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N3 ¿Administrador SCA2?**<br>XOR · `core.4` | — | — | C1 → N4 · Condition: `a!isUserMemberOfGroup(pp!initiator, cons!SCA2_GRP_ADMINISTRADORES)`<br>→ N5 · D · No (encadenada) | — | No verificado |
| **N4 Validar valor y seleccionar constante**<br>XOR · `core.4` | — | — | C1 → N10 · Condition: `if(pv!codigo = "USAR_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C2 → N11 · Condition: `if(pv!codigo = "USAR_WEBAPI_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C3 → N12 · Condition: `if(pv!codigo = "HORA_CADUCIDAD_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C4 → N13 · Condition: `if(pv!codigo = "ZONA_HORARIA_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C5 → N14 · Condition: `if(pv!codigo = "CACHE_REFRESCO_BATCH", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C6 → N15 · Condition: `if(pv!codigo = "RECORTAR_FILA_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C7 → N16 · Condition: `if(pv!codigo = "USAR_TOKEN_CACHE_APICLIENTS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C8 → N17 · Condition: `if(pv!codigo = "USAR_PROPIETARIO_APPIAN", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C9 → N18 · Condition: `if(pv!codigo = "USAR_CATALOGOS_AURORA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C10 → N19 · Condition: `if(pv!codigo = "USAR_POLIZA_RENOVADA_UNICA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C11 → N20 · Condition: `if(pv!codigo = "USAR_GESTION_PRECARGADA_BUSCADOR", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C12 → N21 · Condition: `if(pv!codigo = "ESPERA_DECISION_INICIAL_SEGUNDOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C13 → N22 · Condition: `if(pv!codigo = "ESPERA_DECISION_SONDEO_SEGUNDOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C14 → N23 · Condition: `if(pv!codigo = "ESPERA_AGOTADA_SEGUNDOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C15 → N24 · Condition: `if(pv!codigo = "DIAS_CADUCIDAD_PROPIETARIO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C16 → N25 · Condition: `if(pv!codigo = "DIAS_CADUCIDAD_NO_PROPIETARIO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C17 → N26 · Condition: `if(pv!codigo = "DIAS_CADUCIDAD_POSPUESTA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C18 → N27 · Condition: `if(pv!codigo = "LIMITE_DOCUMENTO_BYTES", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C19 → N28 · Condition: `if(pv!codigo = "BATCH_NSE", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C20 → N29 · Condition: `if(pv!codigo = "BATCH_RESERVA_PRIMA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C21 → N30 · Condition: `if(pv!codigo = "REINTENTO_FIN_ACTIVO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C22 → N31 · Condition: `if(pv!codigo = "ESPERA_NSE_FINALIZAR_MAX_INTENTOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C23 → N32 · Condition: `if(pv!codigo = "USAR_OBSERVABILIDAD", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C24 → N33 · Condition: `if(pv!codigo = "FECHA_INICIO_DATOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C25 → N34 · Condition: `if(pv!codigo = "DNI_OBLIGATORIO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C26 → N35 · Condition: `if(pv!codigo = "FECHAULTIMOSINIESTRO_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C27 → N36 · Condition: `if(pv!codigo = "FICHAAMPLIADA_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C28 → N37 · Condition: `if(pv!codigo = "FORMAPAGO_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C29 → N38 · Condition: `if(pv!codigo = "NUMPOLIZAVIDA_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C30 → N39 · Condition: `if(pv!codigo = "NUMPOLIZA_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C31 → N40 · Condition: `if(pv!codigo = "PLANPAGO_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C32 → N41 · Condition: `if(pv!codigo = "TXT_LINK_GESVIDA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C33 → N42 · Condition: `if(pv!codigo = "TXT_LINK_GESVIDA_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C34 → N43 · Condition: `if(pv!codigo = "TXT_RUTAS_ARGUMENTOS_VAL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C35 → N44 · Condition: `if(pv!codigo = "TXT_URL_NSE_GUIADO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C36 → N45 · Condition: `if(pv!codigo = "TXT_URL_GESCOMWEB", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C37 → N46 · Condition: `if(pv!codigo = "TXT_URL_GESTIONCOMPETENCIAS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C38 → N47 · Condition: `if(pv!codigo = "TXT_URL_LOCALIZADOROFICINAS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>C39 → N48 · Condition: `if(pv!codigo = "TXT_URL_NSE", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false())`<br>→ N5 · D · Código o valor rechazado / sin cambio (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | C21 → N30 · Condition |
| **N5 Fin · sin escritura**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N10 USAR_CACHE_CABECERA**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f093-2064-8000-9d36-011c48011c48_5603399`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N11 USAR_WEBAPI_CACHE_CABECERA**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f093-2064-8000-9d36-011c48011c48_5607587`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N12 HORA_CADUCIDAD_CACHE_CABECERA**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f093-2064-8000-9d36-011c48011c48_5603405`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N13 ZONA_HORARIA_CACHE_CABECERA**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f09f-42ed-8000-9d42-011c48011c48_5654200`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N14 CACHE_REFRESCO_BATCH**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f093-2064-8000-9d36-011c48011c48_5605352`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N15 RECORTAR_FILA_CACHE_CABECERA**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f09f-42ed-8000-9d42-011c48011c48_5649228`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N16 USAR_TOKEN_CACHE_APICLIENTS**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f09f-42ed-8000-9d42-011c48011c48_5644228`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N17 USAR_PROPIETARIO_APPIAN**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f093-2064-8000-9d36-011c48011c48_5603472`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N18 USAR_CATALOGOS_AURORA**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f093-2064-8000-9d36-011c48011c48_5603869`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N19 USAR_POLIZA_RENOVADA_UNICA**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f09f-42ed-8000-9d42-011c48011c48_5644026`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N20 USAR_GESTION_PRECARGADA_BUSCADOR**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f09f-42ed-8000-9d42-011c48011c48_5644032`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N21 ESPERA_DECISION_INICIAL_SEGUNDOS**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f09f-42ed-8000-9d42-011c48011c48_5648797`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N22 ESPERA_DECISION_SONDEO_SEGUNDOS**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f09f-42ed-8000-9d42-011c48011c48_5648809`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N23 ESPERA_AGOTADA_SEGUNDOS**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f0a4-c27c-8000-9d46-011c48011c48_5664605`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N24 DIAS_CADUCIDAD_PROPIETARIO**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f093-2064-8000-9d36-011c48011c48_5603454`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N25 DIAS_CADUCIDAD_NO_PROPIETARIO**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f093-2064-8000-9d36-011c48011c48_5603464`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N26 DIAS_CADUCIDAD_POSPUESTA**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f0bf-3e32-8000-9d57-011c48011c48_5792824`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N27 LIMITE_DOCUMENTO_BYTES**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f0bf-3e32-8000-9d57-011c48011c48_5792820`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N28 BATCH_NSE**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f093-2064-8000-9d36-011c48011c48_5605022`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N29 BATCH_RESERVA_PRIMA**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f0bf-3e32-8000-9d57-011c48011c48_5787314`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N30 REINTENTO_FIN_ACTIVO**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f0bf-3e32-8000-9d57-011c48011c48_5787630`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N31 ESPERA_NSE_FINALIZAR_MAX_INTENTOS**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f0a4-c27c-8000-9d46-011c48011c48_5667193`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N32 USAR_OBSERVABILIDAD**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f09f-42ed-8000-9d42-011c48011c48_5650150`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N33 FECHA_INICIO_DATOS**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f0b4-5b71-8000-9d56-011c48011c48_5760034`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N34 DNI_OBLIGATORIO**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f0bf-3e32-8000-9d57-011c48011c48_5823017`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N35 URL · Fecha del último siniestro**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050275`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N36 URL · Ficha ampliada de cliente**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050281`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N37 URL · Forma de pago**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050317`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N38 URL · Consulta de póliza de Vida**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050551`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N39 URL · Consulta de póliza**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050557`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N40 URL · Plan de pagos**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050563`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N41 URL · Gesvida · detalle de póliza**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050701`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N42 URL · Gesvida · recibos**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050707`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N43 URL · Rutas de argumentos**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050743`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N44 URL · NSE guiado**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f09f-42ed-8000-9d42-011c48011c48_5650549`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N45 URL · Gescomweb**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050773`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N46 URL · Gestión de competencias**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050779`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N47 URL · Localizador de oficinas**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050797`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |
| **N48 URL · NSE**<br>Update Constant · `appian.system.smart-services.constant-update-2`<br>runAs `INITIATOR` | `Constant` `_a-0000f069-4f37-8000-9cc8-011c48011c48_20050803`<br>`NewValue` `rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor).valor`<br>`CreateNewVersion` `1` | `true()` → `pv!guardado` | → N2 (encadenada) | Llamadas: `SCA2_validarCambioVariableAplicacion` | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD Caducar TM {#sca2-cmd-caducar-tm}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c3-9868-8000-dc92-7f0000014e7a` / `3.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Despacho por el Job Type 209 según [81](81-caducidad-nocturna-transaction-manager-sca2.md); configuración efectiva y concurrencia no verificadas por MCP. Nótese la diferencia entre recibir la transacción y caducar: aun descartando una candidatura, el flujo puede completar la transacción TM. |
| runAs | `INITIATOR` × 2 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `idSolicitud` | Text | Parámetro obligatorio | No expuesto | Consumida por ¿Contexto TM válido?; usos: N3, N4, N6 |
| `transaction` | TM_Transaction | Parámetro obligatorio | No expuesto | Consumida por ¿Contexto TM válido?; usos: N3, N8 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio"])
    n1 -->  n3
    n2(["N2 · Fin"])
    n3{"N3 · ¿Contexto TM válido?"}
    %% N3 C1 → N4: and(a!isNotNullOrEmpty(pv!idSolicitud), a!isNotNullOrEmpty(pv!transaction.id))
    n3 -->|"C1 · Válido"| n4
    n3 -->|"D · Sin transacción"| n2
    n4{"N4 · ¿Sigue siendo candidata?"}
    %% N4 C1 → N5: a!isNotNullOrEmpty(rule!SCA2_caducidadTMCandidatas(fechaCursor: null(), idCursor: null(), idSolicitudes: {pv!idSolicitud}))
    n4 -->|"C1 · Candidata"| n5
    n4 -->|"D · No vigente"| n8
    n5{"N5 · ¿Ventana nocturna abierta?"}
    %% N5 C1 → N6: rule!SCA2_caducidadTMVentana(instante: now()).abierta
    n5 -->|"C1 · Abierta"| n6
    n5 -->|"D · Fuera de ventana"| n8
    n6["N6 · Caducar solicitud"]
    n6 -->  n8
    n8["N8 · Completar transacción TM"]
    n8 -->  n2
```

![Grafo de SCA2 CMD Caducar TM](img/89-bpm-sca2-cmd-caducar-tm.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio**<br>Start Node · `core.0` | — | — | → N3 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N3 ¿Contexto TM válido?**<br>XOR · `core.4` | — | — | C1 → N4 · Válido: `and(a!isNotNullOrEmpty(pv!idSolicitud), a!isNotNullOrEmpty(pv!transaction.id))`<br>→ N2 · D · Sin transacción | — | No verificado |
| **N4 ¿Sigue siendo candidata?**<br>XOR · `core.4` | — | — | C1 → N5 · Candidata: `a!isNotNullOrEmpty(rule!SCA2_caducidadTMCandidatas(fechaCursor: null(), idCursor: null(), idSolicitudes: {pv!idSolicitud}))`<br>→ N8 · D · No vigente | Llamadas: `SCA2_caducidadTMCandidatas`<br>R: `sca2_solicitud` | No verificado |
| **N5 ¿Ventana nocturna abierta?**<br>XOR · `core.4` | — | — | C1 → N6 · Abierta: `rule!SCA2_caducidadTMVentana(instante: now()).abierta`<br>→ N8 · D · Fuera de ventana | Llamadas: `SCA2_caducidadTMVentana` | No verificado |
| **N6 Caducar solicitud**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`idSolicitud` `pv!idSolicitud`<br>`idTarea`<br>`pmUUID` `0000f06f-4f07-8000-670d-7f0000014e7a`<br>`isAsynchronous` `0`<br>`isTransparent` `1`<br>`inheritSecurity` `0`<br>`chainsInto` `0` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N8 | — | No verificado |
| **N8 Completar transacción TM**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`transaction` `pv!transaction`<br>`pmUUID` `0002e398-aab5-8000-855d-014d98014d98`<br>`isAsynchronous` `0`<br>`isTransparent` `1`<br>`inheritSecurity` `0`<br>`chainsInto` `0` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N2 | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD Encolar Caducidad TM {#sca2-cmd-encolar-caducidad-tm}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c3-9a3e-8000-dc95-7f0000014e7a` / `6.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | SCA2 CMD BarridoCaducidad N9 (síncrono) |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | SCA2 CMD BarridoCaducidad (Nodo > "Encolar candidatas en Transaction Manager" > Entrada de nodo > "pmID") |
| Timer / TM / API | El productor encola; el consumidor no se inicia como arista de subprocess directa. La configuración efectiva del Job Type no se deduce de las constantes. |
| runAs | `INITIATOR` × 5 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `idSolicitudes` | Text [lista] | Parámetro opcional | No expuesto | Consumida por Seleccionar página de candidatas; usos: N7 |
| `idJobType` | Number (Integer) | Variable | No expuesto | Consumida por ¿Job Type disponible?; usos: N4, N5; Asignada por Resolver Job Type SCA2; destinos: N3 |
| `ultimaTransaccion` | Number (Integer) | Variable | No expuesto | Consumida por Leer pendientes y en curso; usos: N5; Asignada por Leer pendientes y en curso; destinos: N5 |
| `leerMasActivas` | Boolean | Variable | No expuesto | Consumida por ¿Más transacciones activas?; usos: N6; Asignada por Leer pendientes y en curso; destinos: N5 |
| `idsReservados` | Text [lista] | Variable | No expuesto | Consumida por Leer pendientes y en curso; usos: N5, N7, N10; Asignada por Leer pendientes y en curso; destinos: N5, N10 |
| `fechaCursor` | Date and Time | Variable | No expuesto | Consumida por Seleccionar página de candidatas; usos: N7; Asignada por Seleccionar página de candidatas; destinos: N7 |
| `idCursor` | Number (Integer) | Variable | No expuesto | Consumida por Seleccionar página de candidatas; usos: N7; Asignada por Seleccionar página de candidatas; destinos: N7 |
| `leerMasCandidatas` | Boolean | Variable | No expuesto | Consumida por ¿Más páginas tras encolar?; usos: N11, N12; Asignada por Seleccionar página de candidatas; destinos: N7 |
| `idsNuevos` | Text [lista] | Variable | No expuesto | Consumida por ¿Quedan candidatas sin transacción?; usos: N8, N9, N10; Asignada por Seleccionar página de candidatas; destinos: N7 |
| `totalEncoladas` | Number (Integer) | Variable | No expuesto | Consumida por Registrar identificadores encolados; usos: N10; Asignada por Resolver Job Type SCA2; destinos: N3, N10 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio"])
    n1 -->  n3
    n2(["N2 · Fin"])
    n3["N3 · Resolver Job Type SCA2"]
    n3 -->  n4
    n4{"N4 · ¿Job Type disponible?"}
    %% N4 C1 → N5: a!isNotNullOrEmpty(pv!idJobType)
    n4 -->|"C1 · Encontrado · a!isNotNullOrEmpty(pv!idJobType)"| n5
    n4 -->|"D · No encontrado"| n2
    n5["N5 · Leer pendientes y en curso"]
    n5 -->  n6
    n6{"N6 · ¿Más transacciones activas?"}
    %% N6 C1 → N5: pv!leerMasActivas
    n6 -->|"C1 · Otra página · pv!leerMasActivas"| n5
    n6 -->|"D · Continuar"| n7
    n7["N7 · Seleccionar página de candidatas"]
    n7 -->  n8
    n8{"N8 · ¿Quedan candidatas sin transacción?"}
    %% N8 C1 → N9: a!isNotNullOrEmpty(pv!idsNuevos)
    n8 -->|"C1 · Encolar · a!isNotNullOrEmpty(pv!idsNuevos)"| n9
    n8 -->|"D · Omitir página"| n12
    n9["N9 · Encolar página en TM"]
    n9 -->  n10
    n10["N10 · Registrar identificadores encolados"]
    n10 -->  n11
    n11{"N11 · ¿Más páginas tras encolar?"}
    %% N11 C1 → N7: pv!leerMasCandidatas
    n11 -->|"C1 · Otra página · pv!leerMasCandidatas"| n7
    n11 -->|"D · Fin de selección"| n2
    n12{"N12 · ¿Más páginas tras omitir duplicados?"}
    %% N12 C1 → N7: pv!leerMasCandidatas
    n12 -->|"C1 · Otra página · pv!leerMasCandidatas"| n7
    n12 -->|"D · Fin de selección"| n2
```

![Grafo de SCA2 CMD Encolar Caducidad TM](img/89-bpm-sca2-cmd-encolar-caducidad-tm.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio**<br>Start Node · `core.0` | — | — | → N3 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N3 Resolver Job Type SCA2**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `index(rule!TM_getJobTypeByModelUuids(modelUuids: {"0001f0c3-9868-8000-dc92-7f0000014e7a"}).identifiers, 1, null())` → `idJobType`<br>`0` → `totalEncoladas` | → N4 | Llamadas: `TM_getJobTypeByModelUuids`<br>Expansión no verificada: `TM_getJobTypeByModelUuids` | No verificado |
| **N4 ¿Job Type disponible?**<br>XOR · `core.4` | — | — | C1 → N5 · Encontrado: `a!isNotNullOrEmpty(pv!idJobType)`<br>→ N2 · D · No encontrado | — | No verificado |
| **N5 Leer pendientes y en curso**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | `activas` `a!queryEntity( entity: cons!TM_DSE_TRANSACTION_WITH_STATUS, query: a!query( selection: a!querySelection(columns: { a!queryColumn(field: "id"), a!queryColumn(field: "contextJson") }), logicalExpression: a!queryLogicalExpression( operator: "AND", filters: { a!queryFilter(field: "jobTypeId", operator: "=", value: pv!idJobType), a!queryFilter(field: "statusId", operator: "in", value: {cons!TM_STATUS_QUEUED, cons!TM_STATUS_RUNNING}), a!queryFilter(field: "id", operator: ">", value: a!defaultValue(pv!ultimaTransaccion, 0)) } ), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 500, sort: a!sortInfo(field: "id", ascending: true)) ), fetchTotalCount: false ).data` | `union( cast(typeof({"x", "y"}), pv!idsReservados), cast(typeof({"x", "y"}), reject(fn!isnull, a!forEach(items: ac!activas, expression: index(a!fromJson(index(fv!item, "contextJson", "{}")), "idSolicitud", null())))) )` → `idsReservados`<br>`index(reverse(a!forEach(items: ac!activas, expression: index(fv!item, "id", null()))), 1, pv!ultimaTransaccion)` → `ultimaTransaccion`<br>`count(a!forEach(items: ac!activas, expression: 1)) = 500` → `leerMasActivas` | → N6 | — | No verificado |
| **N6 ¿Más transacciones activas?**<br>XOR · `core.4` | — | — | C1 → N5 · Otra página: `pv!leerMasActivas`<br>→ N7 · D · Continuar | — | No verificado |
| **N7 Seleccionar página de candidatas**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | `filas` `rule!SCA2_caducidadTMCandidatas(fechaCursor: pv!fechaCursor, idCursor: pv!idCursor, idSolicitudes: pv!idSolicitudes)` | `index(reverse(a!forEach(items: ac!filas, expression: index(fv!item, 'RT:SCA2 Solicitud.caducidadTarea', null()))), 1, pv!fechaCursor)` → `fechaCursor`<br>`index(reverse(a!forEach(items: ac!filas, expression: index(fv!item, 'RT:SCA2 Solicitud.id', null()))), 1, pv!idCursor)` → `idCursor`<br>`count(a!forEach(items: ac!filas, expression: 1)) = 100` → `leerMasCandidatas`<br>`a!localVariables( local!ids: cast(typeof({"x", "y"}), reject(fn!isnull, a!forEach(items: ac!filas, expression: index(fv!item, 'RT:SCA2 Solicitud.idSolicitud', null())))), if( a!isNullOrEmpty(local!ids), {}, difference(union(local!ids, local!ids), cast(typeof({"x", "y"}), pv!idsReservados)) ) )` → `idsNuevos` | → N8 | Llamadas: `SCA2_caducidadTMCandidatas`<br>R: `sca2_solicitud` | No verificado |
| **N8 ¿Quedan candidatas sin transacción?**<br>XOR · `core.4` | — | — | C1 → N9 · Encolar: `a!isNotNullOrEmpty(pv!idsNuevos)`<br>→ N12 · D · Omitir página | — | No verificado |
| **N9 Encolar página en TM**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`transactions` `a!forEach(items: pv!idsNuevos, expression: 'type!{urn:com:appian:types:TM}TM_QueueTransaction'(modelUuid: "0001f0c3-9868-8000-dc92-7f0000014e7a", context: a!map(idSolicitud: fv!item), scheduled: null()))`<br>`pmUUID` `0002e3ab-560e-8000-855d-014d98014d98`<br>`isAsynchronous` `0`<br>`isTransparent` `1`<br>`inheritSecurity` `0`<br>`chainsInto` `0` | `subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N10 | — | No verificado |
| **N10 Registrar identificadores encolados**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `union(pv!idsReservados, pv!idsNuevos)` → `idsReservados`<br>`pv!totalEncoladas + count(pv!idsNuevos)` → `totalEncoladas` | → N11 | — | No verificado |
| **N11 ¿Más páginas tras encolar?**<br>XOR · `core.4` | — | — | C1 → N7 · Otra página: `pv!leerMasCandidatas`<br>→ N2 · D · Fin de selección | — | No verificado |
| **N12 ¿Más páginas tras omitir duplicados?**<br>XOR · `core.4` | — | — | C1 → N7 · Otra página: `pv!leerMasCandidatas`<br>→ N2 · D · Fin de selección | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 CMD GuardarEjecucionArgumentos {#sca2-cmd-guardarejecucionargumentos}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c3-a2d2-8000-dc9c-7f0000014e7a` / `3.0` |
| Constante(s) | `SCA2_PM_CMD_GUARDAR_EJECUCION_ARGUMENTOS` |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | `SCA2_ContraAnulacionOpciones` |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `INITIATOR` × 3 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `obligatorios` | Map [lista] | Parámetro opcional | No expuesto | Consumida por ¿Hay obligatorios?; usos: N3, N4, N6 |
| `opcionales` | Map [lista] | Parámetro opcional | No expuesto | Consumida por ¿Hay no obligatorios?; usos: N5, N7, N8 |
| `resultados` | Map [lista] | Variable | No expuesto | Consumida por Ejecutar obligatorios; usos: N4, N6, N7, N8; Asignada por Ejecutar obligatorios; destinos: N4, N7, N8 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio"])
    n1 -->  n3
    n2(["N2 · Fin"])
    n3{"N3 · ¿Hay obligatorios?"}
    %% N3 C1 → N4: a!isNotNullOrEmpty(pv!obligatorios)
    n3 -->|"C1 · Sí · a!isNotNullOrEmpty(pv!obligatorios)"| n4
    n3 -->|"D · No"| n5
    n4["N4 · Ejecutar obligatorios"]
    n4 -->  n5
    n5{"N5 · ¿Hay no obligatorios?"}
    %% N5 C1 → N6: a!isNotNullOrEmpty(pv!opcionales)
    n5 -->|"C1 · Sí · a!isNotNullOrEmpty(pv!opcionales)"| n6
    n5 -->|"D · No"| n2
    n6{"N6 · ¿Se grabaron todos los obligatorios seleccionados?"}
    %% N6 C1 → N7: count(pv!obligatorios) = count(wherecontains(true, toboolean(index(pv!resultados, "guardado", {}))))
    n6 -->|"C1 · Sí"| n7
    n6 -->|"D · No"| n8
    n7["N7 · Ejecutar no obligatorios"]
    n7 -->  n2
    n8["N8 · Marcar no obligatorios omitidos"]
    n8 -->  n2
```

![Grafo de SCA2 CMD GuardarEjecucionArgumentos](img/89-bpm-sca2-cmd-guardarejecucionargumentos.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio**<br>Start Node · `core.0` | — | — | → N3 (encadenada) | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N3 ¿Hay obligatorios?**<br>XOR · `core.4` | — | — | C1 → N4 · Sí: `a!isNotNullOrEmpty(pv!obligatorios)`<br>→ N5 · D · No (encadenada) | — | No verificado |
| **N4 Ejecutar obligatorios**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `append(pv!resultados, rule!SCA2_ejecutarArgumentoNegativo(argumento: index(pv!obligatorios, tp!instanceindex, null)))` → `resultados` | → N5 (encadenada)<br>MNI: `{"instances":"PROCESS_VARIABLE_ITEM_COUNT","value":"obligatorios","onlyNewItems":false,"parallel":false,"continueOn":"EACH_INSTANCE","allowBatching":false}` | Llamadas: `SCA2_ejecutarArgumentoNegativo`<br>Integraciones: `SCA2_guardarEjecuArgIntegracion` | No verificado |
| **N5 ¿Hay no obligatorios?**<br>XOR · `core.4` | — | — | C1 → N6 · Sí: `a!isNotNullOrEmpty(pv!opcionales)`<br>→ N2 · D · No (encadenada) | — | No verificado |
| **N6 ¿Se grabaron todos los obligatorios seleccionados?**<br>XOR · `core.4` | — | — | C1 → N7 · Sí: `count(pv!obligatorios) = count(wherecontains(true, toboolean(index(pv!resultados, "guardado", {}))))`<br>→ N8 · D · No (encadenada) | — | No verificado |
| **N7 Ejecutar no obligatorios**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `append(pv!resultados, rule!SCA2_ejecutarArgumentoNegativo(argumento: index(pv!opcionales, tp!instanceindex, null)))` → `resultados` | → N2 (encadenada)<br>MNI: `{"instances":"PROCESS_VARIABLE_ITEM_COUNT","value":"opcionales","onlyNewItems":false,"parallel":false,"continueOn":"EACH_INSTANCE","allowBatching":false}` | Llamadas: `SCA2_ejecutarArgumentoNegativo`<br>Integraciones: `SCA2_guardarEjecuArgIntegracion` | No verificado |
| **N8 Marcar no obligatorios omitidos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `append(pv!resultados, a!forEach(items: pv!opcionales, expression: a!map(indice: index(fv!item, "indice", null), codigo: null, guardado: false, omitido: true)))` → `resultados` | → N2 (encadenada) | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## SCA2 SUB Mecanizar Espera y Gestión ANL {#sca2-sub-mecanizar-espera-y-gestion-anl}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c4-c656-8000-dcf9-7f0000014e7a` / `2.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | SCA2 CMD Mecanizar Designer Candidato IN (Nodo > "Esperar ANL y actualizar mecanización" > Entrada de nodo > "pmID") |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 9, `INITIATOR` × 2 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `err` | Any Type | Parámetro opcional | No expuesto | Asignada por Actualizar Mecanización; destinos: N305 |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Consultar ANL; usos: N303, N306, N308, N309, N344 |
| `idTarea` | Text | Parámetro opcional | No expuesto | Consumida por Write Mecanización OK; usos: N306 |
| `nodoError` | Text | Parámetro opcional | No expuesto | Consumida por Write Mecanización OK; usos: N306; Asignada por Actualizar Mecanización; destinos: N305, N306, N312, N315 |
| `sol` | Map | Parámetro opcional | No expuesto | Consumida por Write Mecanización OK; usos: N306, N308, N309; Asignada por Preparar actualización; destinos: N308 |
| `success` | Boolean | Parámetro opcional | No expuesto | Consumida por ¿Actualizar mecanización OK?; usos: N310; Asignada por Actualizar Mecanización; destinos: N305 |
| `resultBody` | Any Type | Parámetro opcional | No expuesto | Consumida por Error actualización mecanización; usos: N315; Asignada por Actualizar Mecanización; destinos: N305 |
| `wrErr` | Boolean | Parámetro opcional | No expuesto | Consumida por ¿Write mecanización fail?; usos: N313; Asignada por Write Mecanización OK; destinos: N306 |
| `wrErrMsg` | Text | Parámetro opcional | No expuesto | Asignada por Write Mecanización OK; destinos: N306, N312, N315 |
| `wrCodigo` | Text | Parámetro opcional | No expuesto | Consumida por Write Mecanización OK; usos: N306; Asignada por Write Mecanización OK; destinos: N306, N312, N315 |
| `wrNodo` | Text | Parámetro opcional | No expuesto | Consumida por Write Mecanización OK; usos: N306; Asignada por Write Mecanización OK; destinos: N306, N312, N315 |
| `observaciones` | Text | Parámetro opcional | No expuesto | Consumida por Preparar actualización; usos: N308 |
| `desbloqueoAnulacion` | Text | Parámetro opcional | No expuesto | Consumida por ¿ANL desbloqueada?; usos: N304; Asignada por Consultar ANL; destinos: N303 |
| `estadoAnl` | Text | Parámetro opcional | No expuesto | Consumida por ¿ANL desbloqueada?; usos: N304; Asignada por Consultar ANL; destinos: N303 |
| `contadorAnl` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Consultar ANL; usos: N303; Asignada por Consultar ANL; destinos: N303 |
| `polizaVigente` | Text | Parámetro opcional | No expuesto | Consumida por Construir consulta mecanización; usos: N309; Asignada por Preparar actualización; destinos: N308 |
| `numSituacion` | Text | Parámetro opcional | No expuesto | Consumida por Construir consulta mecanización; usos: N309; Asignada por Preparar actualización; destinos: N308 |
| `centroEmisor` | Text | Parámetro opcional | No expuesto | Consumida por Construir consulta mecanización; usos: N309; Asignada por Preparar actualización; destinos: N308 |
| `consultaMecanizacion` | Map | Parámetro opcional | No expuesto | Consumida por Actualizar Mecanización; usos: N305; Asignada por Construir consulta mecanización; destinos: N309 |
| `contadorActualizar` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por ¿Actualizar mecanización OK?; usos: N310, N311; Asignada por Preparar actualización; destinos: N308, N311 |
| `concluidaAnl` | Boolean | Parámetro opcional | No expuesto | Consumida por ¿ANL desbloqueada?; usos: N304; Asignada por Consultar ANL; destinos: N303 |
| `contadorRespuestaAnl` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Consultar ANL; usos: N303, N304; Asignada por Consultar ANL; destinos: N303 |
| `guardarAutorizacion` | Text | Parámetro opcional | No expuesto | Asignada por Preparar actualización; destinos: N308 |
| `llamadaInicio` | Date and Time | Parámetro opcional | No expuesto | Consumida por Registrar llamada Actualizar Mecanización; usos: N344; Asignada por Actualizar Mecanización; destinos: N305 |
| `llamadaFin` | Date and Time | Parámetro opcional | No expuesto | Consumida por Registrar llamada Actualizar Mecanización; usos: N344; Asignada por Actualizar Mecanización; destinos: N305 |
| `llamadaOk` | Boolean | Parámetro opcional | No expuesto | Consumida por Registrar llamada Actualizar Mecanización; usos: N344; Asignada por Actualizar Mecanización; destinos: N305 |
| `llamadaHttp` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Registrar llamada Actualizar Mecanización; usos: N344; Asignada por Actualizar Mecanización; destinos: N305 |
| `llamadaMsg` | Text | Parámetro opcional | No expuesto | Consumida por Registrar llamada Actualizar Mecanización; usos: N344; Asignada por Actualizar Mecanización; destinos: N305 |
| `llamadaWrErr` | Boolean | Parámetro opcional | No expuesto | Asignada por Registrar llamada Actualizar Mecanización; destinos: N344 |
| `idProcesoPadre` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Write Mecanización OK; usos: N306, N344 |
| `iniciadorProcesoPadre` | User | Parámetro opcional | No expuesto | Consumida por Write Mecanización OK; usos: N306 |
| `inicioProcesoPadre` | Date and Time | Parámetro opcional | No expuesto | Consumida por Write Mecanización OK; usos: N306 |
| `destinoBloque` | Text | Parámetro opcional | No expuesto | Asignada por Devolver: error; destinos: N9010, N9011 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio"])
    n1 -->  n302
    n2(["N2 · Fin"])
    n302["N302 · Esperar ANL"]
    n302 -->  n303
    n303["N303 · Consultar ANL"]
    n303 -->  n304
    n304{"N304 · ¿ANL desbloqueada?"}
    %% N304 C1 → N308: and( or(a!isNotNullOrEmpty(pv!desbloqueoAnulacion), a!isNotNullOrEmpty(pv!estadoAnl)), a!defaultValue(pv!concluidaAnl, false) = true )
    n304 -->|"C1 · Sí (concluida)"| n308
    %% N304 C2 → N308: and( a!isNotNullOrEmpty(pv!estadoAnl), tostring(pv!estadoAnl) <> "1" )
    n304 -->|"C2 · Rechazada"| n308
    %% N304 C3 → N302: a!defaultValue(pv!contadorRespuestaAnl, 0) < 288
    n304 -->|"C3 · Reintentar"| n302
    n304 -->|"D · Por defecto"| n312
    n305["N305 · Actualizar Mecanización"]
    n305 -->  n344
    n306["N306 · Write Mecanización OK"]
    n306 -->  n313
    n308["N308 · Preparar actualización"]
    n308 -->  n309
    n309["N309 · Construir consulta mecanización"]
    n309 -->  n305
    n310{"N310 · ¿Actualizar mecanización OK?"}
    %% N310 C1 → N306: a!defaultValue(pv!success, false)
    n310 -->|"C1 · Sí · a!defaultValue(pv!success, false)"| n306
    %% N310 C2 → N311: a!defaultValue(pv!contadorActualizar, 0) < 3
    n310 -->|"C2 · Reintentar · a!defaultValue(pv!contadorActualizar, 0) #60; 3"| n311
    n310 -->|"D · Por defecto"| n315
    n311["N311 · Reintentar actualización"]
    n311 -->  n305
    n312["N312 · Error timeout ANL"]
    n312 -->  n9010
    n313{"N313 · ¿Write mecanización fail?"}
    %% N313 C1 → N9010: a!defaultValue(pv!wrErr, false)
    n313 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n9010
    n313 -->|"D · Por defecto"| n9011
    n315["N315 · Error actualización mecanización"]
    n315 -->  n9010
    n344["N344 · Registrar llamada Actualizar Mecanización"]
    n344 -->  n310
    n9010["N9010 · Devolver: error"]
    n9010 -->  n2
    n9011["N9011 · Devolver: revisar nivel"]
    n9011 -->  n2
```

![Grafo de SCA2 SUB Mecanizar Espera y Gestión ANL](img/89-bpm-sca2-sub-mecanizar-espera-y-gestion-anl.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio**<br>Start Node · `core.0` | — | — | → N302 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N302 Esperar ANL**<br>Intermediate Consuming Event · `event.timer` | `delayFor` `5`<br>`delayUnit` `MINUTES` | — | → N303 (encadenada, override asignación) | — | No verificado |
| **N303 Consultar ANL**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `index(index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null), 'RT:ANL Anulacion.DESBLOQUEO_ANULACION', null)` → `desbloqueoAnulacion`<br>`index(index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null), 'RT:ANL Anulacion.ESTADO', null)` → `estadoAnl`<br>`a!defaultValue(pv!contadorAnl, 0) + 1` → `contadorAnl`<br>`a!defaultValue(index(index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null), 'RT:ANL Anulacion.CONCLUIDA', null), false)` → `concluidaAnl`<br>`a!localVariables( local!anl: index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null), if( or(a!isNotNullOrEmpty(index(local!anl, 'RT:ANL Anulacion.ESTADO', null)), a!isNotNullOrEmpty(index(local!anl, 'RT:ANL Anulacion.DESBLOQUEO_ANULACION', null))), a!defaultValue(pv!contadorRespuestaAnl, 0) + 1, 0 ) )` → `contadorRespuestaAnl` | → N304 | Llamadas: `ANL_getAnulacionByFilter_qr`<br>Expansión no verificada: `ANL_getAnulacionByFilter_qr` | No verificado |
| **N304 ¿ANL desbloqueada?**<br>XOR · `core.4` | — | — | C1 → N308 · Sí (concluida): `and( or(a!isNotNullOrEmpty(pv!desbloqueoAnulacion), a!isNotNullOrEmpty(pv!estadoAnl)), a!defaultValue(pv!concluidaAnl, false) = true )`<br>C2 → N308 · Rechazada: `and( a!isNotNullOrEmpty(pv!estadoAnl), tostring(pv!estadoAnl) <> "1" )`<br>C3 → N302 · Reintentar: `a!defaultValue(pv!contadorRespuestaAnl, 0) < 288`<br>→ N312 · D · Por defecto | — | No verificado |
| **N305 Actualizar Mecanización**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `8e4d4641-0604-4d23-95d6-41cec62fc1f1`<br>`endpoint` `=cons!SCAC_TXT_CORE7_ENDPOINT`<br>`consulta` `=pv!consultaMecanizacion`<br>`inicioLlamada` `=now()` | `Success` → `success`<br>`Result` (sin destino expuesto)<br>`Error` → `err`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Success` → `success`<br>`ac!Result.body` → `resultBody`<br>`"Actualizar Mecanización"` → `nodoError`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N344 | Integraciones: `SCA2_actualizarMecanizacionIntegracion` | `Success` → `success`<br>`Error` → `err`<br>`ac!Success` → `success`<br>`"Actualizar Mecanización"` → `nodoError` |
| **N306 Write Mecanización OK**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={ 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.mecanizacionRealizada': true, 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pv!iniciadorProcesoPadre), if(a!isNotNullOrEmpty(pv!idTarea), 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "FINALIZADA", 'RT:SCA2 Tarea.fechaCierre': now()), {}), a!forEach(items: index(a!queryRecordType(recordType: 'RT:SCA2 Tarea', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'RT:SCA2 Tarea.idSolicitud', operator:"=", value: pv!idSolicitud), a!queryFilter(field:'RT:SCA2 Tarea.tipo', operator:"in", value:{"VERTI","MECANIZAR"}), a!queryFilter(field:'RT:SCA2 Tarea.estado', operator:"=", value:"PENDIENTE"), a!queryFilter(field:'RT:SCA2 Tarea.id', operator:"<>", value: a!defaultValue(tointeger(pv!idTarea), -1))}), fields: {'RT:SCA2 Tarea.id'}, pagingInfo: a!pagingInfo(startIndex:1, batchSize:10), fetchTotalCount:false),"data",{}), expression: 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': fv!item['RT:SCA2 Tarea.id'], 'RT:SCA2 Tarea.estado': "FINALIZADA", 'RT:SCA2 Tarea.fechaCierre': now())), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pv!inicioProcesoPadre), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "MECANIZACION_OK", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pv!idProcesoPadre, 'RT:SCA2 Transicion.usuario': pv!iniciadorProcesoPadre, 'RT:SCA2 Transicion.fecha': now()) , rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud) }`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Actualizar Mecanización", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Actualizar Mecanización", pv!nodoError)` → `nodoError`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "MECANIZACION_UPDATE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N313 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`, `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`, `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Actualizar Mecanización", pv!nodoError)` → `nodoError` |
| **N308 Preparar actualización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol`<br>`rule!SCA2_polizaVigente(numPoliza: index(index(index(pv!sol,"datosCompletosSolicitud",null),"datosBasicosSolicitud",null),"numpoliza",null))` → `polizaVigente`<br>`index(rule!SCA2_obtenerAnulacion(idSolicitud: pv!idSolicitud), 'RT:ANL Anulacion.NUMERO_SUPLEMENTO', null)` → `numSituacion`<br>`index(index(rule!SCA2_consultarEquipos(codNuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null)), "MSSConsultarEquipos", null), "centro_emisor", null)` → `centroEmisor`<br>`1` → `contadorActualizar`<br>`a!localVariables( local!s: rule!SCA2_cargarSolicitud(pv!idSolicitud), local!polizaVigente: rule!SCA2_polizaVigente(numPoliza: index(index(index(local!s, "datosCompletosSolicitud", null), "datosBasicosSolicitud", null), "numpoliza", null)), local!dp: index(local!s, "datosPerfilesPca", null), if( and( tostring(a!defaultValue(index(index(local!s, "estado", null), "origenPoliza", null), "")) = "wAutemis", or(tostring(a!defaultValue(pv!observaciones, "")) = "00000005", tostring(a!defaultValue(pv!observaciones, "")) = "00000006") ), tostring(index(rule!SCA2_guardarAutorizacion(mseGuardarAutorizacionDTO: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mSEGuardarAutorizacionDTO'( codSolicitud: pv!idSolicitud, codPca: "", descPca: "", mcaAutorizada: if(local!polizaVigente = "A", "S", "N"), nivelIntervencion: a!defaultValue(index(index(local!s, "estado", null), "nivelIntervencion", null), 1), numSgo: "", fecAnulAutorizada: text(now(), "dd/MM/yyyy HH:mm:ss"), infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'( codCiaUsuario: index(local!dp, "codcompania", null), nuuma: index(local!dp, "nuuma", null), codPerfil: index(local!dp, "codperfil", null), codSubPerfil: index(local!dp, "codsubperfil", null) ), codEstado: if(local!polizaVigente = "A", "2", "3"), codGestion: "", tipoAutorizacion: "" )), "result", null)), "NO_APLICA" ) )` → `guardarAutorizacion` | → N309 | Llamadas: `SCA2_cargarSolicitud`, `SCA2_consultarEquipos`, `SCA2_guardarAutorizacion`, `SCA2_obtenerAnulacion`, `SCA2_polizaVigente`<br>Integraciones: `SCA2_consultarEquiposIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_consultarPolizasIntegracion`, `SCA2_guardarAutorizacionIntegracion`, `SCA2_consultarPolizaVidaRiesgoIntegracion`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N309 Construir consulta mecanización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_construirConsultaActualizarMecanizacion(idSolicitud: pv!idSolicitud, polizaVigente: pv!polizaVigente, numSituacion: pv!numSituacion, centroEmisor: pv!centroEmisor, nuuma: index(index(pv!sol,"datosPerfilesPca",null),"nuuma",null), codPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codperfil",null), codSubPerfil: index(index(pv!sol,"datosPerfilesPca",null),"codsubperfil",null), codCompania: index(index(pv!sol,"datosPerfilesPca",null),"codcompania",null))` → `consultaMecanizacion` | → N305 | Llamadas: `SCA2_construirConsultaActualizarMecanizacion` | No verificado |
| **N310 ¿Actualizar mecanización OK?**<br>XOR · `core.4` | — | — | C1 → N306 · Sí: `a!defaultValue(pv!success, false)`<br>C2 → N311 · Reintentar: `a!defaultValue(pv!contadorActualizar, 0) < 3`<br>→ N315 · D · Por defecto | — | No verificado |
| **N311 Reintentar actualización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `a!defaultValue(pv!contadorActualizar, 0) + 1` → `contadorActualizar` | → N305 | — | No verificado |
| **N312 Error timeout ANL**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Esperar ANL"` → `wrNodo`<br>`"Esperar ANL"` → `nodoError`<br>`"ANL_TIMEOUT"` → `wrCodigo`<br>`"ANL no ha concluido el ciclo (Central/NEW/SGO) en 24 h desde la respuesta de autorización/rechazo"` → `wrErrMsg` | → N9010 | — | `"Esperar ANL"` → `nodoError` |
| **N313 ¿Write mecanización fail?**<br>XOR · `core.4` | — | — | C1 → N9010 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N9011 · D · Por defecto | — | No verificado |
| **N315 Error actualización mecanización**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Actualizar Mecanización"` → `wrNodo`<br>`"Actualizar Mecanización"` → `nodoError`<br>`"MECANIZACION_UPDATE_FAIL"` → `wrCodigo`<br>`if(a!isNotNullOrEmpty(pv!resultBody), tostring(pv!resultBody), "La integración de mecanización falló tras 3 intentos.")` → `wrErrMsg` | → N9010 | — | `"Actualizar Mecanización"` → `nodoError` |
| **N344 Registrar llamada Actualizar Mecanización**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD Mecanizar", 'RT:SCA2 Llamada Servicio.nodo': "Actualizar Mecanización", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_actualizarMecanizacionIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pv!idProcesoPadre, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N310 | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N9010 Devolver: error**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR"` → `destinoBloque` | → N2 | — | No verificado |
| **N9011 Devolver: revisar nivel**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"REVISAR_NIVEL"` → `destinoBloque` | → N2 | — | No verificado |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N306 · Write Mecanización OK | `SCA2 Tarea.estado = "FINALIZADA"`<br>`SCA2 Tarea.estado = "FINALIZADA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "MECANIZACION_OK"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "MECANIZACION_UPDATE_FAIL", pv!wrCodigo)` |
| N312 · Error timeout ANL | `wrCodigo ← "ANL_TIMEOUT"` |
| N315 · Error actualización mecanización | `wrCodigo ← "MECANIZACION_UPDATE_FAIL"` |
| N344 · Registrar llamada Actualizar Mecanización | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |

## SCA2 CMD CompletarAccion Designer Candid {#sca2-cmd-completaraccion-designer-candid}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `002ef0c1-8dfb-8000-dc22-7f0000014e7a` / `3.0` |
| Constante(s) | `SCA2_PM_INBOX38_COMPLETAR_PRUEBA` |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | `SCA2_INBOX38_AccionesAdministrativasPrueba` |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 9, `INITIATOR` × 4 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Start finalizar; usos: N8, N10, N12, N7, N9, N11, N4, N3, N199, N330, N340, N8002 |
| `idTarea` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Write AUTORIZACION; usos: N9, N11, N5, N4, N199, N330, N8002 |
| `resultado` | Any Type | Parámetro opcional | No expuesto | Consumida por Start finalizar; usos: N8, N11, N6, N5, N13, N14, N199, N200, N330, N340; Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `sol` | Map | Variable | No expuesto | Consumida por Guardar estado pendiente de finalizar; usos: N7, N9, N11, N5, N330, N340, N8002 |
| `wrErr` | Boolean | Variable | No expuesto | Consumida por Registrar error; usos: N199, N200, N202, N204, N206, N208, N341; Asignada por Guardar estado pendiente de finalizar; destinos: N7, N9, N11, N5, N14, N330, N340, N8002 |
| `wrErrMsg` | Text | Variable | No expuesto | Consumida por Registrar error; usos: N199; Asignada por Guardar estado pendiente de finalizar; destinos: N7, N9, N11, N5, N14, N330, N340, N8002 |
| `wrCodigo` | Text | Variable | No expuesto | Consumida por Write AUTORIZACION; usos: N9, N11, N5, N14, N199, N330, N340; Asignada por Write AUTORIZACION; destinos: N9, N11, N5, N14, N330, N340, N8002 |
| `wrNodo` | Text | Variable | No expuesto | Consumida por Write AUTORIZACION; usos: N9, N11, N5, N14, N199, N330, N340; Asignada por Write AUTORIZACION; destinos: N9, N11, N5, N14, N330, N340, N8002 |
| `docsResult` | Any Type | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `caSuccess` | Boolean | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `caErr` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199; Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `caBody` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199; Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `relanzado` | Boolean | Parámetro opcional | No expuesto | Consumida por ¿Ya ejecutado?; usos: N4, N13, N330 |
| `autRes` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199; Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `fsSuccess` | Boolean | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `fsErr` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199; Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `fsBody` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199; Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `imprRes` | Any Type | Variable | No expuesto | Consumida por Registrar error; usos: N199; Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `llamadaInicio` | Date and Time | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `llamadaFin` | Date and Time | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `llamadaOk` | Boolean | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `llamadaHttp` | Number (Integer) | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `llamadaMsg` | Text | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `llamadaWrErr` | Boolean | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `ejArgErr` | Boolean | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `ejArgErrMsg` | Text | Variable | No expuesto | Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |
| `resultadoBloque1` | Text | Variable | No expuesto | Consumida por ¿Resultado del subproceso?; usos: N8001; Asignada por CompletarAccion Documentos y Cierre Externo; destinos: N8002 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n3
    n2(["N2 · End"])
    n3["N3 · Cargar solicitud"]
    n3 -->  n4
    n4{"N4 · ¿Ya ejecutado?"}
    %% N4 C1 → N2: and(not(a!defaultValue(pv!relanzado, false)), index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0)
    n4 -->|"C1 · Si"| n2
    n4 -->|"D · Por defecto"| n5
    n5["N5 · Write Tarea"]
    n5 -->  n206
    n6{"N6 · Cancel?"}
    %% N6 C1 → N7: or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5")
    n6 -->|"C1 · Cancelado"| n7
    %% N6 C2 → N9: a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="6"
    n6 -->|"C2 · Autorizacion"| n9
    %% N6 C3 → N8002: and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")
    n6 -->|"C3 · Autorizacion aceptada"| n8002
    %% N6 C4 → N8002: and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{}))))
    n6 -->|"C4 · AccAdm con documentos"| n8002
    n6 -->|"D · Por defecto"| n11
    n7["N7 · Guardar estado pendiente de finalizar"]
    n7 -->  n8002
    n8["N8 · Start finalizar"]
    n8 -->  n2
    n9["N9 · Write AUTORIZACION"]
    n9 -->  n202
    n10["N10 · Start crearaccion"]
    n10 -->  n2
    n11["N11 · Write Decidir"]
    n11 -->  n204
    n12["N12 · Start decidir"]
    n12 -->  n2
    n13{"N13 · ¿Trazabilidad?"}
    %% N13 C1 → N14: and(not(a!defaultValue(pv!relanzado, false)), a!isNotNullOrEmpty(index(pv!resultado,"operacion",null)))
    n13 -->|"C1 · SI"| n14
    n13 -->|"D · Por defecto"| n6
    n14["N14 · Guardar Trazabilidad"]
    n14 -->  n208
    n199["N199 · Registrar error"]
    n199 -->  n2
    n200{"N200 · ¿Falló la escritura de la transición correcta?"}
    %% N200 C1 → N199: a!defaultValue(pv!wrErr, false)
    n200 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    %% N200 C2 → N11: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))
    n200 -->|"C2 · CA negativa (Decidir → mecanizar)"| n11
    %% N200 C3 → N340: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3")
    n200 -->|"C3 · CA positiva"| n340
    %% N200 C4 → N340: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9")
    n200 -->|"C4 · CA cancelada"| n340
    %% N200 C5 → N11: and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")
    n200 -->|"C5 · Autorizacion aceptada"| n11
    n200 -->|"D · Por defecto"| n8
    n202{"N202 · ¿Falló la escritura de la autorización?"}
    %% N202 C1 → N199: a!defaultValue(pv!wrErr, false)
    n202 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    n202 -->|"D · Por defecto"| n10
    n204{"N204 · ¿Falló la escritura del estado de decisión?"}
    %% N204 C1 → N199: a!defaultValue(pv!wrErr, false)
    n204 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    n204 -->|"D · Por defecto"| n12
    n206{"N206 · ¿Falló la escritura de la tarea?"}
    %% N206 C1 → N199: a!defaultValue(pv!wrErr, false)
    n206 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    n206 -->|"D · Por defecto"| n13
    n208{"N208 · ¿Falló la escritura de la trazabilidad?"}
    %% N208 C1 → N199: a!defaultValue(pv!wrErr, false)
    n208 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    n208 -->|"D · Por defecto"| n6
    n330["N330 · Write Transicion OK"]
    n330 -->  n200
    n340["N340 · Guardar estado finalizado positivo o cancelado"]
    n340 -->  n341
    n341{"N341 · ¿Falló la escritura del estado finalizado positivo o cancelado?"}
    %% N341 C1 → N199: a!defaultValue(pv!wrErr, false)
    n341 -->|"C1 · Sí · a!defaultValue(pv!wrErr, false)"| n199
    n341 -->|"D · Por defecto"| n2
    n8001{"N8001 · ¿Resultado del subproceso?"}
    %% N8001 C1 → N11: pv!resultadoBloque1 = "DECIDIR"
    n8001 -->|"C1 · Decidir · pv!resultadoBloque1 = #34;DECIDIR#34;"| n11
    %% N8001 C2 → N199: pv!resultadoBloque1 = "ERROR"
    n8001 -->|"C2 · Error · pv!resultadoBloque1 = #34;ERROR#34;"| n199
    n8001 -->|"D · Por defecto"| n330
    n8002["N8002 · CompletarAccion Documentos y Cierre Externo"]
    n8002 -->  n8001
```

![Grafo de SCA2 CMD CompletarAccion Designer Candid](img/89-bpm-sca2-cmd-completaraccion-designer-candid.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N3 (encadenada) | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | — | — | No verificado |
| **N3 Cargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `sol` `= rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol` | — | → N4 (encadenada) | Llamadas: `SCA2_cargarSolicitud`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |
| **N4 ¿Ya ejecutado?**<br>XOR · `core.4` | — | — | C1 → N2 · Si: `and(not(a!defaultValue(pv!relanzado, false)), index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea))), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0)`<br>→ N5 · D · Por defecto (encadenada) | Llamadas: `SCA2_claveIdempotencia`<br>R: `sca2_transicion` | C1 → N2 · Si |
| **N5 Write Tarea**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "COMPLETADA", 'RT:SCA2 Tarea.fechaCierre': now()), if(or(a!isNullOrEmpty(index(pv!resultado,"observaciones",null)), a!isNullOrEmpty(index(index(pv!sol,"datos",null),"id",null))), {}, 'RT:SCA2 Datos Solicitud'('RT:SCA2 Datos Solicitud.id': index(index(pv!sol,"datos",null),"id",null), 'RT:SCA2 Datos Solicitud.fecimpresion': left(tostring(index(pv!resultado,"observaciones",null)), 255)))}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Tarea", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N206 (encadenada) | W: `sca2_datos_solicitud`, `sca2_tarea` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N6 Cancel?**<br>XOR · `core.4` | — | — | C1 → N7 · Cancelado: `or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5")`<br>C2 → N9 · Autorizacion: `a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="6"`<br>C3 → N8002 · Autorizacion aceptada: `and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")`<br>C4 → N8002 · AccAdm con documentos: `and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{}))))`<br>→ N11 · D · Por defecto (encadenada) | — | No verificado |
| **N7 Guardar estado pendiente de finalizar**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "PDTE_FINALIZAR", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.interfazActiva': index(index(pv!sol,"estado",null),"interfazActiva",null), 'RT:SCA2 Solicitud.procesoActivo': index(index(pv!sol,"estado",null),"procesoActivo",null)), rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud)}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N8002 (encadenada) | Llamadas: `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`<br>W: `sca2_solicitud` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N8 Start finalizar**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_FINALIZAR`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud`<br>`estadoFinal` `=if(or(tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))="CANCELADO", tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))="9"), "CANCELADA", null())` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N9 Write AUTORIZACION**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.procesoActivo': "AUTORIZACION", 'RT:SCA2 Solicitud.estadoTarea': "PENDIENTE", 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "EN_ACCION", 'RT:SCA2 Transicion.claveIdempotencia': rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write AUTORIZACION", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N202 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>W: `sca2_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N10 Start crearaccion**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_CREAR_ACCION`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N11 Write Decidir**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables(local!clave: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea)), local!prev: index(index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', fields: {'RT:SCA2 Transicion.id'}, filters: a!queryFilter(field: 'RT:SCA2 Transicion.claveIdempotencia', operator: "=", value: local!clave), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)), "data", {}), 1, null), local!idPrevio: index(local!prev, 'RT:SCA2 Transicion.id', null), {'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.id': local!idPrevio, 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "DECIDIR", 'RT:SCA2 Transicion.claveIdempotencia': local!clave, 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), if(a!isNullOrEmpty(index(pv!resultado, "anulaExpertos", null)), {}, a!localVariables(local!ds: index(index(a!queryRecordType(recordType: 'RT:SCA2 Datos Solicitud', fields: {'RT:SCA2 Datos Solicitud.id'}, filters: a!queryFilter(field: 'RT:SCA2 Datos Solicitud.idSolicitud', operator: "=", value: pv!idSolicitud), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)), "data", {}), 1, null), if(a!isNullOrEmpty(local!ds), {}, 'RT:SCA2 Datos Solicitud'('RT:SCA2 Datos Solicitud.id': index(local!ds, 'RT:SCA2 Datos Solicitud.id', null), 'RT:SCA2 Datos Solicitud.mcaanulaexperto': tostring(a!defaultValue(index(pv!resultado, "anulaExpertos", false), false)), 'RT:SCA2 Datos Solicitud.mcaanulatecnico': tostring(a!defaultValue(index(pv!resultado, "anulaTecnicos", false), false))))))})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Decidir", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N204 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>R: `sca2_datos_solicitud`, `sca2_transicion`<br>W: `sca2_datos_solicitud`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N12 Start decidir**<br>Start Process · `appian.system.smart-services.start-process-5`<br>runAs `INITIATOR` | `ProcessModel` `=cons!SCA2_PM_CMD_DECIDIR`<br>`ProcessParameters`<br>`IsSynchronous` `1`<br>`idSolicitud` `=pv!idSolicitud`<br>`regla` `="mecanizar"` | `ProcessInfo` (sin destino expuesto)<br>`Timeout` (sin destino expuesto) | → N2 (encadenada) | — | `Timeout` (sin destino expuesto) |
| **N13 ¿Trazabilidad?**<br>XOR · `core.4` | — | — | C1 → N14 · SI: `and(not(a!defaultValue(pv!relanzado, false)), a!isNotNullOrEmpty(index(pv!resultado,"operacion",null)))`<br>→ N6 · D · Por defecto (encadenada) | — | No verificado |
| **N14 Guardar Trazabilidad**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `='RT:SCA2 Trazabilidad Cliente'('RT:SCA2 Trazabilidad Cliente.id': null, 'RT:SCA2 Trazabilidad Cliente.fecha': now(), 'RT:SCA2 Trazabilidad Cliente.sistema': "SCA", 'RT:SCA2 Trazabilidad Cliente.plataforma': "APPIAN", 'RT:SCA2 Trazabilidad Cliente.ip': a!defaultValue(index(pv!resultado,"ipUsuario",null),cons!SCA2_TXT_IP_TRAZABILIDAD), 'RT:SCA2 Trazabilidad Cliente.perfilUsuario': index(pv!resultado,"perfilUsuario",null), 'RT:SCA2 Trazabilidad Cliente.operacion': index(pv!resultado,"operacion",null), 'RT:SCA2 Trazabilidad Cliente.resultadoOperacion': index(pv!resultado,"resultadoOperacion",null), 'RT:SCA2 Trazabilidad Cliente.cliente': index(pv!resultado,"cliente",null), 'RT:SCA2 Trazabilidad Cliente.poliza': index(pv!resultado,"poliza",null), 'RT:SCA2 Trazabilidad Cliente.tipoPersona': index(pv!resultado,"tipoPersona",null))`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Guardar Trazabilidad", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N208 (encadenada) | W: `sca2_trazabilidad_cliente` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N199 Registrar error**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables( local!autFail: and(not(a!defaultValue(pv!wrErr, false)), a!isNotNullOrEmpty(pv!autRes), a!defaultValue(index(pv!autRes,"success",null),false) <> true), local!imprFail: and(not(a!defaultValue(pv!wrErr, false)), not(local!autFail), a!isNotNullOrEmpty(pv!imprRes), tostring(a!defaultValue(index(pv!imprRes,"success",null),false)) <> "true"), local!errNodo: if(local!autFail, "Actualizar Autorizacion", if(local!imprFail, "Guardar impresion CA", pv!wrNodo)), local!errCodigo: if(local!autFail, "AUT_GUARDAR_FAIL", if(local!imprFail, "IMPR_GUARDAR_FAIL", pv!wrCodigo)), local!errMsg: if(local!autFail, a!defaultValue(tostring(index(index(pv!autRes,"error",null),"faultString",null)), "Error guardando la autorizacion (guardarAutorizacion)"), if(local!imprFail, a!defaultValue(tostring(index(pv!imprRes,"error",null)), "Error guardando la impresion de la contra anulacion (IGenerarContraAnul.guardarImpr)"), pv!wrErrMsg)), if(a!isNotNullOrEmpty(pv!idTarea), {'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: index(split(pp!name, " - "), 1, pp!name), nodo: local!errNodo, codigo: local!errCodigo), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': index(split(pp!name, " - "), 1, pp!name), 'RT:SCA2 Error.nodo': local!errNodo, 'RT:SCA2 Error.codigo': local!errCodigo, 'RT:SCA2 Error.mensaje': local!errMsg, 'RT:SCA2 Error.payload': a!toJson(a!map(nodo: local!errNodo, idTarea: pv!idTarea, resultado: pv!resultado, finalizarCAPca: index(pv!resultado, "finalizarCAPca", null), estadoFinalizar: index(pv!resultado, "estadoFinalizar", null), mcaEstadoFinal: index(pv!resultado, "mcaEstadoFinal", null), operacion: index(pv!resultado, "operacion", null), respuesta: tostring(a!defaultValue(pv!caBody, "")), errorIntegracion: tostring(a!defaultValue(pv!caErr, "")), respuestaFinalizarSolicitud: tostring(a!defaultValue(pv!fsBody, "")), errorFinalizarSolicitud: tostring(a!defaultValue(pv!fsErr, "")))), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: index(split(pp!name, " - "), 1, pp!name), nodo: local!errNodo, codigo: local!errCodigo), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now()), 'RT:SCA2 Tarea'('RT:SCA2 Tarea.id': pv!idTarea, 'RT:SCA2 Tarea.estado': "PENDIENTE", 'RT:SCA2 Tarea.fechaCierre': null)}, {'RT:SCA2 Error'('RT:SCA2 Error.id': index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: index(split(pp!name, " - "), 1, pp!name), nodo: local!errNodo, codigo: local!errCodigo), "id", null), 'RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': index(split(pp!name, " - "), 1, pp!name), 'RT:SCA2 Error.nodo': local!errNodo, 'RT:SCA2 Error.codigo': local!errCodigo, 'RT:SCA2 Error.mensaje': local!errMsg, 'RT:SCA2 Error.payload': a!toJson(a!map(nodo: local!errNodo, idTarea: pv!idTarea, resultado: pv!resultado, finalizarCAPca: index(pv!resultado, "finalizarCAPca", null), estadoFinalizar: index(pv!resultado, "estadoFinalizar", null), mcaEstadoFinal: index(pv!resultado, "mcaEstadoFinal", null), operacion: index(pv!resultado, "operacion", null), respuesta: tostring(a!defaultValue(pv!caBody, "")), errorIntegracion: tostring(a!defaultValue(pv!caErr, "")), respuestaFinalizarSolicitud: tostring(a!defaultValue(pv!fsBody, "")), errorFinalizarSolicitud: tostring(a!defaultValue(pv!fsErr, "")))), 'RT:SCA2 Error.intentos': a!defaultValue(index(rule!SCA2_obtenerErrorPendiente(idSolicitud: pv!idSolicitud, comando: index(split(pp!name, " - "), 1, pp!name), nodo: local!errNodo, codigo: local!errCodigo), "intentos", 0), 0) + 1, 'RT:SCA2 Error.proximoIntento': addminutes(now(), 30), 'RT:SCA2 Error.estado': "PENDIENTE", 'RT:SCA2 Error.fechaCreacion': now())}) )`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N2 (encadenada) | Llamadas: `SCA2_obtenerErrorPendiente`<br>R: `sca2_error`<br>W: `sca2_error`, `sca2_tarea` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N200 ¿Falló la escritura de la transición correcta?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>C2 → N11 · CA negativa (Decidir → mecanizar): `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))`<br>C3 → N340 · CA positiva: `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3")`<br>C4 → N340 · CA cancelada: `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9")`<br>C5 → N11 · Autorizacion aceptada: `and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")`<br>→ N8 · D · Por defecto (encadenada) | — | No verificado |
| **N202 ¿Falló la escritura de la autorización?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N10 · D · Por defecto (encadenada) | — | No verificado |
| **N204 ¿Falló la escritura del estado de decisión?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N12 · D · Por defecto (encadenada) | — | No verificado |
| **N206 ¿Falló la escritura de la tarea?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N13 · D · Por defecto (encadenada) | — | No verificado |
| **N208 ¿Falló la escritura de la trazabilidad?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N6 · D · Por defecto (encadenada) | — | No verificado |
| **N330 Write Transicion OK**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables(local!clave: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea) & if(a!defaultValue(pv!relanzado, false), "-R" & pp!id, "")), local!prev: index(index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', fields: {'RT:SCA2 Transicion.id'}, filters: a!queryFilter(field: 'RT:SCA2 Transicion.claveIdempotencia', operator: "=", value: local!clave), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)), "data", {}), 1, null), local!idPrevio: index(local!prev, 'RT:SCA2 Transicion.id', null), {'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.id': local!idPrevio, 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': if(and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3"),"FINALIZADA_POSITIVO",if(and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9"),"CANCELADA","PDTE_FINALIZAR")), 'RT:SCA2 Transicion.claveIdempotencia': local!clave, 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now())})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write Transicion OK", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N200 (encadenada) | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_claveIdempotencia`<br>R: `sca2_transicion`<br>W: `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N340 Guardar estado finalizado positivo o cancelado**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `={'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': if(tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))="9","CANCELADA","FINALIZADA_POSITIVO"), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 2, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator, 'RT:SCA2 Solicitud.interfazActiva': "FIN", 'RT:SCA2 Solicitud.estadoTarea': "COMPLETADA", 'RT:SCA2 Solicitud.procesoActivo': null()), rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud)}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "Write FINALIZADA_POSITIVO", pv!wrNodo)` → `wrNodo`<br>`=if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` → `wrCodigo` | → N341 (encadenada) | Llamadas: `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`<br>W: `sca2_solicitud` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N341 ¿Falló la escritura del estado finalizado positivo o cancelado?**<br>XOR · `core.4` | — | — | C1 → N199 · Sí: `a!defaultValue(pv!wrErr, false)`<br>→ N2 · D · Por defecto (encadenada) | — | No verificado |
| **N8001 ¿Resultado del subproceso?**<br>XOR · `core.4` | — | — | C1 → N11 · Decidir: `pv!resultadoBloque1 = "DECIDIR"`<br>C2 → N199 · Error: `pv!resultadoBloque1 = "ERROR"`<br>→ N330 · D · Por defecto (encadenada) | — | C2 → N199 · Error |
| **N8002 CompletarAccion Documentos y Cierre Externo**<br>SUB_PROC · `internal.38`<br>runAs `INITIATOR` | `Instructions`<br>`idSolicitud` `pv!idSolicitud`<br>`idTarea` `pv!idTarea`<br>`resultado` `pv!resultado`<br>`sol` `pv!sol`<br>`wrErr` `pv!wrErr`<br>`wrErrMsg` `pv!wrErrMsg`<br>`wrCodigo` `pv!wrCodigo`<br>`wrNodo` `pv!wrNodo`<br>`docsResult` `pv!docsResult`<br>`caSuccess` `pv!caSuccess`<br>`caErr` `pv!caErr`<br>`caBody` `pv!caBody`<br>`autRes` `pv!autRes`<br>`fsSuccess` `pv!fsSuccess`<br>`fsErr` `pv!fsErr`<br>`fsBody` `pv!fsBody`<br>`imprRes` `pv!imprRes`<br>`llamadaInicio` `pv!llamadaInicio`<br>`llamadaFin` `pv!llamadaFin`<br>`llamadaOk` `pv!llamadaOk`<br>`llamadaHttp` `pv!llamadaHttp`<br>`llamadaMsg` `pv!llamadaMsg`<br>`llamadaWrErr` `pv!llamadaWrErr`<br>`ejArgErr` `pv!ejArgErr`<br>`ejArgErrMsg` `pv!ejArgErrMsg`<br>`idProcesoPadre` `pp!id`<br>`iniciadorProcesoPadre` `pp!initiator`<br>`nombreProcesoPadre` `pp!name`<br>`destinoBloque`<br>`pmUUID` `0001f0c1-8ce4-8000-dc1f-7f0000014e7a`<br>`isAsynchronous` `0`<br>`isTransparent` `0`<br>`inheritSecurity` `0`<br>`chainsInto` `1` | `resultado` → `pv!resultado`<br>`wrErr` → `pv!wrErr`<br>`wrErrMsg` → `pv!wrErrMsg`<br>`wrCodigo` → `pv!wrCodigo`<br>`wrNodo` → `pv!wrNodo`<br>`docsResult` → `pv!docsResult`<br>`caSuccess` → `pv!caSuccess`<br>`caErr` → `pv!caErr`<br>`caBody` → `pv!caBody`<br>`autRes` → `pv!autRes`<br>`fsSuccess` → `pv!fsSuccess`<br>`fsErr` → `pv!fsErr`<br>`fsBody` → `pv!fsBody`<br>`imprRes` → `pv!imprRes`<br>`llamadaInicio` → `pv!llamadaInicio`<br>`llamadaFin` → `pv!llamadaFin`<br>`llamadaOk` → `pv!llamadaOk`<br>`llamadaHttp` → `pv!llamadaHttp`<br>`llamadaMsg` → `pv!llamadaMsg`<br>`llamadaWrErr` → `pv!llamadaWrErr`<br>`ejArgErr` → `pv!ejArgErr`<br>`ejArgErrMsg` → `pv!ejArgErrMsg`<br>`destinoBloque` → `pv!resultadoBloque1`<br>`subProcessID` (sin destino expuesto)<br>`procInheritsPriority` (sin destino expuesto) | → N8001 (encadenada) | — | `caSuccess` → `pv!caSuccess`<br>`fsSuccess` → `pv!fsSuccess` |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N5 · Write Tarea | `SCA2 Tarea.estado = "COMPLETADA"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N7 · Guardar estado pendiente de finalizar | `SCA2 Solicitud.estadoSolicitud = "PDTE_FINALIZAR"` |
| N9 · Write AUTORIZACION | `SCA2 Solicitud.estadoTarea = "PENDIENTE"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "EN_ACCION"`<br>`SCA2 Transicion.claveIdempotencia = rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea))`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N11 · Write Decidir | `SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "DECIDIR"`<br>`SCA2 Transicion.claveIdempotencia = local!clave`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N14 · Guardar Trazabilidad | `wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N199 · Registrar error | `SCA2 Error.codigo = local!errCodigo`<br>`SCA2 Error.estado = "PENDIENTE"`<br>`SCA2 Tarea.estado = "PENDIENTE"`<br>`SCA2 Error.codigo = local!errCodigo`<br>`SCA2 Error.estado = "PENDIENTE"` |
| N330 · Write Transicion OK | `SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = if(and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3"),"FINALIZADA_POSITIVO",if(and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9"),"CANCELADA","PDTE_FINALIZAR"))`<br>`SCA2 Transicion.claveIdempotencia = local!clave`<br>`SCA2 Transicion.resultado = "OK"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |
| N340 · Guardar estado finalizado positivo o cancelado | `SCA2 Solicitud.estadoSolicitud = if(tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))="9","CANCELADA","FINALIZADA_POSITIVO")`<br>`SCA2 Solicitud.estadoTarea = "COMPLETADA"`<br>`wrCodigo ← =if(a!defaultValue(ac!ErrorOccurred, false), "WRITE_FAIL", pv!wrCodigo)` |

## SCA2 SUB CompletarAccion Documentos y Cierre Externo {#sca2-sub-completaraccion-documentos-y-cierre-externo}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c1-8ce4-8000-dc1f-7f0000014e7a` / `2.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | SCA2 CMD CompletarAccion Designer Candid N8002 (síncrono) |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | SCA2 CMD CompletarAccion Designer Candid (Nodo > "CompletarAccion Documentos y Cierre Externo" > Entrada de nodo > "pmID") |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 12, `INITIATOR` × 5 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `idSolicitud` | Text | Parámetro opcional | No expuesto | Consumida por Llamada cierre?; usos: N300, N310, N303, N351, N360, N362, N363, N364, N373, N370 |
| `idTarea` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Anotar fallo grabacion argumento; usos: N373, N370 |
| `resultado` | Any Type | Parámetro opcional | No expuesto | Consumida por Finalizar CA PCA; usos: N301, N302, N300, N310, N311, N312, N303, N350, N351, N360, N373, N370, N371; Asignada por Capturar error documentos; destinos: N312 |
| `sol` | Map | Parámetro opcional | No expuesto | Consumida por Actualizar Autorizacion; usos: N303, N360 |
| `wrErr` | Boolean | Parámetro opcional | No expuesto | Asignada por Capturar error documentos; destinos: N312, N321, N353 |
| `wrErrMsg` | Text | Parámetro opcional | No expuesto | Asignada por Capturar error documentos; destinos: N312, N321, N353 |
| `wrCodigo` | Text | Parámetro opcional | No expuesto | Asignada por Capturar error documentos; destinos: N312, N321, N353 |
| `wrNodo` | Text | Parámetro opcional | No expuesto | Asignada por Capturar error documentos; destinos: N312, N321, N353 |
| `docsResult` | Any Type | Parámetro opcional | No expuesto | Consumida por ¿Docs GD ok?; usos: N311, N312; Asignada por Subir documentos GD; destinos: N310 |
| `caSuccess` | Boolean | Parámetro opcional | No expuesto | Consumida por ¿CA ok?; usos: N320; Asignada por Finalizar CA PCA; destinos: N301 |
| `caErr` | Any Type | Parámetro opcional | No expuesto | Consumida por ¿CA ok?; usos: N320, N321; Asignada por Finalizar CA PCA; destinos: N301 |
| `caBody` | Any Type | Parámetro opcional | No expuesto | Consumida por ¿CA ok?; usos: N320, N321; Asignada por Finalizar CA PCA; destinos: N301 |
| `autRes` | Any Type | Parámetro opcional | No expuesto | Consumida por ¿Autorizacion ok?; usos: N304; Asignada por Actualizar Autorizacion; destinos: N303 |
| `fsSuccess` | Boolean | Parámetro opcional | No expuesto | Consumida por ¿Finalizar Solicitud ok?; usos: N352; Asignada por Finalizar Solicitud; destinos: N351 |
| `fsErr` | Any Type | Parámetro opcional | No expuesto | Consumida por ¿Finalizar Solicitud ok?; usos: N352, N353; Asignada por Finalizar Solicitud; destinos: N351 |
| `fsBody` | Any Type | Parámetro opcional | No expuesto | Consumida por ¿Finalizar Solicitud ok?; usos: N352, N353; Asignada por Finalizar Solicitud; destinos: N351 |
| `imprRes` | Any Type | Parámetro opcional | No expuesto | Consumida por ¿Impresion ok?; usos: N361; Asignada por Guardar impresion CA; destinos: N360 |
| `llamadaInicio` | Date and Time | Parámetro opcional | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364; Asignada por Finalizar CA PCA; destinos: N301, N302, N351 |
| `llamadaFin` | Date and Time | Parámetro opcional | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364; Asignada por Finalizar CA PCA; destinos: N301, N302, N351 |
| `llamadaOk` | Boolean | Parámetro opcional | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364; Asignada por Finalizar CA PCA; destinos: N301, N302, N351 |
| `llamadaHttp` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364; Asignada por Finalizar CA PCA; destinos: N301, N302, N351 |
| `llamadaMsg` | Text | Parámetro opcional | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364; Asignada por Finalizar CA PCA; destinos: N301, N302, N351 |
| `llamadaWrErr` | Boolean | Parámetro opcional | No expuesto | Asignada por Registrar llamada Finalizar CA PCA; destinos: N362, N363, N364 |
| `ejArgErr` | Boolean | Parámetro opcional | No expuesto | Consumida por ¿Grabacion argumento fallida?; usos: N372; Asignada por Grabar ejecucion argumento; destinos: N370 |
| `ejArgErrMsg` | Text | Parámetro opcional | No expuesto | Consumida por Anotar fallo grabacion argumento; usos: N373; Asignada por Grabar ejecucion argumento; destinos: N370 |
| `idProcesoPadre` | Number (Integer) | Parámetro opcional | No expuesto | Consumida por Registrar llamada Finalizar CA PCA; usos: N362, N363, N364 |
| `iniciadorProcesoPadre` | User | Parámetro opcional | No expuesto | Consumida por Grabar ejecucion argumento; usos: N370 |
| `nombreProcesoPadre` | Text | Parámetro opcional | No expuesto | Consumida por Anotar fallo grabacion argumento; usos: N373 |
| `destinoBloque` | Text | Parámetro opcional | No expuesto | Asignada por Devolver: decidir; destinos: N9010, N9011, N9012 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio"])
    n1 -->  n310
    n2(["N2 · Fin"])
    n300{"N300 · Llamada cierre?"}
    %% N300 C1 → N9012: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!localVariables(local!g: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: pv!idSolicitud),"MSSConsultaGestion",{}),{}), local!ca: reject(fn!isnull, a!forEach(items: local!g, expression: if(tostring(a!defaultValue(index(fv!item,"accionRealizada",""),""))="2", fv!item, null))), local!ult: index(local!ca, length(local!ca), null), and(a!isNotNullOrEmpty(local!ca), left(upper(tostring(a!defaultValue(index(local!ult,"codEstGestion",""),""))),10)="FINALIZADA")))
    n300 -->|"C1 · CA ya finalizada en CORE"| n9012
    %% N300 C2 → N301: a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true
    n300 -->|"C2 · Finalizar CA"| n301
    %% N300 C3 → N302: a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion"
    n300 -->|"C3 · Autorizacion"| n302
    n300 -->|"D · CA ya finalizada en CORE / Sin cierre externo pendiente"| n9012
    n301["N301 · Finalizar CA PCA"]
    n301 -->  n362
    n302["N302 · Aceptar Autorizacion"]
    n302 -->  n363
    n303["N303 · Actualizar Autorizacion"]
    n303 -->  n304
    n304{"N304 · ¿Autorizacion ok?"}
    %% N304 C1 → N9012: a!defaultValue(index(pv!autRes,"success",null),false)=true
    n304 -->|"C1 · OK"| n9012
    n304 -->|"D · Error de autorización"| n9011
    n310["N310 · Subir documentos GD"]
    n310 -->  n311
    n311{"N311 · ¿Docs GD ok?"}
    %% N311 C1 → N312: not(a!defaultValue(index(pv!docsResult, "success", true), true))
    n311 -->|"C1 · Error"| n312
    %% N311 C2 → N9010: and( and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{})))), not(or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5")), not(and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")) )
    n311 -->|"C2 · AccAdm con documentos (→ Decidir)"| n9010
    n311 -->|"D · Documentos correctos: revisar cierre"| n300
    n312["N312 · Capturar error documentos"]
    n312 -->  n9011
    n320{"N320 · ¿CA ok?"}
    %% N320 C1 → N321: or(a!defaultValue(pv!caSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!caBody, ""))) > 0, search("<respuesta>false</respuesta>", tostring(a!defaultValue(pv!caBody, ""))) > 0, a!isNotNullOrEmpty(pv!caErr))
    n320 -->|"C1 · Error"| n321
    n320 -->|"D · Cierre correcto"| n371
    n321["N321 · Capturar error CA"]
    n321 -->  n9011
    n350{"N350 · ¿CA positiva?"}
    %% N350 C1 → N351: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3")
    n350 -->|"C1 · Sí"| n351
    %% N350 C2 → N351: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9")
    n350 -->|"C2 · CA cancelada (finalizar solicitud)"| n351
    %% N350 C3 → N360: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))
    n350 -->|"C3 · CA negativa (gestion 4)"| n360
    n350 -->|"D · Continuar sin cierre adicional"| n9012
    n351["N351 · Finalizar Solicitud"]
    n351 -->  n364
    n352{"N352 · ¿Finalizar Solicitud ok?"}
    %% N352 C1 → N353: or(a!defaultValue(pv!fsSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, search("<faultcode>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, a!isNotNullOrEmpty(pv!fsErr))
    n352 -->|"C1 · No"| n353
    n352 -->|"D · Finalización correcta"| n9012
    n353["N353 · Capturar error Finalizar Solicitud"]
    n353 -->  n9011
    n360["N360 · Guardar impresion CA"]
    n360 -->  n361
    n361{"N361 · ¿Impresion ok?"}
    %% N361 C1 → N9012: tostring(a!defaultValue(index(pv!imprRes,"success",null),false))="true"
    n361 -->|"C1 · OK"| n9012
    n361 -->|"D · Error de impresión"| n9011
    n362["N362 · Registrar llamada Finalizar CA PCA"]
    n362 -->  n320
    n363["N363 · Registrar llamada Aceptar Autorizacion"]
    n363 -->  n303
    n364["N364 · Registrar llamada Finalizar Solicitud"]
    n364 -->  n352
    n370["N370 · Grabar ejecucion argumento"]
    n370 -->  n372
    n371{"N371 · ¿Argumento cerrado?"}
    %% N371 C1 → N370: and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","3","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))
    n371 -->|"C1 · Sí"| n370
    n371 -->|"D · Sin grabación de argumento"| n350
    n372{"N372 · ¿Grabacion argumento fallida?"}
    %% N372 C1 → N373: a!defaultValue(pv!ejArgErr, false)
    n372 -->|"C1 · Sí · a!defaultValue(pv!ejArgErr, false)"| n373
    n372 -->|"D · Sin fallo de grabación"| n350
    n373["N373 · Anotar fallo grabacion argumento"]
    n373 -->  n350
    n9010["N9010 · Devolver: decidir"]
    n9010 -->  n2
    n9011["N9011 · Devolver: error"]
    n9011 -->  n2
    n9012["N9012 · Devolver: transicion ok"]
    n9012 -->  n2
```

![Grafo de SCA2 SUB CompletarAccion Documentos y Cierre Externo](img/89-bpm-sca2-sub-completaraccion-documentos-y-cierre-externo.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio**<br>Start Node · `core.0` | — | — | → N310 (encadenada) | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N300 Llamada cierre?**<br>XOR · `core.4` | — | — | C1 → N9012 · CA ya finalizada en CORE: `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!localVariables(local!g: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: pv!idSolicitud),"MSSConsultaGestion",{}),{}), local!ca: reject(fn!isnull, a!forEach(items: local!g, expression: if(tostring(a!defaultValue(index(fv!item,"accionRealizada",""),""))="2", fv!item, null))), local!ult: index(local!ca, length(local!ca), null), and(a!isNotNullOrEmpty(local!ca), left(upper(tostring(a!defaultValue(index(local!ult,"codEstGestion",""),""))),10)="FINALIZADA")))`<br>C2 → N301 · Finalizar CA: `a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true`<br>C3 → N302 · Autorizacion: `a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion"`<br>→ N9012 · D · CA ya finalizada en CORE / Sin cierre externo pendiente (encadenada) | Llamadas: `SCA2_consultaGestion`<br>Integraciones: `SCA2_consultaGestionIntegracion` | No verificado |
| **N301 Finalizar CA PCA**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `38e21b61-4811-4bfe-a514-65a5b55ec3b0`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IContraAnularPCA"`<br>`consulta` `='type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}finalizarContraAnulPca'(MSEFinalizarContraAnulPca: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}finalizarContraAnulDTO'(mcaEstadoFinal: index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"mcaEstadoFinal",null), nivelIntervencion: index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"nivelIntervencion",null), codSolicitud: index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"codSolicitud",null), infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(nuuma: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"nuuma",null), codCiaUsuario: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"codCiaUsuario",null), codPerfil: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"codPerfil",null), codSubPerfil: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"codSubPerfil",null))))`<br>`inicioLlamada` `=now()` | `Success` → `caSuccess`<br>`Result` (sin destino expuesto)<br>`Error` → `caErr`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Result.body` → `caBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N362 (encadenada) | Integraciones: `SCA2_finalizarContraAnulPcaIntegracion` | `Success` → `caSuccess`<br>`Error` → `caErr` |
| **N302 Aceptar Autorizacion**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `8b3152ca-5fdb-4fd6-9225-6e6a56f0355f`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGestionarAutorizacionesPCA"`<br>`consulta` `='type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}aceptarAutorizacion'(MSEAceptarAutorizacion: index(pv!resultado,"mSEAceptarAutorizacion",null))`<br>`inicioLlamada` `=now()` | `Success` (sin destino expuesto)<br>`Result` (sin destino expuesto)<br>`Error` (sin destino expuesto)<br>`ConnectedSystem` (sin destino expuesto)<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N363 (encadenada) | Integraciones: `SCA2_aceptarAutorizacionIntegracion` | `Success` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N303 Actualizar Autorizacion**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `if(a!defaultValue(index(pv!resultado, "autorizacionGuardada", null), false), a!map(success: true, omitida: true), rule!SCA2_guardarAutorizacion(mseGuardarAutorizacionDTO: a!localVariables(local!r: pv!resultado, local!iu: a!defaultValue(index(index(local!r,"mSEAceptarAutorizacion",null),"infoUsuario",null), a!map()), a!map(codSolicitud: pv!idSolicitud, codPca: null, descPca: null, mcaAutorizada: a!defaultValue(index(local!r,"mcaEstadoFinal",null),"S"), nivelIntervencion: tostring(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null),1)), numSgo: null, fecAnulAutorizada: index(local!r,"fechaAutorizada",null), infoUsuario: a!map(codCiaUsuario: index(local!iu,"codCiaUsuario",null), nuuma: index(local!iu,"nuuma",null), codPerfil: index(local!iu,"codPerfil",null), codSubPerfil: index(local!iu,"codSubPerfil",null)), codEstado: a!defaultValue(index(local!r,"codEstado",null),"2"), codGestion: index(local!r,"codGestion",null), tipoAutorizacion: index(local!r,"tipoAutorizacion",null)))))` → `autRes` | → N304 (encadenada) | Llamadas: `SCA2_guardarAutorizacion`<br>Integraciones: `SCA2_guardarAutorizacionIntegracion` | No verificado |
| **N304 ¿Autorizacion ok?**<br>XOR · `core.4` | — | — | C1 → N9012 · OK: `a!defaultValue(index(pv!autRes,"success",null),false)=true`<br>→ N9011 · D · Error de autorización (encadenada) | — | → N9011 · D · Error de autorización (encadenada) |
| **N310 Subir documentos GD**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `rule!SCA2_subirDocumentosGD(codSolicitud: pv!idSolicitud, listaNombreDocs: index(pv!resultado, "listaNombreDocs", {}), tipoGestion: index(pv!resultado, "tipoGestion", null), nuuma: index(pv!resultado, "nuuma", null))` → `docsResult` | → N311 (encadenada) | Llamadas: `SCA2_subirDocumentosGD`<br>Integraciones: `SCA2_searchDocumentosIntegracion`, `SCA2_consultarDocumentosIntegracion`, `SCA2_modificarCrearDocumentosAdminIntegracion`, `SCA2_modificarCrearDocumentoDniIntegracion`, `SCA2_modificarCrearDocumentoCartaIntegracion`, `SCA2_altaDocumentoIntegracion`<br>Expansión no verificada: `CMP_existeObjeto` | No verificado |
| **N311 ¿Docs GD ok?**<br>XOR · `core.4` | — | — | C1 → N312 · Error: `not(a!defaultValue(index(pv!docsResult, "success", true), true))`<br>C2 → N9010 · AccAdm con documentos (→ Decidir): `and( and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{})))), not(or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5")), not(and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")) )`<br>→ N300 · D · Documentos correctos: revisar cierre (encadenada) | — | C1 → N312 · Error |
| **N312 Capturar error documentos**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Subir documentos GD"` → `wrNodo`<br>`"DOC_GD_FAIL"` → `wrCodigo`<br>`a!defaultValue(tostring(property(pv!docsResult, "mensaje", null)), "Error subiendo documentos")` → `wrErrMsg`<br>`true` → `wrErr`<br>`a!update(pv!resultado, "listaNombreDocs", a!forEach(items: a!defaultValue(index(pv!resultado, "listaNombreDocs", {}), {}), expression: a!localVariables(local!partes: split(tostring(fv!item), "_"), local!res: index(index(pv!docsResult, "resultados", {}), where(a!forEach(a!defaultValue(index(pv!docsResult, "resultados", {}), {}), tostring(index(fv!item, "idDoc", "")) & "_" & tostring(index(fv!item, "tipoDocumento", "")) = index(local!partes, 1, "") & "_" & index(local!partes, 2, "")), true), {}), local!ref: index(local!res, 1, "idReferencia", null), if(and(length(local!partes) = 2, a!isNotNullOrEmpty(local!ref), not(a!defaultValue(index(local!res, 1, "omitido", false), false))), tostring(fv!item) & "_" & tostring(local!ref), fv!item))))` → `resultado` | → N9011 (encadenada) | — | No verificado |
| **N320 ¿CA ok?**<br>XOR · `core.4` | — | — | C1 → N321 · Error: `or(a!defaultValue(pv!caSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!caBody, ""))) > 0, search("<respuesta>false</respuesta>", tostring(a!defaultValue(pv!caBody, ""))) > 0, a!isNotNullOrEmpty(pv!caErr))`<br>→ N371 · D · Cierre correcto (encadenada) | — | C1 → N321 · Error |
| **N321 Capturar error CA**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Finalizar CA PCA"` → `wrNodo`<br>`"FINALIZAR_CA_ERROR"` → `wrCodigo`<br>`if(a!isNotNullOrEmpty(pv!caErr), a!defaultValue(tostring(index(pv!caErr, "message", null)), tostring(pv!caErr)), if(search("<faultstring>", tostring(a!defaultValue(pv!caBody, ""))) > 0, index(split(index(split(tostring(pv!caBody), "<faultstring>"), 2, ""), "</faultstring>"), 1, ""), if(search("<respuesta>false</respuesta>", tostring(a!defaultValue(pv!caBody, ""))) > 0, "IContraAnularPCA ha devuelto respuesta=false", "IContraAnularPCA no ha devuelto éxito")))` → `wrErrMsg`<br>`true` → `wrErr` | → N9011 (encadenada) | — | No verificado |
| **N350 ¿CA positiva?**<br>XOR · `core.4` | — | — | C1 → N351 · Sí: `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3")`<br>C2 → N351 · CA cancelada (finalizar solicitud): `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9")`<br>C3 → N360 · CA negativa (gestion 4): `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))`<br>→ N9012 · D · Continuar sin cierre adicional (encadenada) | — | No verificado |
| **N351 Finalizar Solicitud**<br>Call Integration · `internal3.integration`<br>runAs `DESIGNER` | `Integration` `71a92ce6-69ef-4731-b519-358a052e6996`<br>`host` `=cons!SCAC_VAL_HOST_CORE7`<br>`endpoint` `="PCA_CORECFSA_HTTPRouter/IGenerarContraAnul"`<br>`consulta` `='type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}finalizarSolicitud'(MSEFinalizarSolicitud: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}mseFinalizarSolicitudDTO'(idSolicitud: pv!idSolicitud, infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(codCiaUsuario: "", nuuma: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"nuuma",null), codPerfil: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"codPerfil",null), codSubPerfil: index(index(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null),"infoUsuario",null),"codSubPerfil",null))))`<br>`inicioLlamada` `=now()` | `Success` → `fsSuccess`<br>`Result` (sin destino expuesto)<br>`Error` → `fsErr`<br>`ConnectedSystem` (sin destino expuesto)<br>`ac!Result.body` → `fsBody`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, ac!inicioLlamada, null)` → `llamadaInicio`<br>`if(cons!SCA2_USAR_OBSERVABILIDAD, now(), null)` → `llamadaFin`<br>`a!defaultValue(ac!Success, false)` → `llamadaOk`<br>`tointeger(index(ac!Result, "statusCode", null))` → `llamadaHttp`<br>`if(a!defaultValue(ac!Success, false), null, left(tostring(a!defaultValue(index(ac!Error, "message", null), "")), 255))` → `llamadaMsg` | → N364 (encadenada) | Integraciones: `SCA2_finalizarSolicitudIntegracion` | `Success` → `fsSuccess`<br>`Error` → `fsErr` |
| **N352 ¿Finalizar Solicitud ok?**<br>XOR · `core.4` | — | — | C1 → N353 · No: `or(a!defaultValue(pv!fsSuccess, false) <> true, search("<faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, search("<faultcode>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, a!isNotNullOrEmpty(pv!fsErr))`<br>→ N9012 · D · Finalización correcta (encadenada) | — | No verificado |
| **N353 Capturar error Finalizar Solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `"Finalizar Solicitud"` → `wrNodo`<br>`"FINALIZAR_SOLICITUD_ERROR"` → `wrCodigo`<br>`if(a!isNotNullOrEmpty(pv!fsErr), a!defaultValue(tostring(index(pv!fsErr, "message", null)), tostring(pv!fsErr)), if(search("<faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, index(split(index(split(tostring(pv!fsBody), "<faultstring>"), 2, ""), "</faultstring>"), 1, ""), "IGenerarContraAnul.finalizarSolicitud no ha devuelto éxito"))` → `wrErrMsg`<br>`true` → `wrErr` | → N9011 (encadenada) | — | No verificado |
| **N360 Guardar impresion CA**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | — | `a!localVariables(local!gestCore: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: tostring(pv!idSolicitud)), "MSSConsultaGestion", {}), {}), local!imprCore: reject(fn!isnull, a!forEach(items: local!gestCore, expression: if(tostring(a!defaultValue(index(fv!item, "accionRealizada", ""), "")) = "4", fv!item, null))), local!docsCore: a!defaultValue(index(index(rule!SCA2_consultarDocumentos(codSolicitud: tointeger(pv!idSolicitud)), "MSSConsultarDocumentos", null), "listaDocumentos", {}), {}), local!yaGuardada: and(a!isNotNullOrEmpty(local!imprCore), a!isNotNullOrEmpty(local!docsCore)), if(local!yaGuardada, a!map(success: true, omitida: true, numGestionImpr: tostring(a!defaultValue(index(index(local!imprCore, length(local!imprCore), null), "numGestion", null), "")), numDocumentos: length(local!docsCore), idDocumento: tostring(a!defaultValue(index(index(local!docsCore, length(local!docsCore), null), "idDocumento", null), "")), body: "Impresión omitida: ya existe gestión CORE 4 y documento persistido", error: null), a!localVariables(local!perf: a!defaultValue(index(pv!sol,"datosPerfilesPca",null), a!map()), local!mse: a!defaultValue(index(index(pv!resultado,"finalizarCAPca",null),"MSEFinalizarContraAnulPca",null), a!map()), local!iu: a!defaultValue(index(local!mse,"infoUsuario",null), a!map()), local!codCia: tointeger(a!defaultValue(index(local!iu,"codCiaUsuario",null), a!defaultValue(index(local!perf,"codcompania",null), 41))), local!nuuma: a!defaultValue(index(local!iu,"nuuma",null), a!defaultValue(index(pv!resultado,"nuuma",null), index(local!perf,"nuuma",null))), local!codPerfil: a!defaultValue(index(local!iu,"codPerfil",null), index(local!perf,"codperfil",null)), local!codSubPerfil: a!defaultValue(index(local!iu,"codSubPerfil",null), index(local!perf,"codsubperfil",null)), local!nivel: tostring(a!defaultValue(index(local!mse,"nivelIntervencion",null), a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))), local!mcaFJ: a!defaultValue(index(pv!resultado,"mcaFisicoJuridico",null), "F"), local!consulta: index(rule!SCA2_consultaImpr(codCia: local!codCia, nuuma: local!nuuma, codPerfil: local!codPerfil, codSubPerfil: local!codSubPerfil, codSolicitud: pv!idSolicitud, mcaFisicoJuridico: local!mcaFJ), "MSSConsultaImpr", null), local!codPlantilla: tostring(a!defaultValue(index(index(index(local!consulta,"listadoPlantillaDTO",null),1,null),"codPlantilla",null), "1")), local!res: rule!SCA2_guardarImprIntegracion(host: cons!SCAC_VAL_HOST_CORE7, endpoint: "PCA_CORECFSA_HTTPRouter/IGenerarContraAnul", consulta: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}guardarImpr'(MSEGuardarImpr: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}guardarImpresionDTO'(codPlantilla: local!codPlantilla, codSolicitud: pv!idSolicitud, nivelIntervencion: local!nivel, infoUsuario: 'type!{http://ejb.cfsa.pca.mapfami.dgtp.mapfre.com/}infoUsuarioDTO'(codCiaUsuario: local!codCia, nuuma: local!nuuma, codPerfil: local!codPerfil, codSubPerfil: local!codSubPerfil)))), local!body: tostring(a!defaultValue(index(index(local!res,"result",null),"body",null), "")), local!yaImpresa: or(search("<codigo>4115</codigo>", local!body)>0, search("ya tiene una impresion", local!body)>0), local!ok: or(and(tostring(a!defaultValue(index(local!res,"success",null),false))="true", search("<faultstring>", local!body)=0, search("<respuesta>false</respuesta>", local!body)=0), local!yaImpresa), local!msgCore: if(search("<msg>", local!body)>0, index(split(index(split(local!body,"<msg>"),2,""),"</msg>"),1,""), if(search("<faultstring>", local!body)>0, index(split(index(split(local!body,"<faultstring>"),2,""),"</faultstring>"),1,""), "")), a!map(success: local!ok, omitida: local!yaImpresa, codPlantilla: local!codPlantilla, nivelIntervencion: local!nivel, nuuma: local!nuuma, body: left(local!body, 4000), error: if(local!ok, null, if(a!isNotNullOrEmpty(local!msgCore), local!msgCore, if(a!isNotNullOrEmpty(index(local!res,"error",null)), tostring(a!defaultValue(index(index(local!res,"error",null),"message",null), index(local!res,"error",null))), "IGenerarContraAnul.guardarImpr no ha devuelto éxito")))))))` → `imprRes` | → N361 (encadenada) | Llamadas: `SCA2_consultaGestion`, `SCA2_consultaImpr`, `SCA2_consultarDocumentos`, `SCA2_guardarImprIntegracion`<br>Integraciones: `SCA2_guardarImprIntegracion`, `SCA2_searchDocumentosIntegracion`, `SCA2_consultarDocumentosIntegracion`, `SCA2_consultaImprIntegracion`, `SCA2_consultaGestionIntegracion` | No verificado |
| **N361 ¿Impresion ok?**<br>XOR · `core.4` | — | — | C1 → N9012 · OK: `tostring(a!defaultValue(index(pv!imprRes,"success",null),false))="true"`<br>→ N9011 · D · Error de impresión (encadenada) | — | → N9011 · D · Error de impresión (encadenada) |
| **N362 Registrar llamada Finalizar CA PCA**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Llamada Servicio.nodo': "Finalizar CA PCA", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_finalizarContraAnulPcaIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pv!idProcesoPadre, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N320 (encadenada) | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N363 Registrar llamada Aceptar Autorizacion**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Llamada Servicio.nodo': "Aceptar Autorizacion", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_aceptarAutorizacionIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pv!idProcesoPadre, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N303 (encadenada) | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N364 Registrar llamada Finalizar Solicitud**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=if(and(cons!SCA2_USAR_OBSERVABILIDAD, a!isNotNullOrEmpty(pv!llamadaInicio)), {'RT:SCA2 Llamada Servicio'('RT:SCA2 Llamada Servicio.idSolicitud': left(tostring(pv!idSolicitud), 50), 'RT:SCA2 Llamada Servicio.comando': "SCA2 CMD CompletarAccion", 'RT:SCA2 Llamada Servicio.nodo': "Finalizar Solicitud", 'RT:SCA2 Llamada Servicio.servicio': "SCA2_finalizarSolicitudIntegracion", 'RT:SCA2 Llamada Servicio.resultado': if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR"), 'RT:SCA2 Llamada Servicio.codigoHttp': pv!llamadaHttp, 'RT:SCA2 Llamada Servicio.mensajeError': pv!llamadaMsg, 'RT:SCA2 Llamada Servicio.processId': pv!idProcesoPadre, 'RT:SCA2 Llamada Servicio.fechaInicio': pv!llamadaInicio, 'RT:SCA2 Llamada Servicio.fechaFin': pv!llamadaFin, 'RT:SCA2 Llamada Servicio.duracionMs': if(a!isNullOrEmpty(pv!llamadaFin), null, tointeger(round(todecimal(pv!llamadaFin - pv!llamadaInicio) * 86400000, 0))))}, {})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) | → N352 (encadenada) | W: `sca2_llamada_servicio` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `llamadaWrErr`<br>`Error` (sin destino expuesto) |
| **N370 Grabar ejecucion argumento**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `INITIATOR` | `Records` `=a!localVariables(local!ea: index(pv!resultado, "ejecucionArgumento", null), local!ef: tostring(a!defaultValue(index(pv!resultado, "estadoFinalizar", null), "")), local!cod: tostring(index(local!ea, "codTipoArgumento", null)), local!reg: if(a!isNullOrEmpty(local!cod), null, index(index(a!queryRecordType(recordType: 'RT:SCA2 Cat Tipo Argumento', fields: {'RT:SCA2 Cat Tipo Argumento.regateable'}, filters: a!queryFilter(field: 'RT:SCA2 Cat Tipo Argumento.codTpArg', operator: "=", value: local!cod), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1)), "data", {}), 1, null)), local!eco: upper(tostring(index(local!ea, "argumentoEconomico", null))), {'RT:SCA2 Ejecucion Argumento'('RT:SCA2 Ejecucion Argumento.idSolicitud': pv!idSolicitud, 'RT:SCA2 Ejecucion Argumento.idTarea': pv!idTarea, 'RT:SCA2 Ejecucion Argumento.numPoliza': tostring(index(pv!resultado, "poliza", null)), 'RT:SCA2 Ejecucion Argumento.lineaNegocio': tointeger(index(local!ea, "lineaNegocio", null)), 'RT:SCA2 Ejecucion Argumento.codTpArg': local!cod, 'RT:SCA2 Ejecucion Argumento.descArg': left(tostring(index(local!ea, "descTipoArgumento", null)), 100), 'RT:SCA2 Ejecucion Argumento.codIdCampana': left(tostring(index(local!ea, "codIdCampana", null)), 30), 'RT:SCA2 Ejecucion Argumento.resultado': if(local!ef = "3", "POSITIVO", "NEGATIVO"), 'RT:SCA2 Ejecucion Argumento.mcaEstadoFinal': local!ef, 'RT:SCA2 Ejecucion Argumento.mcaEconomico': if(a!isNullOrEmpty(local!eco), null, if(contains({"S", "1", "TRUE"}, local!eco), "S", "N")), 'RT:SCA2 Ejecucion Argumento.mcaRegateable': index(local!reg, 'RT:SCA2 Cat Tipo Argumento.regateable', null), 'RT:SCA2 Ejecucion Argumento.numTreboles': if(local!ef = "3", tointeger(index(local!ea, "numBonAplic", null)), null), 'RT:SCA2 Ejecucion Argumento.perfilUsuario': tostring(index(local!ea, "codPerfil", null)), 'RT:SCA2 Ejecucion Argumento.usuario': tostring(pv!iniciadorProcesoPadre), 'RT:SCA2 Ejecucion Argumento.fecha': now())})`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `ejArgErr`<br>`Error` → `ejArgErrMsg` | → N372 (encadenada) | R: `sca2_cat_tipo_argumento`<br>W: `sca2_ejecucion_argumento` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `ejArgErr`<br>`Error` → `ejArgErrMsg` |
| **N371 ¿Argumento cerrado?**<br>XOR · `core.4` | — | — | C1 → N370 · Sí: `and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","3","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),""))))`<br>→ N350 · D · Sin grabación de argumento (encadenada) | — | No verificado |
| **N372 ¿Grabacion argumento fallida?**<br>XOR · `core.4` | — | — | C1 → N373 · Sí: `a!defaultValue(pv!ejArgErr, false)`<br>→ N350 · D · Sin fallo de grabación (encadenada) | — | → N350 · D · Sin fallo de grabación (encadenada) |
| **N373 Anotar fallo grabacion argumento**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `INITIATOR` | `Records` `={'RT:SCA2 Error'('RT:SCA2 Error.idSolicitud': pv!idSolicitud, 'RT:SCA2 Error.comando': index(split(pv!nombreProcesoPadre, " - "), 1, pv!nombreProcesoPadre), 'RT:SCA2 Error.nodo': "Grabar ejecucion argumento", 'RT:SCA2 Error.codigo': "EJEC_ARG_FAIL", 'RT:SCA2 Error.mensaje': "No se pudo grabar la ejecucion del argumento (Cuadro de Gestion); el cierre siguio igual: " & a!defaultValue(pv!ejArgErrMsg, ""), 'RT:SCA2 Error.payload': a!toJson(a!map(idTarea: pv!idTarea, estadoFinalizar: index(pv!resultado, "estadoFinalizar", null), ejecucionArgumento: index(pv!resultado, "ejecucionArgumento", null))), 'RT:SCA2 Error.intentos': 1, 'RT:SCA2 Error.estado': "DESCARTADO", 'RT:SCA2 Error.fechaCreacion': now(), 'RT:SCA2 Error.fechaResolucion': now())}`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) | → N350 (encadenada) | W: `sca2_error` | `PauseOnError` `=false()`<br>`ErrorOccurred` (sin destino expuesto)<br>`Error` (sin destino expuesto) |
| **N9010 Devolver: decidir**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"DECIDIR"` → `destinoBloque` | → N2 (encadenada) | — | No verificado |
| **N9011 Devolver: error**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"ERROR"` → `destinoBloque` | → N2 (encadenada) | — | No verificado |
| **N9012 Devolver: transicion ok**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `"TRANSICION_OK"` → `destinoBloque` | → N2 (encadenada) | — | No verificado |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N312 · Capturar error documentos | `wrCodigo ← "DOC_GD_FAIL"` |
| N321 · Capturar error CA | `wrCodigo ← "FINALIZAR_CA_ERROR"` |
| N353 · Capturar error Finalizar Solicitud | `wrCodigo ← "FINALIZAR_SOLICITUD_ERROR"` |
| N362 · Registrar llamada Finalizar CA PCA | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |
| N363 · Registrar llamada Aceptar Autorizacion | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |
| N364 · Registrar llamada Finalizar Solicitud | `SCA2 Llamada Servicio.resultado = if(a!defaultValue(pv!llamadaOk, false), "OK", "ERROR")` |
| N370 · Grabar ejecucion argumento | `SCA2 Ejecucion Argumento.resultado = if(local!ef = "3", "POSITIVO", "NEGATIVO")` |
| N373 · Anotar fallo grabacion argumento | `SCA2 Error.codigo = "EJEC_ARG_FAIL"`<br>`SCA2 Error.estado = "DESCARTADO"` |

## SCA2 CMD Regularizar caducidad 15789198 {#sca2-cmd-regularizar-caducidad-15789198}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0c6-0efd-8000-dd43-7f0000014e7a` / `2.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `DESIGNER` × 2 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `idSolicitud` | Text | Parámetro obligatorio | No expuesto | Consumida por Cargar solicitud; usos: N11, N3, N6 |
| `sol` | Map | Variable | No expuesto | Consumida por ¿Regularización autorizada para el caso?; usos: N3, N6 |
| `wrErr` | Boolean | Variable | No expuesto | Asignada por Registrar caducidad local; destinos: N6 |
| `wrErrMsg` | Text | Variable | No expuesto | Asignada por Registrar caducidad local; destinos: N6 |
| `idTarea` | Text | Variable | `"930"` | Consumida por Registrar caducidad local; usos: N6 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Start"])
    n1 -->  n11
    n2(["N2 · End"])
    n3{"N3 · ¿Regularización autorizada para el caso?"}
    %% N3 C1 → N6: and( pv!idSolicitud = "15789198", index(a!queryRecordType(recordType: 'RT:SCA2 Llamada Servicio', fields: {'RT:SCA2 Llamada Servicio.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Llamada Servicio.id', operator: "=", value: 1418), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.idSolicitud', operator: "=", value: "15789198"), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.processId', operator: "=", value: 13473794), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.comando', operator: "=", value: "SCA2 CMD Caducar"), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.nodo', operator: "=", value: "Finalizar Solicitud"), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.servicio', operator: "=", value: "SCA2_finalizarSolicitudIntegracion"), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.codigoHttp', operator: "=", value: 200), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.resultado', operator: "=", value: "OK")}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true), "totalCount", 0) = 1, index(a!queryRecordType(recordType: 'RT:SCA2 Solicitud', fields: {'RT:SCA2 Solicitud.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: "=", value: 567), a!queryFilter(field: 'RT:SCA2 Solicitud.idSolicitud', operator: "=", value: "15789198"), a!queryFilter(field: 'RT:SCA2 Solicitud.estadoSolicitud', operator: "=", value: "ERROR"), a!queryFilter(field: 'RT:SCA2 Solicitud.estadoTarea', operator: "=", value: "PENDIENTE"), a!queryFilter(field: 'RT:SCA2 Solicitud.nivelIntervencion', operator: "=", value: 1)}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true), "totalCount", 0) = 1, index(a!queryRecordType(recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Tarea.id', operator: "=", value: 930), a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: "15789198"), a!queryFilter(field: 'RT:SCA2 Tarea.estado', operator: "=", value: "PENDIENTE")}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true), "totalCount", 0) = 1, index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', fields: {'RT:SCA2 Transicion.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Transicion.id', operator: "=", value: 3600), a!queryFilter(field: 'RT:SCA2 Transicion.idSolicitud', operator: "=", value: "15789198"), a!queryFilter(field: 'RT:SCA2 Transicion.claveIdempotencia', operator: "=", value: "SCA2 CMD Caducar|15789198|1"), a!queryFilter(field: 'RT:SCA2 Transicion.resultado', operator: "=", value: "ERROR")}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true), "totalCount", 0) = 1, now() >= a!defaultValue(index(index(pv!sol, "estado", null), "caducidadTarea", null), adddays(now(), 1)), not(index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"in", value: {rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Caducar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), "SCA2 CMD Caducar|" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))}), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"in", value:{"OK","SKIP"})}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0) )
    n3 -->|"C1 · Sí"| n6
    n3 -->|"D · No"| n2
    n6["N6 · Registrar caducidad local"]
    n6 -->  n2
    n11["N11 · Cargar solicitud"]
    n11 -->  n3
```

![Grafo de SCA2 CMD Regularizar caducidad 15789198](img/89-bpm-sca2-cmd-regularizar-caducidad-15789198.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Start**<br>Start Node · `core.0` | — | — | → N11 | — | No verificado |
| **N2 End**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N3 ¿Regularización autorizada para el caso?**<br>XOR · `core.4` | — | — | C1 → N6 · Sí: `and( pv!idSolicitud = "15789198", index(a!queryRecordType(recordType: 'RT:SCA2 Llamada Servicio', fields: {'RT:SCA2 Llamada Servicio.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Llamada Servicio.id', operator: "=", value: 1418), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.idSolicitud', operator: "=", value: "15789198"), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.processId', operator: "=", value: 13473794), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.comando', operator: "=", value: "SCA2 CMD Caducar"), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.nodo', operator: "=", value: "Finalizar Solicitud"), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.servicio', operator: "=", value: "SCA2_finalizarSolicitudIntegracion"), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.codigoHttp', operator: "=", value: 200), a!queryFilter(field: 'RT:SCA2 Llamada Servicio.resultado', operator: "=", value: "OK")}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true), "totalCount", 0) = 1, index(a!queryRecordType(recordType: 'RT:SCA2 Solicitud', fields: {'RT:SCA2 Solicitud.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Solicitud.id', operator: "=", value: 567), a!queryFilter(field: 'RT:SCA2 Solicitud.idSolicitud', operator: "=", value: "15789198"), a!queryFilter(field: 'RT:SCA2 Solicitud.estadoSolicitud', operator: "=", value: "ERROR"), a!queryFilter(field: 'RT:SCA2 Solicitud.estadoTarea', operator: "=", value: "PENDIENTE"), a!queryFilter(field: 'RT:SCA2 Solicitud.nivelIntervencion', operator: "=", value: 1)}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true), "totalCount", 0) = 1, index(a!queryRecordType(recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Tarea.id', operator: "=", value: 930), a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: "15789198"), a!queryFilter(field: 'RT:SCA2 Tarea.estado', operator: "=", value: "PENDIENTE")}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true), "totalCount", 0) = 1, index(a!queryRecordType(recordType: 'RT:SCA2 Transicion', fields: {'RT:SCA2 Transicion.id'}, filters: a!queryLogicalExpression(operator: "AND", filters: {a!queryFilter(field: 'RT:SCA2 Transicion.id', operator: "=", value: 3600), a!queryFilter(field: 'RT:SCA2 Transicion.idSolicitud', operator: "=", value: "15789198"), a!queryFilter(field: 'RT:SCA2 Transicion.claveIdempotencia', operator: "=", value: "SCA2 CMD Caducar&#124;15789198&#124;1"), a!queryFilter(field: 'RT:SCA2 Transicion.resultado', operator: "=", value: "ERROR")}), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1), fetchTotalCount: true), "totalCount", 0) = 1, now() >= a!defaultValue(index(index(pv!sol, "estado", null), "caducidadTarea", null), adddays(now(), 1)), not(index(a!queryRecordType( recordType: 'RT:SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'RT:SCA2 Transicion.claveIdempotencia', operator:"in", value: {rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Caducar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), "SCA2 CMD Caducar&#124;" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))}), a!queryFilter(field:'RT:SCA2 Transicion.resultado', operator:"in", value:{"OK","SKIP"})}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0) )`<br>→ N2 · D · No | Llamadas: `SCA2_claveIdempotencia`<br>R: `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | C1 → N6 · Sí |
| **N6 Registrar caducidad local**<br>Write Records and Related Records · `internal3.write_records_to_source_23r3`<br>runAs `DESIGNER` | `Records` `=a!localVariables( local!tarea: index(index(a!queryRecordType( recordType: 'RT:SCA2 Tarea', fields: {'RT:SCA2 Tarea.id'}, filters: a!queryLogicalExpression( operator: "AND", filters: { a!queryFilter(field: 'RT:SCA2 Tarea.idSolicitud', operator: "=", value: pv!idSolicitud), a!queryFilter(field: 'RT:SCA2 Tarea.estado', operator: "=", value: "PENDIENTE"), a!queryFilter(field: 'RT:SCA2 Tarea.id', operator: "=", value: tointeger(pv!idTarea), applyWhen: a!isNotNullOrEmpty(pv!idTarea)) } ), pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1, sort: a!sortInfo(field: 'RT:SCA2 Tarea.id', ascending: false)) ).data, 1, null), 'RT:SCA2 Tarea.id', null), {if(a!isNullOrEmpty(local!tarea), {}, 'RT:SCA2 Tarea'( 'RT:SCA2 Tarea.id': local!tarea, 'RT:SCA2 Tarea.estado': "COMPLETADA", 'RT:SCA2 Tarea.fechaCierre': now() )), 'RT:SCA2 Solicitud'('RT:SCA2 Solicitud.id': index(index(pv!sol,"estado",null),"id",null), 'RT:SCA2 Solicitud.estadoSolicitud': "CADUCADA", 'RT:SCA2 Solicitud.estadoTarea': "COMPLETADA", 'RT:SCA2 Solicitud.procesoActivo': null(), 'RT:SCA2 Solicitud.version': a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0) + 1, 'RT:SCA2 Solicitud.modifiedAt': now(), 'RT:SCA2 Solicitud.modifiedBy': pp!initiator), 'RT:SCA2 Transicion'('RT:SCA2 Transicion.duracionMs': rule!SCA2_calcularDuracionMs(inicio: pp!starttime), 'RT:SCA2 Transicion.idSolicitud': pv!idSolicitud, 'RT:SCA2 Transicion.comando': "SCA2 CMD Caducar", 'RT:SCA2 Transicion.estadoOrigen': index(index(pv!sol,"estado",null),"estadoSolicitud",null), 'RT:SCA2 Transicion.estadoDestino': "CADUCADA", 'RT:SCA2 Transicion.claveIdempotencia': "SCA2 CMD Caducar&#124;" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), 'RT:SCA2 Transicion.resultado': "OK", 'RT:SCA2 Transicion.processId': pp!id, 'RT:SCA2 Transicion.usuario': pp!initiator, 'RT:SCA2 Transicion.fecha': now()), rule!SCA2_invalidarCacheCabecera(idSolicitud: pv!idSolicitud)} )`<br>`PauseOnError` `=false()`<br>`RecordType`<br>`CaptureEvents` `0` | `RecordsUpdated` (sin destino expuesto)<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` | → N2 | Llamadas: `SCA2_calcularDuracionMs`, `SCA2_invalidarCacheCabecera`<br>R: `sca2_datos_cabecera`, `sca2_tarea`<br>W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | `PauseOnError` `=false()`<br>`ErrorOccurred` → `wrErr`<br>`Error` → `wrErrMsg` |
| **N11 Cargar solicitud**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `DESIGNER` | `sol` `= rule!SCA2_cargarSolicitud(pv!idSolicitud)` → `sol` | — | → N3 | Llamadas: `SCA2_cargarSolicitud`<br>R: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud` | No verificado |

### Estados, idempotencia y códigos

| Nodo | Asignaciones o mapeos observados |
| ----------------------- | ------------------------------------------------------------------------- |
| N6 · Registrar caducidad local | `SCA2 Tarea.estado = "COMPLETADA"`<br>`SCA2 Solicitud.estadoSolicitud = "CADUCADA"`<br>`SCA2 Solicitud.estadoTarea = "COMPLETADA"`<br>`SCA2 Transicion.estadoOrigen = index(index(pv!sol,"estado",null),"estadoSolicitud",null)`<br>`SCA2 Transicion.estadoDestino = "CADUCADA"`<br>`SCA2 Transicion.claveIdempotencia = "SCA2 CMD Caducar&#124;" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))`<br>`SCA2 Transicion.resultado = "OK"` |

## SCA2 TEST Resultado Hijo 6bee8155 {#sca2-test-resultado-hijo-6bee8155}

| Dato | Configuración publicada / contraste |
| ------------------ | ----------------------------------------------------------------- |
| UUID / versión | `0001f0cc-123c-8000-ddfc-7f0000014e7a` / `2.0` |
| Constante(s) | Ninguna referencia por valor en las constantes SCA2 inventariadas; otras referencias no verificadas |
| Arranque desde PM | No se identificó un arco inverso en el conjunto SCA2; otros arranques no verificados |
| Interfaces (arranques estáticos) | No verificado |
| Índice de dependientes adicional | Sin otros dependientes en la respuesta |
| Timer / TM / API | Arranque adicional no verificado; no se infiere que no exista |
| runAs | `INITIATOR` × 1 |
| Limpieza | `AUTO_DELETE`; `autoDeleteDelay=1` día(s); `autoArchiveDelay=7` también figura en la respuesta, no es la acción seleccionada |
| Alertas de proceso | `alertConfigured=true`; `alertUsesGroups=true`; identidades de destinatarios no verificadas |

### Parámetros y variables

| Nombre | Tipo | Rol | Inicial | Finalidad / referencias |
| -------------------- | --------------- | ------------- | ------------- | ---------------------------------------------- |
| `caso` | Text | Parámetro opcional | No expuesto | Consumida por ¿Mantener la instancia abierta?; usos: N25, N27 |
| `estadoSync` | Text | Variable | No expuesto | Asignada por Evaluar manifiesto simulado; destinos: N27 |
| `manifiesto` | Text | Variable | No expuesto | Asignada por Evaluar manifiesto simulado; destinos: N27 |

### Grafo y rutas

```mermaid
flowchart TD
    n1(["N1 · Inicio manual"])
    n1 -->  n25
    n2(["N2 · Fin"])
    n25{"N25 · ¿Mantener la instancia abierta?"}
    %% N25 C1 → N26: pv!caso = "ABIERTA"
    n25 -->|"C1 · Sí · pv!caso = #34;ABIERTA#34;"| n26
    n25 -->|"D · No"| n27
    n26["N26 · Esperar el plazo de aviso"]
    n26 -->  n2
    n27["N27 · Evaluar manifiesto simulado"]
    n27 -->  n2
```

![Grafo de SCA2 TEST Resultado Hijo 6bee8155](img/89-bpm-sca2-test-resultado-hijo-6bee8155.png)

### Detalle nodo por nodo

| Nodo y tipo | Entradas | Salidas | Rutas y condiciones | Reglas, integración y persistencia | Fallo expuesto |
| ----------------------- | -------------------------------- | --------------------------- | ----------------------- | ------------------------- | ------------- |
| **N1 Inicio manual**<br>Start Node · `core.0` | — | — | → N25 | — | No verificado |
| **N2 Fin**<br>End Node · `core.1` | — | — | Evento: `TERMINATE` | — | No verificado |
| **N25 ¿Mantener la instancia abierta?**<br>XOR · `core.4` | — | — | C1 → N26 · Sí: `pv!caso = "ABIERTA"`<br>→ N27 · D · No | — | No verificado |
| **N26 Esperar el plazo de aviso**<br>Intermediate Consuming Event · `event.timer` | `delayUntil` `now() + intervalds(0,0,45)` | — | → N2 | — | No verificado |
| **N27 Evaluar manifiesto simulado**<br>Unattended Multiple Questions · Script Task · `internal.16`<br>runAs `INITIATOR` | — | `if(pv!caso = "VERIFICADA", "{claves, ids}", if(pv!caso = "SIN_TRASLADO", "{}", "{ids}"))` → `manifiesto`<br>`if(pv!caso = "VERIFICADA", "VERIFICADA", if(pv!caso = "SIN_TRASLADO", "SIN_TRASLADO", "ERROR"))` → `estadoSync` | → N2 | — | No verificado |

### Estados, idempotencia y códigos

No se identificaron asignaciones de estado de solicitud/tarea, clave de transición o código BPM en los nodos examinados; los efectos indirectos o de ejecución no están verificados.

## Matriz PM → integraciones y servicios

Integraciones verificadas por UUID de un nodo o por llamada estática en la cadena de reglas SCA2. No se ejecutó ninguna llamada. ANL/Verti/TM por subproceso figuran en el árbol; ejecuciones Appian de correo y alertas se indican aquí aparte. No se expande automáticamente el interior de otro PM en la fila del llamador.

**SCA2 CMD CrearAccion.** CMP API Clients: `SCA2_APIClients_Address`, `SCA2_APIClients_Benefits`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_search`; CMP API Webservices: `SCA2_determinarContactoREST`; CMP LoopBack: `SCA2_guardarContactoIntegracion`, `SCA2_refrescarCacheCabeceraIntegracion`; SCAC SCA Core7: `SCA2_altaAccAdmIntegracion`, `SCA2_altaContraAnulIntegracion`, `SCA2_consultaDetalleSolicitudIntegracion`, `SCA2_consultarSolicitudesIntegracion`, `SCA2_crearAutorizacionIntegracion`, `SCA2_guardarMecanizacionIntegracion`, `SCA2_insertarNotificacionExternaIntegracion`, `SCA2_insertarObservacionesIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_visualizarDatosSolicitudIntegracion`; SCAC SCA Esb: `SCA2_comprobarPropietarioIntegracion`, `SCA2_consultaClaveIntegracion`, `SCA2_consultaPropiedadClaveIntegracion`; SCAC SCA Soa7: `SCA2_CargaGestionPCAIntegration`, `SCA2_consultarPolizasIntegracion`; SCAC SCA Webservice: `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`; SCAC SCA Webservice APP-SCAN: `SCA2_consultaReservaPrima`; SCAC WEBSERVICES VIDA: `SCA2_consultaClaveVida`, `SCA2_consultarPolizaVidaRiesgoIntegracion`; SCAC WPORTALINTERNO VIDA: `SCA2_consultaEstructuraComercialVida`; Subproceso compartido / destino: `N36 CMP Inducir Cliente Completo (inducción Verti) · 0002ea05-adcc-8000-8c7a-7f0000014e7a`

**SCA2 CMD Decidir.** Appian (notificación): `Send E-Mail N18`; CMP API Clients: `SCA2_APIClients_Address`, `SCA2_APIClients_Benefits`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_search`; CMP LoopBack: `SCA2_refrescarCacheCabeceraIntegracion`; SCAC SCA Core7: `SCA2_consultaDetalleSolicitudIntegracion`, `SCA2_consultarNotificacionesExtIntegracion`, `SCA2_consultarSolicitudesIntegracion`, `SCA2_insertarNotificacionExternaIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_visualizarDatosSolicitudIntegracion`; SCAC SCA Esb: `SCA2_comprobarPropietarioIntegracion`, `SCA2_consultaClaveIntegracion`, `SCA2_consultaPropiedadClaveIntegracion`; SCAC SCA Soa7: `SCA2_CargaGestionPCAIntegration`, `SCA2_consultarPolizasIntegracion`; SCAC SCA Webservice: `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`, `SCA2_scaServiciosReglas`; SCAC SCA Webservice APP-SCAN: `SCA2_consultaReservaPrima`; SCAC WEBSERVICES VIDA: `SCA2_consultaClaveVida`, `SCA2_consultarPolizaVidaRiesgoIntegracion`; SCAC WPORTALINTERNO VIDA: `SCA2_consultaEstructuraComercialVida`

**SCA2 CMD CompletarAccion.** SCAC SCA Core7: `SCA2_aceptarAutorizacionIntegracion`, `SCA2_consultaGestionIntegracion`, `SCA2_consultaImprIntegracion`, `SCA2_consultarDocumentosIntegracion`, `SCA2_finalizarContraAnulPcaIntegracion`, `SCA2_finalizarSolicitudIntegracion`, `SCA2_guardarAutorizacionIntegracion`, `SCA2_guardarImprIntegracion`, `SCA2_modificarCrearDocumentoCartaIntegracion`, `SCA2_modificarCrearDocumentoDniIntegracion`, `SCA2_modificarCrearDocumentosAdminIntegracion`; SCAC SCA WEBSERVICE SEARCH: `SCA2_searchDocumentosIntegracion`; SCAC SCA Webservices Documentacion: `SCA2_altaDocumentoIntegracion`

**SCA2 CMD Finalizar.** CMP API Clients: `SCA2_APIClients_Address`, `SCA2_APIClients_Benefits`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_search`; CMP LoopBack: `SCA2_refrescarCacheCabeceraIntegracion`; SCAC SCA Core7: `SCA2_actualizarMecanizacionIntegracion`, `SCA2_consultaDetalleSolicitudIntegracion`, `SCA2_consultaGestionIntegracion`, `SCA2_consultarSolicitudesIntegracion`, `SCA2_finalizarSolicitudIntegracion`, `SCA2_insertarNotificacionExternaIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_visualizarDatosSolicitudIntegracion`; SCAC SCA Esb: `SCA2_comprobarPropietarioIntegracion`, `SCA2_consultaClaveIntegracion`, `SCA2_consultaPropiedadClaveIntegracion`; SCAC SCA Soa7: `SCA2_CargaGestionPCAIntegration`, `SCA2_consultarEquiposIntegracion`, `SCA2_consultarPolizasIntegracion`; SCAC SCA Webservice: `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`; SCAC SCA Webservice APP-SCAN: `SCA2_consultaReservaPrima`; SCAC WEBSERVICES VIDA: `SCA2_consultaClaveVida`, `SCA2_consultarPolizaVidaRiesgoIntegracion`; SCAC WPORTALINTERNO VIDA: `SCA2_consultaEstructuraComercialVida`

**SCA2 CMD Alta.** CMP API Clients: `SCA2_APIClients_Address`, `SCA2_APIClients_Benefits`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_search`; CMP LoopBack: `SCA2_refrescarCacheCabeceraIntegracion`; SCAC SCA Core7: `SCA2_consultarSolicitudesIntegracion`, `SCA2_generarStudAnul`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`; SCAC SCA Esb: `SCA2_consultaClaveIntegracion`, `SCA2_consultaPropiedadClaveIntegracion`; SCAC SCA Soa7: `SCA2_consultarPolizasIntegracion`; SCAC SCA Webservice: `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`; SCAC SCA Webservice APP-SCAN: `SCA2_consultaReservaPrima`; SCAC WEBSERVICES VIDA: `SCA2_consultaClaveVida`, `SCA2_consultarPolizaVidaRiesgoIntegracion`; SCAC WPORTALINTERNO VIDA: `SCA2_consultaEstructuraComercialVida`

**SCA2 CMD Mecanizar.** CMP API Clients: `SCA2_APIClients_Address`, `SCA2_APIClients_Benefits`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_search`; CMP API Webservices: `SCA2_determinarContactoREST`; CMP LoopBack: `SCA2_guardarContactoIntegracion`, `SCA2_refrescarCacheCabeceraIntegracion`; SCAC SCA Core7: `SCA2_actualizarMecanizacionIntegracion`, `SCA2_consultaDetalleSolicitudIntegracion`, `SCA2_consultaGestionIntegracion`, `SCA2_consultarCabeceraIntegracion`, `SCA2_consultarSolicitudesIntegracion`, `SCA2_crearAutorizacionIntegracion`, `SCA2_guardarAutorizacionIntegracion`, `SCA2_guardarMecanizacionIntegracion`, `SCA2_insertarNotificacionExternaIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`, `SCA2_visualizarDatosSolicitudIntegracion`; SCAC SCA Esb: `SCA2_comprobarPropietarioIntegracion`, `SCA2_consultaClaveIntegracion`, `SCA2_consultaPropiedadClaveIntegracion`, `SCA2_obtenerEstComNuumaIntegracion`; SCAC SCA Soa7: `SCA2_CargaGestionPCAIntegration`, `SCA2_consultarEquiposIntegracion`, `SCA2_consultarPolizasIntegracion`; SCAC SCA Webservice: `SCA2_bloquearPolizaEnCentralIntegracion`, `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`, `SCA2_consultarUltimaGestionIntegracion`; SCAC SCA Webservice APP-SCAN: `SCA2_consultaReservaPrima`; SCAC WEBSERVICES VIDA: `SCA2_consultaClaveVida`, `SCA2_consultarPolizaVidaRiesgoIntegracion`; SCAC WPORTALINTERNO VIDA: `SCA2_consultaEstructuraComercialVida`; Subproceso compartido / destino: `N301 ANL Alta (externo al inventario SCA2) · 0002ea90-3244-8000-afaa-7f0000014e7a`, `N334 CMP Inducir Cliente Completo (inducción Verti) · 0002ea05-adcc-8000-8c7a-7f0000014e7a`

**SCA2 CMD Caducar.** SCAC SCA Core7: `SCA2_finalizarSolicitudIntegracion`

**SCA2 CMD BarridoCaducidad.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 CMD Posponer.** SCAC SCA Core7: `SCA2_actualizarSolicitudIntegracion`, `SCA2_consultarAccAdmIntegracion`, `SCA2_consultarDocumentosIntegracion`, `SCA2_finalizarContraAnulPcaIntegracion`, `SCA2_guardarAccAdmIntegracion`, `SCA2_guardarAutorizacionIntegracion`, `SCA2_insertarNotificacionExternaIntegracion`, `SCA2_insertarObservacionesIntegracion`, `SCA2_modificarCrearDocumentoCartaIntegracion`, `SCA2_modificarCrearDocumentoDniIntegracion`, `SCA2_modificarCrearDocumentosAdminIntegracion`, `SCA2_pBuscarPolizaIntegracion`; SCAC SCA Soa7: `SCA2_CargaGestionPCAIntegration`; SCAC SCA WEBSERVICE SEARCH: `SCA2_searchDocumentosIntegracion`; SCAC SCA Webservices Documentacion: `SCA2_altaDocumentoIntegracion`

**SCA2 CMD ObtenerDocumentoGD.** SCAC SCA Webservices Documentacion: `SCA2_consultaDocumentoIntegracion`

**SCA2 CMD GenerarPdf.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 CMD MarcarErrorRelanzado.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 CMD MecanizarNSE.** SCAC SCA Core7: `SCA2_actualizarMecanizacionIntegracion`, `SCA2_crearAutorizacionIntegracion`, `SCA2_finalizarSolicitudIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`; SCAC SCA Soa7: `SCA2_consultarEquiposIntegracion`, `SCA2_consultarPolizasIntegracion`; SCAC WEBSERVICES VIDA: `SCA2_consultarPolizaVidaRiesgoIntegracion`; Subproceso compartido / destino: `N23 Destino por constante externa; UUID no verificado (véase entrada del nodo)`, `N30 ANL OS FinalizarMecanizacion · 0012eabd-4050-8000-bc63-7f0000014e7a`

**SCA2 Batch Mecanizacion NSE.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 CMD RefrescarCacheCabecera.** CMP API Clients: `SCA2_APIClients_Address`, `SCA2_APIClients_Benefits`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_search`; SCAC SCA Core7: `SCA2_consultarSolicitudesIntegracion`, `SCA2_obtenerDatosProductorIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`; SCAC SCA Esb: `SCA2_consultaClaveIntegracion`; SCAC SCA Soa7: `SCA2_consultarPolizasIntegracion`; SCAC SCA Webservice: `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarPlanPagoPorPolizaIntegracion`, `SCA2_consultarSiniestrosAutosIntegracion`; SCAC SCA Webservice APP-SCAN: `SCA2_consultaReservaPrima`; SCAC WEBSERVICES VIDA: `SCA2_consultaClaveVida`, `SCA2_consultarPolizaVidaRiesgoIntegracion`; SCAC WPORTALINTERNO VIDA: `SCA2_consultaEstructuraComercialVida`

**SCA2 CMD ProcesarLoteErrores.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 Batch Reserva Prima.** Appian (notificación): `Send E-Mail N107`; Subproceso compartido / destino: `N105 TM Add Transactions to Job Type · 0002e3ab-560e-8000-855d-014d98014d98`, `N106 TM Mark Transaction as Complete · 0002e398-aab5-8000-855d-014d98014d98`

**SCA2 CMD Procesar Reserva Prima.** Appian (notificación): `Send E-Mail N117`; SCAC SCA Core7: `SCA2_pBuscarPolizaIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`; SCAC SCA Soa7: `SCA2_consultarPolizasIntegracion`; SCAC SCA Webservice APP-SCAN: `SCA2_consultaReservaPrima`; SCAC WEBSERVICES VIDA: `SCA2_consultarPolizaVidaRiesgoIntegracion`; Sistema no verificado: `a9fcea95-60c0-4676-9c30-4613701d81b9`; Subproceso compartido / destino: `N108 ANL OSS AltaSGO · 0002eaaa-9908-8000-b535-7f0000014e7a`

**SCA2 Batch Reintentar Finalizaciones.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 CMD SimularArchivoHistorico.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 CMD TraspasarArchivoHistorico.** Appian (notificación): `Send Alert N126`

**SCA2 CMD SimularArchivoHistorico_HistPiloto.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 CMD ArchivoHistoricoNocturno.** Appian (notificación): `Send Alert N17`, `Send Alert N24`

**SCA2 CMD ProcesarLoteErrores Candidato INBOX38.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 SUB MecanizarNSE Crear y Registrar Autorización.** SCAC SCA Core7: `SCA2_crearAutorizacionIntegracion`

**SCA2 CMD MecanizarNSE Candidato INBOX38.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 SUB CrearAccion Alta CORE y Registro de Acción.** SCAC SCA Core7: `SCA2_altaAccAdmIntegracion`, `SCA2_altaContraAnulIntegracion`, `SCA2_crearAutorizacionIntegracion`, `SCA2_guardarMecanizacionIntegracion`, `SCA2_insertarObservacionesIntegracion`

**SCA2 CMD Guardar Variable de Aplicación.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 CMD Caducar TM.** Subproceso compartido / destino: `N8 TM Mark Transaction as Complete · 0002e398-aab5-8000-855d-014d98014d98`

**SCA2 CMD Encolar Caducidad TM.** Subproceso compartido / destino: `N9 TM Add Transactions to Job Type · 0002e3ab-560e-8000-855d-014d98014d98`

**SCA2 CMD GuardarEjecucionArgumentos.** SCAC SCA Core7: `SCA2_guardarEjecuArgIntegracion`

**SCA2 SUB Mecanizar Espera y Gestión ANL.** SCAC SCA Core7: `SCA2_actualizarMecanizacionIntegracion`, `SCA2_guardarAutorizacionIntegracion`, `SCA2_pBuscarPolizaIntegracion`, `SCA2_pObtenerPolizaFechaIntegracion`; SCAC SCA Soa7: `SCA2_consultarEquiposIntegracion`, `SCA2_consultarPolizasIntegracion`; SCAC WEBSERVICES VIDA: `SCA2_consultarPolizaVidaRiesgoIntegracion`

**SCA2 CMD CompletarAccion Designer Candid.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 SUB CompletarAccion Documentos y Cierre Externo.** SCAC SCA Core7: `SCA2_aceptarAutorizacionIntegracion`, `SCA2_consultaGestionIntegracion`, `SCA2_consultaImprIntegracion`, `SCA2_consultarDocumentosIntegracion`, `SCA2_finalizarContraAnulPcaIntegracion`, `SCA2_finalizarSolicitudIntegracion`, `SCA2_guardarAutorizacionIntegracion`, `SCA2_guardarImprIntegracion`, `SCA2_modificarCrearDocumentoCartaIntegracion`, `SCA2_modificarCrearDocumentoDniIntegracion`, `SCA2_modificarCrearDocumentosAdminIntegracion`; SCAC SCA WEBSERVICE SEARCH: `SCA2_searchDocumentosIntegracion`; SCAC SCA Webservices Documentacion: `SCA2_altaDocumentoIntegracion`

**SCA2 CMD Regularizar caducidad 15789198.** Ninguna integración identificada; dependencias dinámicas no verificadas.

**SCA2 TEST Resultado Hijo 6bee8155.** Ninguna integración identificada; dependencias dinámicas no verificadas.

## Matriz PM → tablas / records

Alcance: nodos y reglas SCA2 inspeccionadas. No incluye el I/O interno de otros PMs; el SQL se contrasta solo con el script versionado, no contra una ejecución ni contra el código de la rutina desplegada en TEST.

| Modelo | R (lectura) | W/D (escritura/borrado) | S (sincronización) / SQL |
| --------------------------- | --------------------------- | --------------------------- | ------------------------------- |
| SCA2 CMD CrearAccion | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | W: `sca2_error`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — |
| SCA2 CMD Decidir | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_transicion` | W: `sca2_datos_basicos_solicitud`, `sca2_datos_perfiles_pca`, `sca2_error`, `sca2_solicitud`, `sca2_transicion` | — |
| SCA2 CMD CompletarAccion | `sca2_adjunto_compraventa`, `sca2_cat_tipo_argumento`, `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | W: `sca2_adjunto_compraventa`, `sca2_datos_solicitud`, `sca2_ejecucion_argumento`, `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion`, `sca2_trazabilidad_cliente` | — |
| SCA2 CMD Finalizar | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_transicion` | W: `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_transicion` | `sca2_pm_capturar_reintento_fin`: R: sca2_solicitud, sca2_reintento_fin_veto_manual; W: sca2_reintento_fin |
| SCA2 CMD Alta | `sca2_datos_cabecera`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud` | W: `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_llamada_servicio`, `sca2_niveles_cobertura_autos`, `sca2_otras_solicitudes_cabecera`, `sca2_solicitud`, `sca2_transicion`, `sca2_trazabilidad_cliente` | — |
| SCA2 CMD Mecanizar | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | W: `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — |
| SCA2 CMD Caducar | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | W: `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — |
| SCA2 CMD BarridoCaducidad | — | — | — |
| SCA2 CMD Posponer | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_transicion` | W: `sca2_datos_basicos_solicitud`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — |
| SCA2 CMD ObtenerDocumentoGD | `sca2_error` | W: `sca2_error` | — |
| SCA2 CMD GenerarPdf | — | — | — |
| SCA2 CMD MarcarErrorRelanzado | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud` | W: `sca2_error` | `sca2_error`<br>`sca2_pm_reservar_manual_fin`: R: sca2_reintento_fin_config; R/W: sca2_reintento_fin, sca2_error; W: sca2_reintento_fin_veto_manual |
| SCA2 CMD MecanizarNSE | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_transicion` | W: `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — |
| SCA2 Batch Mecanizacion NSE | `sca2_solicitud` | — | — |
| SCA2 CMD RefrescarCacheCabecera | `sca2_datos_cabecera`, `sca2_error`, `sca2_solicitud` | W: `sca2_datos_cabecera`, `sca2_error` | — |
| SCA2 CMD ProcesarLoteErrores | `sca2_error` | W: `sca2_error`, `sca2_transicion` | — |
| SCA2 Batch Reserva Prima | `sca2_cola_reserva_prima` | — | — |
| SCA2 CMD Procesar Reserva Prima | — | W: `ANL Anulacion (tabla no verificada)`, `sca2_cola_reserva_prima`<br>D: `sca2_cola_reserva_prima` | — |
| SCA2 Batch Reintentar Finalizaciones | — | — | `sca2_datos_cabecera`, `sca2_error`, `sca2_solicitud`, `sca2_transicion`<br>`sca2_pm_ejecutar_reintento_fin`: R: sca2_reintento_fin_config, sca2_reintento_fin_veto_manual; R/W: sca2_reintento_fin, sca2_solicitud, sca2_error, sca2_transicion; W: sca2_datos_cabecera |
| SCA2 CMD SimularArchivoHistorico | `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — | — |
| SCA2 CMD TraspasarArchivoHistorico | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_llamada_servicio`, `sca2_niveles_cobertura_autos`, `sca2_otras_solicitudes_cabecera`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_llamada_servicio`, `sca2_niveles_cobertura_autos`, `sca2_otras_solicitudes_cabecera`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion`<br>`sca2_pm_traspasar_historico`: R/W: solicitud y dependientes vivas (mueve/copias y borra origen); W: correspondientes `_hist`; R: sca2_reintento_fin. Véase relación de tablas en SQL. |
| SCA2 CMD SimularArchivoHistorico_HistPiloto | `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — | — |
| SCA2 CMD ArchivoHistoricoNocturno | `sca2_error`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — | — |
| SCA2 CMD ProcesarLoteErrores Candidato INBOX38 | `sca2_error` | W: `sca2_error`, `sca2_transicion` | — |
| SCA2 SUB MecanizarNSE Crear y Registrar Autorización | — | W: `sca2_llamada_servicio` | — |
| SCA2 CMD MecanizarNSE Candidato INBOX38 | — | — | — |
| SCA2 SUB CrearAccion Alta CORE y Registro de Acción | `sca2_tarea` | W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — |
| SCA2 CMD Guardar Variable de Aplicación | — | — | — |
| SCA2 CMD Caducar TM | `sca2_solicitud` | — | — |
| SCA2 CMD Encolar Caducidad TM | `sca2_solicitud` | — | — |
| SCA2 CMD GuardarEjecucionArgumentos | — | — | — |
| SCA2 SUB Mecanizar Espera y Gestión ANL | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_solicitud`, `sca2_tarea` | W: `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — |
| SCA2 CMD CompletarAccion Designer Candid | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_transicion` | W: `sca2_datos_solicitud`, `sca2_error`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion`, `sca2_trazabilidad_cliente` | — |
| SCA2 SUB CompletarAccion Documentos y Cierre Externo | `sca2_cat_tipo_argumento` | W: `sca2_ejecucion_argumento`, `sca2_error`, `sca2_llamada_servicio` | — |
| SCA2 CMD Regularizar caducidad 15789198 | `sca2_datos_basicos_solicitud`, `sca2_datos_cabecera`, `sca2_datos_perfiles_pca`, `sca2_datos_poliza_autos`, `sca2_datos_poliza_hogar`, `sca2_datos_poliza_vida`, `sca2_datos_productor`, `sca2_datos_solicitud`, `sca2_llamada_servicio`, `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | W: `sca2_solicitud`, `sca2_tarea`, `sca2_transicion` | — |
| SCA2 TEST Resultado Hijo 6bee8155 | — | — | — |

## Pendientes de verificación

Identidad de ejecución real, detalles de las alertas de proceso, timers de inicio, activación efectiva y concurrencia de Job Types TM, cuerpos de Web APIs, dependencias compartidas/dinámicas, valores no serializados y comportamiento en ejecución. La guarda SQL de recuperación local no se verificó (`listRecordData`: HTTP 500); no extrapolar estas fichas de TEST a PRO.

Referencias: [caducidad por acción](72-caducidad-por-accion-sca2.md), [caducidad TM](81-caducidad-nocturna-transaction-manager-sca2.md), [históricos](71-diseno-tablas-vivas-historicas-sca2.md), [alertas](78-avisos-monitorizacion-sca2.md), [variables](79-variables-aplicacion-sca2.md), [batches](batch-sca2.md), [DDL/rutinas SQL de referencia](sql/78-despliegue-produccion-sca2-completo.sql).
