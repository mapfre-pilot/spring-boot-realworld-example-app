# Casuísticas funcionales de SCA2

Referencia para actualizar Confluence. Fuente primaria: definiciones publicadas de los objetos SCA2 en Appian TEST, consultadas el 02/12/2026 con el MCP en modo solo lectura. Las rondas de `docs/sca` aportan contexto, evidencia histórica y pruebas ya realizadas. **Lectura de definición no equivale a ejecución.** No se lanzaron solicitudes, procesos, integraciones de negocio ni escrituras para elaborar este documento. Los estados locales, los códigos CORE y los literales del buscador son capas distintas.

Las matrices identifican casos funcionales; el inventario de anexos conserva predicados, destinos, literales y datos disponibles para que negocio pueda localizar cada caso. **Diferencias y dudas** al final separan lo que se vio en las definiciones de lo que aún requiere un caso real o decisión de negocio.

## 1. Decisora y decisión de acción

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| D01 | Alta correcta o acción completada que requiere decisión | Consultar servicio de reglas con póliza, causa, catalogación, contexto del gestor y nivel. No elegir acción manualmente. | Alta/gestión → EN_DECISION; con respuesta válida, decisión registrada. |
| D02 | CCC/CCR cuando se informa insistencia | Enviar marca de insistencia por defecto; no hay pregunta general visible. | Sin cambio de estado específico. |
| D03 | Motor devuelve familia AUTORIZACION, MECANIZAR, CONTRAANULAR o ACCIONES ADMINISTRATIVAS de niveles 1–3 | Abrir acción y grupo indicados; solo puede retomarla el perfil autorizado. | Tarea pendiente o PDTE_MECANIZAR; plazo común. |
| D04 | Motor indica IR A NIVEL 2/3 | Registrar cambio de nivel y volver a decidir; integración comercial SGC y aviso SI24/DUE según recorrido. | Nuevo nivel, no cierre automático. |
| D05 | Motor indica FIN PROCESO | Cerrar según resultado de negocio; finalizar gestión SGC si existe. | Estado final, no abre tarea. |
| D06 | Respuesta técnica fallida o cuerpo malformado | La regla devuelve error normalizado; no usar una acción inválida. | Reintento según el modelo; agotado, ERROR_DECISION y bandeja. |
| D07 | Ya existe acción creada en un estado posterior | No volver a despachar Decidir mediante relanzamiento obsoleto. | Conserva estado/acción; error obsoleto descartado por la ruta de relanzamiento. |
| D08 | El contacto Verti/Vencimiento no responde | El contacto se trata como ausente; no es equivalente a fallo del motor de decisión. | No ofrecer inducción por un contacto desconocido. |
| D09 | Decidir con regla «mecanizar» y destino REDIRECCION_VIDA | El modelo registra el destino y termina por esa rama, sin abrir CrearAccion. Es distinto del formulario manual Alta Vida. | No deducir la pantalla final del modelo aislado. |
| D10 | wAutemis con pdteAutorizar=N, en rama ordinaria posterior a validación del motor | Selección de ruta POPUP_SGO antes de la condición de Detalle. Si no coincide esa rama y hay FIN PROCESO, nivel superior a 1 o un error previo, se evalúa Detalle. | Ver prioridad exacta en nodo 6; POPUP_SGO no equivale a una pantalla de autorización. |

## 2. Alta

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| A01 | Póliza con solicitud abierta en CORE | VER SOLICITUD en lugar de Nueva solicitud; consulta viva de otras solicitudes. | No se crea duplicado. |
| A02 | Guardar mientras ya existe alta en curso | Se ofrece consultar la existente en vez de lanzar otra; la espera no devuelve un formulario listo para guardar. | Sin duplicar; al quedar lista se accede a la gestión. |
| A03 | Autos NSE o Hogar NSE | Cabecera, catalogaciones y validaciones de la póliza según ramo; Hogar no muestra Vehículo. | Sin cambio hasta confirmar. |
| A04 | Vida Riesgo | Rama de Vida con cabecera, estructura y listas del ramo (línea 3); no asumir redirección general a GESVIDA. | Alta de extremo a extremo no repetida. |
| A05 | MásMóvil | No admite alta. | Sin transición. |
| A06 | Póliza vencida o anulada | Que se pueda abrir el formulario no implica que se pueda guardar; aplicar validaciones durante GUARDAR. | Sin transición si no pasa validación. |
| A07 | Motivo, detalle y causa | Listas dependientes del paso anterior; restricciones por ramo y por causas permitidas al perfil. | Cambiar el antecedente puede hacer inaplicable la selección anterior. |
| A08 | Fecha de anulación anterior al efecto, posterior al vencimiento o fuera de antigüedad/impagos | Validar al guardar, según el supuesto de póliza, no extrapolar bloqueo común por etiqueta. | Sin alta mientras no se supera la validación aplicable. |
| A09 | Catalogación 1 ofrecida y fecha igual a efecto | Seleccionar 1. Si coincide también vencimiento, se prioriza efecto. | No se añade opción al desplegable. |
| A10 | Catalogación 2 ofrecida y fecha igual a vencimiento, sin coincidencia prioritaria de efecto | Seleccionar 2. | Conserva regla de fecha del guardado. |
| A11 | El código calculado 1/2 no está entre las opciones del servicio | Conservar selección válida; no sustituir por una opción inexistente desde v62 según doc 90. | Evita error de render; no prueba guardado real. |
| A12 | wAutemis y simulación disponible | Mostrar prima/deducciones si procede; PRRA/reserva según datos de Emisión. | Simular no crea alta. |
| A13 | M201: operación pendiente | La operación bloquea la continuación de la simulación. | No se registra alta por esa vía. |
| A14 | M206: error de consulta de situación | Permite continuar por la vía prevista. | Sin cierre automático. |
| A15 | CORE devuelve ID definitivo | Persistir datos de alta, solicitud y motivos reales si proceden; arrancar Decidir. | ALTA → EN_DECISION. |
| A16 | CORE devuelve ID vacío/provisional PDTE- | No tratar como alta confirmada; registrar error. | ALTA_ERROR, sin nueva acción. |
| A17 | CORE acepta pero falla una escritura local | Distinguir escritura de datos, solicitud o motivos reales; recuperar desde el punto registrado. | Puede existir ID CORE: verificar antes de reintentar. |
| A18 | Motor tarda en contestar | Aviso de espera, sin habilitar otro GUARDAR. Si hay ERROR_DECISION, aceptar la pantalla de error retorna al buscador. | Solicitud previamente creada no se borra. |
| A19 | Canal entrada contacto | Obligatorio. Medio comunicación pasa a obligatorio si canal=5. | No se debe interpretar medio como obligatorio para cualquier canal. |
| A20 | Medio comunicación=1 | Número fax obligatorio; aplica validación de formato del campo. | Sin envío mientras incumpla. |
| A21 | Observaciones en Alta | Campo de texto limitado a 240 caracteres. | No confundir con el límite de observaciones de los argumentos. |
| A22 | La lista de catalogación devuelve cero opciones | Alta usa la variante visible de Tipo catalogación para lista vacía; conserva el requisito de campo. | Ver propiedades en el Anexo B; sin ejecución de guardado con esta respuesta. |
| A23 | PRRA con origen NSE-Autos o NSE-Hogar y solicitud local escrita | Alta escribe los motivos reales antes de arrancar Decidir. | Si falla esa escritura, ruta de error específica, no despacho normal. |

## 3. Contra anular

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| C01 | Tarea N1 de oficina frente a SI24 (y viceversa en N2) | Aplicar grupo, nivel y oficina; ofrecer RETOMAR solo cuando puede gestionar. | Sin permiso: solo consulta. |
| C02 | Una fila obligatoria pendiente del nivel actual | POSITIVO si no hay positivo previo; NEGATIVO disponible. | Registro por argumento en CORE. |
| C03 | Varios obligatorios y ningún opcional | NEGATIVO; POSITIVO no permite selección múltiple. | Se ejecutan por separado. |
| C04 | Obligatorios + opcionales, todos los obligatorios pendientes incluidos | NEGATIVO habilitado. | Obligatorios primero. |
| C05 | Obligatorios + opcionales, falta un obligatorio pendiente | Bloquea POSITIVO y NEGATIVO; aviso de obligatorios. | No registra nada. |
| C06 | Solo opcionales con obligatorios pendientes | Bloquea ambos; aviso de obligatorios. | Sin ejecución. |
| C07 | Solo opcionales, sin obligatorios pendientes y sin positivo previo | POSITIVO con una fila; NEGATIVO con una o varias. | Mantiene selección por nivel. |
| C08 | Ya hay positivo previo | No admite otro positivo, aun con una única fila seleccionada. | Negativos posibles según selección. |
| C09 | Argumento ejecutado o de nivel anterior | No reejecutar ni usar su posición como selección única; 99 pendiente sí se admite. | El selector de nivel actual no borra historial. |
| C10 | CORE confirma negativo con código 2 | Actualizar la fila de la pantalla sin esperar a reabrir. | La fila deja de estar pendiente. |
| C11 | Fallo parcial de CORE | Conservar confirmados, mantener fallidos/omitidos seleccionados. Si falla un obligatorio no ejecutar los opcionales que dependan de él. | Reintentar solo lo pendiente. |
| C12 | Argumento con documento/aplicación requerida | Mantener requisitos de documento y URL al ejecutarlo. | La multiselección no los elimina. |
| C13 | Posponer | Guardar dietario, oficina, catalogación y compañía contraria cuando apliquen. | Permanece pendiente; corte +7 días naturales con tope. |
| C14 | Finalizar en positivo | Registrar resultado y conservar la póliza. | Cierre positivo. |
| C15 | Finalizar en negativo con corredor, ilocalizable, canal telemático o acuerdo | Mostrar el encadenamiento de avisos que corresponda; volver a consultar reglas. | Puede mecanizar o pasar a SI24; no significa póliza anulada. |
| C16 | Cancelar cuando está disponible | Cerrar CA en CORE y dejar cancelada. | Cancelada; no continúa el motor ordinario. |
| C17 | Carta exigida y DNI_OBLIGATORIO activo | Añadir DNI solo si documentación visible, carta no impresa y perfil no exento. | No afecta a las otras vías. |
| C18 | Registrar un cierre para Cuadro de Gestión | Positivo como referencia de cierre si existe; de lo contrario último negativo confirmado. Al reabrir, el empate en el mismo segundo no reconstruye el orden real. | Una fila de cierre, no una fila del cuadro por cada selección. |
| C19 | Administrador vs. usuario no administrador | La regla SCA2_puedeGestionarTarea acepta al administrador como primer supuesto. | No implica que toda pantalla ignore sus guardas propias. |
| C20 | Tarea asignada a usuario exacto, marcada SI24, usuario no SI24 | No basta estar asignado. Excepción en la regla: tarea Verti asignada al usuario exacto. Marca SI24 si grupo o subperfil de tarea contiene SI24. | No extrapolar permisos de una acción a otra. |
| C21 | Tarea no asignada y no marcada SI24; usuario SI24 | Requiere nivel distinto de 1 y perfil igual al grupo o tipo CONTRA ANULAR NIVEL 2. | Nivel 1 solo consulta por esta rama. |
| C22 | Tarea no asignada y no marcada SI24; usuario no SI24 | La regla acepta nivel 1 o coincidencia de perfil/grupo. Oficinas y otros permisos pueden verificarse en el llamador. | No atribuir el filtro por oficina a esta regla. |
| C23 | Tarea no asignada y marcada SI24 | La regla acepta al usuario de SI24. | El criterio de asignación no es solo «nivel 2». |

## 4. Acciones Administrativas

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| AA01 | Tarea del grupo y nivel asignados | Abrir acción; cualquier miembro del grupo autorizado puede retomar según las reglas de nivel/oficina. | No crea segunda tarea. |
| AA02 | Causa administrativa de baja, venta, duplicidad o fallecimiento | Aplicar catalogación y documentación de la causa; comprobar compañía cuando corresponda. | Sin transición hasta finalizar. |
| AA03 | Acción exige fecha de disponibilidad y esta es posterior al vencimiento | Aviso de fecha posterior. | Comparación con vencimiento; no usar fecha nula como si fuese real. |
| AA04 | Fecha de disponibilidad anterior o igual al vencimiento | No aparece el aviso de posterioridad solo por esa fecha. | El resto de validaciones sigue aplicando. |
| AA05 | DNI_OBLIGATORIO=false con otro justificante admitido | Puede finalizar sin DNI. | La documentación completa no se deduce de que haya cualquier fichero. |
| AA06 | DNI_OBLIGATORIO=true | Requerir el otro justificante y tipo 7 DNI, según vía. | No cambia el tratamiento de no entrega. |
| AA07 | Tipo 9 (compraventa sin traspaso) | Puede acreditar la documentación de su supuesto; conservar referencia propia para detalle SCA2 si se cierra AA. | Tipo no enviado por el circuito ordinario de CORE/SGD. |
| AA08 | Compraventa con traspaso sin acreditación requerida | Avisar de anulación a vencimiento. | No equivale a documentación completa. |
| AA09 | Posponer o retomar | Conservar oficina/dietario y contexto de gestión; aplicar permisos del grupo. | Acción pendiente; al posponer, +7 días naturales con tope. |
| AA10 | Finalizar con documentación válida | Guardar documentación admisible, completar gestión y volver a decidir. | Normalmente mecanización; si falla GD, no completar. |

## 5. Anulación Fuera de Norma y mecanización

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| M01 | Motor elige autorización o Emisión deja pendiente de aceptar | Abrir o mantener autorización según origen de póliza. | Pendiente de autorización o circuito ANL/NSE. |
| M02 | Consulta de oficinas vacía en Autorización | «No se han podido obtener oficinas». | No puede finalizar; no arranca CMD de cierre. |
| M03 | Varias oficinas autorizadas | Mostrar selector, conservar validación. | La selección válida permite seguir. |
| M04 | Documentación entregada y DNI obligatorio activo | Añadir requisito DNI; no suprimir no entrega. | Autorización no se cierra si no cumple el criterio aplicable. |
| M05 | Aceptar autorización | Registrar decisión en CORE; tipo 9 propio solo si AUT aceptada y corresponde. | Continúa mecanización según recorrido. |
| M06 | Rechazar autorización | Registrar rechazo; tarjeta «Autorización Rechazada». | No anula por esa autorización; motor puede abrir otra acción. |
| M07 | Cancelar o posponer autorización | Cancelar por CORE según resultado real; posponer conserva tarea pendiente. | Cancelada o +7 días naturales con tope. |
| M08 | Pantalla de mecanizar | Revisar fecha, motivo/detalle/causa, catalogación y reserva de prima cuando aplica; ANULAR PÓLIZA envía a Emisión. | Pendiente → ejecución/enviada; no equivale todavía a anulada. |
| M09 | CA previa + MECANIZAR + contacto VERTI/VENCIMIENTO + interruptor activo | Pantalla previa Verti/Vencimiento y CONTINUAR. | No cambia resultado ni autoriza. |
| M10 | Sin cualquiera de esas condiciones o desde AA | No mostrar la pantalla previa por esa vía. | El circuito principal no depende de la pantalla previa. |
| M11 | Inducción elegible al mecanizar (no AA y contacto VERTI/VENCIMIENTO) | El componente comercial se presenta en la misma pestaña; su resultado no decide la anulación. | No asumir que interruptor de presentación impide toda inducción. |
| M12 | wAutemis responde 00000005/00000006 | Registrar pendiente, coordinar autorización/espera con ANL, Central, NEW y SGO. | Espera ANL fuera del selector de caducidad por acción. |
| M13 | ANL tiene respuesta, pero ciclo no concluido | Esperar fin de Central/NEW/SGO; si sigue con errores tras 24 h desde respuesta, registrar fallo. | ANL_TIMEOUT; no tratar como anulación ejecutada. |
| M14 | NSE no responde | Mecanización incompleta; el listado puede mostrar «Pendiente de Autorización». | Batch NSE de SCA2 desactivado en TEST. |
| M15 | Mecanización confirmada con gestión SGC | Actualizar CORE y finalizar gestión en SGC cuando existe. | Puede abrir CA N2; «Póliza Anulada. Solicitud Pendiente Nivel 2». |
| M16 | Fallo de persistencia/servicio tras mecanizar o al finalizar | Distinguir fallo local de rechazo externo; no reiterar anulación a ciegas. | Registrar error/recuperación según el nodo de salida. |

## 6. Mantenimiento

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| MT01 | Administrador en sitio propio, o administrador + piloto activo y miembro en fachada | Mostrar mantenimiento y errores según permisos. | No otorga permisos de tareas del negocio. |
| MT02 | Conceptos y clases, argumentos, aplicaciones, catálogos | Buscar y editar dentro del apartado correspondiente; las listas alimentan formularios y argumentarios. | No cambia retrospectivamente el resultado de una gestión cerrada. |
| MT03 | Alta/edición del documento de un argumento | Aceptar PDF hasta 50 MB; no aceptar imagen como PDF. | El límite es por archivo. |
| MT04 | Variable booleana con texto válido | Aceptar true/false y guardar con privilegio de administrador. | Cambia comportamiento futuro del consumidor. |
| MT05 | Variable desconocida, valor inválido o sin cambio | No escribir; conservar valor de entorno. | No informar guardado exitoso antes de la escritura. |
| MT06 | URL HTTP/HTTPS de navegación | Guardar parámetros, fragmentos y marcadores literalmente. | No comprueba que el destino exista. |
| MT07 | Lista de rutas de argumentos | Informar diez URL, una por línea, mismo orden; wAutemis segunda. | Mantener posición requerida por consumidor. |
| MT08 | URL NSE guiado con consulta o fragmento | Debe indicarse solo la base; la aplicación añade los parámetros. | No confundir con las demás URL. |
| MT09 | Configuración de destinos de integración | Fuera del editor de navegación. | No se cambia mediante este mantenimiento. |
| MT10 | Cuadro de Mando / Cuadro de Gestión | Consultar y filtrar cierres, tréboles y argumentos que se hayan registrado. | No reparte tréboles ni edita gestiones. |
| MT11 | Pendiente wAutemis con respuesta de pruebas | AUTORIZAR/RECHAZAR después de confirmación comunica a ANL. | No asegura que sistemas externos finalicen. |
| MT12 | Cancelar desde pendientes wAutemis | Cierre por CORE, no respuesta a ANL. | No asumir que detiene el sondeo de ANL. |
| MT13 | Resumen de batch | Consultar ejecución y resultados. | Terminado técnicamente no implica éxito de cada solicitud. |

## 7. Errores y relanzamiento

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| E01 | Error pendiente de Decidir con solicitud en ERROR_DECISION | Ofrecer relanzar, volver a decisión. | Si vuelve a fallar, conserva error/estado correspondiente. |
| E02 | Decidir obsoleto porque solicitud salió de ERROR_DECISION | Ocultar operación en pantalla; guarda del proceso descarta si recibe la petición. | No pisa EN_ACCION ni duplica tarea. |
| E03 | Decidir recuperado que registra nueva decisión | Cerrar errores DECISION_ERROR pendientes o bloqueados relacionados. | RELANZADO, con autor y fecha de resolución. |
| E04 | Alta aceptada en CORE y escritura local pendiente | Reanudar punto de fallo según datos persistidos y guardas; no siempre repetir alta externa. | Evitar duplicar solicitud. |
| E05 | Error documental con usuario en acción | Mostrar error y permitir corregir adjunto/reintentar por la ruta admitida. | DOC_GD_FAIL no equivale a acción completada. |
| E06 | Descartar error | Quitar del circuito pendiente; no resolver póliza ni alterar CORE por el descarte. | DESCARTADO. |
| E07 | Selección masiva | Solo PENDIENTE; máximo 50, un lote simultáneo; avance espaciado. | El lote conserva resultado por error. |
| E08 | Error bloqueado o previamente resuelto | No tratar como pendiente ordinario; revisar ámbito de recuperación. | No forzar ejecución manual sin confirmar causa. |
| E09 | CORE cerrado y SCA2 abierto | Registrar desincronización y conciliar estados antes de reintentar. | No asumir que hay que volver a cerrar en CORE. |

## 8. Caducidad y batch nocturno

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| B01 | Entrada en una acción tramitable | Plazo final del mismo día, 23:59:59 hora Europe/Madrid. | El batch actúa cuando fecha < ahora. |
| B02 | Posponer válido | Plazo final del séptimo día natural posterior, con posible tope por vencimiento de póliza. | No son 168 horas ni la fecha de dietario. |
| B03 | Acción AUTORIZACION, MECANIZAR, CONTRAANULAR o AA de niveles 1–3; vencida | Candidata aunque el estado general sea vacío/error si cumple selector. | Procesar por fecha y solicitud. |
| B04 | Estado final, cancelado, caducado o mecanizado/ANL | Excluir aunque figure una fecha pasada. | No llama cierre por esta vía. |
| B05 | Sin plazo, plazo futuro o acción no admitida | Excluir. | No inferir que un error siempre caduca. |
| B06 | Candidata repetida o ya cerrada | Aplicar guardas y no duplicar cierre terminal. | Un fallo anterior no bloquea un cierre posterior válido. |
| B07 | CORE confirma cierre | Cerrar solicitud y tarea si aplica y vaciar acción activa. | CADUCADA según resultado de la rama. |
| B08 | CORE no confirma o devuelve fallo | Registrar error; no declarar cierre local exitoso. | El 28/11 se documentaron 197 caducadas y 26 errores. |
| B09 | Barrido paginado a las 01:00 en TEST | Procesar en páginas de 100 y continuar con el cursor; el trabajo se reparte en TM. | El estado técnico de TM no acredita éxito de negocio. |
| B10 | NSE periódico desactivado | No tramitar solicitudes por ese batch. | Independiente del barrido de caducidad. |
| B11 | Reintento de finalización | Distinguir interruptores y modelo de recuperación del flujo ordinario. | No asumir automatismo efectivo por ver configuración Appian. |

## 9. Avisos y monitorización

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| AV01 | Cambio hacia SI24 según recorrido | Generar gestión SGC y aviso DUE si aplica. | No confundir con alerta técnica. |
| AV02 | Error técnico de un modelo con alertas de grupo | Grupo SCA2 Alertas recibe los fallos configurados. | La retención configurada no es plazo de negocio. |
| AV03 | Espera de alta o decisión | Mostrar mensaje de espera; no habilitar duplicación de alta. | La siguiente gestión solo aparece si se crea. |
| AV04 | Aviso del Health Dashboard | Diagnóstico de diseño; no implica que una solicitud se haya bloqueado. | El informe 89 registra recomendaciones pendientes. |
| AV05 | Modelo terminado y gestión de negocio fallida | Consultar CORE/transición/error de cada solicitud. | No concluir éxito a partir del estado COMPLETED. |

## 10. Convivencia piloto

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| P01 | Entrada manual a SCA, miembro SCA2 Piloto e interruptor activo | Mostrar buscador SCA2 en las fachadas habilitadas. | Alta SCA2 si pasa las reglas; sin migrar expedientes. |
| P02 | Interruptor apagado o usuario no miembro | Buscador legacy desde sitio SCA. | No elimina acceso al sitio nativo autorizado. |
| P03 | Portales, entrada de Decisora o enlace con idSolicitud en el recorrido legacy | Mantener pantalla/parámetros SCA; no usar fachada como Decisora propia. | Sin alta automática SCA2. |
| P04 | Sitio propio y miembro de Piloto o Administradores con acceso | Permitir alta nativa incluso con el interruptor general apagado. | No generalizar la regla de fachada al sitio propio. |
| P05 | Fila con origen SCA acreditado | Abrir detalle legacy desde tabla mixta. | No es el detalle SCA2 de solo lectura. |
| P06 | Fila SCA2, viva o histórica | Abrir detalle SCA2; histórico consulta. | No convertir estado entre aplicaciones. |
| P07 | Fila CORE sin origen acreditado o colisión | No clasificar como SCA sin evidencia; marcar colisión sin abrir por un origen supuesto. | Deduplicar antes de ordenar/paginar. |
| P08 | Búsqueda por póliza no ampliada y fuente con más de 250 | «La póliza supera el límite de 250 solicitudes por fuente. No se muestran resultados parciales.» | No implica que falten solicitudes en CORE. |
| P09 | Volver desde cabecera/gestión Estratégicas | Retornar al buscador del sitio de origen. | No saltar a otro sitio. |
| P10 | Fila de solo CORE en modo INICIAL | Excluir esa fila. En el listado no inicial se distingue el origen CORE cuando se presenta. | No confundir con SCA acreditado ni con la colisión «Conflicto». |

## 11. Cabecera y caché

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| H01 | Autos NSE o wAutemis | Columna Vehículo visible. | Consulta, sin transición. |
| H02 | Hogar por tipo NSE-Hogar o línea HOGAR | Ocultar Vehículo sin sustituirlo por Ramo. | Aplica a consumidores de SCA2_DatosPoliza, no a SCA. |
| H03 | Vida Riesgo | Mostrar Ramo, no Vehículo. | Forma parte de variante de Vida. |
| H04 | API Clients devuelve algún código de beneficio 1 | Activo Club Mapfre «Sí». | Evaluación en vivo; no es el tipo de oferta BBE. |
| H05 | API Clients responde con beneficios, ninguno 1 | Activo Club Mapfre «No». | La modalidad Te Cuidamos puede seguir apareciendo. |
| H06 | Respuesta vacía o error en API Clients | Activo Club Mapfre «-». | No convertir fallo externo en «No» ni en «Sí». |
| H07 | Detalle con solicitud y caché vigente | Leer por ID de solicitud si la caché está activada. | Puede mostrar un valor anterior a una corrección. |
| H08 | Alta antes de crear ID con caché habilitada | Leer por número de póliza; primera carga, en vivo. | Otras solicitudes se siguen consultando en vivo. |
| H09 | Llega corte 05:00 Madrid o se fuerza refresco aplicable | Cargar nuevamente desde las fuentes de cabecera. | La corrección de código no reescribe snapshots ya guardados. |

## 12. Documentos, GD y compraventa

| ID | Condición | Comportamiento, mensaje o integración | Estado, plazo o excepción |
| --- | --- | --- | --- |
| G01 | Añadir o modificar justificante admisible | Un fichero por campo; PDF/PNG/TIFF/JPG/JPEG según componente. | No es todavía una referencia SGD. |
| G02 | Tamaño superior a 52.428.800 bytes en campos con la validación | «El archivo no puede superar los 50 MB.» | 50 MiB exactos no disparan esta condición. |
| G03 | Ojo sobre adjunto / imprimir plantilla | Abrir visor del fichero; IMPRIMIR sigue usando plantilla. | Impresión única por solicitud cuando aplica. |
| G04 | Tipo admitido por gestión | Subir al gestor documental y registrar referencia válida en CORE. | No repetir lo ya confirmado al relanzar cuando se conserva referencia. |
| G05 | Tipo no admitido para gestión | Omitirlo por la vía ordinaria; no equivale a fallo general del gestor documental. | Tipo 9 en AA/AUT requiere referencia SCA2 separada. |
| G06 | AA completada o AUT aceptada con tipo 9 | Conservar referencia para el detalle SCA2, también en histórico/piloto cuando está disponible. | No afirmar envío a CORE. |
| G07 | AUT rechazada/no aceptada o contrato ya asociado a AA | No duplicar por la rama de AUT de preparación. | Conservar relación existente. |
| G08 | Falla subida o falta referencia válida | Bloquear cierre de la vía que exige GD; notificar error y guardar para reintento. | No marcar completada la acción. |
| G09 | Falla escritura de referencia propia de compraventa | Ruta de fallo/reintento independiente de los documentos admitidos por CORE. | No validada en un cierre nuevo completo con usuario funcional. |

## Cómo localizar la evidencia de cada funcionalidad

| Matriz | Interfaces y reglas de referencia | Modelos y dependencia principal |
| --- | --- | --- |
| Decisora | SCA2_consultarServiciosReglas, SCA2_construirEntradaReglas | Decidir, CrearAccion y Finalizar; motor corporativo, SGC y DUE. |
| Alta | SCA2_AltaSolicitudPage y sus diálogos de validación/simulación | Alta y Decidir; CORE (alta y catálogos), Emisión (simulación). |
| Contra anular | SCA2_ContraAnulacionOpciones, SCA2_ContraAnulacionArgumentarioEstrategicas, SCA2_habilitacionArgumentosContraAnulacion, SCA2_puedeGestionarTarea | GuardarEjecucionArgumentos, CompletarAccion y Posponer; BBE/CORE, Documentum. |
| Acciones Administrativas | SCA2_AccionesAdministrativasPrincipal, SCA2_AccionesAdministrativasDocumentacion, SCA2_FechaDisponibilidadVehiculo | CompletarAccion y Posponer; CORE y Documentum. |
| AUT/MEC | SCA2_AnulacionFueraNormaPrincipal, SCA2_MecanizacionPrincipal, SCA2_determinarContacto | CompletarAccion, Mecanizar, MecanizarNSE y Finalizar; CORE, Emisión, ANL, SGO y CMP. |
| Mantenimiento y errores | SCA2_GestionMantenimientoMenu, SCA2_GestionVariablesAplicacion, SCA2_BandejaErrores, SCA2_DetalleErrores | Guardar Variable de Aplicación, MarcarErrorRelanzado, ProcesarLoteErrores; administración Appian y recuperación CORE/ANL según operación. |
| Caducidad / avisos | SCA2_calcularCaducidadAccion, SCA2_ResumenBatch | Caducar, BarridoCaducidad, Encolar Caducidad TM, Batch Reintentar Finalizaciones, Batch Mecanizacion NSE; TM y CORE. |
| Piloto, cabecera y documentos | SCA2_pilotoHabilitado, SCA2_Buscador, SCA2_DatosPoliza, SCA2_obtenerDatosCabecera/Live, SCA2_subirDocumentosGD, SCA2_prepararAdjuntoCompraventa | Alta, CompletarAccion y pantallas de detalle; CORE, API Clients y Documentum. |

