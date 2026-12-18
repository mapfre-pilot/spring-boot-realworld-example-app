---
title: "SCA2 — Diseño técnico"
subtitle: "Sistema Comercial de Anulaciones · Appian TEST"
lang: es-ES
---

## 1. Arquitectura y alcance

SCA2 tramita solicitudes de anulación en **Appian Cloud**. Sus pantallas SAIL consultan tipos de registro (*record types*) y arrancan modelos de proceso por comando (`SCA2 CMD …`). El expediente no depende de una instancia única de larga duración: **Aurora PostgreSQL en AWS** conserva el estado, las tareas y las transiciones. **CORE/PCA** genera el identificador de solicitud y ejecuta las operaciones de su dominio; el servicio de reglas devuelve la siguiente acción. Appian coordina esos resultados con la persistencia local y con servicios de cliente, gestión, documentación y mecanización.

| Componente | Responsabilidad |
|---|---|
| Appian SCA2 | Site, pantallas, asignación de trabajo, comandos, errores, procesos programados y consulta de históricos. |
| AWS · `SCA2 DataBase AWS` | Conexión PostgreSQL al esquema `sca2_anulaciones`. El DDL de despliegue tiene como objetivo Aurora PostgreSQL 14. |
| Servicios corporativos | CORE/PCA, reglas, clientes, servicios de póliza y red comercial, gestiones, ANL, Verti y Documentum. SCA2 reutiliza conexiones y componentes compartidos, pero no es su propietario. |
| Entornos | El estado descrito procede de TEST (`mapfrespain-test`). La documentación de promoción identifica `mapfrespain-newreleases` como destino PRO; no se ha inspeccionado PRO ni se extrapolan valores de TEST. |

**Convivencia.** SCA y SCA2 tienen circuitos y persistencias diferenciados. La regla `SCA2_pilotoHabilitado` combina `SCA2_BOOL_PILOTO_ACTIVO` y la pertenencia a `SCA2 Piloto`. El diseño de [la ronda 80](80-convivencia-piloto-sca-sca2.md) resuelve el detalle por origen, sin convertir una solicitud legacy en SCA2; la tabla piloto puede combinar CORE y registros vivos/históricos, deduplicar por ID y mantener las altas pendientes separadas. El acceso al site nativo y sus permisos no dependen de la fachada. En TEST se leyó el interruptor a verdadero y se encontró la bifurcación a SCA2 dentro de `SCA_DecidirAccion`, pero no los mismos destinos ni todas las páginas legacy descritas en la ronda 80 (véase §4).

## 2. BPM técnico de alto nivel

![Flujo técnico de solicitud y caducidad. Las aristas representan rutas principales, no todas las condiciones internas.](img/88-sca2-bpm.png){width=93%}

```{.mermaid .repo-only}
flowchart TB
    A["SAIL · Alta"] --> B["CMD Alta · contexto y alta en CORE"]
    B --> C["CMD Decidir · servicio de reglas"]
    C --> D["CMD CrearAccion · gestión y tarea"]
    D --> E["EN_ACCION · Contra anular / Acciones administrativas"]
    E --> F["CMD CompletarAccion · documentos y resultado"]
    E --> P["CMD Posponer · nuevo plazo"]
    F -->|"Otra acción o nivel"| C
    C -->|"Mecanizar"| M["PDTE_MECANIZAR · CMD Mecanizar / MecanizarNSE"]
    D -->|"Mecanizar"| M
    F -->|"Procede cierre"| G["CMD Finalizar · CORE/PCA y SGC si aplica"]
    M -->|"Reevaluar nivel"| D
    M -->|"Cierre según rama"| G
    C -->|"Fin por decisión"| G
    G --> H["FINALIZADA"]
    F -->|"Cierre directo según rama"| I["FINALIZADA_POSITIVO / CANCELADA"]
    N["Barrido nocturno → productor TM"] --> W["Trabajador TM · ventana y elegibilidad"]
    W --> K["CMD Caducar · cerrar en CORE"]
    K --> Y["CADUCADA"]
    G -.->|"Fallo"| X["ERROR · traza y bandeja"]
    K -.->|"Fallo"| X
    C -.->|"Fallo"| X
    X --> R["Relanzar → comando y contexto de origen"]
```