## Discrepancias y casuísticas sin acreditar

- **88 vs. fuente actual:** para Decisora, el portal externo sigue en SCA; no confundir con la decisión dentro de SCA2 ni con la entrada manual piloto. El sitio propio permite altas del grupo autorizado con piloto apagado. La guía 36 presentaba Vida como una redirección genérica a GESVIDA; la interfaz actual sí contempla Alta Vida Riesgo. No se ha reproducido el alta Vida completa en esta entrega ni se extrapola el error CORE 4004 a todos los casos.
- **Buscador piloto:** la evidencia anterior de 80 muestra la fila SCA con fondo `#EBEFF4`; SCA2_BuscadorTablaPiloto v6 asigna `#FFFFFF` a SCA y `#DFEEFF` a SCA2 en su modelo de filas. «Conflicto» no abre enlace por el identificador; las filas CORE sin atribución se excluyen específicamente en modo INICIAL.
- **Fecha de alta:** la guía 88 no contempla la recatalogación por coincidencia de fechas y catálogo incompleto. La corrección 90 conserva el valor válido cuando no se ofrece 1/2; el render sin entradas no demuestra guardado extremo a extremo.
- **Cabecera:** la guía 88 no identifica la ocultación de Vehículo en Hogar o el criterio Club MAPFRE de API Clients. La antigua regla consideraba «Sí» a una respuesta vacía; la definición corregida diferencia desconocido de «No». Una caché anterior puede mantener el valor hasta las 05:00 o el refresco. No se verificó el dato real de PRE.
- **Caducidad:** la guía 36 describe cómputo por nivel y la 43-A un régimen anterior; prevalecen el corte por acción y el aplazamiento de 72/81. La fecha de la tarjeta puede no ser el corte de batch. El 28/11 la terminación del trabajo técnico no implicó cierre CORE en 26 casos.
- **Compraventa:** la guía 36 decía que tipo 9 no quedaba en CORE; eso sigue siendo distinto de la visibilidad propia en SCA2 (83). Sigue sin acreditarse un nuevo cierre AA/AUT extremo a extremo con perfil funcional, incluidos el fallo y la recuperación de la escritura propia. No se confirma deduplicación del fichero en SGD ante toda combinación de reintentos desde pantalla.
- **Argumentos:** la guía 88 sintetiza la selección múltiple; la matriz separa obligatorio/opcional, positivo previo, fallo parcial y salto de nivel. Al reabrir y empatar en el mismo segundo el «último» negativo no garantiza orden real.
- **Permisos:** la descripción por perfil de 88 es orientativa. La regla publicada separa administrador, asignación, marca SI24, excepción Verti y regla especial CA nivel 2. No es una comparación simple entre nivel y grupo; los filtros adicionales dependen de la pantalla.
- **Límites configurables:** 76 describe el límite documental como fijo en la interfaz; ahora se consulta `SCA2_LIMITE_DOCUMENTO_BYTES` (52.428.800 en TEST). Los 7 días de posposición también se consultan mediante `SCA2_DIAS_CADUCIDAD_POSPUESTA`; no son un valor inmutable del formulario.
- **Verti:** no confundir interruptor de la pantalla previa con condición de inducción. No se acredita el vencimiento comercial a un año ni un cambio de diseño por el documento 70 de separación Verti; es una propuesta, no prueba de publicación.
- **Monitorización:** No inferir éxito por COMPLETED ni aplicación en PRO de una política de TEST. No se ha reejecutado batch ni probado respuesta de todos los avisos externos.
- **Alcance de la exhaustividad:** los anexos detallan lo que se pudo enumerar estáticamente en la selección de objetos leídos y en los seis catálogos locales, no todos los resultados de CORE, BBE, ANL o del motor. Mensajes dependientes de datos, catálogos externos, ramas de objetos fuera de la selección y combinaciones no observadas requieren caso real o una especificación del sistema propietario.

Fuentes secundarias: `36`, `43`, `56`, `70`, `72`, `75–87`, `88-analisis-funcional-sca2`, `88-cabecera-hogar-vehiculo`, `89-health-dashboard-sca2` y `90-correccion-recatalogacion-guardar`.

## Anexo A. Ramas publicadas de los modelos de proceso

Lectura de `getProcessModel`: condiciones XOR en orden de evaluación y destino por defecto, y bifurcaciones sin condición. Los destinos se identifican con el rótulo publicado; la matriz funcional anterior explica el efecto de negocio. Una expresión de escritura fallida describe el encaminamiento, no prueba que se produjo el fallo. Este inventario no sustituye el diseño técnico BPM ni reproduce parámetros de integraciones externas.

### SCA2 Batch Mecanizacion NSE

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 2 · ¿Batch activo? (SCA2_BOOL_BATCH_NSE) | Activo | a!defaultValue(cons!SCA2_BOOL_BATCH_NSE, false) = true | 3 · Cargar solicitudes NSE pendientes |
| 2 · ¿Batch activo? (SCA2_BOOL_BATCH_NSE) | Por defecto | Ninguna condición anterior se cumple | 9 · End |
| 4 · ¿Quedan solicitudes? | Sí | a!defaultValue(pv!indice,0) &lt; a!defaultValue(pv!total,0) | 5 · Siguiente solicitud |
| 4 · ¿Quedan solicitudes? | Por defecto | Ninguna condición anterior se cumple | 9 · End |

### SCA2 Batch Reintentar Finalizaciones

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 4 · ¿Reintento habilitado? | Sí | a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false()) | 3 · Recuperar escrituras locales |
| 4 · ¿Reintento habilitado? | Por defecto | Ninguna condición anterior se cumple | 2 · Fin |
| 6 · ¿Hay recuperaciones? | Sí | a!isNotNullOrEmpty(pv!solicitudes) | 7 · Sincronizar solicitudes |
| 6 · ¿Hay recuperaciones? | Por defecto | Ninguna condición anterior se cumple | 2 · Fin |
| 10 · ¿Hay caché caducada? | Sí | a!isNotNullOrEmpty(pv!cache) | 11 · Sincronizar cabeceras |
| 10 · ¿Hay caché caducada? | Por defecto | Ninguna condición anterior se cumple | 2 · Fin |

### SCA2 CMD Alta

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 5 · Resultado? | Error | or(a!isNullOrEmpty(pv!idSolicitud), left(pv!idSolicitud, 5) = "PDTE-") | 206 · Guardar solicitud con error |
| 5 · Resultado? | Por defecto | Ninguna condición anterior se cumple | 7 · Contexto |
| 10 · Poliza PRRA y NSE? | PRRA | and(a!defaultValue(pv!isPolizaPRRA,false), or(pv!origenPoliza="NSE-Autos",pv!origenPoliza="NSE-Hogar")) | 11 · Write Motivos reales |
| 10 · Poliza PRRA y NSE? | Por defecto | Ninguna condición anterior se cumple | 12 · Start Decidir |
| 14 · ¿Reanudar? | Reanudar | and(not(a!isNullOrEmpty(pv!idSolicitudExistente)), left(tostring(pv!idSolicitudExistente), 5) &lt;> "PDTE-") | 15 · Reanudar |
| 14 · ¿Reanudar? | Por defecto | Ninguna condición anterior se cumple | 4 · generarStudAnul |
| 200 · ¿Falló la escritura de los motivos reales? | Sí | a!defaultValue(pv!wrErr, false) | 201 · Capturar error de escritura de los motivos reales |
| 200 · ¿Falló la escritura de los motivos reales? | Por defecto | Ninguna condición anterior se cumple | 12 · Start Decidir |
| 202 · ¿Falló la escritura de la solicitud? | Sí | a!defaultValue(pv!wrErr, false) | 203 · Capturar error de escritura de la solicitud |
| 202 · ¿Falló la escritura de la solicitud? | Por defecto | Ninguna condición anterior se cumple | 10 · Poliza PRRA y NSE? |
| 204 · ¿Falló la escritura de los datos de la solicitud? | Sí | a!defaultValue(pv!wrErr, false) | 205 · Capturar error de escritura de los datos de la solicitud |
| 204 · ¿Falló la escritura de los datos de la solicitud? | Por defecto | Ninguna condición anterior se cumple | 9 · Write Solicitud |

### SCA2 CMD Caducar

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 3 · ¿Ya ejecutado? | Sí | index(a!queryRecordType( recordType: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{7d88ecb4-e44a-4769-9406-e6f929dde5e1}claveIdempotencia', operator:"in", value: {rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Caducar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1)), "SCA2 CMD Caducar&#124;" & pv!idSolicitud & "#" & tointeger(a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))}), a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{afb1bd95-e12a-4919-a15d-9a414a6857cd}resultado', operator:"in", value:{"OK","SKIP"})}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0 | 2 · End |
| 3 · ¿Ya ejecutado? | Por defecto | Ninguna condición anterior se cumple | 4 · ¿Caducada? |
| 4 · ¿Caducada? | Caducada | now() >= a!defaultValue(index(index(pv!sol,"estado",null),"caducidadTarea",null), a!defaultValue(index(index(pv!sol,"estado",null),"fechaDietario",null), adddays(now(),1))) | 7 · Finalizar Solicitud |
| 4 · ¿Caducada? | Por defecto | Ninguna condición anterior se cumple | 5 · Write Skip |
| 8 · ¿Se finalizó la solicitud? | Sí | pv!success | 6 · Write Caducada |
| 8 · ¿Se finalizó la solicitud? | Por defecto | Ninguna condición anterior se cumple | 9 · Registrar error |
| 200 · ¿Falló la escritura del estado caducado? | Sí | a!defaultValue(pv!wrErr, false) | 201 · Capturar error de escritura del estado caducado |
| 200 · ¿Falló la escritura del estado caducado? | Por defecto | Ninguna condición anterior se cumple | 2 · End |
| 202 · ¿Falló la escritura del resultado omitido? | Sí | a!defaultValue(pv!wrErr, false) | 203 · Capturar error de escritura del resultado omitido |
| 202 · ¿Falló la escritura del resultado omitido? | Por defecto | Ninguna condición anterior se cumple | 2 · End |

### SCA2 CMD Caducar TM

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 3 · ¿Contexto TM válido? | Válido | and(a!isNotNullOrEmpty(pv!idSolicitud), a!isNotNullOrEmpty(pv!transaction.id)) | 4 · ¿Sigue siendo candidata? |
| 3 · ¿Contexto TM válido? | Por defecto | Ninguna condición anterior se cumple | 2 · Fin |
| 4 · ¿Sigue siendo candidata? | Candidata | a!isNotNullOrEmpty(rule!SCA2_caducidadTMCandidatas(fechaCursor: null(), idCursor: null(), idSolicitudes: {pv!idSolicitud})) | 5 · ¿Ventana nocturna abierta? |
| 4 · ¿Sigue siendo candidata? | Por defecto | Ninguna condición anterior se cumple | 8 · Completar transacción TM |
| 5 · ¿Ventana nocturna abierta? | Abierta | rule!SCA2_caducidadTMVentana(instante: now()).abierta | 6 · Caducar solicitud |
| 5 · ¿Ventana nocturna abierta? | Por defecto | Ninguna condición anterior se cumple | 8 · Completar transacción TM |

### SCA2 CMD CompletarAccion

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 4 · ¿Ya ejecutado? | Si | and(not(a!defaultValue(pv!relanzado, false)), index(a!queryRecordType( recordType: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{7d88ecb4-e44a-4769-9406-e6f929dde5e1}claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CompletarAccion", idSolicitud: pv!idSolicitud, version: tostring(pv!idTarea))), a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{afb1bd95-e12a-4919-a15d-9a414a6857cd}resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0) | 2 · End |
| 4 · ¿Ya ejecutado? | Por defecto | Ninguna condición anterior se cumple | 5 · Write Tarea |
| 6 · Cancel? | Cancelado | or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5") | 7 · Guardar estado pendiente de finalizar |
| 6 · Cancel? | Autorizacion | a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="6" | 9 · Write AUTORIZACION |
| 6 · Cancel? | Autorizacion aceptada | and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2") | 310 · Subir documentos GD |
| 6 · Cancel? | AccAdm con documentos | and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{})))) | 310 · Subir documentos GD |
| 6 · Cancel? | Por defecto | Ninguna condición anterior se cumple | 11 · Write Decidir |
| 13 · ¿Trazabilidad? | SI | and(not(a!defaultValue(pv!relanzado, false)), a!isNotNullOrEmpty(index(pv!resultado,"operacion",null))) | 14 · Guardar Trazabilidad |
| 13 · ¿Trazabilidad? | Por defecto | Ninguna condición anterior se cumple | 6 · Cancel? |
| 200 · ¿Falló la escritura de la transición correcta? | Sí | a!defaultValue(pv!wrErr, false) | 199 · Registrar error |
| 200 · ¿Falló la escritura de la transición correcta? | CA negativa (Decidir → mecanizar) | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")))) | 11 · Write Decidir |
| 200 · ¿Falló la escritura de la transición correcta? | CA positiva | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3") | 340 · Guardar estado finalizado positivo o cancelado |
| 200 · ¿Falló la escritura de la transición correcta? | CA cancelada | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9") | 340 · Guardar estado finalizado positivo o cancelado |
| 200 · ¿Falló la escritura de la transición correcta? | Autorizacion aceptada | and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2") | 11 · Write Decidir |
| 200 · ¿Falló la escritura de la transición correcta? | Por defecto | Ninguna condición anterior se cumple | 8 · Start finalizar |
| 202 · ¿Falló la escritura de la autorización? | Sí | a!defaultValue(pv!wrErr, false) | 199 · Registrar error |
| 202 · ¿Falló la escritura de la autorización? | Por defecto | Ninguna condición anterior se cumple | 10 · Start crearaccion |
| 204 · ¿Falló la escritura del estado de decisión? | Sí | a!defaultValue(pv!wrErr, false) | 199 · Registrar error |
| 204 · ¿Falló la escritura del estado de decisión? | Por defecto | Ninguna condición anterior se cumple | 12 · Start decidir |
| 206 · ¿Falló la escritura de la tarea? | Sí | a!defaultValue(pv!wrErr, false) | 199 · Registrar error |
| 206 · ¿Falló la escritura de la tarea? | Por defecto | Ninguna condición anterior se cumple | 13 · ¿Trazabilidad? |
| 208 · ¿Falló la escritura de la trazabilidad? | Sí | a!defaultValue(pv!wrErr, false) | 199 · Registrar error |
| 208 · ¿Falló la escritura de la trazabilidad? | Por defecto | Ninguna condición anterior se cumple | 6 · Cancel? |
| 300 · Llamada cierre? | CA ya finalizada en CORE | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!localVariables(local!g: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: pv!idSolicitud),"MSSConsultaGestion",{}),{}), local!ca: reject(fn!isnull, a!forEach(items: local!g, expression: if(tostring(a!defaultValue(index(fv!item,"accionRealizada",""),""))="2", fv!item, null))), local!ult: index(local!ca, length(local!ca), null), and(a!isNotNullOrEmpty(local!ca), left(upper(tostring(a!defaultValue(index(local!ult,"codEstGestion",""),""))),10)="FINALIZADA"))) | 330 · Write Transicion OK |
| 300 · Llamada cierre? | Finalizar CA | a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true | 301 · Finalizar CA PCA |
| 300 · Llamada cierre? | Autorizacion | a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion" | 302 · Aceptar Autorizacion |
| 300 · Llamada cierre? | Por defecto | Ninguna condición anterior se cumple | 330 · Write Transicion OK |
| 304 · ¿Autorizacion ok? | OK | a!defaultValue(index(pv!autRes,"success",null),false)=true | 330 · Write Transicion OK |
| 304 · ¿Autorizacion ok? | Por defecto | Ninguna condición anterior se cumple | 199 · Registrar error |
| 311 · ¿Docs GD ok? | Error | not(a!defaultValue(index(pv!docsResult, "success", true), true)) | 312 · Capturar error documentos |
| 311 · ¿Docs GD ok? | Por defecto | Ninguna condición anterior se cumple | 380 · Preparar adjunto compraventa |
| 320 · ¿CA ok? | Error | or(a!defaultValue(pv!caSuccess, false) &lt;> true, search("&lt;faultstring>", tostring(a!defaultValue(pv!caBody, ""))) > 0, search("&lt;respuesta>false&lt;/respuesta>", tostring(a!defaultValue(pv!caBody, ""))) > 0, a!isNotNullOrEmpty(pv!caErr)) | 321 · Capturar error CA |
| 320 · ¿CA ok? | Por defecto | Ninguna condición anterior se cumple | 371 · ¿Argumento cerrado? |
| 341 · ¿Falló la escritura del estado finalizado positivo o cancelado? | Sí | a!defaultValue(pv!wrErr, false) | 199 · Registrar error |
| 341 · ¿Falló la escritura del estado finalizado positivo o cancelado? | Por defecto | Ninguna condición anterior se cumple | 2 · End |
| 350 · ¿CA positiva? | Sí | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3") | 351 · Finalizar Solicitud |
| 350 · ¿CA positiva? | CA cancelada (finalizar solicitud) | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9") | 351 · Finalizar Solicitud |
| 350 · ¿CA positiva? | CA negativa (gestion 4) | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")))) | 360 · Guardar impresion CA |
| 350 · ¿CA positiva? | Por defecto | Ninguna condición anterior se cumple | 330 · Write Transicion OK |
| 352 · ¿Finalizar Solicitud ok? | No | or(a!defaultValue(pv!fsSuccess, false) &lt;> true, search("&lt;faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, search("&lt;faultcode>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, a!isNotNullOrEmpty(pv!fsErr)) | 353 · Capturar error Finalizar Solicitud |
| 352 · ¿Finalizar Solicitud ok? | Por defecto | Ninguna condición anterior se cumple | 330 · Write Transicion OK |
| 361 · ¿Impresion ok? | OK | tostring(a!defaultValue(index(pv!imprRes,"success",null),false))="true" | 330 · Write Transicion OK |
| 361 · ¿Impresion ok? | Por defecto | Ninguna condición anterior se cumple | 199 · Registrar error |
| 371 · ¿Argumento cerrado? | Sí | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","3","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")))) | 370 · Grabar ejecucion argumento |
| 371 · ¿Argumento cerrado? | Por defecto | Ninguna condición anterior se cumple | 350 · ¿CA positiva? |
| 372 · ¿Grabacion argumento fallida? | Sí | a!defaultValue(pv!ejArgErr, false) | 373 · Anotar fallo grabacion argumento |
| 372 · ¿Grabacion argumento fallida? | Por defecto | Ninguna condición anterior se cumple | 350 · ¿CA positiva? |
| 381 · ¿Guardar compraventa? | Sin cambios | a!isNullOrEmpty(pv!adjuntoCompraventa) | 384 · Continuar tras documentos |
| 381 · ¿Guardar compraventa? | Falta solicitud o gestión | or(a!isNullOrEmpty(pv!adjuntoCompraventa['recordType!{a2953258-c308-418f-b5b3-1b3fd024ad92}SCA2 Adjunto Compraventa.fields.{8003fe4b-d36d-48eb-a10b-7aa33a06adde}idSolicitud']), a!isNullOrEmpty(pv!adjuntoCompraventa['recordType!{a2953258-c308-418f-b5b3-1b3fd024ad92}SCA2 Adjunto Compraventa.fields.{45de9ab8-44e7-4fa9-9648-257d82412cdc}numGestion'])) | 383 · Capturar falta de clave compraventa |
| 381 · ¿Guardar compraventa? | Por defecto | Ninguna condición anterior se cumple | 382 · Guardar adjunto compraventa |
| 384 · Continuar tras documentos | AccAdm con documentos (→ Decidir) | and( and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{})))), not(or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5")), not(and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")) ) | 11 · Write Decidir |
| 384 · Continuar tras documentos | Por defecto | Ninguna condición anterior se cumple | 300 · Llamada cierre? |

### SCA2 CMD CrearAccion

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 4 · ¿Ya ejecutado? | Si | index(a!queryRecordType( recordType: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{7d88ecb4-e44a-4769-9406-e6f929dde5e1}claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD CrearAccion", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{afb1bd95-e12a-4919-a15d-9a414a6857cd}resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0 | 2 · End |
| 4 · ¿Ya ejecutado? | Por defecto | Ninguna condición anterior se cumple | 30 · ¿Inducción VERTI previa? |
| 5 · Accion? | Humana | or(or(pv!accionCalc="AUTORIZACION",pv!accionCalc="CONTRAANULAR"),pv!accionCalc="AUTORIZACION NIVEL 2",pv!accionCalc="AUTORIZACION NIVEL 3",pv!accionCalc="ACCIONES ADMINISTRATIVAS",pv!accionCalc="ACCIONES ADMINISTRATIVAS NIVEL 2",pv!accionCalc="ACCIONES ADMINISTRATIVAS NIVEL 3",pv!accionCalc="CONTRA ANULAR NIVEL 2",pv!accionCalc="CONTRA ANULAR NIVEL 3") | 17 · Alta gestion CORE |
| 5 · Accion? | Mecanizar (alta gestión CORE) | or(pv!accionCalc="MECANIZAR",pv!accionCalc="MECANIZAR NIVEL 2",pv!accionCalc="MECANIZAR NIVEL 3") | 17 · Alta gestion CORE |
| 5 · Accion? | Cambio nivel | or(pv!accionCalc="IR A NIVEL 2",pv!accionCalc="IR A NIVEL 3") | 10 · Cambio de nivel (IR A NIVEL N / NO_MECANIZAR) |
| 5 · Accion? | No mecanizar → cambio nivel / fin (SCA: Nivel 3? → Cambio de nivel) | pv!accionCalc="NO_MECANIZAR" | 22 · Finalizar gestión SGC (NO_MECANIZAR) |
| 5 · Accion? | Cambio asignacion | pv!accionCalc="CAMBIO ASIGNACION" | 16 · Write Asignacion |
| 5 · Accion? | Fin | pv!accionCalc="FIN PROCESO" | 13 · Write FIN |
| 5 · Accion? | Error decisión | pv!accionCalc="ERROR" | 21 · Capturar error decisión |
| 5 · Accion? | Por defecto | Ninguna condición anterior se cumple | 8 · Registrar error |
| 12 · Destino nivel? | FIN | pv!destino="FIN" | 13 · Write FIN |
| 12 · Destino nivel? | Por defecto | Ninguna condición anterior se cumple | 15 · Start Decidir |
| 18 · ¿Alta CORE ok? | Error | a!defaultValue(pv!wrErr, false) | 8 · Registrar error |
| 18 · ¿Alta CORE ok? | Mecanizar | left(a!defaultValue(pv!accionCalc,""),9)="MECANIZAR" | 19 · Inicia Subproceso (obs CORE) |
| 18 · ¿Alta CORE ok? | Por defecto | Ninguna condición anterior se cumple | 7 · Write Tarea |
| 30 · ¿Inducción VERTI previa? | Sí: pantalla VERTI tras CA negativa | a!defaultValue(pv!pedirVerti, false) | 31 · Write Tarea VERTI (previa) |
| 30 · ¿Inducción VERTI previa? | Por defecto | Ninguna condición anterior se cumple | 33 · ¿Vuelve de VERTI? |
| 32 · ¿Falló la escritura de la tarea previa de Verti? | Sí | a!defaultValue(pv!wrErr, false) | 39 · Capturar error de escritura de la tarea previa de Verti |
| 32 · ¿Falló la escritura de la tarea previa de Verti? | Por defecto | Ninguna condición anterior se cumple | 2 · End |
| 33 · ¿Vuelve de VERTI? | Sí: cerrar tarea VERTI | a!isNotNullOrEmpty(pv!idTareaVerti) | 34 · Write cierre tarea VERTI |
| 33 · ¿Vuelve de VERTI? | Por defecto | Ninguna condición anterior se cumple | 5 · Accion? |
| 35 · ¿Inducir Verti sin mecanizar? | Sí | /* R24 (doc 45): si no se mecaniza no se induce nunca; rama inerte */ false | 36 · Inducción Verti (CMP) sin mecanizar |
| 35 · ¿Inducir Verti sin mecanizar? | Por defecto | Ninguna condición anterior se cumple | 5 · Accion? |
| 37 · ¿Falló la escritura del cierre de la tarea de Verti? | Sí | a!defaultValue(pv!wrErr, false) | 40 · Capturar error de escritura del cierre de la tarea de Verti |
| 37 · ¿Falló la escritura del cierre de la tarea de Verti? | Por defecto | Ninguna condición anterior se cumple | 35 · ¿Inducir Verti sin mecanizar? |
| 200 · ¿Falló la escritura del estado finalizado? | Sí | a!defaultValue(pv!wrErr, false) | 201 · Capturar error de escritura del estado finalizado |
| 200 · ¿Falló la escritura del estado finalizado? | Por defecto | Ninguna condición anterior se cumple | 14 · Start Finalizar |
| 202 · ¿Falló la escritura del cambio de nivel? | Sí | a!defaultValue(pv!wrErr, false) | 203 · Capturar error de escritura del cambio de nivel |
| 202 · ¿Falló la escritura del cambio de nivel? | Por defecto | Ninguna condición anterior se cumple | 12 · Destino nivel? |
| 204 · ¿Falló la escritura de la asignación? | Sí | a!defaultValue(pv!wrErr, false) | 205 · Capturar error de escritura de la asignación |
| 204 · ¿Falló la escritura de la asignación? | Por defecto | Ninguna condición anterior se cumple | 2 · End |
| 206 · ¿Falló la escritura del estado pendiente de mecanizar y su tarea? | Sí | a!defaultValue(pv!wrErr, false) | 207 · Capturar error de escritura del estado pendiente de mecanizar y su tarea |
| 206 · ¿Falló la escritura del estado pendiente de mecanizar y su tarea? | Por defecto | Ninguna condición anterior se cumple | 2 · End |
| 208 · ¿Falló la escritura de la tarea? | Sí | a!defaultValue(pv!wrErr, false) | 209 · Capturar error de escritura de la tarea |
| 208 · ¿Falló la escritura de la tarea? | Por defecto | Ninguna condición anterior se cumple | 2 · End |

### SCA2 CMD Decidir

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 4 · ¿Ya ejecutado? | Si | index(a!queryRecordType( recordType: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{7d88ecb4-e44a-4769-9406-e6f929dde5e1}claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Decidir", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{afb1bd95-e12a-4919-a15d-9a414a6857cd}resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0 | 2 · End |
| 4 · ¿Ya ejecutado? | Por defecto | Ninguna condición anterior se cumple | 5 · Consultar reglas |
| 6 · Resultado | Error&lt;3 | and(index(pv!decision,"accion",null)="ERROR", pv!intentos &lt; 3) | 7 · Registrar error |
| 6 · Resultado | Error>=3 | and(index(pv!decision,"accion",null)="ERROR", pv!intentos >= 3) | 8 · Registrar error bloqueado |
| 6 · Resultado | Mecanizar | pv!regla="mecanizar" | 13 · Write Destino Mecanizar |
| 6 · Resultado | SGO/STCAT | and(pv!origenCalc="wAutemis", index(pv!sol,"pdteAutorizar",null)="N") | 9 · Write Decidida POPUP_SGO |
| 6 · Resultado | Decidida | or(pv!accion="ERROR", index(pv!decision,"accion","")="FIN PROCESO", index(pv!decision,"accion","")="ERROR", todecimal(a!defaultValue(pv!nivelCalc, 0))>1) | 10 · Write Decidida DETALLE |
| 6 · Resultado | Por defecto | Ninguna condición anterior se cumple | 9 · Write Decidida POPUP_SGO |
| 14 · Acción tras mecanizar? | Mecanizar (alta gestión CORE) | left(pv!destinoMecanizar,9)="MECANIZAR" | 12 · Start CrearAccion |
| 14 · Acción tras mecanizar? | Redirección Vida | pv!destinoMecanizar="REDIRECCION_VIDA" | 2 · End |
| 14 · Acción tras mecanizar? | Fin proceso | pv!destinoMecanizar="FIN PROCESO" | 15 · Start Finalizar |
| 14 · Acción tras mecanizar? | Por defecto | Ninguna condición anterior se cumple | 12 · Start CrearAccion |
| 17 · ¿Enviar DUE / SGC? | DUE SI24 | a!defaultValue(pv!enviarDue,false) | 18 · DUE SI24 |
| 17 · ¿Enviar DUE / SGC? | SGC CE_RM | a!isNotNullOrEmpty(pv!idGestionSGC) | 20 · Guardar envío DUE e identificador de gestión SGC |
| 17 · ¿Enviar DUE / SGC? | Por defecto | Ninguna condición anterior se cumple | 12 · Start CrearAccion |
| 200 · ¿Falló la escritura de Detalle? | Sí | a!defaultValue(pv!wrErr, false) | 201 · Capturar error de escritura de Detalle |
| 200 · ¿Falló la escritura de Detalle? | Por defecto | Ninguna condición anterior se cumple | 16 · Notificar nivel (SGC CE_RM / DUE SI24) |
| 202 · ¿Falló la escritura de SGO? | Sí | a!defaultValue(pv!wrErr, false) | 203 · Capturar error de escritura de SGO |
| 202 · ¿Falló la escritura de SGO? | Por defecto | Ninguna condición anterior se cumple | 12 · Start CrearAccion |
| 204 · ¿Falló la escritura de Mecanización? | Sí | a!defaultValue(pv!wrErr, false) | 205 · Capturar error de escritura de Mecanización |
| 204 · ¿Falló la escritura de Mecanización? | Por defecto | Ninguna condición anterior se cumple | 14 · Acción tras mecanizar? |

### SCA2 CMD Encolar Caducidad TM

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 4 · ¿Job Type disponible? | Encontrado | a!isNotNullOrEmpty(pv!idJobType) | 5 · Leer pendientes y en curso |
| 4 · ¿Job Type disponible? | Por defecto | Ninguna condición anterior se cumple | 2 · Fin |
| 6 · ¿Más transacciones activas? | Otra página | pv!leerMasActivas | 5 · Leer pendientes y en curso |
| 6 · ¿Más transacciones activas? | Por defecto | Ninguna condición anterior se cumple | 7 · Seleccionar página de candidatas |
| 8 · ¿Quedan candidatas sin transacción? | Encolar | a!isNotNullOrEmpty(pv!idsNuevos) | 9 · Encolar página en TM |
| 8 · ¿Quedan candidatas sin transacción? | Por defecto | Ninguna condición anterior se cumple | 12 · ¿Más páginas tras omitir duplicados? |
| 11 · ¿Más páginas tras encolar? | Otra página | pv!leerMasCandidatas | 7 · Seleccionar página de candidatas |
| 11 · ¿Más páginas tras encolar? | Por defecto | Ninguna condición anterior se cumple | 2 · Fin |
| 12 · ¿Más páginas tras omitir duplicados? | Otra página | pv!leerMasCandidatas | 7 · Seleccionar página de candidatas |
| 12 · ¿Más páginas tras omitir duplicados? | Por defecto | Ninguna condición anterior se cumple | 2 · Fin |

### SCA2 CMD Finalizar

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 4 · ¿Ya ejecutado? | Si | index(a!queryRecordType( recordType: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{7d88ecb4-e44a-4769-9406-e6f929dde5e1}claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Finalizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{afb1bd95-e12a-4919-a15d-9a414a6857cd}resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0 | 2 · End |
| 4 · ¿Ya ejecutado? | Por defecto | Ninguna condición anterior se cumple | 14 · Actualizar mecanización NSE (R44-A) |
| 6 · ¿Se finalizó la solicitud? | Error | pv!successPca&lt;>true | 9 · Registrar error |
| 6 · ¿Se finalizó la solicitud? | Por defecto | Ninguna condición anterior se cumple | 7 · idGestionSGC? |
| 7 · idGestionSGC? | Sin SGC | or(a!isNullOrEmpty(pv!idGestionCalc), pv!idGestionCalc="0") | 8 · Write FINALIZADA |
| 7 · idGestionSGC? | Por defecto | Ninguna condición anterior se cumple | 13 · Finalizar gestión SGC |
| 11 · Success SGC? | Error | tostring(a!defaultValue(index(pv!sgcFinRes, "codigo", 0), 0)) &lt;> "0" | 12 · Capturar error SGC |
| 11 · Success SGC? | Por defecto | Ninguna condición anterior se cumple | 8 · Write FINALIZADA |
| 15 · ¿Esperar respuesta NSE? (R44-A) | Esperar | and(a!defaultValue(index(pv!mecNseRes, "esperar", false), false), a!defaultValue(pv!contadorNse, 0) &lt; cons!SCA2_VAL_ESPERA_NSE_FINALIZAR_MAX_INTENTOS) | 16 · Esperar NSE (R44-A, 30 s R46-B) |
| 15 · ¿Esperar respuesta NSE? (R44-A) | Exceso de tiempo | /* R46-B: agotada la espera y la mecanización de CORE sigue INCOMPLETA (ANL no ha recibido respuesta de NSE/NEW) → error de exceso de tiempo en la bandeja. Una mecanización PENDIENTE DE AUTORIZAR no es un exceso de tiempo. */ and( a!defaultValue(index(pv!mecNseRes, "esperar", false), false), a!localVariables( local!gestiones: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: pv!idSolicitud), "MSSConsultaGestion", {}), {}), local!mecanizaciones: if( a!isNullOrEmpty(local!gestiones), {}, index( local!gestiones, wherecontains( tostring(cons!SCA2_TXT_ACCION_GESTION_MECANIZACION), touniformstring(a!forEach(local!gestiones, tostring(index(fv!item, "accionRealizada", "")))) ), {} ) ), upper(tostring(if( a!isNullOrEmpty(local!mecanizaciones), "", index(index(local!mecanizaciones, length(local!mecanizaciones), null), "codEstGestion", "") ))) = cons!SCA2_TXT_EST_GESTION_INCOMPLETA ) ) | 17 · Registrar error por tiempo de espera NSE |
| 15 · ¿Esperar respuesta NSE? (R44-A) | Por defecto | Ninguna condición anterior se cumple | 5 · Finalizar Solicitud |
| 200 · ¿Falló la escritura del estado finalizado? | Sí | a!defaultValue(pv!wrErr, false) | 201 · Capturar error escritura |
| 200 · ¿Falló la escritura del estado finalizado? | Por defecto | Ninguna condición anterior se cumple | 2 · End |
| 203 · ¿Se puede recuperar la escritura local? | Confirmada | if(a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false()), and(not(a!defaultValue(pv!falloRegistroFin, true())), pv!wrCodigo = "WRITE_FAIL", pv!wrNodo = "Write FINALIZADA", a!defaultValue(pv!successPca, false()), or(a!isNullOrEmpty(pv!idGestionCalc), pv!idGestionCalc = "0", tostring(index(pv!sgcFinRes, "codigo", null)) = "0"), count(pv!erroresRegistroFin) = 1, a!isNotNullOrEmpty(index(pv!erroresRegistroFin, 1, null)['recordType!{d7111f93-55f3-4b43-b921-aedadd2af7c3}SCA2 Error.fields.{e5dc602a-1e18-44df-bbde-5d580de8ad21}id'])), false()) | 204 · Registrar recuperación local confirmada |
| 203 · ¿Se puede recuperar la escritura local? | Por defecto | Ninguna condición anterior se cumple | 2 · End |

### SCA2 CMD GuardarEjecucionArgumentos

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 3 · ¿Hay obligatorios? | Sí | a!isNotNullOrEmpty(pv!obligatorios) | 4 · Ejecutar obligatorios |
| 3 · ¿Hay obligatorios? | Por defecto | Ninguna condición anterior se cumple | 5 · ¿Hay no obligatorios? |
| 5 · ¿Hay no obligatorios? | Sí | a!isNotNullOrEmpty(pv!opcionales) | 6 · ¿Se grabaron todos los obligatorios seleccionados? |
| 5 · ¿Hay no obligatorios? | Por defecto | Ninguna condición anterior se cumple | 2 · Fin |
| 6 · ¿Se grabaron todos los obligatorios seleccionados? | Sí | count(pv!obligatorios) = count(wherecontains(true, toboolean(index(pv!resultados, "guardado", {})))) | 7 · Ejecutar no obligatorios |
| 6 · ¿Se grabaron todos los obligatorios seleccionados? | Por defecto | Ninguna condición anterior se cumple | 8 · Marcar no obligatorios omitidos |

### SCA2 CMD Guardar Variable de Aplicación

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 3 · ¿Administrador SCA2? | Condition | a!isUserMemberOfGroup(pp!initiator, cons!SCA2_GRP_ADMINISTRADORES) | 4 · Validar valor y seleccionar constante |
| 3 · ¿Administrador SCA2? | Por defecto | Ninguna condición anterior se cumple | 5 · Fin · sin escritura |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "USAR_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 10 · USAR_CACHE_CABECERA |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "USAR_WEBAPI_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 11 · USAR_WEBAPI_CACHE_CABECERA |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "HORA_CADUCIDAD_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 12 · HORA_CADUCIDAD_CACHE_CABECERA |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "ZONA_HORARIA_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 13 · ZONA_HORARIA_CACHE_CABECERA |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "CACHE_REFRESCO_BATCH", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 14 · CACHE_REFRESCO_BATCH |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "RECORTAR_FILA_CACHE_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 15 · RECORTAR_FILA_CACHE_CABECERA |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "USAR_TOKEN_CACHE_APICLIENTS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 16 · USAR_TOKEN_CACHE_APICLIENTS |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "USAR_PROPIETARIO_APPIAN", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 17 · USAR_PROPIETARIO_APPIAN |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "USAR_CATALOGOS_AURORA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 18 · USAR_CATALOGOS_AURORA |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "USAR_POLIZA_RENOVADA_UNICA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 19 · USAR_POLIZA_RENOVADA_UNICA |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "USAR_GESTION_PRECARGADA_BUSCADOR", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 20 · USAR_GESTION_PRECARGADA_BUSCADOR |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "ESPERA_DECISION_INICIAL_SEGUNDOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 21 · ESPERA_DECISION_INICIAL_SEGUNDOS |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "ESPERA_DECISION_SONDEO_SEGUNDOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 22 · ESPERA_DECISION_SONDEO_SEGUNDOS |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "ESPERA_AGOTADA_SEGUNDOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 23 · ESPERA_AGOTADA_SEGUNDOS |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "DIAS_CADUCIDAD_PROPIETARIO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 24 · DIAS_CADUCIDAD_PROPIETARIO |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "DIAS_CADUCIDAD_NO_PROPIETARIO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 25 · DIAS_CADUCIDAD_NO_PROPIETARIO |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "DIAS_CADUCIDAD_POSPUESTA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 26 · DIAS_CADUCIDAD_POSPUESTA |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "LIMITE_DOCUMENTO_BYTES", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 27 · LIMITE_DOCUMENTO_BYTES |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "BATCH_NSE", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 28 · BATCH_NSE |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "BATCH_RESERVA_PRIMA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 29 · BATCH_RESERVA_PRIMA |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "REINTENTO_FIN_ACTIVO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 30 · REINTENTO_FIN_ACTIVO |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "ESPERA_NSE_FINALIZAR_MAX_INTENTOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 31 · ESPERA_NSE_FINALIZAR_MAX_INTENTOS |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "USAR_OBSERVABILIDAD", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 32 · USAR_OBSERVABILIDAD |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "FECHA_INICIO_DATOS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 33 · FECHA_INICIO_DATOS |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "DNI_OBLIGATORIO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 34 · DNI_OBLIGATORIO |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "FECHAULTIMOSINIESTRO_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 35 · URL · Fecha del último siniestro |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "FICHAAMPLIADA_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 36 · URL · Ficha ampliada de cliente |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "FORMAPAGO_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 37 · URL · Forma de pago |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "NUMPOLIZAVIDA_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 38 · URL · Consulta de póliza de Vida |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "NUMPOLIZA_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 39 · URL · Consulta de póliza |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "PLANPAGO_URL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 40 · URL · Plan de pagos |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "TXT_LINK_GESVIDA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 41 · URL · Gesvida · detalle de póliza |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "TXT_LINK_GESVIDA_CABECERA", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 42 · URL · Gesvida · recibos |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "TXT_RUTAS_ARGUMENTOS_VAL", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 43 · URL · Rutas de argumentos |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "TXT_URL_NSE_GUIADO", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 44 · URL · NSE guiado |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "TXT_URL_GESCOMWEB", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 45 · URL · Gescomweb |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "TXT_URL_GESTIONCOMPETENCIAS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 46 · URL · Gestión de competencias |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "TXT_URL_LOCALIZADOROFICINAS", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 47 · URL · Localizador de oficinas |
| 4 · Validar valor y seleccionar constante | Condition | if(pv!codigo = "TXT_URL_NSE", a!localVariables(local!cambio: rule!SCA2_validarCambioVariableAplicacion(codigo: pv!codigo, nuevoValor: pv!nuevoValor), and(local!cambio.valido, not(local!cambio.sinCambio))), false()) | 48 · URL · NSE |
| 4 · Validar valor y seleccionar constante | Por defecto | Ninguna condición anterior se cumple | 5 · Fin · sin escritura |

### SCA2 CMD MarcarErrorRelanzado

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 4 · Comando? | Decidir | and(a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Decidir", not(and(index(split(a!defaultValue(pv!comando, ""), " - "), 1, "") = "SCA2 CMD Decidir", a!defaultValue(tostring(index(index(rule!SCA2_cargarSolicitud(pv!idSolicitud), "estado", null), "estadoSolicitud", null)), "") &lt;> "ERROR_DECISION"))) | 10 · Start Decidir |
| 4 · Comando? | CrearAccion | a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD CrearAccion" | 11 · Start CrearAccion |
| 4 · Comando? | CompletarAccion | a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD CompletarAccion" | 12 · Start CompletarAccion |
| 4 · Comando? | Finalizar | a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Finalizar" | 13 · Start Finalizar |
| 4 · Comando? | Mecanizar | a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Mecanizar" | 14 · Start Mecanizar |
| 4 · Comando? | Caducar | a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Caducar" | 15 · Start Caducar |
| 4 · Comando? | Alta | a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD Alta" | 16 · Start Alta |
| 4 · Comando? | MecanizarNSE | a!defaultValue(pv!comandoBase, pv!comando)="SCA2 CMD MecanizarNSE" | 17 · Start MecanizarNSE |
| 4 · Comando? | Por defecto | Ninguna condición anterior se cumple | 2 · End |
| 21 · ¿Reserva de finalización habilitada? | Sí | if(a!defaultValue(cons!SCA2_REINTENTO_FIN_ACTIVO, false()), and(a!isNotNullOrEmpty(pv!idError), index(split(a!defaultValue(pv!comando, ""), " - "), 1, "") = "SCA2 CMD Finalizar"), false()) | 22 · Reservar relanzamiento |
| 21 · ¿Reserva de finalización habilitada? | Por defecto | Ninguna condición anterior se cumple | 3 · Marcar error RELANZADO |
| 23 · Resultado de reserva | Flujo manual habitual | pv!resultadoReservaFin = "NORMAL" | 3 · Marcar error RELANZADO |
| 23 · Resultado de reserva | Reserva concedida | pv!resultadoReservaFin = "LANZAR" | 24 · Sincronizar marca de relanzamiento |
| 23 · Resultado de reserva | Cierre ya reservado | pv!resultadoReservaFin = "OMITIR" | 2 · End |
| 23 · Resultado de reserva | Por defecto | Ninguna condición anterior se cumple | 25 · Fin sin relanzar: error técnico de reserva |
| 26 · ¿Marca sincronizada? | Sí | a!isNullOrEmpty(pv!errorSyncReservaFin) | 20 · Cargar parámetros relanzamiento |
| 26 · ¿Marca sincronizada? | Por defecto | Ninguna condición anterior se cumple | 25 · Fin sin relanzar: error técnico de reserva |

### SCA2 CMD Mecanizar

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 3 · ¿Ya ejecutado? | Sí | and(index(a!queryRecordType( recordType: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{7d88ecb4-e44a-4769-9406-e6f929dde5e1}claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Mecanizar", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"nivelIntervencion",null), 1))), a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{afb1bd95-e12a-4919-a15d-9a414a6857cd}resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0, tostring(a!defaultValue(index(index(pv!sol, "estado", null), "interfazActiva", null), "")) &lt;> "VERTI") | 2 · End |
| 3 · ¿Ya ejecutado? | Por defecto | Ninguna condición anterior se cumple | 4 · ¿Caducada? |
| 4 · ¿Caducada? | Caducada | now() >= a!defaultValue(index(index(pv!sol,"estado",null),"caducidadTarea",null), a!defaultValue(index(index(pv!sol,"estado",null),"fechaDietario",null), adddays(now(),1))) | 5 · Write Caducada |
| 4 · ¿Caducada? | Por defecto | Ninguna condición anterior se cumple | 6 · Inducción VERTI? |
| 6 · Inducción VERTI? | VERTI | and(a!defaultValue(pv!verti, false), tostring(a!defaultValue(index(index(pv!sol, "estado", null), "interfazActiva", null), "")) &lt;> "VERTI") | 7 · Guardar tarea de Verti |
| 6 · Inducción VERTI? | Por defecto | Ninguna condición anterior se cumple | 8 · Guardar Mecanización |
| 9 · Success Mecanización? | Sí: wAutemis pdte. aceptar → Autorización | and(a!defaultValue(pv!success, false) = true, tostring(a!defaultValue(index(index(pv!sol,"estado",null),"origenPoliza",null), "")) = "wAutemis", or(tostring(a!defaultValue(pv!observaciones, "")) = "00000005", tostring(a!defaultValue(pv!observaciones, "")) = "00000006")) | 340 · Bloquear póliza en Central (NEW) |
| 9 · Success Mecanización? | Sí | a!defaultValue(pv!success, false) = true | 13 · Write Éxito |
| 9 · Success Mecanización? | Por defecto | Ninguna condición anterior se cumple | 12 · Registrar error |
| 11 · Success Autoriz? | Sí | pv!success | 13 · Write Éxito |
| 11 · Success Autoriz? | Por defecto | Ninguna condición anterior se cumple | 12 · Registrar error |
| 200 · ¿Falló la escritura del resultado de mecanización? | Sí | a!defaultValue(pv!wrErr, false) | 12 · Registrar error |
| 200 · ¿Falló la escritura del resultado de mecanización? | Por defecto | Ninguna condición anterior se cumple | 300 · ¿ANL ya creada? |
| 202 · ¿Falló la escritura de la tarea de Verti? | Sí | a!defaultValue(pv!wrErr, false) | 12 · Registrar error |
| 202 · ¿Falló la escritura de la tarea de Verti? | Por defecto | Ninguna condición anterior se cumple | 2 · End |
| 204 · ¿Falló la escritura del estado caducado? | Sí | a!defaultValue(pv!wrErr, false) | 12 · Registrar error |
| 204 · ¿Falló la escritura del estado caducado? | Por defecto | Ninguna condición anterior se cumple | 2 · End |
| 300 · ¿ANL ya creada? | Sí | a!isNotNullOrEmpty(index(rule!ANL_getAnulacionByFilter_qr(idSolicitud: pv!idSolicitud), 1, null)) | 331 · ¿Inducir Verti? |
| 300 · ¿ANL ya creada? | Por defecto | Ninguna condición anterior se cumple | 301 · ANL Alta |
| 304 · ¿ANL desbloqueada? | Sí (concluida) | /* R23-A (duda #3 analista): SCA2 reanuda sólo cuando ANL ha concluido el ciclo completo (CONCLUIDA), como SCA («Desbloquear proceso principal») */ and( or(a!isNotNullOrEmpty(pv!desbloqueoAnulacion), a!isNotNullOrEmpty(pv!estadoAnl)), a!defaultValue(pv!concluidaAnl, false) = true ) | 308 · Preparar actualización |
| 304 · ¿ANL desbloqueada? | Rechazada | /* R46-B (analista, «ANL CONCLUIDA en PRE»): un rechazo (ESTADO informado distinto de 1) no espera a CONCLUIDA; se actualiza la mecanización en CORE con estado 4, cerrada sin mecanizar (póliza vigente) */ and( a!isNotNullOrEmpty(pv!estadoAnl), tostring(pv!estadoAnl) &lt;> "1" ) | 308 · Preparar actualización |
| 304 · ¿ANL desbloqueada? | Reintentar | /* Sin respuesta de autorización/rechazo se espera indefinidamente (como SCA); con respuesta, 288 sondeos × 5 min = 24 h */ a!defaultValue(pv!contadorRespuestaAnl, 0) &lt; 288 | 302 · Esperar ANL |
| 304 · ¿ANL desbloqueada? | Por defecto | Ninguna condición anterior se cumple | 312 · Error timeout ANL |
| 310 · ¿Actualizar mecanización OK? | Sí | a!defaultValue(pv!success, false) | 306 · Guardar mecanización correcta |
| 310 · ¿Actualizar mecanización OK? | Reintentar | a!defaultValue(pv!contadorActualizar, 0) &lt; 3 | 311 · Reintentar actualización |
| 310 · ¿Actualizar mecanización OK? | Por defecto | Ninguna condición anterior se cumple | 315 · Error actualización mecanización |
| 313 · ¿Write mecanización fail? | Sí | a!defaultValue(pv!wrErr, false) | 12 · Registrar error |
| 313 · ¿Write mecanización fail? | Por defecto | Ninguna condición anterior se cumple | 325 · Recargar solicitud |
| 321 · ¿Write cambio nivel fail? | Sí | a!defaultValue(pv!wrErr, false) | 12 · Registrar error |
| 321 · ¿Write cambio nivel fail? | Por defecto | Ninguna condición anterior se cumple | 322 · Start CrearAccion |
| 324 · ¿wAutemis pdte. aceptar? | Sí: esperar ANL | and(tostring(index(index(pv!sol,"estado",null),"origenPoliza",null)) = "wAutemis", or(tostring(pv!observaciones) = "00000005", tostring(pv!observaciones) = "00000006")) | 302 · Esperar ANL |
| 324 · ¿wAutemis pdte. aceptar? | Por defecto | Ninguna condición anterior se cumple | 325 · Recargar solicitud |
| 331 · ¿Inducir Verti? | Sí (contacto VERTI/VENCIMIENTO) | /* R44-A: como SCA, la anulación que viene de una Acción Administrativa no induce VERTI/Vencimiento */ and(not(rule!SCA2_vieneDeAccionAdministrativa(idSolicitud: pv!idSolicitud)), /* R27-C (22/10): paridad SCA_Mecanizacion: la inducción CMP (331→332→330→333) se ejecuta DESPUÉS de guardarMecanizacion (8) y del alta ANL (300/301), y antes de la espera ANL/cierre (324); antes iba antes del nodo 8. */ /* R24 (analista, doc 45 / duda #1): inducir a Verti siempre que el contacto (determinarContacto, nodo 16) sea VERTI y/o VENCIMIENTO y se mecanice, con independencia del switch vertiSuscripcionInteligente y de la pantalla de casillas (paridad SCA_Mecanizacion nodo 27). Ronda 23-A. */ a!localVariables( local!lista: a!defaultValue(index(pv!contacto, "listaContactos", {}), {}), if( a!isNullOrEmpty(local!lista), false, or( a!forEach( items: local!lista, expression: or( tostring(index(fv!item, "codContacto", "")) = "VERTI", tostring(index(fv!item, "codContacto", "")) = "VENCIMIENTO" ) ) ) ) )) | 332 · Guardar tarea de inducción |
| 331 · ¿Inducir Verti? | Por defecto | Ninguna condición anterior se cumple | 324 · ¿wAutemis pdte. aceptar? |
| 332 · Guardar tarea de inducción | Rama | Con encadenamiento | 334 · Inducción Verti (CMP) [SUB encadenado] |
| 332 · Guardar tarea de inducción | Rama | Sin encadenamiento | 324 · ¿wAutemis pdte. aceptar? |

### SCA2 CMD MecanizarNSE

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 4 · ¿Aplica? | Ya ejecutado | and(not(a!defaultValue(pv!relanzado, false)), index(a!queryRecordType(recordType: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{7d88ecb4-e44a-4769-9406-e6f929dde5e1}claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD MecanizarNSE", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{afb1bd95-e12a-4919-a15d-9a414a6857cd}resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0) | 2 · End |
| 4 · ¿Aplica? | No aplica (no MECANIZADA/ANL/NSE) | not(and(a!defaultValue(index(index(pv!sol,"estado",null),"estadoSolicitud",null),"") = "MECANIZADA", a!defaultValue(index(index(pv!sol,"estado",null),"procesoActivo",null),"") = "ANL", contains({cons!SCA2_TXT_NSE_AUTOS, cons!SCA2_TXT_NSE_HOGAR}, a!defaultValue(index(index(pv!sol,"estado",null),"origenPoliza",null),"")), rule!SCA2_obtenerTipoPoliza(a!defaultValue(index(index(pv!sol,"estado",null),"numPoliza",null),"")) &lt;> cons!SCA2_TXT_WAUTEMIS)) | 2 · End |
| 4 · ¿Aplica? | Por defecto | Ninguna condición anterior se cumple | 5 · Consultar póliza |
| 6 · ¿Vigente / Anulada? | Vigente | a!defaultValue(pv!polizaVigente,"") = "V" | 10 · Preparar vigente (mec 4 + aut rechazada) |
| 6 · ¿Vigente / Anulada? | Anulada | a!defaultValue(pv!polizaVigente,"") = "A" | 20 · Preparar anulada (mec 4 + aut aceptada) |
| 6 · ¿Vigente / Anulada? | Por defecto | Ninguna condición anterior se cumple | 90 · Capturar estado póliza desconocido |
| 12 · ¿Mecanización OK? | Error | or(a!defaultValue(pv!mecSuccess, false) &lt;> true, search("&lt;faultstring>", tostring(a!defaultValue(pv!mecBody, ""))) > 0, search("&lt;faultcode>", tostring(a!defaultValue(pv!mecBody, ""))) > 0, a!isNotNullOrEmpty(pv!mecErr)) | 91 · Capturar error mecanización |
| 12 · ¿Mecanización OK? | Por defecto | Ninguna condición anterior se cumple | 13 · Crear Autorización |
| 14 · ¿Autorización OK? | Error | or(a!defaultValue(pv!autSuccess, false) &lt;> true, search("&lt;faultstring>", tostring(a!defaultValue(pv!autBody, ""))) > 0, search("&lt;faultcode>", tostring(a!defaultValue(pv!autBody, ""))) > 0, a!isNotNullOrEmpty(pv!autErr)) | 92 · Capturar error autorización |
| 14 · ¿Autorización OK? | Por defecto | Ninguna condición anterior se cumple | 15 · ¿Anulada? |
| 15 · ¿Anulada? | Sí | a!defaultValue(pv!esAnulada,false) | 21 · Finalizar Solicitud CORE |
| 15 · ¿Anulada? | Por defecto | Ninguna condición anterior se cumple | 30 · Cerrar instancia ANL |
| 22 · ¿Finalizar OK? | Error | or(a!defaultValue(pv!fsSuccess, false) &lt;> true, search("&lt;faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, search("&lt;faultcode>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, a!isNotNullOrEmpty(pv!fsErr)) | 93 · Capturar error finalizar |
| 22 · ¿Finalizar OK? | Por defecto | Ninguna condición anterior se cumple | 23 · Observaciones post-anulación (ANL) |
| 31 · ¿Transición? | Anulada → FINALIZADA | a!defaultValue(pv!esAnulada,false) | 33 · Guardar estado finalizado para póliza anulada |
| 31 · ¿Transición? | Por defecto | Ninguna condición anterior se cumple | 32 · Guardar paso al nivel siguiente para póliza vigente |
| 34 · ¿Falló la escritura del nivel siguiente de la póliza vigente? | Sí | a!defaultValue(pv!wrErr, false) | 99 · Registrar error |
| 34 · ¿Falló la escritura del nivel siguiente de la póliza vigente? | Por defecto | Ninguna condición anterior se cumple | 36 · Start CrearAccion |
| 35 · ¿Falló la escritura del estado finalizado de la póliza anulada? | Sí | a!defaultValue(pv!wrErr, false) | 99 · Registrar error |
| 35 · ¿Falló la escritura del estado finalizado de la póliza anulada? | Por defecto | Ninguna condición anterior se cumple | 2 · End |

### SCA2 CMD Posponer

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 4 · ¿Ya ejecutado? | Sí | index(a!queryRecordType( recordType: 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion', filters: a!queryLogicalExpression(operator:"AND", filters:{ a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{7d88ecb4-e44a-4769-9406-e6f929dde5e1}claveIdempotencia', operator:"=", value: rule!SCA2_claveIdempotencia(comando: "SCA2 CMD Posponer", idSolicitud: pv!idSolicitud, version: a!defaultValue(index(index(pv!sol,"estado",null),"version",null), 0))), a!queryFilter(field:'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{afb1bd95-e12a-4919-a15d-9a414a6857cd}resultado', operator:"=", value:"OK")}), pagingInfo: a!pagingInfo(startIndex:1, batchSize:1), fetchTotalCount: true), "totalCount", 0) > 0 | 2 · End |
| 4 · ¿Ya ejecutado? | Por defecto | Ninguna condición anterior se cumple | 6 · Alta gestión SGC |
| 200 · ¿Falló la escritura del aplazamiento? | Sí | a!defaultValue(pv!wrErr, false) | 201 · Capturar error escritura |
| 200 · ¿Falló la escritura del aplazamiento? | Por defecto | Ninguna condición anterior se cumple | 202 · ¿Error SGC/Obs/Docs? |
| 202 · ¿Error SGC/Obs/Docs? | Sí | or(a!defaultValue(pv!sgcErr,false), a!defaultValue(pv!obsErr,false), a!defaultValue(pv!docsErr,false)) | 199 · Registrar error |
| 202 · ¿Error SGC/Obs/Docs? | Por defecto | Ninguna condición anterior se cumple | 2 · End |

### SCA2 CMD ProcesarLoteErrores

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 33 · ¿Terminar, omitir, relanzar o descartar el error? | Lote terminado | length(pv!ids) = 0 | 40 · Registrar fin de lote |
| 33 · ¿Terminar, omitir, relanzar o descartar el error? | No pendiente | not(pv!estadoActual = cons!SCA2_TXT_ESTADO_TAREA_PENDIENTE) | 43 · Iniciar siguiente error del lote |
| 33 · ¿Terminar, omitir, relanzar o descartar el error? | Relanzar | pv!accion = "RELANZAR" | 34 · Relanzar error |
| 33 · ¿Terminar, omitir, relanzar o descartar el error? | Descartar | pv!accion = "DESCARTAR" | 35 · Descartar error |
| 33 · ¿Terminar, omitir, relanzar o descartar el error? | Por defecto | Ninguna condición anterior se cumple | 43 · Iniciar siguiente error del lote |

### SCA2 SUB CompletarAccion Documentos y Cierre Externo

Modelo auxiliar publicado. Su definición no demuestra que el flujo vigente lo llame. Véanse los nodos del modelo principal antes de trasladar esta rama a Confluence.

| Nodo | Rama | Predicado / criterio publicado | Destino |
| --- | --- | --- | --- |
| 300 · Llamada cierre? | CA ya finalizada en CORE | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!localVariables(local!g: a!defaultValue(index(rule!SCA2_consultaGestion(codSolicitud: pv!idSolicitud),"MSSConsultaGestion",{}),{}), local!ca: reject(fn!isnull, a!forEach(items: local!g, expression: if(tostring(a!defaultValue(index(fv!item,"accionRealizada",""),""))="2", fv!item, null))), local!ult: index(local!ca, length(local!ca), null), and(a!isNotNullOrEmpty(local!ca), left(upper(tostring(a!defaultValue(index(local!ult,"codEstGestion",""),""))),10)="FINALIZADA"))) | 9012 · Devolver: transicion ok |
| 300 · Llamada cierre? | Finalizar CA | a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true | 301 · Finalizar CA PCA |
| 300 · Llamada cierre? | Autorizacion | a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion" | 302 · Aceptar Autorizacion |
| 300 · Llamada cierre? | Por defecto | Ninguna condición anterior se cumple | 9012 · Devolver: transicion ok |
| 304 · ¿Autorizacion ok? | OK | a!defaultValue(index(pv!autRes,"success",null),false)=true | 9012 · Devolver: transicion ok |
| 304 · ¿Autorizacion ok? | Por defecto | Ninguna condición anterior se cumple | 9011 · Devolver: error |
| 311 · ¿Docs GD ok? | Error | not(a!defaultValue(index(pv!docsResult, "success", true), true)) | 312 · Capturar error documentos |
| 311 · ¿Docs GD ok? | AccAdm con documentos (→ Decidir) | and( and(a!defaultValue(index(pv!resultado,"operacion",null),"")="ACCIONES ADMINISTRATIVAS", a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),"")="FINALIZADA", a!isNotNullOrEmpty(reject(fn!isnull, a!defaultValue(index(pv!resultado,"listaNombreDocs",null),{})))), not(or(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"9","3","CANCELADO"}, tostring(a!defaultValue(index(pv!resultado,"mcaEstadoFinal",null),""))), a!defaultValue(index(pv!resultado,"codEstado",null),"")="5")), not(and(a!defaultValue(index(pv!resultado,"operacion",null),"")="Autorizacion", a!defaultValue(index(pv!resultado,"codEstado",null),"")="2")) ) | 9010 · Devolver: decidir |
| 311 · ¿Docs GD ok? | Por defecto | Ninguna condición anterior se cumple | 300 · Llamada cierre? |
| 320 · ¿CA ok? | Error | or(a!defaultValue(pv!caSuccess, false) &lt;> true, search("&lt;faultstring>", tostring(a!defaultValue(pv!caBody, ""))) > 0, search("&lt;respuesta>false&lt;/respuesta>", tostring(a!defaultValue(pv!caBody, ""))) > 0, a!isNotNullOrEmpty(pv!caErr)) | 321 · Capturar error CA |
| 320 · ¿CA ok? | Por defecto | Ninguna condición anterior se cumple | 371 · ¿Argumento cerrado? |
| 350 · ¿CA positiva? | Sí | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="3") | 351 · Finalizar Solicitud |
| 350 · ¿CA positiva? | CA cancelada (finalizar solicitud) | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")="9") | 351 · Finalizar Solicitud |
| 350 · ¿CA positiva? | CA negativa (gestion 4) | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")))) | 360 · Guardar impresion CA |
| 350 · ¿CA positiva? | Por defecto | Ninguna condición anterior se cumple | 9012 · Devolver: transicion ok |
| 352 · ¿Finalizar Solicitud ok? | No | or(a!defaultValue(pv!fsSuccess, false) &lt;> true, search("&lt;faultstring>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, search("&lt;faultcode>", tostring(a!defaultValue(pv!fsBody, ""))) > 0, a!isNotNullOrEmpty(pv!fsErr)) | 353 · Capturar error Finalizar Solicitud |
| 352 · ¿Finalizar Solicitud ok? | Por defecto | Ninguna condición anterior se cumple | 9012 · Devolver: transicion ok |
| 361 · ¿Impresion ok? | OK | tostring(a!defaultValue(index(pv!imprRes,"success",null),false))="true" | 9012 · Devolver: transicion ok |
| 361 · ¿Impresion ok? | Por defecto | Ninguna condición anterior se cumple | 9011 · Devolver: error |
| 371 · ¿Argumento cerrado? | Sí | and(a!defaultValue(index(pv!resultado,"finalizadoCA",null),false)=true, contains({"2","3","4"}, tostring(a!defaultValue(index(pv!resultado,"estadoFinalizar",null),"")))) | 370 · Grabar ejecucion argumento |
| 371 · ¿Argumento cerrado? | Por defecto | Ninguna condición anterior se cumple | 350 · ¿CA positiva? |
| 372 · ¿Grabacion argumento fallida? | Sí | a!defaultValue(pv!ejArgErr, false) | 373 · Anotar fallo grabacion argumento |
| 372 · ¿Grabacion argumento fallida? | Por defecto | Ninguna condición anterior se cumple | 350 · ¿CA positiva? |

**Cobertura del anexo:** 20 modelos leídos, 326 ramas/default documentados en los modelos con decisión o bifurcación.

## Anexo B. Campos, reglas de validación y mensajes en interfaces

Extracción estática de propiedades SAIL que controlan editabilidad, obligación, validación, confirmación y banners. Se incluye la expresión completa si es corta; las expresiones extensas se muestran con sus literales y referencia de línea. Las reglas invocadas, los textos corporativos y las respuestas dinámicas no se sustituyen por un literal supuesto. Los saltos de línea de las expresiones se compactan.

### SCA2_AccionesAdministrativasCatalogacion (v2)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 24 | "Tipo catalogación" | required | true |
| 25 | "Tipo catalogación" | disabled | not(ri!activoPanCatalogacion) |
| 26 | "Tipo catalogación" | validations | {} |
| 38 | "Fecha anulación" | required | true |
| 40 | "Fecha anulación" | disabled | if(ri!tipoCatalogacion = "4", false, true) |
| 41 | "Fecha anulación" | validations | { /*Validar la fecha de anulación y las condiciones que debe cumplir*/ if( and( a!isNotNullOrEmpty(ri!fechaAnulacion), reduce(index(_,_,null), ri!usuario, {"infoUsuarioDTO","codSubPerfil"}) &lt;> cons!SCA2_TXT_SUBPERFIL_CE_MF_RECIBOS_CCC, reduce(index(_,_,null), ri!usuario, {"infoUsuarioDTO","codSubPerfil"}) &lt;> cons!SCA2_TXT_SUBPERFIL_CE_MF_RECIBOS_CCR ), a!match( value: todate(ri!fechaAnulacion), whenTrue: todate(ri!fechaAnulacion) > todate(reduce(index(_,_, […] · Literales: infoUsuarioDTO / codSubPerfil / datosPoliza / fechaVencimiento / La fecha de anulación no puede ser superior a la fecha de vencimiento de la póliza. / La fecha de anulación no puede ser más antigua de los 18 meses anteriores a la fecha de hoy. / fechaUltimoSiniestro / No es posible anular a la fecha solicitada, ya que existe un siniestro con fecha posterior. Rectifique la fecha de solicitud de anulación. / |

### SCA2_AccionesAdministrativasDocumentacion (v12)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 380 | "Tipo de documento" | required | true() |
| 381 | "Tipo de documento" | disabled | a!isNotNullOrEmpty(local!tipoDocumento) |
| 382 | "Tipo de documento" | validations | {} |
| 387 | "" | instructions | if( a!isNullOrEmpty(local!documento), "*No hay ningún documento asociado", "" ) |
| 402 | "" | maxSelections | 1 |
| 420 | "" | validations | { if(or(fv!files.size > cons!SCA2_LIMITE_DOCUMENTO_BYTES), "El archivo no puede superar los " & if(mod(cons!SCA2_LIMITE_DOCUMENTO_BYTES, 1048576) = 0, tointeger(cons!SCA2_LIMITE_DOCUMENTO_BYTES / 1048576) & " MB", cons!SCA2_LIMITE_DOCUMENTO_BYTES & " bytes") & ".", ""), /* R35-B: documentos de la solicitud admiten las mismas extensiones que el DNI (cons!SCA2_TXT_EXTENSIONES_DOCUMENTO) */ if( not(contains(cons!SCA2_TXT_EXTENSIONES_DOCUMENTO, upper(tostring(index(fv!files, "extension", ""))))), if( local!tipoDocumento = "7", cons!SCA2_TXT_MSG_EXTENSION_DNI, cons!SCA2_TXT_MSG_EXTENSION_DOCUMENTO ), "" ) } |
| 433 | "" | validationGroup | "documento" |
| 451 | a!richTextDisplayField | showWhen | a!isNotNullOrEmpty(local!errorSubida) |
| 532 | "AÑADIR" | disabled | a!isNullOrEmpty(local!documento) |
| 534 | "AÑADIR" | validationGroup | "documento" |
| 540 | "CANCELAR" | disabled | local!archivoGrandePendiente |
| 608 | a!sectionLayout | showWhen | local!add = true |
| 650 | "Tipo de documento" | required | true() |
| 651 | "Tipo de documento" | disabled | a!isNotNullOrEmpty(local!tipoDocumento) |
| 652 | "Tipo de documento" | validations | {} |
| 657 | "" | instructions | if( a!isNullOrEmpty(local!listaDocumentosNuevo[local!seleccionado]["idDocumento"]), "*No hay ningún documento asociado", "" ) |
| 672 | "" | maxSelections | 1 |
| 690 | "" | required | true() |
| 691 | "" | validations | { if(or(fv!files.size > cons!SCA2_LIMITE_DOCUMENTO_BYTES), "El archivo no puede superar los " & if(mod(cons!SCA2_LIMITE_DOCUMENTO_BYTES, 1048576) = 0, tointeger(cons!SCA2_LIMITE_DOCUMENTO_BYTES / 1048576) & " MB", cons!SCA2_LIMITE_DOCUMENTO_BYTES & " bytes") & ".", ""), /* R35-B: documentos de la solicitud admiten las mismas extensiones que el DNI (cons!SCA2_TXT_EXTENSIONES_DOCUMENTO) */ if( not(contains(cons!SCA2_TXT_EXTENSIONES_DOCUMENTO, upper(tostring(index(fv!files, "extension", ""))))), if( local!tipoDocumento = "7", cons!SCA2_TXT_MSG_EXTENSION_DNI, cons!SCA2_TXT_MSG_EXTENSION_DOCUMENTO ), "" ) } |
| 704 | "" | validationGroup | "documento" |
| 716 | a!richTextDisplayField | showWhen | a!isNotNullOrEmpty(local!errorSubida) |
| 763 | "MODIFICAR" | disabled | a!isNullOrEmpty(local!documento) |
| 765 | "MODIFICAR" | validationGroup | "documento" |
| 771 | "CANCELAR" | disabled | local!archivoGrandePendiente |
| 793 | a!sectionLayout | showWhen | local!modificacion = true |
| 824 | a!sectionLayout | showWhen | local!eliminar = true |
| 835 | a!sectionLayout | showWhen | local!visualizar = true |
| 878 | "" | showWhen | ri!accion="1" |
| 879 | "" | validations | {} |
| 919 | a!sectionLayout | showWhen | local!flagEliminarDoc = true |
| 972 | "Referencia" | showWhen | or(local!perfil = cons!SCA2_TXT_PERFIL_CE_MF_CENTRAL_AT, local!perfil = cons!SCA2_TXT_PERFIL_CE_MF_CONTROL) |
| 1066 | "" | disabled | not(ri!oficinaSeleccionada) |
| 1109 | "" | disabled | a!isNotNullOrEmpty(index(fv!row, "idDocumento", "")) |
| 1138 | "" | disabled | if( len(tostring(index(fv!row, "idDocumento", ""))) &lt;> 16, a!isNullOrEmpty(index(fv!row, "idDocumento", null)), or( a!isNullOrEmpty(fv!row.idDocumento), search(fv!row.idDocumento, local!consultaDocumentosGD) = 0 ) ) |
| 1186 | "" | disabled | if( a!isNullOrEmpty(index(fv!row, "idDocumento", "")), true, false ) |
| 1218 | "" | disabled | a!isNullOrEmpty(index(fv!row, "idDocumento", "")) |
| 1225 | "" | validations | {} |
| 1230 | a!cardLayout | showWhen | not(a!defaultValue(ri!noEntregaDoc, false)) |
| 1242 | "Observaciones" | showWhen | not(a!defaultValue(ri!noEntregaDoc, false)) |
| 1244 | "Observaciones" | characterLimit | 250 |
| 1246 | "Observaciones" | validations | {} |
| 1250 | a!cardLayout | showWhen | and( local!add = false, local!modificacion = false, local!eliminar = false, local!visualizar = false, local!flagEliminarDoc = false ) |

### SCA2_AccionesAdministrativasPrincipal (v29)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 179 | a!cardLayout | showWhen | a!isNotNullOrEmpty(local!erroresDocs) |
| 224 | a!cardLayout | showWhen | and( or( upper(local!descCausa) = cons!SCA2_TXT_CAUSA_BAJA_TEMPORAL, upper(local!descCausa) = cons!SCA2_TXT_CAUSA_BAJA_VEHICULO ), local!origenPoliza = cons!SCA2_TXT_NSE_AUTOS ) |
| 246 | a!horizontalLine | showWhen | local!collapse1 |
| 254 | a!cardLayout | showWhen | and(local!origen = "FDC", local!collapse1) |
| 269 | a!horizontalLine | showWhen | local!collapse2 |
| 295 | a!cardLayout | showWhen | and(not(local!mcaVentanaVisualizarDoc), local!collapse2) |
| 306 | a!columnsLayout | showWhen | and(local!mcaVentanaVisualizarDoc, local!collapse2) |
| 374 | "FINALIZAR" | disabled | not(local!documentosEntregados) |
| 376 | "FINALIZAR" | confirmHeader | "¿Desea continuar?" |
| 378 | "FINALIZAR" | confirmMessage | if(a!defaultValue(local!noEntregaDoc, false), cons!SCA2_TXT_MSG_ACCADM_SIN_DOCUMENTACION, if(and(local!causaExigeContrato, not(local!9Adjunto)), cons!SCA2_TXT_MSG_ACCADM_SIN_COMPRAVENTA, "Se va a finalizar la revisión de acciones administrativas")) |
| 383 | "FINALIZAR" | confirmButtonLabel | "ACEPTAR" |
| 383 | "FINALIZAR" | cancelButtonLabel | "CANCELAR" |
| 414 | "CANCELAR" | confirmHeader | "¿Desea continuar?" |
| 415 | "CANCELAR" | confirmMessage | "Va a proceder a cancelar la solicitud de anulación" |
| 416 | "CANCELAR" | confirmButtonLabel | "ACEPTAR" |
| 416 | "CANCELAR" | cancelButtonLabel | "CANCELAR" |
| 450 | "POSPONER" | disabled | a!defaultValue(index(local!sol, "estado", "contadorPosponer", 0), 0) > 0 |
| 453 | "POSPONER" | confirmHeader | "¿Desea continuar?" |
| 454 | "POSPONER" | confirmMessage | "Se va a posponer la solicitud de anulación" |
| 455 | "POSPONER" | confirmButtonLabel | "ACEPTAR" |
| 455 | "POSPONER" | cancelButtonLabel | "CANCELAR" |
| 464 | a!richTextDisplayField | showWhen | false |

### SCA2_AltaGestionArgumento (v11)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 538 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{44f1a2f6-c6ba-4eca-a513-56e880e03bbd}Referencia' | required | true |
| 539 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{44f1a2f6-c6ba-4eca-a513-56e880e03bbd}Referencia' | disabled | a!isNotNullOrEmpty(ri!argumento) |
| 540 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{44f1a2f6-c6ba-4eca-a513-56e880e03bbd}Referencia' | validations | if( and( a!isNotNullOrEmpty(local!referencia), quotient(tointeger(local!referencia), 1000) > 0 ), "No puede haber más de 3 dígitos", "" ) |
| 548 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{44f1a2f6-c6ba-4eca-a513-56e880e03bbd}Referencia' | validationGroup | "Reference" |
| 564 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{92e11580-843c-4e7f-b884-c52113d35d6b}Línea de negoc | required | true() |
| 565 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{92e11580-843c-4e7f-b884-c52113d35d6b}Línea de negoc | requiredMessage | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{e7bac9f0-8fb4-4b56-941f-2fbc7874fc45}Por favor |
| 566 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{92e11580-843c-4e7f-b884-c52113d35d6b}Línea de negoc | disabled | if( a!isNullOrEmpty(ri!argumento), false(), true() ) |
| 571 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{92e11580-843c-4e7f-b884-c52113d35d6b}Línea de negoc | validations | {} |
| 587 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{b5a61e74-47ee-49b4-bf9d-9b783cf7b605}Rama de negoci | required | true() |
| 588 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{b5a61e74-47ee-49b4-bf9d-9b783cf7b605}Rama de negoci | requiredMessage | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{e7bac9f0-8fb4-4b56-941f-2fbc7874fc45}Por favor |
| 589 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{b5a61e74-47ee-49b4-bf9d-9b783cf7b605}Rama de negoci | validations | {} |
| 604 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{50821279-38f0-4a9d-b2c3-1fc4b2fb45fd}Estado' | validations | {} |
| 622 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{210aba70-f4db-43e3-b7f2-36dee38af96c}Descripción' | characterLimit | 30 |
| 623 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{210aba70-f4db-43e3-b7f2-36dee38af96c}Descripción' | required | true() |
| 624 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{210aba70-f4db-43e3-b7f2-36dee38af96c}Descripción' | validations | {} |
| 641 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{a401a43a-499f-4fc5-9472-519fe4f6f8f0}Fecha de vigen | required | true |
| 643 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{a401a43a-499f-4fc5-9472-519fe4f6f8f0}Fecha de vigen | disabled | false |
| 644 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{a401a43a-499f-4fc5-9472-519fe4f6f8f0}Fecha de vigen | validations | {} |
| 660 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{3dc1d1b6-4c38-42e2-bbc8-cb34ba5c04df}Fecha modifica | disabled | true() |
| 661 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{3dc1d1b6-4c38-42e2-bbc8-cb34ba5c04df}Fecha modifica | validations | {} |
| 705 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{b2f0987c-bfe6-4bc8-8a3e-d78c979c9556}Código de comp | required | true() |
| 706 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{b2f0987c-bfe6-4bc8-8a3e-d78c979c9556}Código de comp | requiredMessage | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{e7bac9f0-8fb4-4b56-941f-2fbc7874fc45}Por favor |
| 707 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{b2f0987c-bfe6-4bc8-8a3e-d78c979c9556}Código de comp | validations | {} |
| 724 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{a35aa6b2-3e00-4402-9b7e-414d6e007b0c}Bonificación' | validations | {} |
| 739 | "" | validations | {} |
| 761 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{27f5763e-221d-4d5f-b4ce-6ca167b43aee}SGO' | validations | {} |
| 793 | " " | validations | {} |
| 840 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{c714f07a-2cb8-4b98-9079-6147ffe73fe7}URL' | validations | {} |
| 857 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{53c17516-09d7-488d-b0d1-18f764feadc1}Aplicación a e | disabled | true |
| 858 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{53c17516-09d7-488d-b0d1-18f764feadc1}Aplicación a e | validations | {} |
| 891 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{ca7d2103-fa28-4896-8530-11cb0080efca}Documento a vi | instructions | if( a!isNullOrEmpty(local!documento), "*No hay ningún documento asociado", "" ) |
| 898 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{ca7d2103-fa28-4896-8530-11cb0080efca}Documento a vi | maxSelections | 1 |
| 908 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{ca7d2103-fa28-4896-8530-11cb0080efca}Documento a vi | validations | { if(or(fv!files.size > cons!SCA2_LIMITE_DOCUMENTO_BYTES), "El archivo no puede superar los " & if(mod(cons!SCA2_LIMITE_DOCUMENTO_BYTES, 1048576) = 0, tointeger(cons!SCA2_LIMITE_DOCUMENTO_BYTES / 1048576) & " MB", cons!SCA2_LIMITE_DOCUMENTO_BYTES & " bytes") & ".", ""), if( upper(fv!files.extension) &lt;> "PDF", "Los documentos adjuntos han de ser PDF", "" ) } |
| 1005 | "" | validations | {} |
| 1020 | "" | validations | {} |
| 1035 | "" | validations | {} |
| 1050 | "" | validations | {} |
| 1066 | "" | validations | {} |
| 1089 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{cc1ec718-fd2c-4c0d-8aca-a7682b959e21}Instrucciones' | characterLimit | 1000 |
| 1091 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{cc1ec718-fd2c-4c0d-8aca-a7682b959e21}Instrucciones' | required | true() |
| 1092 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{cc1ec718-fd2c-4c0d-8aca-a7682b959e21}Instrucciones' | requiredMessage | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{e7bac9f0-8fb4-4b56-941f-2fbc7874fc45}Por favor |
| 1093 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{cc1ec718-fd2c-4c0d-8aca-a7682b959e21}Instrucciones' | validations | {} |
| 1102 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{ee4f6b48-57f5-4057-883d-cbd6c6303784}Observaciones' | characterLimit | 1000 |
| 1104 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{ee4f6b48-57f5-4057-883d-cbd6c6303784}Observaciones' | validations | {} |
| 1520 | 'translation!{af55580e-8058-4c43-92d3-29e57c7d4445}SCA Traducciones.{3303cc79-5445-4beb-a056-5d7d05c45612}GUARDAR' | validationGroup | "Reference" |
| 1578 | a!cardLayout | showWhen | and(or( ri!visualizarDoc = false, a!isNullOrEmpty(ri!visualizarDoc)), local!mcaVentanaInfo = false) |
| 1595 | a!cardLayout | showWhen | local!mcaVentanaInfo |

### SCA2_AltaSolicitudAnulacionPopUp (v14)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 432 | a!cardLayout | showWhen | local!errorRolAltitude |
| 466 | "Número póliza" | characterLimit | if(local!eleccionPoliza = 1, 13, 10) |
| 468 | "Número póliza" | required | true |
| 469 | "Número póliza" | validations | if( regexmatch("[a-zA-Z]+", ri!poliza), "El formato de la póliza no es el esperado", if( len(ri!poliza) > 13, "La longitud del número de póliza debe ser inferior a 13 caracteres", if( or( a!isNullOrEmpty( if( local!polizaVida, index( local!detallesPoliza, "contractData", null ), if( local!polizawAutemis, index( local!detallesPoliza, "MSSConsultarPolizas", null ), reduce( index(_, _, null), local!detallesPoliza, { "MSSPObtenerPolizaFecha", "poconpolizat" } […] · Literales: [a-zA-Z]+ / El formato de la póliza no es el esperado / La longitud del número de póliza debe ser inferior a 13 caracteres / contractData / MSSConsultarPolizas / MSSPObtenerPolizaFecha / poconpolizat / 210 / 200 / 73 / 101 / La póliza no es una póliza válida o no se encuentra disponible, por lo tanto, no se puede gestionar la anulación por SCA. / MCA_PRRA / S / POLIZA EN PRRA / msg / La póliza tiene una duración de caracter temporal. Esta póliza se anulará al vencimiento por lo que no se precisa contra anulación. / |
| 600 | "ALTA SOLICITUD ANULACIÓN" | disabled | a!isNullOrEmpty(ri!poliza) |

### SCA2_AltaSolicitudPage (v62)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 597 | a!cardLayout | showWhen | local!masDatos |
| 617 | cons!SCA2_TXT_COMPROBAR_AHORA | showWhen | not(or(local!decisionLista, left(tostring(local!idSolEfectiva), 5) = "PDTE-")) |
| 620 | if(local!esperaAgotada, "CONSULTAR SOLICITUD", cons!SCA2_TXT_ACEPTAR_CONSULTA_SOLICITUD) | showWhen | and(not(local!errorDecision), or(not(local!esperaAgotada), a!isNotNullOrEmpty(local!idSolEfectiva))) |
| 622 | if(local!esperaAgotada, "CONSULTAR SOLICITUD", cons!SCA2_TXT_ACEPTAR_CONSULTA_SOLICITUD) | disabled | or(a!defaultValue(local!aceptarPulsado, false), not(and(a!isNotNullOrEmpty(local!idSolEfectiva), or(local!decisionLista, local!esperaAgotada, left(tostring(local!idSolEfectiva), 5) = "PDTE-")))) |
| 631 | cons!SCA2_TXT_ACEPTAR_CONSULTA_SOLICITUD | showWhen | local!errorDecision |
| 636 | "VOLVER AL BUSCADOR" | showWhen | local!esperaAgotada |
| 675 | "Motivo anulación" | required | true |
| 696 | "Detalle" | required | true |
| 697 | "Detalle" | disabled | a!isNullOrEmpty(local!motivoAnulacion) |
| 707 | "Causa" | required | true |
| 708 | "Causa" | disabled | a!isNullOrEmpty(local!detalle) |
| 720 | "Compañía aseguradora contraria" | disabled | true |
| 740 | "Canal entrada contacto" | required | true |
| 750 | "Medio comunicación" | required | tointeger(a!defaultValue(local!canalEntrada, 0)) = 5 |
| 751 | "Medio comunicación" | disabled | tointeger(a!defaultValue(local!canalEntrada, 0)) &lt;> 5 |
| 757 | "Número fax" | required | tointeger(a!defaultValue(local!medioComunicacion, 0)) = 1 |
| 758 | "Número fax" | disabled | tointeger(a!defaultValue(local!medioComunicacion, 0)) &lt;> 1 |
| 759 | "Número fax" | validations | if( and(tointeger(a!defaultValue(local!medioComunicacion, 0)) = 1, regexmatch("^[0-9]{1,9}$", local!numFax)), null, "El formato del fax es incorrecto") |
| 772 | "Tipo catalogación" | showWhen | a!isNullOrEmpty(local!catalogacionDD) |
| 773 | "Tipo catalogación" | required | true |
| 774 | "Tipo catalogación" | disabled | true |
| 786 | "Tipo catalogación" | showWhen | a!isNotNullOrEmpty(local!catalogacionDD) |
| 787 | "Tipo catalogación" | required | true |
| 795 | "Fecha anulación" | required | true |
| 796 | "Fecha anulación" | disabled | if( and( local!tipoCatalogacion &lt;> local!catalogacionOriginal, local!tipoCatalogacion = "4"), false, or( not(a!defaultValue( index(local!consultaCatalogacion, "fechaHabilitada", null), "false")), a!isNullOrEmpty(local!tipoCatalogacion))) |
| 834 | "Observaciones" | characterLimit | 240 |
| 846 | "GUARDAR" | disabled | or( and( a!defaultValue(local!procesoLanzado, false), not(a!defaultValue(local!esError, false))), a!isNotNullOrEmpty(local!idSolEfectiva), a!defaultValue(local!sinEstructuraVida, false), a!isNullOrEmpty(local!numPoliza), a!isNullOrEmpty(local!motivoAnulacion), a!isNullOrEmpty(local!detalle), a!isNullOrEmpty(local!causa), a!isNullOrEmpty(local!canalEntrada), a!isNullOrEmpty(local!tipoCatalogacion), a!isNullOrEmpty(local!fechaAnulacion), and(tointeger(a!defaultValue(local!canalEntrada, 0)) = 5, a!isNullOrEmpty(local!medioComunicacion)), and(tointeger(a!defaultValue(local!medioComunicacion, 0)) = 1, a!isNullOrEmpty(local!numFax))) |
| 874 | "GUARDAR" | confirmHeader | if(local!solicitudVigente, "¿Desea continuar?", null) |
| 875 | "GUARDAR" | confirmMessage | if( local!solicitudVigente, "Está grabando una solicitud con los mismos datos que la anterior. ¿Desea continuar?", null ) |
| 966 | "CANCELAR" | disabled | and( not(a!defaultValue(local!esError, false)), a!isNotNullOrEmpty(local!idSolEfectiva), not(left(tostring(local!idSolEfectiva), 5) = "PDTE-"), not(local!decisionLista) ) |
| 972 | "CANCELAR" | confirmHeader | "" |
| 973 | "CANCELAR" | confirmMessage | "Si sale de esta pantalla sin guardar los datos se perderán. ¿Desea salir de todos modos?" |
| 974 | "CANCELAR" | confirmButtonLabel | "Sí" |
| 975 | "CANCELAR" | cancelButtonLabel | "No" |
| 986 | a!cardLayout | showWhen | not(a!defaultValue(local!showPopupSimular, false)) |
| 1058 | "Introduzca un teléfono" | instructions | "Introduzca un nuevo número de teléfono si lo desea" |
| 1067 | "Introduzca un teléfono" | characterLimit | 9 |
| 1068 | "Introduzca un teléfono" | required | true |
| 1082 | a!cardLayout | showWhen | and(not(local!esErrorSimular), local!expertosSi) |
| 1099 | fv!item.label | showWhen | fv!item.mostrar |
| 1103 | fv!item.label | disabled | and(fv!item.nivel2, local!expertosSi, or(a!isNullOrEmpty(local!tlfSeleccionado), tostring(local!tlfSeleccionado) = "0")) |

### SCA2_AnulacionFueraNormaPrincipal (v28)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 113 | "Fecha de anulación autorizada *" | required | true |
| 114 | "Fecha de anulación autorizada *" | validations | if( and(a!isNotNullOrEmpty(local!fechaAnulacion), local!codSubPerfil &lt;> cons!SCA2_TXT_SUBPERFIL_CE_MF_RECIBOS_CCC, local!codSubPerfil &lt;> cons!SCA2_TXT_SUBPERFIL_CE_MF_RECIBOS_CCR), {a!match( value: todate(local!fechaAnulacion), whenTrue: todate(local!fechaAnulacion) > todate(index(local!cab, "datosPoliza", "fechaVencimiento", null)), then: "La fecha de anulación no puede ser superior a la fecha de vencimiento de la póliza.", whenTrue: elapsedmonths(todatet […] · Literales: datosPoliza / fechaVencimiento / La fecha de anulación no puede ser superior a la fecha de vencimiento de la póliza. / La fecha de anulación no puede ser más antigua de los 18 meses anteriores a la fecha de hoy. / fechaUltimoSiniestro / No es posible anular a la fecha solicitada, ya que existe un siniestro con fecha posterior. Rectifique la fecha de solicitud de anulación. / |
| 130 | "Fecha de anulación autorizada *" | validationGroup | "FechaDeAnulacion" |
| 146 | a!horizontalLine | showWhen | not(local!collapse1) |
| 167 | a!cardLayout | showWhen | local!collapse1 |
| 179 | a!messageBanner | primaryText | "No se han podido obtener oficinas" |
| 181 | a!messageBanner | showWhen | a!isNullOrEmpty(local!oficinas) |
| 233 | "FINALIZAR" | disabled | not(local!documentosEntregados) |
| 234 | "FINALIZAR" | validationGroup | "FechaDeAnulacion" |
| 235 | "FINALIZAR" | confirmHeader | "¿Desea continuar?" |
| 236 | "FINALIZAR" | confirmMessage | "Se va a finalizar la revisión de autorización" |
| 237 | "FINALIZAR" | confirmButtonLabel | "ACEPTAR" |
| 237 | "FINALIZAR" | cancelButtonLabel | "CANCELAR" |
| 306 | "CANCELAR" | confirmHeader | "¿Desea continuar?" |
| 307 | "CANCELAR" | confirmMessage | "Va a proceder a cancelar la solicitud de anulación" |
| 308 | "CANCELAR" | confirmButtonLabel | "ACEPTAR" |
| 308 | "CANCELAR" | cancelButtonLabel | "CANCELAR" |
| 339 | "POSPONER" | validationGroup | "FechaDeAnulacion" |
| 340 | "POSPONER" | confirmHeader | "¿Desea continuar?" |
| 341 | "POSPONER" | confirmMessage | "Se va a posponer la revisión de autorización" |
| 342 | "POSPONER" | confirmButtonLabel | "ACEPTAR" |
| 342 | "POSPONER" | cancelButtonLabel | "CANCELAR" |

### SCA2_BandejaErrores (v19)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 331 | a!messageBanner | primaryText | local!msgOk |
| 331 | a!messageBanner | showWhen | a!isNotNullOrEmpty(local!msgOk) |
| 332 | a!messageBanner | primaryText | local!msgError |
| 332 | a!messageBanner | showWhen | a!isNotNullOrEmpty(local!msgError) |
| 358 | a!messageBanner | primaryText | "Hay un lote en curso (" & a!defaultValue(index(local!ultLote, 'recordType!{0b46024c-58b4-48be-a2a4-20d54bc40815}SCA2 Transicion.fields.{c5a7d996-9a79-4c92-afa2-7930f4d967c1}detalle', null), "") & "). Espere a que termine para lanzar otro." |
| 360 | a!messageBanner | showWhen | local!loteEnCurso |
| 363 | a!messageBanner | primaryText | "Ha seleccionado " & length(local!sel) & " errores; el máximo por lote es " & local!maxLote & "." |
| 365 | a!messageBanner | showWhen | length(local!sel) > local!maxLote |
| 369 | "Relanzar seleccionados (" & length(local!selRelanzables) & ")" | disabled | or(local!loteEnCurso, length(local!selRelanzables) = 0, length(local!sel) > local!maxLote) |
| 370 | "Relanzar seleccionados (" & length(local!selRelanzables) & ")" | confirmHeader | "Relanzar en bloque" |
| 371 | "Relanzar seleccionados (" & length(local!selRelanzables) & ")" | confirmMessage | "Se van a relanzar " & length(local!selRelanzables) & " errores PENDIENTE, uno cada 10 segundos. Los no pendientes se omiten. ¿Desea continuar?" |
| 372 | "Relanzar seleccionados (" & length(local!selRelanzables) & ")" | confirmButtonLabel | "Relanzar" |
| 372 | "Relanzar seleccionados (" & length(local!selRelanzables) & ")" | cancelButtonLabel | "Cancelar" |
| 414 | "Descartar seleccionados (" & length(local!selPend) & ")" | disabled | or(local!loteEnCurso, length(local!selPend) = 0, length(local!sel) > local!maxLote) |
| 415 | "Descartar seleccionados (" & length(local!selPend) & ")" | confirmHeader | "Descartar en bloque" |
| 416 | "Descartar seleccionados (" & length(local!selPend) & ")" | confirmMessage | "Se van a descartar " & length(local!selPend) & " errores PENDIENTE, uno cada 10 segundos. Los no pendientes se omiten. ¿Desea continuar?" |
| 417 | "Descartar seleccionados (" & length(local!selPend) & ")" | confirmButtonLabel | "Descartar" |
| 417 | "Descartar seleccionados (" & length(local!selPend) & ")" | cancelButtonLabel | "Cancelar" |
| 458 | "Quitar selección" | showWhen | length(local!sel) > 0 |
| 487 | "Estado" | showWhen | a!isNullOrEmpty(local!fEstado) |
| 509 | "Relanzar" | showWhen | and(local!esPendiente, local!relanzable) |
| 510 | "Relanzar" | confirmHeader | "Relanzar error" |
| 511 | "Relanzar" | confirmMessage | "Se va a relanzar «" & local!cmdBase & "» para la solicitud " & a!defaultValue(index(fv!row, 'recordType!{d7111f93-55f3-4b43-b921-aedadd2af7c3}SCA2 Error.fields.{263ccc68-f8c2-4913-b78d-8fce31e7ed9a}idSolicitud', null), "-") & ". ¿Desea continuar?" |
| 512 | "Relanzar" | confirmButtonLabel | "Relanzar" |
| 512 | "Relanzar" | cancelButtonLabel | "Cancelar" |
| 575 | "Descartar" | showWhen | local!esPendiente |
| 576 | "Descartar" | confirmHeader | "Descartar error" |
| 577 | "Descartar" | confirmMessage | "El error dejará de aparecer como pendiente y no se relanzará. ¿Desea continuar?" |
| 578 | "Descartar" | confirmButtonLabel | "Descartar" |
| 578 | "Descartar" | cancelButtonLabel | "Cancelar" |
| 602 | "Ver solicitud" | showWhen | a!isNotNullOrEmpty(index(fv!row, 'recordType!{d7111f93-55f3-4b43-b921-aedadd2af7c3}SCA2 Error.fields.{263ccc68-f8c2-4913-b78d-8fce31e7ed9a}idSolicitud', null)) |
| 607 | "grid" | validations | {} |
| 612 | a!messageBanner | primaryText | "No tienes permiso para ver esta página" |

### SCA2_Buscador (v49)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 1710 | "ALTA SOLICITUD ANULACIÓN" | showWhen | local!altaHabilitada |
| 1756 | "Nombre o razón social" | required | true |
| 1768 | "Primer apellido" | required | true |
| 1810 | "Número documento" | required | true |
| 1860 | "Número póliza" | required | true |
| 1861 | "Número póliza" | validations | local!errorPolizaBusq |
| 1862 | "Número póliza" | characterLimit | 13 |
| 1875 | "Matrícula" | required | true |
| 1887 | "Número bastidor" | required | true |
| 1943 | "BUSCAR SOLICITUD" | disabled | if( local!seleccionado = 1, /* Paridad SCA: tipo+nº documento, o nombre+primer apellido */ not( or( and( a!isNotNullOrEmpty(local!fTipoDoc), a!isNotNullOrEmpty(local!fNumDoc) ), and( a!isNotNullOrEmpty(local!fNombre), a!isNotNullOrEmpty(local!fApe1) ) ) ), and( a!isNullOrEmpty(local!fPoliza), a!isNullOrEmpty(local!fMatricula), a!isNullOrEmpty(local!fBastidor) ) ) |

### SCA2_ContraAnulacionArgumentarioEstrategicas (v9)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 78 | "" | disabled | if( fv!row.arg.mcaObligatorio = "S", false, if(or(ri!obligatoriosEjecutados = true, a!isNullOrEmpty(ri!obligatoriosEjecutados)), false, true) ) |
| 137 | "Argumentos ejecutados en contra anulaciones anteriores" | validations | {} |
| 138 | "Argumentos ejecutados en contra anulaciones anteriores" | showWhen | length(local!filasAnteriores) > 0 |
| 180 | "" | disabled | if( fv!row.arg.mcaObligatorio = "S", false, if(or(ri!obligatoriosEjecutados = true, a!isNullOrEmpty(ri!obligatoriosEjecutados)), false, true) ) |
| 264 | "Argumentos disponibles para esta contra anulación" | validations | {} |
| 271 | a!cardLayout | showWhen | and(local!verDocumento = false, ri!mcaDeducciones = false) |

### SCA2_ContraAnulacionCompaniaCatalogacion (v10)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 21 | "Compañía aseguradora contraria" | disabled | true |
| 119 | "Tipo catalogación" | required | true() |
| 120 | "Tipo catalogación" | validations | {} |
| 121 | "Tipo catalogación" | disabled | not(if(isnull(ri!activoPanCatalogacion), false, ri!activoPanCatalogacion)) |
| 133 | "Fecha anulación" | required | true() |
| 135 | "Fecha anulación" | disabled | true |
| 136 | "Fecha anulación" | validations | {} |

### SCA2_ContraAnulacionModalRecuperacionPoliza (v17)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 92 | "ACEPTAR" | disabled | a!defaultValue(ri!archivoGrandePendiente, false) |
| 370 | a!cardLayout | showWhen | local!mcaVentanaInfo = false |
| 407 | "ACEPTAR" | disabled | a!defaultValue(ri!archivoGrandePendiente, false) |
| 429 | a!columnsLayout | showWhen | local!mcaVentanaInfo |

### SCA2_ContraAnulacionModalRetos (v2)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 15 | "Indique el número de " & ri!tipoBonificacion & " a aplicar (máximo " & ri!maximo & ")" | validations | if( ri!numBonAplic &lt; 1, "El valor ha de ser mayor que 0", if( ri!numBonAplic > ri!maximo, "El valor no puede ser mayor que el máximo indicado", null ) ) |
| 65 | "ACEPTAR" | disabled | if( and(ri!numBonAplic > 0, ri!numBonAplic &lt; ri!maximo + 1), false, true ) |

### SCA2_ContraAnulacionModalSVA (v1)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 46 | "ACEPTAR" | disabled | a!isNullOrEmpty(ri!svaElegido) |

### SCA2_ContraAnulacionModalSVAEmail (v2)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 52 | a!richTextDisplayField | showWhen | a!isNotNullOrEmpty(local!mensajeError) |
| 60 | a!richTextDisplayField | showWhen | a!isNotNullOrEmpty(local!mensajeExito) |

### SCA2_ContraAnulacionModalSiNo (v8)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 104 | if(local!caso2, "OK", "Si") | disabled | a!defaultValue(ri!archivoGrandePendiente, false) |
| 432 | "No" | disabled | and( a!defaultValue(ri!archivoGrandePendiente, false), or( and(or(local!caso = 3, local!caso = 4), ri!datosContextoSolicitud.contadorPosponer &lt; 2), and(or(local!caso = 3, local!caso = 4), local!caso5 = false, local!caso6 = false), local!caso = 5 ) ) |
| 713 | "No" | showWhen | not(local!caso = 2) |
| 720 | a!cardLayout | showWhen | ri!mcaVentanaInfo |

### SCA2_ContraAnulacionOpciones (v88)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 1622 | a!cardLayout | showWhen | and(local!isAcuerdoSi24, not(local!tratadaPorSi24)) |
| 1656 | a!cardLayout | showWhen | local!masDeUnaOficina |
| 1693 | a!horizontalLine | showWhen | local!collapse1 |
| 1714 | a!cardLayout | showWhen | local!collapse1 |
| 1754 | a!horizontalLine | showWhen | local!collapse2 |
| 1979 | "POSITIVO" | disabled | or(local!negativoSinConfirmar, not(local!habilitacionArgumentos.positivo)) |
| 1986 | "NEGATIVO" | disabled | or(local!negativoSinConfirmar, not(local!habilitacionArgumentos.negativo)) |
| 2083 | a!buttonLayout | showWhen | local!mcaDeducciones = false |
| 2086 | a!cardLayout | showWhen | local!collapse2 |
| 2126 | a!horizontalLine | showWhen | local!collapse3 |
| 2158 | a!cardLayout | showWhen | local!collapse3 |
| 2174 | "REVISIÓN" | confirmMessage | "Para anular a una fecha correspondiente a un periodo anterior, tiene que solicitar permiso a su director de oficina. Cuando éste se lo dé, genere un SGO al CCR con la evidencia (correo electrónico, documento, etc.) de dicho permiso. Pulse 'Aceptar' si va a solicitar el permiso, 'Cancelar' para volver a la contra anulación" |
| 2175 | "REVISIÓN" | confirmButtonLabel | "Aceptar" |
| 2176 | "REVISIÓN" | cancelButtonLabel | "Cancelar" |
| 2296 | "REVISIÓN" | disabled | or( local!archivoGrandePendiente, if( and( or( a!isNullOrEmpty(local!numArgEjec), local!numArgEjec = 0 ), not( or(local!noEntregaDoc, local!documentosOk) ) ), true, false ) ) |
| 2320 | "REVISIÓN" | showWhen | local!mostrarRevision |
| 2378 | "FINALIZAR" | disabled | or( local!archivoGrandePendiente, local!faltaDni, if( local!finalizarSinDocumentos, and(not(local!caFinalizadaCore), not(local!hayArgNegativo)), if( or( and( not(local!caFinalizadaCore), or( a!isNullOrEmpty(local!numArgEjec), local!numArgEjec = 0 ) ), and( local!codPerfilGGE = false, local!codPerfilSi24Experto = false, local!codPerfilSi24Front = false, local!mostrarDocumentacion, local!yaImpreso = false, not( or( local!cartaAdjunta, and(local!cartaAdjunta, local!dniAdjunto) ) ) ) ), true, if( and( local!codPerfilGGE = false, local!codPerfilSi24Experto = false, local!obligEjecu = false ), true, false ) )) ) |
| 2557 | "CANCELAR" | showWhen | index( local!mostrarBotonesCancelarPosponer, "mostrarBotonCancelar", false ) |
| 2562 | "CANCELAR" | confirmHeader | "¿Desea continuar?" |
| 2563 | "CANCELAR" | confirmMessage | "Va a proceder a cancelar la solicitud de contra anulación" |
| 2564 | "CANCELAR" | confirmButtonLabel | "ACEPTAR" |
| 2565 | "CANCELAR" | cancelButtonLabel | "CANCELAR" |
| 2702 | "POSPONER" | showWhen | index( local!mostrarBotonesCancelarPosponer, "mostrarBotonPosponer", false ) |
| 2707 | "POSPONER" | disabled | or( local!archivoGrandePendiente, if( and( local!masDeUnaOficina = true, a!isNullOrEmpty(local!detalleOficina) ), true, false ) ) |
| 2726 | "POSPONER" | confirmHeader | "¿Desea continuar?" |
| 2727 | "POSPONER" | confirmMessage | "Se va a posponer la solicitud de contra anulación" |
| 2728 | "POSPONER" | confirmButtonLabel | "ACEPTAR" |
| 2729 | "POSPONER" | cancelButtonLabel | "CANCELAR" |
| 2745 | a!cardLayout | showWhen | and( not(a!defaultValue(local!showPopup, false)), not( a!defaultValue(local!mcaVentanaVisualizarDoc, false) ), not( a!defaultValue(local!mcaVentanaRecuperacion, false) ), not( a!defaultValue(local!mcaVentanaInfo, false) ), not( a!defaultValue(local!mcaVentanaSiNo, false) ), not( a!defaultValue(local!mcaVentanaRegateo, false) ), not( a!defaultValue(local!mcaVentanaRetos, false) ), not( a!defaultValue(local!mcaVentanaSVADisponibles, false) ), not( a!defaultValue(local!mcaVentanaEmail, false) ), not( a!defaultValue(local!showDescuentosVida, false) ) ) |
| 2793 | a!columnsLayout | showWhen | a!defaultValue(local!showPopup, false) |
| 2798 | a!richTextDisplayField | showWhen | false |
| 3412 | a!columnsLayout | showWhen | local!mcaVentanaVisualizarDoc |

### SCA2_ContraAnulacionRehabilitacion (v7)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 53 | a!cardLayout | showWhen | a!isNotNullOrEmpty(ri!urlNSE) |
| 65 | a!cardLayout | showWhen | a!defaultValue(ri!mcaVentanaInfo, false) |

### SCA2_ContraAnulacionSGO (v7)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 73 | a!richTextDisplayField | showWhen | a!isNotNullOrEmpty(local!urlAltaClub) |
| 129 | concat( "Indique el número de ", ri!tipoBonificacion, " a aplicar (máximo: ", ri!maximo, if( and( a!isNotNullOrEmpty(ind | validations | if( ri!numBonAplic &lt; 1, "El valor ha de ser mayor que 0", if(ri!numBonAplic > ri!maximo, "El valor no puede ser mayor que el máximo indicado", null) ) |
| 287 | "ACEPTAR" | disabled | if(and(ri!numBonAplic > 0, ri!numBonAplic &lt; ri!maximo + 1), false, true) |

### SCA2_DetalleErrores (v8)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 30 | a!messageBanner | primaryText | local!msgOk |
| 30 | a!messageBanner | showWhen | a!isNotNullOrEmpty(local!msgOk) |
| 31 | a!messageBanner | primaryText | local!msgError |
| 31 | a!messageBanner | showWhen | a!isNotNullOrEmpty(local!msgError) |
| 71 | "Relanzar" | showWhen | and(local!esPendiente, local!relanzable) |
| 72 | "Relanzar" | confirmHeader | "Relanzar error" |
| 73 | "Relanzar" | confirmMessage | "Se va a relanzar «" & local!cmdBase & "» para la solicitud " & a!defaultValue(index(fv!row, 'recordType!{d7111f93-55f3-4b43-b921-aedadd2af7c3}SCA2 Error.fields.{263ccc68-f8c2-4913-b78d-8fce31e7ed9a}idSolicitud', null), "-") & ". ¿Desea continuar?" |
| 74 | "Relanzar" | confirmButtonLabel | "Relanzar" |
| 74 | "Relanzar" | cancelButtonLabel | "Cancelar" |
| 137 | "Descartar" | showWhen | local!esPendiente |
| 138 | "Descartar" | confirmHeader | "Descartar error" |
| 139 | "Descartar" | confirmMessage | "El error dejará de aparecer como pendiente y no se relanzará. ¿Desea continuar?" |
| 140 | "Descartar" | confirmButtonLabel | "Descartar" |
| 140 | "Descartar" | cancelButtonLabel | "Cancelar" |
| 165 | "grid" | validations | {} |

### SCA2_DetalleErrores_HistPiloto (v1)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 58 | a!messageBanner | primaryText | local!msgOk |
| 58 | a!messageBanner | showWhen | a!isNotNullOrEmpty(local!msgOk) |
| 59 | a!messageBanner | primaryText | local!msgError |
| 59 | a!messageBanner | showWhen | a!isNotNullOrEmpty(local!msgError) |
| 99 | "Relanzar" | showWhen | and(local!esPendiente, local!relanzable) |
| 100 | "Relanzar" | confirmHeader | "Relanzar error" |
| 101 | "Relanzar" | confirmMessage | "Se va a relanzar «" & local!cmdBase & "» para la solicitud " & a!defaultValue(index(fv!row, 'recordType!{d7111f93-55f3-4b43-b921-aedadd2af7c3}SCA2 Error.fields.{263ccc68-f8c2-4913-b78d-8fce31e7ed9a}idSolicitud', null), "-") & ". ¿Desea continuar?" |
| 102 | "Relanzar" | confirmButtonLabel | "Relanzar" |
| 102 | "Relanzar" | cancelButtonLabel | "Cancelar" |
| 165 | "Descartar" | showWhen | local!esPendiente |
| 166 | "Descartar" | confirmHeader | "Descartar error" |
| 167 | "Descartar" | confirmMessage | "El error dejará de aparecer como pendiente y no se relanzará. ¿Desea continuar?" |
| 168 | "Descartar" | confirmButtonLabel | "Descartar" |
| 168 | "Descartar" | cancelButtonLabel | "Cancelar" |
| 193 | "grid" | validations | {} |

### SCA2_DetalleSolicitud_HistPiloto (v5)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 1118 | a!cardLayout | showWhen | and( a!isNotNullOrEmpty(ri!tipoAccion), local!solicitudCerrada, /* R29-A: vuelta del componente encadenado con la tarea de la URL ya cerrada (la solicitud pudo finalizar mientras tanto): Detalle sin aviso */not(local!tareaUrlCerrada) ) |
| 1139 | a!cardLayout | showWhen | local!soloCore |
| 1224 | a!sideBySideItem | showWhen | a!defaultValue(cons!SCA2_USAR_CACHE_CABECERA, false) |
| 1350 | rule!SCA2_TablaNotificaciones | showWhen | true |
| 1358 | a!cardLayout | showWhen | not(local!collapseData) |
| 1584 | a!cardLayout | showWhen | local!altaExpandida |
| 2847 | a!cardLayout | showWhen | and(local!abierta, local!esImpr) |
| 2970 | a!columnsLayout | showWhen | or(local!esVertiCard, local!esIndCard) |
| 2995 | a!richTextDisplayField | showWhen | local!esIndCard |
| 3008 | a!richTextDisplayField | showWhen | local!esIndCard |
| 3028 | a!richTextDisplayField | showWhen | local!esIndCard |
| 3044 | a!richTextDisplayField | showWhen | local!esIndCard |
| 3064 | a!richTextDisplayField | showWhen | and(local!esIndCard, local!trazaError &lt;> "") |
| 3081 | a!richTextDisplayField | showWhen | local!esMec |
| 3083 | a!horizontalLine | showWhen | local!esMec |
| 3085 | a!columnsLayout | showWhen | local!esMec |
| 3165 | a!columnsLayout | showWhen | and( local!esMec, or( local!hayObsMec, a!isNotNullOrEmpty(local!numGestionCA) ) ) |
| 3243 | a!richTextDisplayField | showWhen | and( fv!index &lt;= local!pasosCompletadosMec + 1, a!isNotNullOrEmpty(index(local!fecHitosMec, fv!index, "")) ) |
| 3275 | a!buttonArrayLayout | showWhen | local!esMec |
| 3293 | a!textField | showWhen | and(local!esMec, local!trazarAnulacion) |
| 3382 | a!columnsLayout | showWhen | and(local!esAut, a!isNotNullOrEmpty(local!idSuscripcionNse)) |
| 3413 | a!columnsLayout | showWhen | local!esAut |
| 3477 | "Argumentos ejecutados" | showWhen | local!esCA |
| 3544 | a!buttonLayout | showWhen | tostring(index(fv!row, "txtApliArgumento", "")) = "WAUTEMIS" |
| 3667 | "" | disabled | a!isNullOrEmpty(index(fv!row, "idDocumento", null)) |
| 3682 | a!cardLayout | showWhen | not(local!verDoc) |
| 3689 | a!sectionLayout | showWhen | and( local!verDoc, a!isNotNullOrEmpty(local!docVis) ) |
| 3735 | a!richTextDisplayField | showWhen | and( not(local!esImpr), a!isNotNullOrEmpty(local!tareaBtn), or( search( "SI24", upper( a!defaultValue( tostring(index(local!tareaBtn, "grupo", "")), "" ) ) ) > 0, search("SI24", local!subPerfilSol) > 0 ), not(local!usuarioSI24), not(local!esAdmin), /* R46-C: no se avisa al usuario del alta en su propia Verti */ not( and( upper(a!defaultValue(tostring(index(local!tareaBtn, "tipo", "")), "")) = cons!SCA2_TXT_CONTACTO_VERTI, tostring(index(local!tareaBtn, "asignadoA", "")) = tostring(loggedInUser()) ) ) ) |
| 3763 | a!buttonArrayLayout | showWhen | and( not(local!esImpr), a!isNotNullOrEmpty(local!tareaBtn), rule!SCA2_puedeGestionarTarea( /* R22 #1: como en SCA, la asignación a otro usuario no oculta RETOMAR/REASIGNAR; se evalúa el permiso por grupo/nivel */ tarea: if( /* R46-C: la Verti asignada al usuario del alta se evalúa con su asignación */ upper(a!defaultValue(tostring(index(local!tareaBtn, "tipo", "")), "")) = cons!SCA2_TXT_CONTACTO_VERTI, local!tareaBtn, a!update(local!tareaBtn, "asignadoA", null) ), nivelIntervencion: tostring( index(local!est, "nivelIntervencion", null) ), codSubPerfil: local!subPerfilSol ), not( and( search( "MECANIZA", upper( a!defaultValue( tostring(index(local!tareaBtn, "tipo", "")), "" ) ) ) > 0, tostring(index(local!est, "procesoActivo", "")) = "ANL" ) ) ) |
| 3797 | "RETOMAR" | showWhen | or( not(or(local!esCA, local!esMec, local!esVertiCard)), a!isNullOrEmpty(index(local!tareaBtn, "asignadoA", null)), touser(index(local!tareaBtn, "asignadoA", null)) = loggedInUser() ) |
| 3881 | "REASIGNAR" | showWhen | if( and(local!esCA, tostring(local!nivelCard) = "2"), tostring(index(index(rule!SCA2_obtenerInformacionUsuario(), "infoUsuarioDTO", null), "codSubPerfil", null)) &lt;> cons!SCA2_TXT_PERFIL_CE_MF_SI24, true ) |
| 3902 | a!cardLayout | showWhen | not(local!showPopupReasignar) |
| 3910 | a!cardLayout | showWhen | and(local!abierta, not(local!esImpr)) |
| 3932 | a!cardLayout | showWhen | and(local!esAdmin, not(local!soloCore)) |
| 3968 | a!columnsLayout | showWhen | local!tecAbierto |

### SCA2_ErroresDocumentacion (v1)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 48 | a!cardLayout | showWhen | local!showWhen |

### SCA2_FechaDisponibilidadVehiculo (v3)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 20 | "Fecha disponibilidad vehiculo" | validations | { /*Validar la fecha de anulación y las condiciones que debe cumplir*/ if( and( a!isNotNullOrEmpty(ri!fechaDisponibilidadVehiculo), reduce(index(_,_,null), ri!usuario, {"infoUsuarioDTO","codSubPerfil"}) &lt;> cons!SCA2_TXT_SUBPERFIL_CE_MF_RECIBOS_CCC, reduce(index(_,_,null), ri!usuario, {"infoUsuarioDTO","codSubPerfil"}) &lt;> cons!SCA2_TXT_SUBPERFIL_CE_MF_RECIBOS_CCR ), a!match( value: todate(ri!fechaDisponibilidadVehiculo), whenTrue: todate(ri!fechaDisponibili […] · Literales: infoUsuarioDTO / codSubPerfil / datosPoliza / fechaVencimiento / La fecha de anulación no puede ser superior a la fecha de vencimiento de la póliza. / La fecha de anulación no puede ser más antigua de los 18 meses anteriores a la fecha de hoy. / fechaUltimoSiniestro / No es posible anular a la fecha solicitada, ya que existe un siniestro con fecha posterior. Rectifique la fecha de solicitud de anulación. / |

### SCA2_GestionVariablesAplicacion (v6)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 73 | "Nuevas rutas" | instructions | "Escriba las 10 URLs, una por línea, en el orden actual. La segunda corresponde a wAutemis. Conserve los parámetros y separadores de cada enlace." |
| 81 | "Nueva URL" | instructions | if( local!codigo = "TXT_URL_NSE_GUIADO", "Introduzca la URL base HTTP o HTTPS, sin parámetros ni fragmento. SCA2 añade los parámetros.", "Introduzca una URL HTTP o HTTPS. Conserve los parámetros, marcadores y separadores que utilice el enlace." ) |
| 122 | "Guardar" | disabled | or(not(local!cambio.valido), local!cambio.sinCambio, local!recargaPendiente) |
| 123 | "Guardar" | confirmMessage | "Este valor puede cambiar el comportamiento de SCA2. ¿Desea guardarlo?" |

### SCA2_INBOX38_AccionesAdministrativasPrueba (v3)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 183 | a!cardLayout | showWhen | a!isNotNullOrEmpty(local!erroresDocs) |
| 227 | a!cardLayout | showWhen | and( or( upper(local!descCausa) = cons!SCA2_TXT_CAUSA_BAJA_TEMPORAL, upper(local!descCausa) = cons!SCA2_TXT_CAUSA_BAJA_VEHICULO ), local!origenPoliza = cons!SCA2_TXT_NSE_AUTOS ) |
| 249 | a!horizontalLine | showWhen | local!collapse1 |
| 257 | a!cardLayout | showWhen | and(local!origen = "FDC", local!collapse1) |
| 272 | a!horizontalLine | showWhen | local!collapse2 |
| 298 | a!cardLayout | showWhen | and(not(local!mcaVentanaVisualizarDoc), local!collapse2) |
| 309 | a!columnsLayout | showWhen | and(local!mcaVentanaVisualizarDoc, local!collapse2) |
| 376 | "FINALIZAR" | disabled | not(local!documentosEntregados) |
| 378 | "FINALIZAR" | confirmHeader | "¿Desea continuar?" |
| 380 | "FINALIZAR" | confirmMessage | if(a!defaultValue(local!noEntregaDoc, false), cons!SCA2_TXT_MSG_ACCADM_SIN_DOCUMENTACION, if(and(local!causaExigeContrato, not(local!9Adjunto)), cons!SCA2_TXT_MSG_ACCADM_SIN_COMPRAVENTA, "Se va a finalizar la revisión de acciones administrativas")) |
| 385 | "FINALIZAR" | confirmButtonLabel | "ACEPTAR" |
| 385 | "FINALIZAR" | cancelButtonLabel | "CANCELAR" |
| 416 | "CANCELAR" | confirmHeader | "¿Desea continuar?" |
| 417 | "CANCELAR" | confirmMessage | "Va a proceder a cancelar la solicitud de anulación" |
| 418 | "CANCELAR" | confirmButtonLabel | "ACEPTAR" |
| 418 | "CANCELAR" | cancelButtonLabel | "CANCELAR" |
| 452 | "POSPONER" | disabled | a!defaultValue(index(local!sol, "estado", "contadorPosponer", 0), 0) > 0 |
| 455 | "POSPONER" | confirmHeader | "¿Desea continuar?" |
| 456 | "POSPONER" | confirmMessage | "Se va a posponer la solicitud de anulación" |
| 457 | "POSPONER" | confirmButtonLabel | "ACEPTAR" |
| 457 | "POSPONER" | cancelButtonLabel | "CANCELAR" |
| 466 | a!richTextDisplayField | showWhen | false |

### SCA2_MantenimientoPendientesAutorizar (v3)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 106 | "Observaciones (opcional, se envían a ANL en Autorizar / Rechazar)" | characterLimit | 220 |
| 200 | "AUTORIZAR" | disabled | local!accionEnCurso |
| 201 | "AUTORIZAR" | confirmMessage | "Se va a AUTORIZAR en ANL la anulación de la solicitud " & local!idSolicitud & " (póliza " & local!numPoliza & "). ¿Continuar?" |
| 233 | "RECHAZAR" | disabled | local!accionEnCurso |
| 234 | "RECHAZAR" | confirmMessage | "Se va a RECHAZAR en ANL la anulación de la solicitud " & local!idSolicitud & " (póliza " & local!numPoliza & "). ¿Continuar?" |
| 266 | "CANCELAR" | disabled | local!accionEnCurso |
| 267 | "CANCELAR" | confirmMessage | "Se va a CANCELAR la solicitud " & local!idSolicitud & " (póliza " & local!numPoliza & ") directamente, sin pasar por ANL. ¿Continuar?" |
| 346 | a!richTextDisplayField | showWhen | a!isNotNullOrEmpty(local!mensaje) |

### SCA2_MecanizacionPrincipal (v23)

| Línea | Campo / componente | Propiedad | Condición o mensaje |
| --- | --- | --- | --- |
| 932 | a!richTextDisplayField | showWhen | false |
| 1047 | if( local!controlRechazo, "FINALIZAR SOLICITUD", "ANULAR PÓLIZA" ) | disabled | local!anularDeshabilitado |
| 1123 | a!cardLayout | showWhen | and( local!modalInformativo = false, local!controlRechazo = false ) |
| 1164 | a!richTextDisplayField | showWhen | local!errorLanzar |
| 1257 | a!cardLayout | showWhen | local!modalInformativo |

**Cobertura del anexo:** 397 propiedades extraídas; los mensajes que proceden de servicios externos no se enumeran como si fueran fijos.

## Anexo C. Valores de constantes y catálogos SCA2

Foto de la lectura en TEST, no contrato de valores para otros entornos. Se omiten datos de auditoría personal, enlaces y ficheros. Las combinaciones servidas por CORE/BBE no se pueden reconstruir solo con registros locales. La presencia de una fila en un catálogo no demuestra que todas las interfaces lo consulten: validar perfil, flags y origen en la matriz.

| Constante | Valor leído | Descripción publicada |
| --- | --- | --- |
| SCA2_BOOL_BATCH_NSE | 0 | R24-D #14: interruptor del proceso SCA2 Batch Mecanizacion NSE. false = el batch termina en el primer nodo sin tocar CORE/ANL (analista: dejar desactivado). |
| SCA2_BOOL_DNI_OBLIGATORIO | 0 | Exige el DNI (tipo 7) al finalizar en SCA2 cuando la acción requiere documentación. |
| SCA2_BOOL_PILOTO_ACTIVO | 1 | Interruptor general del piloto SCA2. false: todas las altas nuevas siguen en SCA. true: los gestores de SCA2 Piloto dan de alta en SCA2. Las solicitudes ya creadas en SCA2 se abren siempre en SCA2. |
| SCA2_DIAS_CADUCIDAD_POSPUESTA | 7 | Días naturales de caducidad por cada posposición. |
| SCA2_INT_CADUCIDAD_TM_CONCURRENCIA | 10 | Máximo inicial de transacciones simultáneas del Job Type de caducidad SCA2; aplicar al configurar el tipo en Transaction Manager. |
| SCA2_INT_CADUCIDAD_TM_HORA_FIN | 7 | Hora local de Madrid a partir de la cual no se inician nuevas caducidades SCA2 en Transaction Manager. |
| SCA2_LIMITE_DOCUMENTO_BYTES | 52428800 | Tamaño máximo por archivo de documentación SCA2, en bytes. |
| SCA2_TXT_CONTACTO_VERTI | VERTI | [SCA2] Tipo de contacto Verti (derivación a Verti). |
| SCA2_TXT_ESPERA_DECISION_ADICIONAL | El sistema está tardando en responder más de lo habitual. Espere, por favor: su solicitud se está procesando. No vuelva a dar de alta la solicitud ni cierre la pantalla. | R48-A: espera de respaldo tras el alta o tras completar una acción (sondeo cada SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS; tope SCA2_VAL_ESPERA_AGOTADA_SEGUNDOS). Texto revisable por negocio. |
| SCA2_TXT_ESPERA_DECISION_INICIAL | Su solicitud se está generando. Determinando la siguiente gestión, espere un momento: el botón ACEPTAR se habilitará cuando esté lista. | Espera de decisión tras el alta; sin tope automático. Sondeo nativo mínimo: 30 segundos. |
| SCA2_TXT_ESPERA_DECISION_LISTA | Su solicitud se ha generado correctamente. Acepte para abrir la gestión correspondiente. | Espera de decisión tras el alta; sin tope automático. Sondeo nativo mínimo: 30 segundos. |
| SCA2_TXT_ESTADOS_AUTORIZACION | Pendiente · Aceptada · Rechazada · Caducada · Cancelada | Constante que contiene las descripciones de los estados de autorización [SCA2] copia de SCA_TXT_ESTADOS_AUTORIZACION |
| SCA2_TXT_ESTADOS_MECANIZACION | ANULACIÓN REALIZADA · ANULACIÓN PENDIENTE DE AUTORIZAR · MECANIZACIÓN INCOMPLETA · CERRADA SIN MECANIZAR · CADUCADA · Finalizada Caducada · Mecanización Enviada · Cerrada sin mecanizar por mecanización Rechazada · Cerrada sin mecanizar por fuera de plazo | Constante con la descripción de los estados de mecanización [SCA2] copia de SCA_TXT_ESTADOS_MECANIZACION |
| SCA2_TXT_ESTADO_ARGUMENTO | Pendiente · Positivo · Negativo | Contiene los tres tipos de estados en los que se puede encontrar un argumento de contra anulación [SCA2] copia de SCA_TXT_ESTADO_ARGUMENTO |
| SCA2_TXT_EXTENSIONES_DOCUMENTO | PDF · PNG · TIFF · JPG · JPEG | R35-B: extensiones (en mayúsculas) admitidas en la carga de documentos de la solicitud; las mismas que la carga de DNI |
| SCA2_TXT_MSG_ALTA_VALIDACIONES_OK | Se han completado todas las validaciones para permitir generar la solicitud de contra anulación, se va a proceder a dar de alta la solicitud en el sistema | R51-B MEJ-05: mensaje de validaciones completadas en el alta (SCA2_AltaSolicitudPage). Literal validado por negocio 16/11/2026. |
| SCA2_VAL_ESPERA_AGOTADA_SEGUNDOS | 90 | R42-A: segundos tras completar una acción en SCA2_DetalleTareas a partir de los cuales se deja de esperar la siguiente gestión (antes literal intervalds(0,1,30)). |
| SCA2_VAL_ESPERA_DECISION_INICIAL_SEGUNDOS | 30 | Espera de decisión tras el alta; sin tope automático. Sondeo nativo mínimo: 30 segundos. |
| SCA2_VAL_ESPERA_DECISION_SONDEO_SEGUNDOS | 30 | Espera de decisión tras el alta; sin tope automático. Sondeo nativo mínimo: 30 segundos. |

### Catálogo Causa: 146 filas

| ID | Códigos/valores de negocio | Descripción |
| --- | --- | --- |
| 1 | codLineaNegocio=1 · codMotivo=1 · codDetalle=9 · codPerfil=CE_RM · codCausa=30 · activo=true | COMPROMISOS |
| 2 | codLineaNegocio=1 · codMotivo=1 · codDetalle=9 · codPerfil=CE_RM · codCausa=29 · activo=true | ILOCALIZADO |
| 3 | codLineaNegocio=1 · codMotivo=1 · codDetalle=9 · codPerfil=CE_MF_SI24 · codCausa=30 · activo=true | COMPROMISOS |
| 4 | codLineaNegocio=1 · codMotivo=1 · codDetalle=9 · codPerfil=CE_MF_SI24 · codCausa=29 · activo=true | ILOCALIZADO |
| 5 | codLineaNegocio=1 · codMotivo=1 · codDetalle=9 · codPerfil=CE_MF_BK · codCausa=30 · activo=true | COMPROMISOS |
| 6 | codLineaNegocio=1 · codMotivo=1 · codDetalle=9 · codPerfil=CE_MF_BK · codCausa=29 · activo=true | ILOCALIZADO |
| 7 | codLineaNegocio=1 · codMotivo=1 · codDetalle=6 · codPerfil=CE_RM · codCausa=15 · activo=true | ASEGURADO NO LOCALIZADO |
| 8 | codLineaNegocio=1 · codMotivo=1 · codDetalle=6 · codPerfil=CE_MF_SI24 · codCausa=15 · activo=true | ASEGURADO NO LOCALIZADO |
| 9 | codLineaNegocio=1 · codMotivo=1 · codDetalle=6 · codPerfil=CE_MF_BK · codCausa=15 · activo=true | ASEGURADO NO LOCALIZADO |
| 10 | codLineaNegocio=1 · codMotivo=1 · codDetalle=4 · codPerfil=CE_RM · codCausa=12 · activo=true | ERRORES ADMINISTRATIVOS DE LA COMPAÑIA |
| 11 | codLineaNegocio=1 · codMotivo=1 · codDetalle=4 · codPerfil=CE_RM · codCausa=10 · activo=true | ME TRATARON MAL |
| 12 | codLineaNegocio=1 · codMotivo=1 · codDetalle=4 · codPerfil=CE_RM · codCausa=11 · activo=true | NUNCA ME RESUELVEN LO QUE NECESITO |
| 13 | codLineaNegocio=1 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_SI24 · codCausa=12 · activo=true | ERRORES ADMINISTRATIVOS DE LA COMPAÑIA |
| 14 | codLineaNegocio=1 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_SI24 · codCausa=10 · activo=true | ME TRATARON MAL |
| 15 | codLineaNegocio=1 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_SI24 · codCausa=11 · activo=true | NUNCA ME RESUELVEN LO QUE NECESITO |
| 16 | codLineaNegocio=1 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_BK · codCausa=12 · activo=true | ERRORES ADMINISTRATIVOS DE LA COMPAÑIA |
| 17 | codLineaNegocio=1 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_BK · codCausa=10 · activo=true | ME TRATARON MAL |
| 18 | codLineaNegocio=1 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_BK · codCausa=11 · activo=true | NUNCA ME RESUELVEN LO QUE NECESITO |
| 19 | codLineaNegocio=1 · codMotivo=1 · codDetalle=1 · codPerfil=CE_RM · codCausa=1 · activo=true | ME HA SUBIDO MUCHO LA PRIMA |
| 20 | codLineaNegocio=1 · codMotivo=1 · codDetalle=1 · codPerfil=CE_RM · codCausa=3 · activo=true | MEJOR PRECIO DE LA COMPETENCIA |
| 21 | codLineaNegocio=1 · codMotivo=1 · codDetalle=1 · codPerfil=CE_RM · codCausa=2 · activo=true | NO PUEDO PAGAR ESA CANTIDAD |
| 22 | codLineaNegocio=1 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_SI24 · codCausa=1 · activo=true | ME HA SUBIDO MUCHO LA PRIMA |
| 23 | codLineaNegocio=1 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_SI24 · codCausa=3 · activo=true | MEJOR PRECIO DE LA COMPETENCIA |
| 24 | codLineaNegocio=1 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_SI24 · codCausa=2 · activo=true | NO PUEDO PAGAR ESA CANTIDAD |
| 25 | codLineaNegocio=1 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_BK · codCausa=1 · activo=true | ME HA SUBIDO MUCHO LA PRIMA |
| 26 | codLineaNegocio=1 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_BK · codCausa=3 · activo=true | MEJOR PRECIO DE LA COMPETENCIA |
| 27 | codLineaNegocio=1 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_BK · codCausa=2 · activo=true | NO PUEDO PAGAR ESA CANTIDAD |
| 28 | codLineaNegocio=1 · codMotivo=1 · codDetalle=2 · codPerfil=CE_RM · codCausa=6 · activo=true | EL PRODUCTO NO SATISFACE AL CLIENTE |
| 29 | codLineaNegocio=1 · codMotivo=1 · codDetalle=2 · codPerfil=CE_RM · codCausa=4 · activo=true | MEJORES COBERTURAS EN OTRA COMPAÑIA |
| 30 | codLineaNegocio=1 · codMotivo=1 · codDetalle=2 · codPerfil=CE_RM · codCausa=5 · activo=true | QUIERO UNA FRANQUICIA MAS BAJA |
| 31 | codLineaNegocio=1 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_SI24 · codCausa=6 · activo=true | EL PRODUCTO NO SATISFACE AL CLIENTE |
| 32 | codLineaNegocio=1 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_SI24 · codCausa=4 · activo=true | MEJORES COBERTURAS EN OTRA COMPAÑIA |
| 33 | codLineaNegocio=1 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_SI24 · codCausa=5 · activo=true | QUIERO UNA FRANQUICIA MAS BAJA |
| 34 | codLineaNegocio=1 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_BK · codCausa=6 · activo=true | EL PRODUCTO NO SATISFACE AL CLIENTE |
| 35 | codLineaNegocio=1 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_BK · codCausa=4 · activo=true | MEJORES COBERTURAS EN OTRA COMPAÑIA |
| 36 | codLineaNegocio=1 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_BK · codCausa=5 · activo=true | QUIERO UNA FRANQUICIA MAS BAJA |
| 37 | codLineaNegocio=1 · codMotivo=1 · codDetalle=3 · codPerfil=CE_RM · codCausa=9 · activo=true | INSATISFECHO CON LA REPARACION |
| 38 | codLineaNegocio=1 · codMotivo=1 · codDetalle=3 · codPerfil=CE_RM · codCausa=7 · activo=true | NO ME CUBRIERON UN SINIESTRO |
| 39 | codLineaNegocio=1 · codMotivo=1 · codDetalle=3 · codPerfil=CE_RM · codCausa=8 · activo=true | TARDARON MUCHO EN RESOLVERLO |
| 40 | codLineaNegocio=1 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_SI24 · codCausa=9 · activo=true | INSATISFECHO CON LA REPARACION |
| 41 | codLineaNegocio=1 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_SI24 · codCausa=7 · activo=true | NO ME CUBRIERON UN SINIESTRO |
| 42 | codLineaNegocio=1 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_SI24 · codCausa=8 · activo=true | TARDARON MUCHO EN RESOLVERLO |
| 43 | codLineaNegocio=1 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_BK · codCausa=9 · activo=true | INSATISFECHO CON LA REPARACION |
| 44 | codLineaNegocio=1 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_BK · codCausa=7 · activo=true | NO ME CUBRIERON UN SINIESTRO |
| 45 | codLineaNegocio=1 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_BK · codCausa=8 · activo=true | TARDARON MUCHO EN RESOLVERLO |
| 46 | codLineaNegocio=1 · codMotivo=1 · codDetalle=5 · codPerfil=CE_RM · codCausa=14 · activo=true | NO VOY A COMPRARME OTRO COCHE |
| 47 | codLineaNegocio=1 · codMotivo=1 · codDetalle=5 · codPerfil=CE_RM · codCausa=13 · activo=true | SEGURO REGALADO POR LA COMPRA DE COCHE |
| 48 | codLineaNegocio=1 · codMotivo=1 · codDetalle=5 · codPerfil=CE_MF_BK · codCausa=14 · activo=true | NO VOY A COMPRARME OTRO COCHE |
| 49 | codLineaNegocio=1 · codMotivo=1 · codDetalle=5 · codPerfil=CE_MF_BK · codCausa=13 · activo=true | SEGURO REGALADO POR LA COMPRA DE COCHE |
| 50 | codLineaNegocio=1 · codMotivo=4 · codDetalle=9 · codPerfil=CE_RM · codCausa=28 · activo=true | ANULACIÓN FUERA DE NORMA |
| 51 | codLineaNegocio=1 · codMotivo=4 · codDetalle=9 · codPerfil=CE_RM · codCausa=26 · activo=true | REEMPLAZO POR ERROR EN FECHA DE EMISION |
| 52 | codLineaNegocio=1 · codMotivo=4 · codDetalle=9 · codPerfil=CE_RM · codCausa=27 · activo=true | REEMPLAZO POR UNIFICACIÓN DE VENCIMIENTOS |
| 53 | codLineaNegocio=1 · codMotivo=2 · codDetalle=7 · codPerfil=CE_RM · codCausa=17 · activo=true | BAJA TEMPORAL |
| 54 | codLineaNegocio=1 · codMotivo=2 · codDetalle=7 · codPerfil=CE_RM · codCausa=16 · activo=true | BAJA VEHICULO |
| 55 | codLineaNegocio=1 · codMotivo=2 · codDetalle=7 · codPerfil=CE_RM · codCausa=18 · activo=true | SINIESTRO TOTAL |
| 56 | codLineaNegocio=1 · codMotivo=2 · codDetalle=7 · codPerfil=CE_MF_BK · codCausa=17 · activo=true | BAJA TEMPORAL |
| 57 | codLineaNegocio=1 · codMotivo=2 · codDetalle=7 · codPerfil=CE_MF_BK · codCausa=16 · activo=true | BAJA VEHICULO |
| 58 | codLineaNegocio=1 · codMotivo=2 · codDetalle=7 · codPerfil=CE_MF_BK · codCausa=18 · activo=true | SINIESTRO TOTAL |
| 59 | codLineaNegocio=2 · codMotivo=1 · codDetalle=9 · codPerfil=CE_RM · codCausa=30 · activo=true | COMPROMISOS |
| 60 | codLineaNegocio=2 · codMotivo=1 · codDetalle=9 · codPerfil=CE_RM · codCausa=29 · activo=true | ILOCALIZADO |
| 61 | codLineaNegocio=2 · codMotivo=1 · codDetalle=9 · codPerfil=CE_MF_SI24 · codCausa=30 · activo=true | COMPROMISOS |
| 62 | codLineaNegocio=2 · codMotivo=1 · codDetalle=9 · codPerfil=CE_MF_SI24 · codCausa=29 · activo=true | ILOCALIZADO |
| 63 | codLineaNegocio=2 · codMotivo=1 · codDetalle=9 · codPerfil=CE_MF_BK · codCausa=30 · activo=true | COMPROMISOS |
| 64 | codLineaNegocio=2 · codMotivo=1 · codDetalle=9 · codPerfil=CE_MF_BK · codCausa=29 · activo=true | ILOCALIZADO |
| 65 | codLineaNegocio=2 · codMotivo=1 · codDetalle=6 · codPerfil=CE_RM · codCausa=15 · activo=true | ASEGURADO NO LOCALIZADO |
| 66 | codLineaNegocio=2 · codMotivo=1 · codDetalle=6 · codPerfil=CE_MF_SI24 · codCausa=15 · activo=true | ASEGURADO NO LOCALIZADO |
| 67 | codLineaNegocio=2 · codMotivo=1 · codDetalle=6 · codPerfil=CE_MF_BK · codCausa=15 · activo=true | ASEGURADO NO LOCALIZADO |
| 68 | codLineaNegocio=2 · codMotivo=1 · codDetalle=4 · codPerfil=CE_RM · codCausa=12 · activo=true | ERRORES ADMINISTRATIVOS DE LA COMPAÑIA |
| 69 | codLineaNegocio=2 · codMotivo=1 · codDetalle=4 · codPerfil=CE_RM · codCausa=10 · activo=true | ME TRATARON MAL |
| 70 | codLineaNegocio=2 · codMotivo=1 · codDetalle=4 · codPerfil=CE_RM · codCausa=11 · activo=true | NUNCA ME RESUELVEN LO QUE NECESITO |
| 71 | codLineaNegocio=2 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_SI24 · codCausa=12 · activo=true | ERRORES ADMINISTRATIVOS DE LA COMPAÑIA |
| 72 | codLineaNegocio=2 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_SI24 · codCausa=10 · activo=true | ME TRATARON MAL |
| 73 | codLineaNegocio=2 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_SI24 · codCausa=11 · activo=true | NUNCA ME RESUELVEN LO QUE NECESITO |
| 74 | codLineaNegocio=2 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_BK · codCausa=12 · activo=true | ERRORES ADMINISTRATIVOS DE LA COMPAÑIA |
| 75 | codLineaNegocio=2 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_BK · codCausa=10 · activo=true | ME TRATARON MAL |
| 76 | codLineaNegocio=2 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_BK · codCausa=11 · activo=true | NUNCA ME RESUELVEN LO QUE NECESITO |
| 77 | codLineaNegocio=2 · codMotivo=1 · codDetalle=1 · codPerfil=CE_RM · codCausa=1 · activo=true | ME HA SUBIDO MUCHO LA PRIMA |
| 78 | codLineaNegocio=2 · codMotivo=1 · codDetalle=1 · codPerfil=CE_RM · codCausa=3 · activo=true | MEJOR PRECIO DE LA COMPETENCIA |
| 79 | codLineaNegocio=2 · codMotivo=1 · codDetalle=1 · codPerfil=CE_RM · codCausa=2 · activo=true | NO PUEDO PAGAR ESA CANTIDAD |
| 80 | codLineaNegocio=2 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_SI24 · codCausa=1 · activo=true | ME HA SUBIDO MUCHO LA PRIMA |
| 81 | codLineaNegocio=2 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_SI24 · codCausa=3 · activo=true | MEJOR PRECIO DE LA COMPETENCIA |
| 82 | codLineaNegocio=2 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_SI24 · codCausa=2 · activo=true | NO PUEDO PAGAR ESA CANTIDAD |
| 83 | codLineaNegocio=2 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_BK · codCausa=1 · activo=true | ME HA SUBIDO MUCHO LA PRIMA |
| 84 | codLineaNegocio=2 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_BK · codCausa=3 · activo=true | MEJOR PRECIO DE LA COMPETENCIA |
| 85 | codLineaNegocio=2 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_BK · codCausa=2 · activo=true | NO PUEDO PAGAR ESA CANTIDAD |
| 86 | codLineaNegocio=2 · codMotivo=1 · codDetalle=2 · codPerfil=CE_RM · codCausa=6 · activo=true | EL PRODUCTO NO SATISFACE AL CLIENTE |
| 87 | codLineaNegocio=2 · codMotivo=1 · codDetalle=2 · codPerfil=CE_RM · codCausa=4 · activo=true | MEJORES COBERTURAS EN OTRA COMPAÑIA |
| 88 | codLineaNegocio=2 · codMotivo=1 · codDetalle=2 · codPerfil=CE_RM · codCausa=5 · activo=true | QUIERO UNA FRANQUICIA MAS BAJA |
| 89 | codLineaNegocio=2 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_SI24 · codCausa=6 · activo=true | EL PRODUCTO NO SATISFACE AL CLIENTE |
| 90 | codLineaNegocio=2 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_SI24 · codCausa=4 · activo=true | MEJORES COBERTURAS EN OTRA COMPAÑIA |
| 91 | codLineaNegocio=2 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_SI24 · codCausa=5 · activo=true | QUIERO UNA FRANQUICIA MAS BAJA |
| 92 | codLineaNegocio=2 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_BK · codCausa=6 · activo=true | EL PRODUCTO NO SATISFACE AL CLIENTE |
| 93 | codLineaNegocio=2 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_BK · codCausa=4 · activo=true | MEJORES COBERTURAS EN OTRA COMPAÑIA |
| 94 | codLineaNegocio=2 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_BK · codCausa=5 · activo=true | QUIERO UNA FRANQUICIA MAS BAJA |
| 95 | codLineaNegocio=2 · codMotivo=1 · codDetalle=3 · codPerfil=CE_RM · codCausa=9 · activo=true | INSATISFECHO CON LA REPARACION |
| 96 | codLineaNegocio=2 · codMotivo=1 · codDetalle=3 · codPerfil=CE_RM · codCausa=7 · activo=true | NO ME CUBRIERON UN SINIESTRO |
| 97 | codLineaNegocio=2 · codMotivo=1 · codDetalle=3 · codPerfil=CE_RM · codCausa=8 · activo=true | TARDARON MUCHO EN RESOLVERLO |
| 98 | codLineaNegocio=2 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_SI24 · codCausa=9 · activo=true | INSATISFECHO CON LA REPARACION |
| 99 | codLineaNegocio=2 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_SI24 · codCausa=7 · activo=true | NO ME CUBRIERON UN SINIESTRO |
| 100 | codLineaNegocio=2 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_SI24 · codCausa=8 · activo=true | TARDARON MUCHO EN RESOLVERLO |
| 101 | codLineaNegocio=2 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_BK · codCausa=9 · activo=true | INSATISFECHO CON LA REPARACION |
| 102 | codLineaNegocio=2 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_BK · codCausa=7 · activo=true | NO ME CUBRIERON UN SINIESTRO |
| 103 | codLineaNegocio=2 · codMotivo=1 · codDetalle=3 · codPerfil=CE_MF_BK · codCausa=8 · activo=true | TARDARON MUCHO EN RESOLVERLO |
| 104 | codLineaNegocio=2 · codMotivo=1 · codDetalle=10 · codPerfil=CE_RM · codCausa=31 · activo=true | VENTA CON REEMPLAZO |
| 105 | codLineaNegocio=2 · codMotivo=1 · codDetalle=10 · codPerfil=CE_RM · codCausa=32 · activo=true | VENTA SIN REEMPLAZO |
| 106 | codLineaNegocio=2 · codMotivo=1 · codDetalle=10 · codPerfil=CE_MF_BK · codCausa=31 · activo=true | VENTA CON REEMPLAZO |
| 107 | codLineaNegocio=2 · codMotivo=1 · codDetalle=10 · codPerfil=CE_MF_BK · codCausa=32 · activo=true | VENTA SIN REEMPLAZO |
| 108 | codLineaNegocio=2 · codMotivo=4 · codDetalle=9 · codPerfil=CE_RM · codCausa=28 · activo=true | ANULACIÓN FUERA DE NORMA |
| 109 | codLineaNegocio=2 · codMotivo=4 · codDetalle=9 · codPerfil=CE_RM · codCausa=26 · activo=true | REEMPLAZO POR ERROR EN FECHA DE EMISION |
| 110 | codLineaNegocio=2 · codMotivo=4 · codDetalle=9 · codPerfil=CE_RM · codCausa=27 · activo=true | REEMPLAZO POR UNIFICACIÓN DE VENCIMIENTOS |
| 111 | codLineaNegocio=3 · codMotivo=1 · codDetalle=9 · codPerfil=CE_RM · codCausa=30 · activo=true | COMPROMISOS |
| 112 | codLineaNegocio=3 · codMotivo=1 · codDetalle=9 · codPerfil=CE_MF_SI24 · codCausa=30 · activo=true | COMPROMISOS |
| 113 | codLineaNegocio=3 · codMotivo=1 · codDetalle=9 · codPerfil=CE_MF_BK · codCausa=30 · activo=true | COMPROMISOS |
| 114 | codLineaNegocio=3 · codMotivo=1 · codDetalle=4 · codPerfil=CE_RM · codCausa=12 · activo=true | ERRORES ADMINISTRATIVOS DE LA COMPAÑIA |
| 115 | codLineaNegocio=3 · codMotivo=1 · codDetalle=4 · codPerfil=CE_RM · codCausa=10 · activo=true | ME TRATARON MAL |
| 116 | codLineaNegocio=3 · codMotivo=1 · codDetalle=4 · codPerfil=CE_RM · codCausa=11 · activo=true | NUNCA ME RESUELVEN LO QUE NECESITO |
| 117 | codLineaNegocio=3 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_SI24 · codCausa=12 · activo=true | ERRORES ADMINISTRATIVOS DE LA COMPAÑIA |
| 118 | codLineaNegocio=3 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_SI24 · codCausa=10 · activo=true | ME TRATARON MAL |
| 119 | codLineaNegocio=3 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_SI24 · codCausa=11 · activo=true | NUNCA ME RESUELVEN LO QUE NECESITO |
| 120 | codLineaNegocio=3 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_BK · codCausa=12 · activo=true | ERRORES ADMINISTRATIVOS DE LA COMPAÑIA |
| 121 | codLineaNegocio=3 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_BK · codCausa=10 · activo=true | ME TRATARON MAL |
| 122 | codLineaNegocio=3 · codMotivo=1 · codDetalle=4 · codPerfil=CE_MF_BK · codCausa=11 · activo=true | NUNCA ME RESUELVEN LO QUE NECESITO |
| 123 | codLineaNegocio=3 · codMotivo=1 · codDetalle=1 · codPerfil=CE_RM · codCausa=1 · activo=true | ME HA SUBIDO MUCHO LA PRIMA |
| 124 | codLineaNegocio=3 · codMotivo=1 · codDetalle=1 · codPerfil=CE_RM · codCausa=3 · activo=true | MEJOR PRECIO DE LA COMPETENCIA |
| 125 | codLineaNegocio=3 · codMotivo=1 · codDetalle=1 · codPerfil=CE_RM · codCausa=2 · activo=true | NO PUEDO PAGAR ESA CANTIDAD |
| 126 | codLineaNegocio=3 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_SI24 · codCausa=1 · activo=true | ME HA SUBIDO MUCHO LA PRIMA |
| 127 | codLineaNegocio=3 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_SI24 · codCausa=3 · activo=true | MEJOR PRECIO DE LA COMPETENCIA |
| 128 | codLineaNegocio=3 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_SI24 · codCausa=2 · activo=true | NO PUEDO PAGAR ESA CANTIDAD |
| 129 | codLineaNegocio=3 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_BK · codCausa=1 · activo=true | ME HA SUBIDO MUCHO LA PRIMA |
| 130 | codLineaNegocio=3 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_BK · codCausa=3 · activo=true | MEJOR PRECIO DE LA COMPETENCIA |
| 131 | codLineaNegocio=3 · codMotivo=1 · codDetalle=1 · codPerfil=CE_MF_BK · codCausa=2 · activo=true | NO PUEDO PAGAR ESA CANTIDAD |
| 132 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_RM · codCausa=6 · activo=true | EL PRODUCTO NO SATISFACE AL CLIENTE |
| 133 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_RM · codCausa=34 · activo=true | ME GUSTARIA BAJAR CAPITALES |
| 134 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_RM · codCausa=4 · activo=true | MEJORES COBERTURAS EN OTRA COMPAÑIA |
| 135 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_RM · codCausa=33 · activo=true | NO QUIERO TANTAS GARANTIAS |
| 136 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_SI24 · codCausa=6 · activo=true | EL PRODUCTO NO SATISFACE AL CLIENTE |
| 137 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_SI24 · codCausa=34 · activo=true | ME GUSTARIA BAJAR CAPITALES |
| 138 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_SI24 · codCausa=4 · activo=true | MEJORES COBERTURAS EN OTRA COMPAÑIA |
| 139 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_SI24 · codCausa=33 · activo=true | NO QUIERO TANTAS GARANTIAS |
| 140 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_BK · codCausa=6 · activo=true | EL PRODUCTO NO SATISFACE AL CLIENTE |
| 141 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_BK · codCausa=34 · activo=true | ME GUSTARIA BAJAR CAPITALES |
| 142 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_BK · codCausa=4 · activo=true | MEJORES COBERTURAS EN OTRA COMPAÑIA |
| 143 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · codPerfil=CE_MF_BK · codCausa=33 · activo=true | NO QUIERO TANTAS GARANTIAS |
| 144 | codLineaNegocio=3 · codMotivo=1 · codDetalle=10 · codPerfil=CE_RM · codCausa=35 · activo=true | PRESTAMO DESAPARECIDO |
| 145 | codLineaNegocio=3 · codMotivo=1 · codDetalle=10 · codPerfil=CE_MF_SI24 · codCausa=35 · activo=true | PRESTAMO DESAPARECIDO |
| 146 | codLineaNegocio=3 · codMotivo=1 · codDetalle=10 · codPerfil=CE_MF_BK · codCausa=35 · activo=true | PRESTAMO DESAPARECIDO |

### Catálogo Concepto: 17 filas

| ID | Códigos/valores de negocio | Descripción |
| --- | --- | --- |
| 1 | idnConceptoPca=0 · mcaInh=N · activo=true | PRODUCTOR |
| 2 | idnConceptoPca=1 · mcaInh=N · activo=true | Corredores |
| 3 | idnConceptoPca=2 · mcaInh=N · activo=true | Banca-seguros |
| 4 | idnConceptoPca=3 · mcaInh=N · activo=true | RCI |
| 5 | idnConceptoPca=4 · mcaInh=N · activo=true | Volkswagen |
| 6 | idnConceptoPca=5 · mcaInh=N · activo=true | Mercedes |
| 7 | idnConceptoPca=6 · mcaInh=N · activo=true | FGA |
| 8 | idnConceptoPca=7 · mcaInh=N · activo=true | Keeway |
| 9 | idnConceptoPca=8 · mcaInh=N · activo=true | Go insurance |
| 10 | idnConceptoPca=9 · mcaInh=N · activo=true | BPSA |
| 11 | idnConceptoPca=10 · mcaInh=N · activo=true | BBVA |
| 12 | idnConceptoPca=11 · mcaInh=N · activo=true | Acuerdos tratables SI24 |
| 13 | idnConceptoPca=12 · mcaInh=N · activo=true | MAC |
| 14 | idnConceptoPca=13 · mcaInh=N · activo=true | Tipo Contrato Localizador |
| 15 | idnConceptoPca=14 · mcaInh=N · activo=true | Flotas |
| 16 | idnConceptoPca=CAMP · mcaInh=N · activo=true | CAMPAÑAS ARGUMENTARIOS |
| 17 | idnConceptoPca=URL · mcaInh=N · activo=true | CAT URLS DINAMICAS ARGUM |

### Catálogo Detalle: 22 filas

| ID | Códigos/valores de negocio | Descripción |
| --- | --- | --- |
| 1 | codLineaNegocio=1 · codMotivo=1 · codDetalle=9 · activo=true | ASEGURADO NO DESEA SEGURO |
| 2 | codLineaNegocio=1 · codMotivo=1 · codDetalle=6 · activo=true | IMPAGO DEL SEGURO |
| 3 | codLineaNegocio=1 · codMotivo=1 · codDetalle=4 · activo=true | MALA GESTION |
| 4 | codLineaNegocio=1 · codMotivo=1 · codDetalle=1 · activo=true | PRECIO |
| 5 | codLineaNegocio=1 · codMotivo=1 · codDetalle=2 · activo=true | PRODUCTO |
| 6 | codLineaNegocio=1 · codMotivo=1 · codDetalle=3 · activo=true | SINIESTRO |
| 7 | codLineaNegocio=1 · codMotivo=1 · codDetalle=5 · activo=true | VENTA DEL VEHICULO |
| 8 | codLineaNegocio=1 · codMotivo=4 · codDetalle=9 · activo=true | DECISION DE LA ENTIDAD |
| 9 | codLineaNegocio=1 · codMotivo=2 · codDetalle=7 · activo=true | BAJA DE VEHICULO |
| 10 | codLineaNegocio=2 · codMotivo=1 · codDetalle=9 · activo=true | ASEGURADO NO DESEA SEGURO |
| 11 | codLineaNegocio=2 · codMotivo=1 · codDetalle=6 · activo=true | IMPAGO DEL SEGURO |
| 12 | codLineaNegocio=2 · codMotivo=1 · codDetalle=4 · activo=true | MALA GESTION |
| 13 | codLineaNegocio=2 · codMotivo=1 · codDetalle=1 · activo=true | PRECIO |
| 14 | codLineaNegocio=2 · codMotivo=1 · codDetalle=2 · activo=true | PRODUCTO |
| 15 | codLineaNegocio=2 · codMotivo=1 · codDetalle=3 · activo=true | SINIESTRO |
| 16 | codLineaNegocio=2 · codMotivo=1 · codDetalle=10 · activo=true | VENTA/DESAPARICION DEL RIESGO |
| 17 | codLineaNegocio=2 · codMotivo=4 · codDetalle=9 · activo=true | DECISION DE LA ENTIDAD |
| 18 | codLineaNegocio=3 · codMotivo=1 · codDetalle=9 · activo=true | ASEGURADO NO DESEA SEGURO |
| 19 | codLineaNegocio=3 · codMotivo=1 · codDetalle=4 · activo=true | MALA GESTION |
| 20 | codLineaNegocio=3 · codMotivo=1 · codDetalle=1 · activo=true | PRECIO |
| 21 | codLineaNegocio=3 · codMotivo=1 · codDetalle=2 · activo=true | PRODUCTO |
| 22 | codLineaNegocio=3 · codMotivo=1 · codDetalle=10 · activo=true | VENTA/DESAPARICION DEL RIESGO |

### Catálogo Motivo: 14 filas

| ID | Códigos/valores de negocio | Descripción |
| --- | --- | --- |
| 1 | codLineaNegocio=1 · codPerfil=CE_RM · codSubPerfil=CE_RM_OFICINA · codMotivo=1 · activo=true | DECISION DE CLIENTE |
| 2 | codLineaNegocio=1 · codPerfil=CE_RM · codSubPerfil=CE_RM_OFICINA · codMotivo=4 · activo=true | DECISION DE LA ENTIDAD |
| 3 | codLineaNegocio=1 · codPerfil=CE_RM · codSubPerfil=CE_RM_OFICINA · codMotivo=2 · activo=true | DESAPARICION DEL RIESGO |
| 4 | codLineaNegocio=2 · codPerfil=CE_RM · codSubPerfil=CE_RM_OFICINA · codMotivo=1 · activo=true | DECISION DE CLIENTE |
| 5 | codLineaNegocio=2 · codPerfil=CE_RM · codSubPerfil=CE_RM_OFICINA · codMotivo=4 · activo=true | DECISION DE LA ENTIDAD |
| 6 | codLineaNegocio=3 · codPerfil=CE_RM · codSubPerfil=CE_RM_OFICINA · codMotivo=1 · activo=true | DECISION DE CLIENTE |
| 7 | codLineaNegocio=1 · codPerfil=CE_MF_SI24 · codSubPerfil=CE_MF_SI24_EXPERTO · codMotivo=1 · activo=true | DECISION DE CLIENTE |
| 8 | codLineaNegocio=1 · codPerfil=CE_MF_SI24 · codSubPerfil=CE_MF_SI24_EXPERTO · codMotivo=2 · activo=true | DESAPARICION DEL RIESGO |
| 9 | codLineaNegocio=2 · codPerfil=CE_MF_SI24 · codSubPerfil=CE_MF_SI24_EXPERTO · codMotivo=1 · activo=true | DECISION DE CLIENTE |
| 10 | codLineaNegocio=3 · codPerfil=CE_MF_SI24 · codSubPerfil=CE_MF_SI24_EXPERTO · codMotivo=1 · activo=true | DECISION DE CLIENTE |
| 11 | codLineaNegocio=1 · codPerfil=CE_MF_BK · codSubPerfil=CE_MF_BK_EXPERTOSI24 · codMotivo=1 · activo=true | DECISION DE CLIENTE |
| 12 | codLineaNegocio=1 · codPerfil=CE_MF_BK · codSubPerfil=CE_MF_BK_EXPERTOSI24 · codMotivo=2 · activo=true | DESAPARICION DEL RIESGO |
| 13 | codLineaNegocio=2 · codPerfil=CE_MF_BK · codSubPerfil=CE_MF_BK_EXPERTOSI24 · codMotivo=1 · activo=true | DECISION DE CLIENTE |
| 14 | codLineaNegocio=3 · codPerfil=CE_MF_BK · codSubPerfil=CE_MF_BK_EXPERTOSI24 · codMotivo=1 · activo=true | DECISION DE CLIENTE |

### Catálogo Tipo Argumento: 347 filas

| ID | Códigos/valores de negocio | Descripción |
| --- | --- | --- |
| 1 | codTpArg=1 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | SERVICIOS MAPFRE |
| 2 | codTpArg=2 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | GESTION COMPETENCIA |
| 3 | codTpArg=3 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=N · mcaFinalizado=S · regateable=S | Club Mapfre |
| 4 | codTpArg=4 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | INSATISFACCION CON EL SERVICIO |
| 5 | codTpArg=5 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | CONSULTA DE SINIESTROS |
| 6 | codTpArg=6 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=S · regateable=S | PRODUCTO ALTERNATIVO |
| 7 | codTpArg=7 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | BONUS MALUS GENERAL |
| 8 | codTpArg=8 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | SUPLEMENTO EN GENERAL |
| 9 | codTpArg=9 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | REDUCCION DE COBERTURAS |
| 10 | codTpArg=10 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | CAMBIO DE FORMA DE PAGO |
| 11 | codTpArg=11 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | SAT |
| 12 | codTpArg=12 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | APLICAR INTEGRALIDAD |
| 13 | codTpArg=13 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | CHEQUE SEGURO |
| 14 | codTpArg=14 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | Club Mapfre NO Socios Tipo A |
| 15 | codTpArg=15 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | Club Mapfre NO Socios Tipo B |
| 16 | codTpArg=16 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | Club Mapfre NO Socios Tipo C |
| 17 | codTpArg=17 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | Club Mapfre Socios Modalidad A |
| 18 | codTpArg=18 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | Club Mapfre Socios Modalidad B |
| 19 | codTpArg=19 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | Club Mapfre Socios Modalidad C |
| 20 | codTpArg=20 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | BM - Un parte de daños propios |
| 21 | codTpArg=21 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | BM - Un parte de lunas |
| 22 | codTpArg=22 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | BM - 2 partes de daños propios |
| 23 | codTpArg=23 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | BM - 2 partes de lunas |
| 24 | codTpArg=24 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | BM - 3 partes de daños propios |
| 25 | codTpArg=25 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | BM - 3 partes de lunas |
| 26 | codTpArg=26 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | ME HA SUBIDO MUCHO LA PRIMA |
| 27 | codTpArg=27 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | MEJOR PRECIO DE LA COMPETENCIA |
| 28 | codTpArg=28 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | NO PUEDO PAGAR ESA CANTIDAD |
| 29 | codTpArg=34 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | CLUB MAPFRE |
| 30 | codTpArg=35 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE PLATA |
| 31 | codTpArg=36 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | CAMBIO DE PÓLIZA A "BASICar" |
| 32 | codTpArg=37 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | BONUS MALUS "BASICar" |
| 33 | codTpArg=38 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | SUPER BONUS Tú eliges |
| 34 | codTpArg=39 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | SERVICIOS MAPFRE "BASICar" |
| 35 | codTpArg=40 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | SAT AUTORIZADO |
| 36 | codTpArg=41 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | COMPAÑÍA MUTUA MADRILEÑA |
| 37 | codTpArg=42 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | SERVICIOS MAPFRE ACUERDOS |
| 38 | codTpArg=43 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | Servicios CON Puerta a Puerta |
| 39 | codTpArg=44 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | Servicios SIN Puerta a Puerta |
| 40 | codTpArg=45 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | Servicios SIN Puerta a Puerta |
| 41 | codTpArg=46 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | Servicios CON Puerta a Puerta |
| 42 | codTpArg=47 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | COMPAÑÍA ALLIANZ |
| 43 | codTpArg=48 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | CLUB MAPFRE |
| 44 | codTpArg=49 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | CLUB MAPFRE MAS |
| 45 | codTpArg=50 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=S · regateable=N | ALARMAS |
| 46 | codTpArg=51 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | TRÉBOLES CANJEABLES |
| 47 | codTpArg=52 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | SUBIDA PRIMA IMPUESTO IPS 8% |
| 48 | codTpArg=53 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | SUPER BONUS TERCEROS |
| 49 | codTpArg=54 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | SUPER BONUS FRANQUICIA |
| 50 | codTpArg=55 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | SUPER BONUS TODO RIESGO |
| 51 | codTpArg=56 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | SVA PARA RETENCIÓN |
| 52 | codTpArg=57 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | PÓLIZA ECOLÓGICA |
| 53 | codTpArg=58 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | PÓLIZA YCAR |
| 54 | codTpArg=59 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | CAMBIO MODALIDAD YCAR/ECOL |
| 55 | codTpArg=60 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | SUBIDA PRECIO MOTOS |
| 56 | codTpArg=61 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | DOMICILIACION TARJETA |
| 57 | codTpArg=62 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | MOTO CLUB MAPFRE |
| 58 | codTpArg=63 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | ALLIANZ TERCEROS |
| 59 | codTpArg=64 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | ALLIANZ TODO RIESGO |
| 60 | codTpArg=65 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | ALLIANZ TODO RIESGO FRANQUICIA |
| 61 | codTpArg=66 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | MUTUA MAD TERCEROS |
| 62 | codTpArg=67 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | MUTUA MAD TODO RIESGO |
| 63 | codTpArg=68 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | MUTUA MAD MOTOS |
| 64 | codTpArg=69 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | COMPAÑÍA CONTRARIA GENÉRICO |
| 65 | codTpArg=70 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | PUERTA A PUERTA |
| 66 | codTpArg=71 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | COMPROMISOS |
| 67 | codTpArg=72 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=S · regateable=N | Revisión Técnica |
| 68 | codTpArg=73 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | PAGO TARJETA BONIF 20 TRÉBOLES |
| 69 | codTpArg=74 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | PAGO TARJETA BONIF 30 TRÉBOLES |
| 70 | codTpArg=75 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | PAGO TARJETA BONIF 50 TRÉBOLES |
| 71 | codTpArg=76 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | PAGO TARJETA GENÉRICO |
| 72 | codTpArg=77 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 10 TREBOLES |
| 73 | codTpArg=78 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 15 TRÉBOLES |
| 74 | codTpArg=79 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 20 TRÉBOLES |
| 75 | codTpArg=80 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 25 TRÉBOLES |
| 76 | codTpArg=81 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 30 TRÉBOLES |
| 77 | codTpArg=82 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 35 TRÉBOLES |
| 78 | codTpArg=83 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 40 TRÉBOLES |
| 79 | codTpArg=84 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 45 TRÉBOLES |
| 80 | codTpArg=85 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 50 TRÉBOLES |
| 81 | codTpArg=86 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 55 TRÉBOLES |
| 82 | codTpArg=87 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 60 TRÉBOLES |
| 83 | codTpArg=88 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 10 TRB NO CLUB M. |
| 84 | codTpArg=89 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 15 TRB NO CLUB M. |
| 85 | codTpArg=90 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 20 TRB NO CLUB M. |
| 86 | codTpArg=91 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 25 TRB NO CLUB M. |
| 87 | codTpArg=92 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 30 TRB NO CLUB M. |
| 88 | codTpArg=93 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 35 TRB NO CLUB M. |
| 89 | codTpArg=94 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 40 TRB NO CLUB M. |
| 90 | codTpArg=95 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 45 TRB NO CLUB M. |
| 91 | codTpArg=96 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 50 TRB NO CLUB M. |
| 92 | codTpArg=97 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 55 TRB NO CLUB M. |
| 93 | codTpArg=98 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 60 TRB NO CLUB M. |
| 94 | codTpArg=99 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | SUPERBONUS GENERICO |
| 95 | codTpArg=100 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | SUPERBONUS 1a ANUALIDAD |
| 96 | codTpArg=101 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | SUPERBONUS 2a ANUALIDAD |
| 97 | codTpArg=102 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | SUPERBONUS 3a ANUALIDAD |
| 98 | codTpArg=103 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | SUPERBONUS PIERDE CANDIDATURA |
| 99 | codTpArg=104 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | BASICar GRANDES CIUDADES |
| 100 | codTpArg=105 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | TIPOLOGÍA CLIENTE PLATA |
| 101 | codTpArg=106 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | TIPOLOGÍA CLIENTE ORO |
| 102 | codTpArg=107 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | TIPOLOGÍA CLIENTE PLATINO |
| 103 | codTpArg=108 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | PAGO TARJETA BONIF 25 TRÉBOLES |
| 104 | codTpArg=109 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | *TU TE QUEDAS 30 TRÉBOLES |
| 105 | codTpArg=110 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | *TU TE QUEDAS 35 TRÉBOLES |
| 106 | codTpArg=111 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | *TU TE QUEDAS 40 TRÉBOLES |
| 107 | codTpArg=112 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | *TU TE QUEDAS 45 TRÉBOLES |
| 108 | codTpArg=113 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | *TU TE QUEDAS 50 TRÉBOLES |
| 109 | codTpArg=114 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | TU TE QUEDAS 30 TRB NO CLUB M. |
| 110 | codTpArg=115 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | TU TE QUEDAS 35 TRB CLUN M. |
| 111 | codTpArg=116 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | TU TE QUEDAS 40 TRB NO CLUB M. |
| 112 | codTpArg=117 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | TU TE QUEDAS 45 TRB NO CLUB M. |
| 113 | codTpArg=118 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | TU TE QUEDAS 50 TRB NO CLUB M. |
| 114 | codTpArg=119 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | REGALO DISP MOTO CONECTADA |
| 115 | codTpArg=120 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | TREBOLES CAMBIO BANKIA ON |
| 116 | codTpArg=121 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 10 TREBOLES RCI |
| 117 | codTpArg=122 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 15 TREBOLES RCI |
| 118 | codTpArg=123 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 20 TRÉBOLES RCI |
| 119 | codTpArg=124 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 25 TRÉBOLES RCI |
| 120 | codTpArg=125 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 30 TRÉBOLES RCI |
| 121 | codTpArg=126 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 35 TRÉBOLES RCI |
| 122 | codTpArg=127 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 40 TRÉBOLES RCI |
| 123 | codTpArg=128 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 45 TRÉBOLES RCI |
| 124 | codTpArg=129 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 50 TRÉBOLES RCI |
| 125 | codTpArg=130 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 55 TRÉBOLES RCI |
| 126 | codTpArg=131 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 60 TRÉBOLES RCI |
| 127 | codTpArg=132 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 10 TR RCI |
| 128 | codTpArg=133 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 15 TR RCI |
| 129 | codTpArg=134 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 20 TR RCI |
| 130 | codTpArg=135 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 25 TR RCI |
| 131 | codTpArg=136 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 30 TR RCI |
| 132 | codTpArg=137 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 35 TR RCI |
| 133 | codTpArg=138 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 40 TR RCI |
| 134 | codTpArg=139 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 45 TR RCI |
| 135 | codTpArg=140 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 50 TR RCI |
| 136 | codTpArg=141 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 55 TR RCI |
| 137 | codTpArg=142 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | ALTA CLUB MAPFRE TTQ 60 TR RCI |
| 138 | codTpArg=143 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE ORO |
| 139 | codTpArg=144 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE PLATA |
| 140 | codTpArg=145 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE PLATINO |
| 141 | codTpArg=147 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | COVID-19 Campaña Autónomos |
| 142 | codTpArg=148 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | COVID-19 campaña Pymes |
| 143 | codTpArg=149 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=N · regateable=N | COVID-19 Contingencia Mapfre |
| 144 | codTpArg=150 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | POTENCIAL PLAN DE PAGOS |
| 145 | codTpArg=151 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | PAGO TARJETA BONIFICADO 3% |
| 146 | codTpArg=152 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 10 TRB |
| 147 | codTpArg=153 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 15 TRB |
| 148 | codTpArg=154 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 20 TRB |
| 149 | codTpArg=155 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 25 TRB |
| 150 | codTpArg=156 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 30 TRB |
| 151 | codTpArg=157 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 35 TRB |
| 152 | codTpArg=158 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 40 TRB |
| 153 | codTpArg=159 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 45 TRB |
| 154 | codTpArg=160 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 50 TRB |
| 155 | codTpArg=161 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 55 TRB |
| 156 | codTpArg=162 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA 60 TRB |
| 157 | codTpArg=163 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 10 TRB NO TC |
| 158 | codTpArg=164 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 15 TRB NO TC |
| 159 | codTpArg=165 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 20 TRB NO TC |
| 160 | codTpArg=166 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 25 TRB NO TC |
| 161 | codTpArg=167 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 30 TRB NO TC |
| 162 | codTpArg=168 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 35 TRB NO TC |
| 163 | codTpArg=169 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 40 TRB NO TC |
| 164 | codTpArg=170 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 45 TRB NO TC |
| 165 | codTpArg=171 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 50 TRB NO TC |
| 166 | codTpArg=172 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 55 TRB NO TC |
| 167 | codTpArg=173 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 60 TRB NO TC |
| 168 | codTpArg=174 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=N · mcaFinalizado=N · regateable=N | RESERVA DE PRIMA |
| 169 | codTpArg=175 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=N | CAMBIO DE FORMA DE PAGO |
| 170 | codTpArg=176 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=N | GESTIÓN COMPETENCIA |
| 171 | codTpArg=177 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | PAGO TARJETA BONIFICADO 3% |
| 172 | codTpArg=178 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | AJUSTE COMERCIAL DE CARTERA 2 |
| 173 | codTpArg=179 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | POTENCIAL PLAN DE PAGOS |
| 174 | codTpArg=180 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=N | CESIÓN DERE./REDUCCIÓN GARAN. |
| 175 | codTpArg=181 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=N | SUPLEMENTO GENERAL |
| 176 | codTpArg=182 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE PLATA |
| 177 | codTpArg=183 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=N | COMPROMISOS |
| 178 | codTpArg=184 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=N | INSATISFACCIÓN CON EL SERVICIO |
| 179 | codTpArg=185 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | ME HA SUBIDO MUCHO LA PRIMA |
| 180 | codTpArg=186 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | MEJOR PRECIO DE LA COMPETENCIA |
| 181 | codTpArg=187 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | NO PUEDO PAGAR ESA CANTIDAD |
| 182 | codTpArg=188 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | SERVICIOS MAPFRE |
| 183 | codTpArg=190 · idLineaNegocio=2 · idRamo=73 · codEstado=S · mcaFinalizado=N · regateable=N | SUBIDA DE IMPUESTOS IPS |
| 184 | codTpArg=192 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | VENTAJAS DEL PRODUCTO |
| 185 | codTpArg=193 · idLineaNegocio=1 · idRamo=200 · codEstado=S · mcaFinalizado=S · regateable=N | DESCUENTO SAT B |
| 186 | codTpArg=200 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 10 TREBOLES |
| 187 | codTpArg=201 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 15 TREBOLES |
| 188 | codTpArg=202 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 20 TREBOLES |
| 189 | codTpArg=203 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 25 TREBOLES |
| 190 | codTpArg=204 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 30 TREBOLES |
| 191 | codTpArg=205 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 35 TREBOLES |
| 192 | codTpArg=206 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 40 TREBOLES |
| 193 | codTpArg=207 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 45 TREBOLES |
| 194 | codTpArg=208 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 50 TREBOLES |
| 195 | codTpArg=209 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 55 TREBOLES |
| 196 | codTpArg=210 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 60 TREBOLES |
| 197 | codTpArg=211 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 10 TRB NO CLUB |
| 198 | codTpArg=212 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 15 TRB NO CLUB |
| 199 | codTpArg=213 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 20 TRB NO CLUB |
| 200 | codTpArg=214 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 25 TRB NO CLUB |
| 201 | codTpArg=215 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 30 TRB NO CLUB |
| 202 | codTpArg=216 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 35 TRB NO CLUB |
| 203 | codTpArg=217 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 40 TRB NO CLUB |
| 204 | codTpArg=218 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 45 TRB NO CLUB |
| 205 | codTpArg=219 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 50 TRB NO CLUB |
| 206 | codTpArg=220 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 55 TRB NO CLUB |
| 207 | codTpArg=221 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H 60 TRB NO CLUB |
| 208 | codTpArg=222 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 10 TRB |
| 209 | codTpArg=223 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 15 TRB |
| 210 | codTpArg=224 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 20 TRB |
| 211 | codTpArg=225 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 25 TRB |
| 212 | codTpArg=226 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 30 TRB |
| 213 | codTpArg=227 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 35 TRB |
| 214 | codTpArg=228 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 40 TRB |
| 215 | codTpArg=229 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 45 TRB |
| 216 | codTpArg=230 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 50 TRB |
| 217 | codTpArg=231 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 55 TRB |
| 218 | codTpArg=232 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA 60 TRB |
| 219 | codTpArg=233 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 10 TRB NO TC |
| 220 | codTpArg=234 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 15 TRB NO TC |
| 221 | codTpArg=235 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 20 TRB NO TC |
| 222 | codTpArg=236 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 25 TRB NO TC |
| 223 | codTpArg=237 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 30 TRB NO TC |
| 224 | codTpArg=238 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 35 TRB NO TC |
| 225 | codTpArg=239 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 40 TRB NO TC |
| 226 | codTpArg=240 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 45 TRB NO TC |
| 227 | codTpArg=241 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 50 TRB NO TC |
| 228 | codTpArg=242 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 55 TRB NO TC |
| 229 | codTpArg=243 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | TT QUEDAS BANKIA 60 TRB NO TC |
| 230 | codTpArg=245 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE ORO |
| 231 | codTpArg=246 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE PLATA |
| 232 | codTpArg=247 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE PLATINO |
| 233 | codTpArg=250 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | RESERVA DE PRIMA |
| 234 | codTpArg=251 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=S | REGALO DE PERMANENCIA |
| 235 | codTpArg=252 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | SERVICIO VALOR AÑADIDO |
| 236 | codTpArg=253 · idLineaNegocio=2 · idRamo=73 · codEstado=N · mcaFinalizado=N · regateable=S | REGALO DE PERMANENCIA |
| 237 | codTpArg=254 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | SERVICIO VALOR AÑADIDO |
| 238 | codTpArg=255 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | PREMIO DE FIDELIZACIÓN AUTOS |
| 239 | codTpArg=256 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | PREMIO DE FIDELIZACIÓN HOGAR |
| 240 | codTpArg=257 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | GRACIAS MADRID |
| 241 | codTpArg=258 · idLineaNegocio=2 · idRamo=73 · codEstado=S · mcaFinalizado=N · regateable=N | GRACIAS MADRID |
| 242 | codTpArg=259 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | INCREMENTO PRIMA PLATINO |
| 243 | codTpArg=261 · idLineaNegocio=1 · idRamo=200 · codEstado=N · mcaFinalizado=N · regateable=N | INCREMENTO PRIMA CON SINIESTRO |
| 244 | codTpArg=263 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | INCREMENTO PRIMA SIN SINIESTRO |
| 245 | codTpArg=265 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | INCREMENTO PRIMA |
| 246 | codTpArg=267 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | INCREMENTO PRIMA SINIESTROS |
| 247 | codTpArg=270 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 70 TRÉBOLES |
| 248 | codTpArg=271 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 80 TRÉBOLES |
| 249 | codTpArg=272 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 90 TRÉBOLES |
| 250 | codTpArg=273 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 100 TRÉBOLES |
| 251 | codTpArg=274 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ 70 NO CLUB MAPFRE |
| 252 | codTpArg=275 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ 80 NO CLUB MAPFRE |
| 253 | codTpArg=276 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ 90 NO CLUB MAPFRE |
| 254 | codTpArg=277 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ 100 NO CLUB MAPFRE |
| 255 | codTpArg=278 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ RCI 70 TRÉBOLES |
| 256 | codTpArg=279 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ RCI 80 TRÉBOLES |
| 257 | codTpArg=280 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ RCI 90 TRÉBOLES |
| 258 | codTpArg=281 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ RCI 100 TRÉBOLES |
| 259 | codTpArg=282 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ RCI 70 NO CLUB MAPFRE |
| 260 | codTpArg=283 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ RCI 80 NO CLUB MAPFRE |
| 261 | codTpArg=284 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ RCI 90 NO CLUB MAPFRE |
| 262 | codTpArg=285 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ RCI 100 NO CLUB MAPFRE |
| 263 | codTpArg=286 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TRÉBOLES DE RETOS |
| 264 | codTpArg=287 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TREBOLES DE RETOS |
| 265 | codTpArg=290 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | PÉRDIDA DE DESCUENTOS |
| 266 | codTpArg=291 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | PÉRDIDA DE DESCUENTOS |
| 267 | codTpArg=292 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | SUPLEMENTO DESMARCAR ANULACION |
| 268 | codTpArg=293 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | SUPLEMENTO DESMARCAR ANULACIÓN |
| 269 | codTpArg=294 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | DESCUENTO COMUNIDAD |
| 270 | codTpArg=295 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | OPORTUNIDAD DE DESCUENTOS |
| 271 | codTpArg=296 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | OPORTUNIDAD DE DESCUENTOS |
| 272 | codTpArg=297 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=1 · codEstado=S · mcaFinalizado=N · regateable=N | SUPLEMENTO DESMARCAR ANULACION |
| 273 | codTpArg=300 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS |
| 274 | codTpArg=301 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS NO CLUB MAPFRE |
| 275 | codTpArg=302 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS RCI |
| 276 | codTpArg=303 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS RCI NO CLB MAPFRE |
| 277 | codTpArg=304 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA |
| 278 | codTpArg=305 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS BANKIA NO CLB MAP |
| 279 | codTpArg=306 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS HOGAR |
| 280 | codTpArg=307 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS HOGAR NO CLUB |
| 281 | codTpArg=308 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA |
| 282 | codTpArg=309 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS H BANKIA NO CLB |
| 283 | codTpArg=310 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | DEFENSA DE CARTERA |
| 284 | codTpArg=311 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | DEFENSA DE CARTERA |
| 285 | codTpArg=312 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 10 TRÉBOLES CON |
| 286 | codTpArg=313 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 15 TRÉBOLES CON |
| 287 | codTpArg=314 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 20 TRÉBOLES CON |
| 288 | codTpArg=315 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 25 TRÉBOLES CON |
| 289 | codTpArg=316 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 30 TRÉBOLES CON |
| 290 | codTpArg=317 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 35 TRÉBOLES CON |
| 291 | codTpArg=318 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 40 TRÉBOLES CON |
| 292 | codTpArg=319 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 45 TRÉBOLES CON |
| 293 | codTpArg=320 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 50 TRÉBOLES CON |
| 294 | codTpArg=321 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 55 TRÉBOLES CON |
| 295 | codTpArg=322 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 60 TRÉBOLES CON |
| 296 | codTpArg=323 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 10 TRB NO CLUB MAPFRE |
| 297 | codTpArg=324 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 15 TRB NO CLUB MAPFRE |
| 298 | codTpArg=325 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 20 TRB NO CLUB MAPFRE |
| 299 | codTpArg=326 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 25 TRB NO CLUB MAPFRE |
| 300 | codTpArg=327 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 30 TRB NO CLUB MAPFRE |
| 301 | codTpArg=328 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 35 TRB NO CLUB MAPFRE |
| 302 | codTpArg=329 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 40 TRB NO CLUB MAPFRE |
| 303 | codTpArg=330 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 45 TRB NO CLUB MAPFRE |
| 304 | codTpArg=331 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 50 TRB NO CLUB MAPFRE |
| 305 | codTpArg=332 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 55 TRB NO CLUB MAPFRE |
| 306 | codTpArg=333 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 60 TRB NO CLUB MAPFRE |
| 307 | codTpArg=334 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 70 TRÉBOLES CON |
| 308 | codTpArg=335 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 80 TRÉBOLES CON |
| 309 | codTpArg=336 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 90 TRÉBOLES CON |
| 310 | codTpArg=337 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS 100 TRÉBOLES CON |
| 311 | codTpArg=338 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 70 TRB NO CLUB MAPFRE |
| 312 | codTpArg=339 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 80 TRB NO CLUB MAPFRE |
| 313 | codTpArg=340 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 90 TRB NO CLUB MAPFRE |
| 314 | codTpArg=341 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CON 100 TRB NO CLUB MAPFRE |
| 315 | codTpArg=342 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS CONCESIONARIOS |
| 316 | codTpArg=343 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ CONCES NO CLUB MAPFRE |
| 317 | codTpArg=344 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS VW |
| 318 | codTpArg=345 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=S | TU TE QUEDAS VW NO CLB MAPFRE |
| 319 | codTpArg=346 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | TARJETA BANKINTER |
| 320 | codTpArg=347 · idLineaNegocio=2 · idRamo=73 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=N · regateable=N | TARJETA BANKINTER |
| 321 | codTpArg=348 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | BALIZA INTELIGENTE |
| 322 | codTpArg=350 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | CAMBIO DE FORMA DE PAGO |
| 323 | codTpArg=351 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | CESIÓN DERE./REDUCCIÓN GARAN |
| 324 | codTpArg=352 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE PLATA |
| 325 | codTpArg=353 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE ORO |
| 326 | codTpArg=354 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | CLUB MAPFRE PLATINO |
| 327 | codTpArg=355 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | DERIVAR BUNKER RETENCIÓN |
| 328 | codTpArg=356 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | DESCUENTO POR RETENCIÓN |
| 329 | codTpArg=357 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | SIN DESCUENTO POR VINCULACIÓN |
| 330 | codTpArg=358 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | CON DESCUENTO POR VINCULACIÓN |
| 331 | codTpArg=359 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | INCREMENTO DE PRIMA |
| 332 | codTpArg=360 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | INCREMENTO DE PRIMA PLATINO |
| 333 | codTpArg=361 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | PAGO TARJETA BONIFICADO 3% |
| 334 | codTpArg=362 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | POTENCIAL PLAN DE PAGOS |
| 335 | codTpArg=363 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=S | PREMIO FIDELIDAD |
| 336 | codTpArg=364 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | REDUCCION DE COBERTURAS |
| 337 | codTpArg=365 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=S | SERVICIO VALOR AÑADIDO |
| 338 | codTpArg=366 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | SERVICIOS MAPFRE |
| 339 | codTpArg=367 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ VIDA CLUB MAPFRE |
| 340 | codTpArg=368 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=S | TTQ VIDA NO CLUB MAPFRE |
| 341 | codTpArg=369 · idLineaNegocio=3 · idRamo=101 · codCompaniaArg=3 · codEstado=N · mcaFinalizado=N · regateable=N | VENTAJAS DEL PRODUCTO |
| 344 | codTpArg=999 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=S · regateable=S | Prueba |
| 345 | codTpArg=999 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=N · mcaFinalizado=S · regateable=S | Prueba |
| 347 | codTpArg=370 · idLineaNegocio=1 · idRamo=200 · codCompaniaArg=41 · codEstado=S · mcaFinalizado=N · regateable=N | Bajada de Prima |

### Catálogo Valor Concepto: 101 filas

| ID | Códigos/valores de negocio | Descripción |
| --- | --- | --- |
| 1 | idnConceptoPca=3 · idnPca=0 · valorConcepto=10014717 · mcaInh=N · activo=true | 10014717 |
| 2 | idnConceptoPca=3 · idnPca=1 · valorConcepto=10014895 · mcaInh=N · activo=true | 10014895 |
| 3 | idnConceptoPca=3 · idnPca=2 · valorConcepto=10014952 · mcaInh=N · activo=true | 10014952 |
| 4 | idnConceptoPca=3 · idnPca=3 · valorConcepto=10016325 · mcaInh=N · activo=true | 10016325 |
| 5 | idnConceptoPca=3 · idnPca=4 · valorConcepto=10016396 · mcaInh=N · activo=true | 10016396 |
| 6 | idnConceptoPca=3 · idnPca=5 · valorConcepto=10020278 · mcaInh=N · activo=true | 10020278 |
| 7 | idnConceptoPca=3 · idnPca=6 · valorConcepto=10023995 · mcaInh=N · activo=true | 10023995 |
| 8 | idnConceptoPca=3 · idnPca=7 · valorConcepto=10025733 · mcaInh=N · activo=true | 10025733 |
| 9 | idnConceptoPca=3 · idnPca=8 · valorConcepto=10026420 · mcaInh=N · activo=true | 10026420 |
| 10 | idnConceptoPca=3 · idnPca=9 · valorConcepto=10029500 · mcaInh=N · activo=true | 10029500 |
| 11 | idnConceptoPca=3 · idnPca=10 · valorConcepto=10030235 · mcaInh=N · activo=true | 10030235 |
| 12 | idnConceptoPca=3 · idnPca=11 · valorConcepto=10030236 · mcaInh=N · activo=true | 10030236 |
| 13 | idnConceptoPca=3 · idnPca=12 · valorConcepto=10030739 · mcaInh=N · activo=true | 10030739 |
| 14 | idnConceptoPca=3 · idnPca=13 · valorConcepto=10018717 · mcaInh=N · activo=true | 10018717 |
| 15 | idnConceptoPca=3 · idnPca=14 · valorConcepto=10025665 · mcaInh=N · activo=true | 10025665 |
| 16 | idnConceptoPca=3 · idnPca=15 · valorConcepto=10029822 · mcaInh=N · activo=true | 10029822 |
| 17 | idnConceptoPca=4 · idnPca=16 · valorConcepto=10025081 · mcaInh=N · activo=true | 10025081 |
| 18 | idnConceptoPca=4 · idnPca=17 · valorConcepto=10026434 · mcaInh=N · activo=true | 10026434 |
| 19 | idnConceptoPca=4 · idnPca=18 · valorConcepto=10031034 · mcaInh=N · activo=true | 10031034 |
| 20 | idnConceptoPca=4 · idnPca=19 · valorConcepto=10024079 · mcaInh=N · activo=true | 10024079 |
| 21 | idnConceptoPca=4 · idnPca=20 · valorConcepto=35713 · mcaInh=N · activo=true | 35713 |
| 22 | idnConceptoPca=5 · idnPca=21 · valorConcepto=10034516 · mcaInh=N · activo=true | 10034516 |
| 23 | idnConceptoPca=5 · idnPca=22 · valorConcepto=10034514 · mcaInh=N · activo=true | 10034514 |
| 24 | idnConceptoPca=5 · idnPca=23 · valorConcepto=10035188 · mcaInh=N · activo=true | 10035188 |
| 25 | idnConceptoPca=5 · idnPca=24 · valorConcepto=10035189 · mcaInh=N · activo=true | 10035189 |
| 26 | idnConceptoPca=6 · idnPca=25 · valorConcepto=10036158 · mcaInh=N · activo=true | 10036158 |
| 27 | idnConceptoPca=6 · idnPca=26 · valorConcepto=10036269 · mcaInh=N · activo=true | 10036269 |
| 28 | idnConceptoPca=6 · idnPca=27 · valorConcepto=10036157 · mcaInh=N · activo=true | 10036157 |
| 29 | idnConceptoPca=6 · idnPca=28 · valorConcepto=10036268 · mcaInh=N · activo=true | 10036268 |
| 30 | idnConceptoPca=6 · idnPca=29 · valorConcepto=10037272 · mcaInh=N · activo=true | 10037272 |
| 31 | idnConceptoPca=7 · idnPca=30 · valorConcepto=10037271 · mcaInh=N · activo=true | 10037271 |
| 32 | idnConceptoPca=8 · idnPca=31 · valorConcepto=10037259 · mcaInh=N · activo=true | 10037259 |
| 33 | idnConceptoPca=9 · idnPca=32 · valorConcepto=10037120 · mcaInh=N · activo=true | 10037120 |
| 34 | idnConceptoPca=10 · idnPca=33 · valorConcepto=10009787 · mcaInh=N · activo=true | BBVA GENERAL |
| 35 | idnConceptoPca=11 · idnPca=34 · valorConcepto=10011745 · mcaInh=N · activo=true | RGA |
| 36 | idnConceptoPca=11 · idnPca=35 · valorConcepto=10011761 · mcaInh=N · activo=true | RGA MAGA |
| 37 | idnConceptoPca=11 · idnPca=36 · valorConcepto=10013401 · mcaInh=N · activo=true | RGA AGROPECUARIA |
| 38 | idnConceptoPca=11 · idnPca=37 · valorConcepto=10013403 · mcaInh=N · activo=true | RGA EMPL.-CAJAS RURALES |
| 39 | idnConceptoPca=11 · idnPca=38 · valorConcepto=1000172 · mcaInh=N · activo=true | UNICAJA CLIENTES |
| 40 | idnConceptoPca=11 · idnPca=39 · valorConcepto=10015526 · mcaInh=N · activo=true | UNICAJA EMPLEADOS |
| 41 | idnConceptoPca=11 · idnPca=40 · valorConcepto=10000165 · mcaInh=N · activo=true | CAJA CIRCULO |
| 42 | idnConceptoPca=11 · idnPca=41 · valorConcepto=10000198 · mcaInh=N · activo=true | CAJA CIRCULO |
| 43 | idnConceptoPca=11 · idnPca=42 · valorConcepto=10014373 · mcaInh=N · activo=true | CAJA ESPAÃ‘A DUERO OBSV |
| 44 | idnConceptoPca=11 · idnPca=43 · valorConcepto=10009787 · mcaInh=N · activo=true | BBVA GENERAL |
| 45 | idnConceptoPca=11 · idnPca=44 · valorConcepto=10025081 · mcaInh=N · activo=true | VAG FINANCIACION 1 AÃ‘O |
| 46 | idnConceptoPca=11 · idnPca=45 · valorConcepto=10026434 · mcaInh=N · activo=true | VAG CARTERA |
| 47 | idnConceptoPca=11 · idnPca=46 · valorConcepto=10031034 · mcaInh=N · activo=true | 10031034 |
| 48 | idnConceptoPca=11 · idnPca=47 · valorConcepto=10024079 · mcaInh=N · activo=true | VAG PLURIANUAL |
| 49 | idnConceptoPca=11 · idnPca=48 · valorConcepto=10035713 · mcaInh=N · activo=true | 10035713 |
| 50 | idnConceptoPca=11 · idnPca=49 · valorConcepto=10014717 · mcaInh=N · activo=true | RCI RENAULT FINANCIADO |
| 51 | idnConceptoPca=11 · idnPca=50 · valorConcepto=10014895 · mcaInh=N · activo=true | RCI RENAULT REGALADO |
| 52 | idnConceptoPca=11 · idnPca=51 · valorConcepto=10014952 · mcaInh=N · activo=true | RCI DACIA REGALADO |
| 53 | idnConceptoPca=11 · idnPca=52 · valorConcepto=10016325 · mcaInh=N · activo=true | RCI NISSAN REGALADO |
| 54 | idnConceptoPca=11 · idnPca=53 · valorConcepto=10016396 · mcaInh=N · activo=true | RCI CARTERA |
| 55 | idnConceptoPca=11 · idnPca=54 · valorConcepto=10020278 · mcaInh=N · activo=true | RCI DACIA FINANCIADO |
| 56 | idnConceptoPca=11 · idnPca=55 · valorConcepto=10023995 · mcaInh=N · activo=true | RCI NISSAN FINANCIADO |
| 57 | idnConceptoPca=11 · idnPca=56 · valorConcepto=10025733 · mcaInh=N · activo=true | RCI BOX EMPRESA RENAULT |
| 58 | idnConceptoPca=11 · idnPca=57 · valorConcepto=10026420 · mcaInh=N · activo=true | RCI BOX EMPRESA NISSAN |
| 59 | idnConceptoPca=11 · idnPca=58 · valorConcepto=10029500 · mcaInh=N · activo=true | 10029500 |
| 60 | idnConceptoPca=11 · idnPca=59 · valorConcepto=10030235 · mcaInh=N · activo=true | 10030235 |
| 61 | idnConceptoPca=11 · idnPca=60 · valorConcepto=10030236 · mcaInh=N · activo=true | 10030236 |
| 62 | idnConceptoPca=11 · idnPca=61 · valorConcepto=10030739 · mcaInh=N · activo=true | 10030739 |
| 63 | idnConceptoPca=11 · idnPca=62 · valorConcepto=10018717 · mcaInh=N · activo=true | RCI PLURIANUAL FINANCIADO |
| 64 | idnConceptoPca=11 · idnPca=63 · valorConcepto=10025665 · mcaInh=N · activo=true | RCI PLURIANUAL REGALADO |
| 65 | idnConceptoPca=11 · idnPca=64 · valorConcepto=10029822 · mcaInh=N · activo=true | 10029822 |
| 66 | idnConceptoPca=11 · idnPca=65 · valorConcepto=10026380 · mcaInh=N · activo=true | IBERICAR EMPLEADOS |
| 67 | idnConceptoPca=11 · idnPca=66 · valorConcepto=10000035 · mcaInh=N · activo=true | CORREDURIA CORTE INGLES |
| 68 | idnConceptoPca=11 · idnPca=67 · valorConcepto=10007608 · mcaInh=N · activo=true | EMPLEADOS CORTE INGLES |
| 69 | idnConceptoPca=11 · idnPca=68 · valorConcepto=10007609 · mcaInh=N · activo=true | EMPL. CORTE INGLES C/BONO |
| 70 | idnConceptoPca=11 · idnPca=69 · valorConcepto=10007611 · mcaInh=N · activo=true | CORTE INGLES CAMP. COMERC. |
| 71 | idnConceptoPca=11 · idnPca=70 · valorConcepto=10008673 · mcaInh=N · activo=true | CORTE INGLES CAMP. COMERC. |
| 72 | idnConceptoPca=11 · idnPca=71 · valorConcepto=10008674 · mcaInh=N · activo=true | EMPL. CORTE INGLES C/BONO |
| 73 | idnConceptoPca=11 · idnPca=72 · valorConcepto=10008675 · mcaInh=N · activo=true | EMPLEADOS CORTE INGLES |
| 74 | idnConceptoPca=11 · idnPca=73 · valorConcepto=10013693 · mcaInh=N · activo=true | EL CORTE INGLES |
| 75 | idnConceptoPca=11 · idnPca=74 · valorConcepto=10013694 · mcaInh=N · activo=true | EL CORTE INGLES |
| 76 | idnConceptoPca=12 · idnPca=75 · valorConcepto=0000001 · mcaInh=N · activo=true | Gama producto |
| 77 | idnConceptoPca=13 · idnPca=0 · valorConcepto=001 · mcaInh=N · activo=true | Detector |
| 78 | idnConceptoPca=13 · idnPca=1 · valorConcepto=007 · mcaInh=N · activo=true | PÃ³liza ecolÃ³gica |
| 79 | idnConceptoPca=14 · idnPca=78 · valorConcepto=20 · mcaInh=N · activo=true | Tipo acuerdo |
| 80 | idnConceptoPca=14 · idnPca=79 · valorConcepto=33 · mcaInh=N · activo=true | Tipo acuerdo |
| 81 | idnConceptoPca=14 · idnPca=80 · valorConcepto=35 · mcaInh=N · activo=true | Tipo acuerdo |
| 82 | idnConceptoPca=CAMP · idnPca=0 · valorConcepto=TTQAUTOS · mcaInh=N · activo=true | Tú Te Quedas Autos |
| 83 | idnConceptoPca=CAMP · idnPca=1 · valorConcepto=TTQHOGAR · mcaInh=N · activo=true | Tú Te Quedas Hogar |
| 84 | idnConceptoPca=CAMP · idnPca=2 · valorConcepto=PAGOTARJ · mcaInh=N · activo=true | Pago Tarjeta Bonificado |
| 85 | idnConceptoPca=CAMP · idnPca=3 · valorConcepto=TTQAUTORCI · mcaInh=N · activo=true | Tú Te Quedas Autos RCI |
| 86 | idnConceptoPca=CAMP · idnPca=4 · valorConcepto=TTQBANKIA · mcaInh=N · activo=true | Tú Te Quedas Bankia |
| 87 | idnConceptoPca=CAMP · idnPca=5 · valorConcepto=TTQHOGBNK · mcaInh=N · activo=true | TTQ Hogar Bankia |
| 88 | idnConceptoPca=CAMP · idnPca=6 · valorConcepto=PREMAN · mcaInh=N · activo=true | Regalo de Permanencia |
| 89 | idnConceptoPca=CAMP · idnPca=7 · valorConcepto=PREMFIDE · mcaInh=N · activo=true | Premio fidelidad |
| 90 | idnConceptoPca=CAMP · idnPca=8 · valorConcepto=GRACIASMAS · mcaInh=N · activo=true | Gracias madrid |
| 91 | idnConceptoPca=CAMP · idnPca=9 · valorConcepto=RETOS · mcaInh=N · activo=true | Tréboles del servicio RETOS |
| 92 | idnConceptoPca=CAMP · idnPca=10 · valorConcepto=DEFCART · mcaInh=N · activo=true | Defensa de Cartera |
| 93 | idnConceptoPca=CAMP · idnPca=11 · valorConcepto=TTQAUTOCON · mcaInh=N · activo=true | Tú Te Quedas Concesionarios |
| 94 | idnConceptoPca=CAMP · idnPca=12 · valorConcepto=TTQAUTOSVW · mcaInh=N · activo=true | TTQ de Volkswagen |
| 95 | idnConceptoPca=CAMP · idnPca=13 · valorConcepto=TTQVIDA · mcaInh=N · activo=true | Tú te Quedas Vida |
| 96 | idnConceptoPca=CAMP · idnPca=14 · valorConcepto=DESRET · mcaInh=N · activo=true | Descuento retención de vida |
| 97 | idnConceptoPca=CAMP · idnPca=15 · valorConcepto=BAJAPRIM · mcaInh=N · activo=true | Bajada de Prima |
| 98 | idnConceptoPca=URL · idnPca=0 · mcaInh=N · activo=true | Gesvida |
| 99 | idnConceptoPca=URL · idnPca=1 · mcaInh=N · activo=true | Club Mapfre |
| 100 | idnConceptoPca=URL · idnPca=2 · mcaInh=N · activo=true | Aplicación Club Mapfre |