| Tramo | Comportamiento técnico |
|---|---|
| Alta y decisión | `SCA2 CMD Alta` construye el contexto, llama a `SCA2_generarStudAnul`, registra la llamada, escribe solicitud y datos anexos y arranca `Decidir`. `Decidir` carga el expediente, consulta reglas y distingue decisión de detalle, ventana SGO/derivación, mecanización o finalización. Si procede, emite notificación de nivel/DUE y guarda sus referencias. |
| Creación y trabajo | `CrearAccion` tramita la gestión en CORE cuando procede, persiste asignación y tarea, y abre acción o mecanización. Puede cambiar de nivel, volver a decidir o cerrar. La capa SAIL presenta la acción según el estado, el nivel, el perfil y la asignación. |
| Resolución y cierre | `CompletarAccion` registra el resultado, documentos y argumento cuando aplican; según la rama termina directamente, deja `PDTE_FINALIZAR`, deriva a autorización o encadena decisión/acción. `Mecanizar` coordina la interacción con ANL, autorización y, en su rama, inducción Verti. `MecanizarNSE` verifica el estado de póliza, actualiza mecanización y resuelve autorización antes del siguiente nivel o cierre. `Finalizar` cierra en PCA y, cuando corresponde, SGC; no marca el cierre local por el mero inicio de la llamada. |
| Posponer y caducar | Al entrar en una acción se calcula hasta las 23:59:59 del día local; al posponer, hasta las 23:59:59 del séptimo día natural posterior; un vencimiento anterior de la póliza limita el plazo cuando se informa. El selector usa la caducidad de **solicitud**, no la fecha que muestra el registro de tarea. `Caducar` llama primero a CORE. Si sale bien, graba `CADUCADA`, cierra la tarea y vacía el proceso activo; si falla, conserva tarea/proceso activo y registra error. |
| Error y relanzamiento | `SCA2 Error` y `SCA2 Transicion` guardan el contexto técnico. `MarcarErrorRelanzado` recupera los parámetros y despacha al CMD original, incluido Alta. `ProcesarLoteErrores` orquesta las actuaciones masivas; no implica que se deban repetir manualmente las llamadas de CORE. Los errores de proceso y los de negocio se revisan por separado. |

### Procesamiento nocturno

| Proceso | Disparo y tratamiento |
|---|---|
| Caducidad | A las **01:00**, según [la operación documentada](81-caducidad-nocturna-transaction-manager-sca2.md), `SCA2 CMD BarridoCaducidad` delega en `SCA2 CMD Encolar Caducidad TM`. El productor pagina de 100 por plazo e ID y deduplica frente a transacciones pendientes/en curso. El trabajador `SCA2 CMD Caducar TM` revalida la solicitud y la ventana **[01:00, 07:00) Europe/Madrid** antes de llamar al CMD. El Job Type 209 tiene concurrencia 10 según el último seguimiento del repositorio; la constante 10 es de referencia, no modifica la cola. Fuera de ventana se completa la transacción sin ejecutar el CMD; no se documenta reintento automático de TM. `COMPLETED` en TM no equivale a cierre en CORE. |
| Archivo histórico | Circuito separado de caducidad; la documentación registra ejecución a las **04:30 Europe/Madrid**. Se filtran cierres acreditados de más de un mes natural en `FINALIZADA`, `FINALIZADA_POSITIVO`, `CANCELADA` o `CADUCADA`. Se excluyen expedientes retenidos, reabribles o con trabajo pendiente y no se mueve un lote sin acreditación. `ArchivoHistoricoNocturno` y `TraspasarArchivoHistorico` separan selección, traspaso y verificación de sincronización. |
| Mecanización NSE / Reserva Prima | Modelos `SCA2 Batch Mecanizacion NSE` y `SCA2 Batch Reserva Prima`, con trabajadores separados. El primero selecciona expedientes NSE admitidos; el segundo lee la cola SCA2 y delega trabajo de reserva de prima. En TEST ambos interruptores estaban apagados; no se presentan como servicio programado activo ni como corte de los consumidores SCA. |
| Recuperación local de finalización | `SCA2 Batch Reintentar Finalizaciones` usa una rutina PostgreSQL para recuperar escrituras locales de cierres externos ya confirmados; no vuelve a llamar a PCA/SGC. Hay dos guardas (Appian y SQL). El interruptor Appian se leyó activo, a diferencia de la documentación inicial; eso no prueba que exista un temporizador activo ni que esté habilitada la guarda SQL (su lectura de registro respondió HTTP 500). No confundir con el reintento TM de caducidad. |

## 3. Servicios integrados

Las integraciones indicadas con el prefijo `SCA2_` son objetos de SCA2; los sistemas conectados HTTP de la tabla son compartidos. La columna «Llamador» indica el recorrido principal, no todas las dependencias transitivas.

| Sistema / protocolo | Sistema conectado e integraciones representativas | Uso y llamador |
|---|---|---|
| CORE7 / PCA · SOAP sobre HTTP(S) | `SCAC SCA Core7`: `SCA2_generarStudAnul`, `SCA2_consultaDetalleSolicitudIntegracion`, `SCA2_altaContraAnulIntegracion`, `SCA2_altaAccAdmIntegracion`, `SCA2_finalizarSolicitudIntegracion` | Alta, consulta, apertura de acción, observaciones, autorización, mecanización y cierre. `Alta`, `CrearAccion`, `CompletarAccion`, `Mecanizar`, `Finalizar`, `Caducar` y reglas de detalle. |
| Servicio de reglas · SOAP/HTTP | `SCAC SCA Webservice`: `SCA2_scaServiciosReglas` | Acción, nivel o destino; `SCA2_consultarServiciosReglas` desde `Decidir`. Un HTTP correcto sin respuesta JSON de negocio interpretable no autoriza a avanzar. |
| Webservices de SCA · REST y servicios SOAP | `SCAC SCA Webservice`: `SCA2_consultarCabeceraRestIntegracion`, `SCA2_consultarListadoArgumentosREST`, `SCA2_obtenerSVADisponiblesRESTIntegracion`, `SCA2_gestionarTTQRESTIntegracion` | Cabecera, catálogo de argumentos y ofertas de retención. Consultas de cabecera y contra anulación; incluye SVA y Tréboles según el caso. |
| Identidad, clientes y contacto · HTTP/REST | Componentes `CMP`; `CMP Login token`, `CMP API Clients`, `CMP API Webservices`: `SCA2_APIClients_Login`, `SCA2_APIClients_search`, `SCA2_APIClients_Benefits`, `SCA2_determinarContactoREST` | Roles/NUUMA mediante CMP; datos de cliente, beneficios, contacto y direcciones para buscador, alta y cabecera. Los datos de acceso no se documentan aquí. |
| SOA7 / ESB · SOAP/HTTP | `SCAC SCA Soa7`: `SCA2_CargaGestionPCAIntegration`, `SCA2_buscarMatriculaIntegracion`; `SCAC SCA Esb`: `SCA2_consultarDPIntegracion`, `SCA2_obtenerEstComNuumaIntegracion` | Carga de gestión, consultas corporativas de póliza/vehículo y red comercial; alta, cabecera y mapeo de asignación. |
| Vida / portal interno · HTTP y navegación URL | `SCAC WEBSERVICES VIDA`, `SCAC WPORTALINTERNO VIDA`: `SCA2_consultarPolizaVidaRiesgoIntegracion`, `SCA2_consultaClaveVida`, `SCA2_consultaEstructuraComercialVida` | Datos y estructura de Vida; cabecera, alta y derivación a herramientas corporativas, incluida GESVIDA según contexto. |
| SGC / SGO / Reserva Prima · HTTP(S) y procesos compartidos | `SCAC SCA Wmapfre`: `SCA2_executeAsignarIntegracion`; `SCAC SCA Webservice APP-SCAN`: `SCA2_consultaReservaPrima`; componentes compartidos de gestión | Gestiones y asignación, cierre SGC cuando aplica, consulta de reserva y recorrido SGO. Consumidores: decisión, acciones, finalización y batch de Reserva Prima. |
| ANL / Verti · subprocesos y records Appian | Componentes ANL y CMP Verti, sin exigir un sistema conectado SCA2 propio | Alta y seguimiento de mecanización, autorizaciones y, si corresponde, inducción; `Mecanizar` / `MecanizarNSE`. |
| SGD / Documentum · REST/HTTP | `SCAC SCA Webservices Documentacion` y `SCAC SCA WEBSERVICE SEARCH`: `SCA2_altaDocumentoIntegracion`, `SCA2_consultaDocumentoIntegracion`, `SCA2_searchDocumentosIntegracion` | Alta, consulta, modificación, descarga y búsqueda. `SCA2_subirDocumentosGD`, `CMD ObtenerDocumentoGD` y detalle. `CMD GenerarPdf` genera documentos en Appian; el contrato de compraventa se conserva como referencia Appian. |
| Appian interno · HTTPS | `CMP LoopBack`: `SCA2_refrescarCacheCabeceraIntegracion`, `SCA2_guardarContactoIntegracion` | Las Web APIs SCA2 son privadas: **POST** `sca2-cache-cabecera` renueva la cabecera y **POST** `sca2-contacto` guarda contacto. Las primeras consultas de cabecera que necesitan una escritura pasan por el *loopback*. |
| AWS y Transaction Manager · JDBC / Appian | `SCA2 DataBase AWS`; subprocesos públicos de TM para encolar y completar | Escrituras de registros y rutinas de archivo/recuperación; productor y trabajador desacoplan el despacho nocturno de su lógica de negocio. |
| Avisos · correo y gestión corporativa | Nodos Appian de correo/alerta, grupo `SCA2 Alertas` y notificación externa asociada | `Decidir` puede enviar DUE/SI24 según nivel; los procesos notifican errores y el archivo emite avisos de acreditación, traspaso o sincronización. No son sustitutos del registro de error. |

## 4. Objetos de frontal

| Entrada o función | Objetos y destino |
|---|---|
| Site operativo | `SCA2 Anulaciones`, ruta `/suite/sites/sca2`. Páginas: `buscador` → `SCA2_Buscador`; `errores` → `SCA2_BandejaErrores`; `gestiones-mantenimiento` → `SCA2_GestionMantenimientoMenu`. Las dos últimas comprueban pertenencia a administradores en su visibilidad. |
| Entrada Decisora / convivencia | Decisora es un consumidor legacy, no un site SCA2 independiente. En TEST, `/decidir-accion/page/decidiraccion` apunta a `SCA_DecidirAccion`, que sí deriva a `SCA2_Buscador` con la guarda de piloto. `/sca-site/page/b-squeda` apunta a `SCA_BuscadorSolicitudPrincipal`, sin referencia directa a SCA2 en su expresión. Ninguno de esos sites enumeró las dos pestañas SCA2 adicionales descritas en la ronda 80. |
| Buscador, alta y detalle | `SCA2_BuscadorTabla`, `SCA2_AltaSolicitudAnulacionPopUp`, `SCA2_AltaSolicitudPage`, `SCA2_DatosCabecera_Estrategicas`, `SCA2_DetalleSolicitud`, `SCA2_DetalleTareas` y `SCA2_DetalleTransiciones`. El circuito de alta arranca `CMD Alta`; el detalle consulta datos y habilita acciones según contexto. |
| Contra anular | `SCA2_ContraAnulacionPrincipal`, `SCA2_ContraAnulacionOpciones` y `SCA2_ContraAnulacionArgumentarioEstrategicas`; componentes de rehabilitación, descuentos, documentación, SGO y diálogos de SVA/Retos. El resultado actúa sobre la tarea del expediente, no sobre la navegación sola. |
| Acciones administrativas | `SCA2_AccionesAdministrativasPrincipal`, `SCA2_AccionesAdministrativasCatalogacion`, `SCA2_AccionesAdministrativasDocumentacion`. Datos, documentos y resultado se entregan al comando de resolución. |
| Fuera de norma / mecanización | `SCA2_AnulacionFueraNormaPrincipal`, `SCA2_MecanizacionPrincipal`, `SCA2_VertiVencimientoPrincipal`. Según ruta, autorización, mecanización o inducción; no son tres sites. |
| Mantenimiento y operación | `SCA2_CatMantenimiento`, `SCA2_GestionArgumentos`, `SCA2_GestionConceptosYClases`, `SCA2_MantenimientoPendientesAutorizar`, `SCA2_GestionVariablesAplicacion`, `SCA2_CuadroMando` y `SCA2_ResumenBatch`. La bandeja de errores y sus acciones de repetición/descarte se mantienen diferenciadas del cuadro de lectura. |

## 5. Lógica interna

| Mecanismo | Diseño técnico |
|---|---|
| Contexto y decisión | `SCA2_construirContextoAlta` prepara entradas de póliza, usuario y canal; `SCA2_cargarSolicitud` reconstruye el estado persistido para un CMD; `SCA2_consultarServiciosReglas` adapta la respuesta de decisión. El perfil comercial, la línea/origen de póliza y la tarea actual determinan qué ruta se presenta y ejecuta. |
| Idempotencia | Control previo sobre transiciones y `SCA2_claveIdempotencia`. `CLAVE_IDEMPOTENCIA` aparece como única en TEST. Un error no equivale a «operación externa no ejecutada»; la distinción entre resultado técnico y efecto externo condiciona el relanzamiento. |
| Cabecera | `SCA2_obtenerDatosCabecera` lee la fila vigente de `SCA2 Datos Cabecera`; ante ausencia/caducidad usa la API interna cuando está habilitada, y `SCA2_obtenerDatosCabeceraLive` obtiene de nuevo cliente/póliza/contacto. Clave normal: ID de solicitud; con `cachearPorPoliza` e interruptor de alta, `POL-<número>`. La vigencia se calcula hasta las 05:00 Europe/Madrid del día siguiente; `SCA2_invalidarCacheCabecera` invalida por solicitud cuando aplica. Las filas `POL-` no se invalidan por cambio de estado y «Otras solicitudes» sigue consultándose en vivo. |
| Catálogos y documentos | Reglas `SCA2_catMotivosAurora`, `SCA2_catDetallesAurora`, `SCA2_catCausasAurora`, `SCA2_catTiposArgAurora` y `SCA2_catConceptosAurora` acceden a catálogos locales; sus envoltorios seleccionan Aurora o CORE según `SCA2_USAR_CATALOGOS_AURORA`. `SCA2_subirDocumentosGD` gestiona formatos y referencias según acción; no se identifica sin más un ID de solicitud con una referencia SGD. |
| Variables y entorno | `SCA2_GestionVariablesAplicacion` usa `SCA2 CMD Guardar Variable de Aplicación` y el servicio Appian **Update Constant** con el iniciador. La configuración y su auditoría viven en constantes y versiones Appian, no en un catálogo SQL de variables. Son específicos del entorno, entre otros, los hosts `SCA2_HOST_CORE7`, `SCA2_HOST_ESB`, `SCA2_HOST_SOA7`, `SCA2_HOST_APICLIENTS` y las URL de navegación; su importación se configura por separado. |
| Autorización | `SCA2 Users` y `SCA2 Administrators` controlan acceso Appian; `SCA2 Piloto` acota la convivencia y `SCA2 Alertas` recibe avisos. Roles corporativos, nivel y grupo asignado intervienen en la elegibilidad de la tarea. La visibilidad de una página no reemplaza ACL de objetos, procesos, registros ni acceso al expediente. |
| Rutinas PostgreSQL | `sca2_pm_traspasar_historico` mueve un lote en una transacción; si el movimiento se confirma se sincronizan y verifican los IDs de records vivos por separado. `sca2_pm_capturar_reintento_fin`, `sca2_pm_reservar_manual_fin` y `sca2_pm_ejecutar_reintento_fin` capturan un cierre externo acreditado, arbitran reintento manual y aplican recuperación local. Los nombres/contratos SQL proceden del DDL, no de ejecutar rutinas en TEST. |

La clave idempotente habitual sigue el patrón `comando|idSolicitud|version`. En `Caducar`, OK y SKIP comparten la clave terminal `SCA2 CMD Caducar|idSolicitud#nivelIntervencion`; ERROR conserva el patrón por versión. No generalizar esta excepción a otros comandos.

## 6. Esquema de datos en AWS

**43 tablas físicas observadas** en `sca2_anulaciones`, de las que **15** son históricos. Los **41 tipos de registro Appian** no deben confundirse con 43 tablas: la cola técnica de recuperación y su veto manual se usan desde PostgreSQL sin un record homónimo en el inventario. El modelo ER muestra relaciones **lógicas** por `ID_SOLICITUD` o código de catálogo, no declara FK físicas. En particular, una fila de cabecera de alta puede existir sin solicitud por su clave `POL-`.

![Esquema lógico de AWS. El nombre corto del diagrama omite el prefijo físico sca2_.](img/88-sca2-er.png){width=93%}

```{.mermaid .repo-only}
erDiagram
    direction LR
    SOLICITUD ||--o{ TAREA : "ID_SOLICITUD"
    SOLICITUD ||--o{ TRANSICION : "ID_SOLICITUD"
    SOLICITUD ||--o{ ERROR : "ID_SOLICITUD"
    SOLICITUD ||--o{ LLAMADA_SERVICIO : "ID_SOLICITUD"
    SOLICITUD o|--o{ DATOS_CABECERA : "ID_SOLICITUD o clave de cache"
    SOLICITUD ||--o{ DATOS_Y_SNAPSHOTS : "ID_SOLICITUD"
    SOLICITUD ||--o{ ANEXOS_Y_EJECUCIONES : "ID_SOLICITUD"
    SOLICITUD |o..o| SOLICITUD_HIST : "alternativa tras archivo"
    SOLICITUD_HIST ||--o{ HIJAS_HIST : "ID_SOLICITUD"
    CAT_MOTIVO ||..o{ CAT_DETALLE : "motivo y linea"
    CAT_DETALLE ||..o{ CAT_CAUSA : "detalle y contexto"
    CAT_CONCEPTO ||..o{ CAT_VALOR_CONCEPTO : "codigo de concepto"
```

### Expediente vivo e histórico

Cada tabla de la segunda columna es una tabla física distinta: conserva las columnas de su pareja viva y añade `FECHA_ARCHIVADO`. Los IDs técnicos son `ID` (entero); `ID_SOLICITUD` identifica el expediente desde las tablas hijas y no sustituye a la PK. El archivo no es una eliminación definitiva: el expediente deja el circuito operativo y sigue disponible por lectura histórica en los recorridos habilitados.

| Tabla viva | Tabla histórica | Datos principales |
|---|---|---|
| `sca2_solicitud` | `sca2_solicitud_hist` | Raíz: póliza, estado, nivel, versión, proceso/tarea activa, plazos y usuario. |
| `sca2_tarea` | `sca2_tarea_hist` | Trabajo, propietario, grupo, estado y fechas. |
| `sca2_transicion` | `sca2_transicion_hist` | Comando, origen/destino, resultado, clave idempotente, proceso y duración. |
| `sca2_error` | `sca2_error_hist` | Incidencia, estado y contexto de recuperación. |
| `sca2_llamada_servicio` | `sca2_llamada_servicio_hist` | Servicio, resultado y tiempos de la llamada. |
| `sca2_datos_cabecera` | `sca2_datos_cabecera_hist` | Cabecera de póliza, cliente y contacto; metadatos de caché. |
| `sca2_datos_solicitud` | `sca2_datos_solicitud_hist` | Detalle de la solicitud y sus datos de negocio. |
| `sca2_datos_basicos_solicitud` | `sca2_datos_basicos_solicitud_hist` | Datos esenciales de consulta del expediente. |
| `sca2_datos_perfiles_pca` | `sca2_datos_perfiles_pca_hist` | Datos de perfil PCA asociados. |
| `sca2_datos_productor` | `sca2_datos_productor_hist` | Productor y estructura comercial. |
| `sca2_datos_poliza_autos` | `sca2_datos_poliza_autos_hist` | Datos de póliza Autos. |
| `sca2_datos_poliza_hogar` | `sca2_datos_poliza_hogar_hist` | Datos de póliza Hogar. |
| `sca2_datos_poliza_vida` | `sca2_datos_poliza_vida_hist` | Datos de póliza Vida. |
| `sca2_niveles_cobertura_autos` | `sca2_niveles_cobertura_autos_hist` | Coberturas y niveles de Autos. |
| `sca2_otras_solicitudes_cabecera` | `sca2_otras_solicitudes_cabecera_hist` | Otras solicitudes relacionadas con el contexto de cabecera. |

### Catálogos y tablas auxiliares

| Tabla | Finalidad |
|---|---|
| `sca2_cat_motivo` | Motivos de anulación por contexto de negocio y perfil. |
| `sca2_cat_detalle` | Detalles de motivo. |
| `sca2_cat_causa` | Causas por motivo/detalle y contexto. |
| `sca2_cat_tipo_argumento` | Tipos de argumento; código, activación y marca de regateable. |
| `sca2_cat_concepto` | Conceptos PCA susceptibles de mantenimiento. |
| `sca2_cat_valor_concepto` | Valores de un concepto PCA. |
| `sca2_trazabilidad_cliente` | Interacciones con el cliente; no tiene pareja histórica en este esquema. |
| `sca2_ejecucion_argumento` | Resultados de argumento por solicitud/tarea y datos de campaña/resultado. |
| `sca2_adjunto_compraventa` | Referencia de documento Appian y datos de entrega, sin traspaso documental a SGD para este contrato. |
| `sca2_cola_reserva_prima` | Cola del batch: entradas con fecha y estado de ejecución. |
| `sca2_reintento_fin_config` | Interruptor SQL del circuito de recuperación. |
| `sca2_reintento_fin` | Cola de recuperaciones por error y versión, estado, intentos y siguiente fecha; la PK compuesta procede del DDL. |
| `sca2_reintento_fin_veto_manual` | Exclusión por ID de error cuando se reserva vía manual. |

**Índices.** En TEST, el MCP confirma la PK simple en las tablas principales y la unicidad de `CLAVE_IDEMPOTENCIA` en transición viva e histórica; su salida no inventaría índices compuestos o parciales de forma completa. El [DDL de promoción](sql/78-despliegue-produccion-sca2-completo.sql) y el [inventario de índices](66-indices-bd-sca2.md) describen los índices por `ID_SOLICITUD`, por fecha/orden de alta, `NUM_POLIZA + CREATED_AT`, vencimiento, tareas pendientes por tipo/fecha y errores por estado/fecha. Incluyen también índices de históricos por expediente y de catálogos por clave de negocio. Los índices no observados en TEST que figuran comentados en el DDL no se cuentan como instalados; el inventario de columnas confirma la estructura de las tablas, no el rendimiento de las consultas.

## 7. Observabilidad, despliegue y límites

- **Operación:** cruzar `ID_SOLICITUD`, comando y `PROCESS_ID` entre bandeja, transiciones, llamadas y el monitor de instancias. Una alerta de nodo, un error funcional de CORE, una transición con resultado ERROR y una sincronización pendiente son señales distintas. El autoborrado de las instancias completadas al día se verificó en los CMD principales consultados; no es una regla universal de todos los modelos. Los registros persisten independientemente del ciclo de vida de la instancia.
- **Process HQ:** el diseño documentado de `SCA2 Solicitudes` usa `SCA2 Solicitud` como caso y `SCA2 Transicion` como evento, unido por `idSolicitud`, con actualización diaria. El cuadro de mando y la bandeja permiten revisar incidencias; no se ha revalidado la configuración de Process HQ en esta lectura.
- **Promoción:** preparar por separado el paquete Appian, el fichero de personalización de importación (ICF), la configuración/credenciales por entorno y la instalación del esquema por el responsable de BD. No trasladar filas de prueba de catálogos ni dar por incluido el Job Type de TM al exportar Appian. Cotejar rol JDBC, permisos, orígenes de los records, sincronización y temporizadores en destino antes de habilitar el piloto o los batches. No se desplegó ni se ejecutó ningún proceso para elaborar este documento.

### Contraste de fuentes

| Referencia previa | Lo que se observó en Appian TEST |
|---|---|
| [Piloto](60-piloto-sca2-objetos-sca2.md) y [convivencia](80-convivencia-piloto-sca-sca2.md) | `SCA2_BOOL_PILOTO_ACTIVO` verdadero. No aparecían las dos pestañas nuevas en los sites legacy. En sus interfaces de entrada solo `SCA_DecidirAccion` referencia el buscador SCA2 y su guarda; no se ha ejecutado una entrada externa de Decisora. |
| [Barrido por acción](72-caducidad-por-accion-sca2.md) | El grafo de Barrido en TEST solo delega; el selector paginado y la revalidación se encuentran en productor/trabajador TM, como recoge el [diseño posterior](81-caducidad-nocturna-transaction-manager-sca2.md). |
| Descripción de `SCA2_refrescarCacheCabecera` | El texto del objeto aún menciona GET, pero la propiedad HTTP de la API y la integración que la invoca dicen POST. |
| [Recuperación de finalizaciones](analisis/sca2-reintento-finalizacion.md) | La documentación inicial marca apagado el interruptor Appian; TEST lo devuelve activado. No se leyó el valor SQL ni se activó, ejecutó o verificó un disparo programado. |
| [Avisos y candidatos](78-avisos-monitorizacion-sca2.md) | El inventario incluye candidatos y modelos SUB; los grafos consultados de `CrearAccion`, `Mecanizar`, `CompletarAccion` y `MecanizarNSE` aún muestran sus nodos principales en los CMD. La existencia de un candidato no prueba su uso en la cadena operativa. |

**Trazabilidad del documento (1 de diciembre de 2026).** Lectura de metadatos en Appian TEST con `appian-dev-mcp-c90b`: inventario de la aplicación (1 site, 87 interfaces, 35 modelos de proceso incluidos candidatos, 100 integraciones listadas, 2 Web APIs y 41 records), nodos de modelos operativos, conexiones referenciadas, constantes y reglas representativas, y columnas de las 43 tablas. Para contexto histórico y de despliegue: [arquitectura](02-arquitectura-e-inventario.md), [integraciones](03-integraciones-y-dependencias.md), [modelo de datos](04-modelo-de-datos.md), [seguridad](05-seguridad-y-configuracion.md), [lógica Appian](41-diseno-logica-appian-fase1.md), [consumo externo](57-inventario-consumo-sca.md), [migración](58-plan-migracion-sca-sca2.md), [batches](batch-sca2.md), [caché de alta](43-I-cache-cabecera-alta.md), [histórico](71-diseno-tablas-vivas-historicas-sca2.md), [Process HQ](61-observabilidad-process-hq.md), [variables](79-variables-aplicacion-sca2.md), [URL por entorno](85-urls-por-entorno.md) y [DDL consolidado](sql/78-despliegue-produccion-sca2-completo.sql). Esta lectura no acredita valores de PRO, disponibilidad de servicios, temporizadores actuales ni comportamiento en ejecución.
