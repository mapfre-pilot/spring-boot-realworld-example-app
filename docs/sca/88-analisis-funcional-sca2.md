# Análisis funcional de la aplicación SCA2

**Alcance:** comportamiento de SCA2 en Appian TEST, con documentación de referencia hasta el 28 de noviembre de 2026 y contraste selectivo de solo lectura el 1 de diciembre. No acredita un despliegue en producción ni describe cambios propuestos.

## Introducción: qué es SCA2 y cómo convive con SCA

SCA2 es la nueva versión del Sistema Comercial de Anulaciones. Permite registrar una petición de anulación, intentar que el cliente conserve la póliza, resolver los requisitos administrativos y, si procede, autorizar y ejecutar la anulación. Se puede consultar el historial de la solicitud aunque ya no esté en tramitación.

En TEST, el **sitio propio de SCA2** permite buscar y tramitar solicitudes según los permisos de cada usuario. Con el **piloto activo**, los miembros de **SCA2 Piloto** también ven el buscador SCA2 al entrar manualmente desde los dos sitios de SCA. El listado del piloto distingue las solicitudes acreditadas de SCA y SCA2 y abre cada una en su detalle correspondiente; no convierte solicitudes de SCA en SCA2. Si no se puede acreditar el origen de una fila, no se da por hecho que sea SCA. La entrada externa de la Decisora no forma parte del piloto.

| Perfil o grupo | Papel habitual |
| --- | --- |
| Oficina / Red MAPFRE | Alta si tiene permiso y gestión de nivel 1 dentro de la oficina o ámbito asignado. Consulta las tareas de SI24, pero no las retoma. |
| SI24 / Expertos | Alta si tiene permiso, con las causas disponibles para su perfil. Gestiona las tareas de nivel 2 asignadas a su colectivo; las de nivel 1 son de consulta. |
| CCC / CCR | Tramita dentro de su ámbito. En la decisión inicial se considera por defecto que el cliente insiste en anular. |
| SCA2 Piloto | Habilita el recorrido piloto en la entrada manual cuando el interruptor está activo. No sustituye los permisos de tramitación. |
| SCA2 Administradores y SCA2 Alertas | Los administradores mantienen la aplicación y gestionan errores; el grupo de alertas recibe avisos operativos. |

## Mapa de estados de la solicitud

El estado general, el resultado de cada gestión y la etiqueta del buscador no son lo mismo. Por ejemplo, una mecanización incompleta por falta de respuesta de NSE puede mostrarse como **Pendiente de Autorización** en el listado, sin que eso confirme que exista una autorización concedida.

| Situación | Transición posible |
| --- | --- |
| Alta registrada → decisión en curso | El motor indica acción y nivel, pide un cambio de nivel o da por terminada la tramitación. Si falla, puede quedar un error de decisión sin abrir una tarea nueva. |
| Pendiente de acción → en gestión o pospuesta | El gestor retoma la tarea activa si tiene permiso. Al finalizar, según el resultado se cierra la solicitud o se vuelve a pedir una decisión. Posponer no finaliza la solicitud. |
| Contraanulación positiva | El cliente conserva la póliza; la solicitud puede verse como **Finalizado Contra Anulación Positiva**. |
| Contraanulación negativa o acción administrativa completada | Nueva decisión: mecanizar, cambiar de nivel, abrir otra acción o finalizar según el caso. Una CA negativa no equivale a una anulación realizada. |
| Pendiente de mecanización → mecanización enviada o pendiente de autorización | Puede quedar en espera de Emisión, ANL o NSE. Tras el resultado se puede finalizar o pasar a otra gestión, incluso una contraanulación de nivel 2 después de anular la póliza. |
| Cierre | El buscador distingue, entre otros, **Finalizada. Anulación realizada**, **Solicitud Finalizada sin anular**, **Solicitud Finalizada. Rechazada anulación**, **Cancelada**, **Solicitud Caducada** y **Anulada Caducada**. |

**Caducidad común.** Para contraanulación, acciones administrativas, autorización y mecanización pendientes, el plazo general al entrar en la acción acaba a las 23:59:59 de ese día (hora peninsular). Un aplazamiento válido lo lleva al final del séptimo día natural posterior. Un vencimiento anterior de la póliza puede acortar ese plazo. El dietario y la fecha de la tarea que se muestra en pantalla no son necesariamente esa fecha de corte. En TEST, el barrido diario de las 01:00 intenta cerrar en CORE las solicitudes elegibles vencidas y registrar el cierre en SCA2. No selecciona las ya cerradas ni la espera de ANL; si CORE no confirma el cierre, se trata como error, no como caducidad completada.

## 1. Decisora

**Objetivo y alcance.** Determinar qué acción corresponde y a qué nivel. En SCA2 esta decisión es parte de la tramitación y no una pantalla de entrada separada. No debe confundirse con la **Decisora externa de SCA**, que conserva su recorrido desde los portales.

**Usuarios y entrada.** El tramitador inicia el alta o acaba una gestión; no selecciona manualmente el itinerario. El motor también interviene tras la mecanización cuando corresponde.

1. SCA2 reúne el contexto de la póliza, la causa y catalogación, el canal, el perfil y el ámbito del gestor y el resultado anterior, si lo hay.
2. El **motor corporativo de reglas** devuelve la siguiente acción, el nivel y, cuando corresponde, el grupo. Oficina y SI24 solo pueden gestionar las tareas autorizadas para su nivel y ámbito.
3. SCA2 abre la tarea de contraanulación, acción administrativa, autorización o mecanización; o registra un cambio de nivel o un fin de proceso. Al cambiar de nivel puede crearse una gestión en **SGC** y avisarse a SI24 por **DUE**.
4. Si hay una acción siguiente disponible para el usuario, se continúa desde la misma solicitud; si queda asignada a otro grupo, su detalle se puede consultar según los permisos.

**Avisos, estados y excepciones.** Mientras se resuelve la decisión se muestra un aviso de espera. Si la consulta falla, SCA2 realiza hasta tres intentos en total y registra el error si no obtiene una decisión válida. El administrador puede relanzar un error de decisión pendiente mientras la solicitud siga en ese punto; si ya hay una acción abierta, no debe generar otra. El plazo del mapa se aplica al abrir la acción resultante.

## 2. Alta

**Objetivo, usuarios y entrada.** Registrar una solicitud desde el **Buscador**, por póliza, cliente o NIF. En el sitio propio pueden abrir un alta los miembros de SCA2 Piloto o SCA2 Administradores autorizados; desde el buscador integrado en SCA se requiere pertenecer al piloto y tenerlo activo.

1. Buscar la póliza y revisar la cabecera y **Otras solicitudes**. Si ya hay una solicitud abierta en CORE, se ofrece **VER SOLICITUD** en lugar de dar de alta otra.
2. Elegir motivo, detalle y causa (listas dependientes entre sí); revisar catalogación y fecha de anulación; completar canal, medio de comunicación, contacto y observaciones según el caso.
3. Pulsar **GUARDAR** y atender los avisos de póliza y de fecha. Se comprueban, entre otros, efecto, vencimiento, antigüedad e impagos. Una póliza vencida o anulada no es, por sí sola, un bloqueo de acceso al formulario. MásMóvil no admite alta. En Vida Riesgo hay un formulario específico, con datos y motivos del ramo.
4. En wAutemis se realiza la simulación prevista y, si aplica, se identifica la reserva de prima. Una operación pendiente bloquea la tramitación (M201); un error de consulta de situación (M206) permite continuar.
5. Confirmar. Si **CORE** admite el alta, SCA2 registra el número y envía la solicitud al motor de reglas. Si la decisión se demora, no hay que volver a guardar: se mantiene el aviso de espera. Al quedar lista, **ACEPTAR** lleva a la gestión; si ya hay una solicitud en curso, se ofrece consultar su detalle.

**Integraciones, estados y excepciones.** CORE aporta póliza, solicitudes, usuario y catálogos; **Emisión** aporta datos y simulación; el motor elige la primera acción. SI24 solo ve las combinaciones de motivo, detalle y causa que puede tramitar. Un fallo de alta va a la bandeja de errores; si falla la decisión después de registrar el alta, no se debe crear otra solicitud. La caducidad aplicable al acto pendiente se explica en el mapa. No se repitió un alta de Vida de extremo a extremo para este documento.

## 3. Contra anular (contraanulación)

**Objetivo, usuarios y entrada.** Intentar retener al cliente. El gestor de Oficina/Red o SI24, según nivel y asignación, entra desde la acción que abre el motor o mediante **RETOMAR** en la tarjeta autorizada.

1. Revisar la póliza, los datos del cliente, la oficina y los argumentos del nivel. Según la póliza pueden aparecer ofertas, tréboles, Retos, servicios de valor añadido o descuentos.
2. Registrar los resultados del argumentario. **POSITIVO** admite un solo argumento y no se habilita si ya hay otro positivo; **NEGATIVO** permite seleccionar varios pendientes del nivel actual. Para incluir opcionales deben cubrirse los obligatorios pendientes; si se eligen solo obligatorios se pueden registrar negativos sin incluir opcionales. No se vuelven a ejecutar las filas ya resueltas.
3. Completar la catalogación, compañía contraria, observaciones y documentación si aplican. Consultar el adjunto con el icono del ojo; usar **IMPRIMIR** para la plantilla cuando corresponda. La carta se imprime una sola vez por solicitud y se puede consultar la gestión de impresión. Con el DNI obligatorio activo, se añade el DNI solo en la vía que exige carta.
4. **FINALIZAR**: en positivo se conserva la póliza y se cierra la solicitud. En negativo se atienden los avisos que apliquen (por ejemplo, corredor, cliente ilocalizable o canal telemático) y decide de nuevo el motor; puede pasar a mecanización o, si corresponde, a SI24. **CANCELAR**, cuando está disponible, cierra como cancelada.
5. **POSPONER** conserva el dietario y la oficina elegida, además de la catalogación informada. Al retomar se recuperan los datos guardados y se mantiene el control de grupo y nivel. Se aplica la caducidad común.

**Integraciones y excepciones.** El argumentario y las ofertas se consultan a través de los servicios corporativos; CORE confirma cada negativo por separado y **Documentum** conserva la documentación aceptada. Si falla un negativo, se mantienen los ya confirmados y quedan para reintento los fallidos u omitidos; si falla un obligatorio, no se intentan sus opcionales dependientes. No se presenta una pregunta general de insistencia al cliente para decidir el canal.

## 4. Acciones administrativas

**Objetivo, usuarios y entrada.** Acreditar causas como la baja o venta del vehículo, duplicidad o fallecimiento. Actúa el gestor del grupo y nivel asignado, desde la tarea abierta por el motor o desde **RETOMAR**. En esta acción puede retomar un miembro del grupo autorizado, no solo el gestor inicial.

1. Revisar causa, catalogación y compañía contraria; informar los datos específicos que aparezcan, como la **fecha de disponibilidad del vehículo**.
2. Adjuntar los justificantes exigidos por la causa y comprobarlos con el icono del ojo. Los campos de alta y sustitución admiten PDF y las imágenes autorizadas (PNG, TIFF, JPG, JPEG), hasta **50 MB por archivo**. Si se exige DNI, debe acompañar al otro justificante; con el parámetro desactivado en TEST, un justificante admitido puede bastar sin DNI.
3. Distinguir **compraventa sin traspaso** del documento con traspaso: el primero acredita la documentación requerida en el supuesto correspondiente; con el segundo, si falta la documentación requerida, se avisa de que la póliza se anulará a vencimiento. Una fecha de disponibilidad posterior al vencimiento genera el aviso correspondiente; no debe mostrarse ese aviso solo por informar una fecha anterior o igual.
4. **FINALIZAR** registra la gestión y vuelve a consultar el motor, normalmente para mecanizar; **POSPONER** deja la acción pendiente y guarda el contexto para retomarla. Se aplica la caducidad común.

**Integraciones y excepciones.** CORE aporta la catalogación y recibe la gestión; Documentum conserva los adjuntos que correspondan. La compraventa **sin traspaso** se puede ver desde el detalle de SCA2 aunque CORE no la admita para esa acción. Si no se obtiene una referencia válida del gestor documental, se muestra un error y no se da por completada la acción: se puede corregir el adjunto y reintentar. La comprobación publicada de la visibilidad no cubrió un cierre nuevo completo con un perfil funcional.

## 5. Anulación Fuera de Norma y mecanizar

**Objetivo, usuarios y entrada.** Resolver la autorización de una excepción y ejecutar, si procede, la anulación efectiva. Actúan los gestores autorizados por el nivel, el grupo y la oficina. Se entra a la acción indicada por el motor o desde su tarjeta de detalle; Emisión también puede dejar la operación pendiente de autorización tras intentar mecanizar.

### Anulación Fuera de Norma

1. Revisar los datos de la anulación, la documentación y la oficina. Si hay varias oficinas, seleccionar la que corresponda; si no se obtiene ninguna, aparece **«No se han podido obtener oficinas»** y no se puede finalizar.
2. Confirmar la resolución disponible: aceptar, rechazar, cancelar o posponer. Con el DNI obligatorio activo, se añade al requisito de documentación entregada; no se suprimen las vías previstas de no entrega.
3. CORE registra el resultado. Si se autoriza, continúa la mecanización; si se rechaza, se muestra **Autorización Rechazada** y la póliza no se anula por esa autorización. La solicitud aún puede pasar por otra gestión si el motor así lo decide. Si se cancela, se muestra el resultado efectivo de CORE; si se pospone, queda pendiente y se aplica el plazo del mapa.

### Mecanizar

1. Revisar fecha y causa de anulación, catalogación y, si aplica, importe y reserva de prima. La acción **ANULAR PÓLIZA** solicita a **Emisión** la ejecución y registra la gestión en CORE; la confirmación de pantalla no implica por sí sola que la póliza ya esté anulada.
2. Si una contraanulación desemboca en mecanizar y hay contacto **VERTI** o **VENCIMIENTO** con el interruptor correspondiente activo, puede aparecer antes la pantalla **Verti / Vencimiento**, con **CONTINUAR**. No es una autorización ni se presenta para acciones administrativas. Cuando procede la inducción, el componente corporativo de contacto se abre en el recorrido de mecanización; la decisión de anular no depende del resultado comercial de ese componente.
3. Si wAutemis queda pendiente de aceptar, **ANL** coordina la resolución con **Central, NEW y SGO**. SCA2 espera la respuesta y la conclusión del ciclo completo; si persisten errores 24 horas después de la respuesta, la gestión termina con error. Si falta respuesta de **NSE**, la mecanización puede quedar incompleta. El proceso periódico propio de NSE está desactivado en TEST.
4. Con el resultado, se actualiza CORE y se cierra la gestión en **SGC** si existe. El motor puede abrir otra acción, por ejemplo una contraanulación de nivel 2. En ese caso puede verse **Póliza Anulada. Solicitud Pendiente Nivel 2**. Se aplica la caducidad común a la mecanización pendiente, no a la espera de ANL.

## 6. Funcionalidades de mantenimiento

**Objetivo, usuarios y entrada.** Los administradores de SCA2 acceden a **Gestiones de mantenimiento** y **Errores** según permisos. En los sitios de SCA las pestañas piloto de SCA2 requieren, además de permisos de administrador, pertenecer al piloto y tenerlo activo.

| Funcionalidad | Cómo se usa y qué controla |
| --- | --- |
| Conceptos y clases, argumentos, aplicaciones, compañías contrarias y catálogos | Abrir el apartado, buscar el elemento y gestionar sus datos según las opciones disponibles. Los catálogos alimentan formularios y argumentarios. El documento de un argumento admite PDF de hasta 50 MB. |
| Variables de la aplicación | Elegir una variable, informar un valor válido y guardar. Incluye el DNI obligatorio y las URL de navegación del entorno. Se comprueba el formato, no que el destino responda. Los destinos de integración no se editan desde esta pantalla. |
| Cuadro de Mando y Cuadro de Gestión | Consultar y filtrar información de operación y cierres. El Cuadro de Gestión es de consulta; no permite modificar argumentos ejecutados ni repartir o retirar tréboles desde el cuadro. No reconstruye los indicadores anteriores a su recogida. |
| Seguimiento de procesos periódicos | Consultar el resumen de procesos automáticos, entre ellos el barrido de caducidad. Un error operativo se escala o se trata en la bandeja; no se debe confundir un intento con un cierre confirmado en CORE. |
| Pendientes de autorizar (wAutemis) | Consultar el detalle y resolver un caso pendiente si corresponde. **AUTORIZAR** y **RECHAZAR** envían la respuesta a ANL por el recorrido de pruebas previsto; **CANCELAR** cierra por CORE y no equivale a una respuesta de ANL. Se pide confirmación. |
| Bandeja de errores | Filtrar, revisar el detalle y **RELANZAR** si la solicitud sigue en el punto de fallo, o **DESCARTAR** cuando corresponde. Un relanzamiento correcto puede resolver el error; descartarlo no anula ni corrige la póliza. Los errores reiterados pueden quedar bloqueados; la selección en bloque se limita a errores pendientes, con un máximo de 50 y un lote simultáneo. |

**Avisos, estados y excepciones.** Los fallos de las operaciones periódicas o de tramitación pueden llegar a **SCA2 Alertas** y a la bandeja según la operación. En mantenimiento no hay un plazo general de caducidad propio: una solicitud que se abra desde allí mantiene el plazo y los estados de su gestión. Los parámetros son del entorno; que una opción esté visible en TEST no acredita su disponibilidad en producción.

## Glosario

| Término | Significado funcional |
| --- | --- |
| Acción / nivel | Gestión pendiente y ámbito que puede realizarla (por ejemplo, oficina en nivel 1 o SI24 en nivel 2). |
| CORE / PCA | Entorno corporativo que identifica pólizas y solicitudes y registra las gestiones y sus resultados. |
| Emisión, wAutemis, NEW y NSE | Servicios o circuitos que informan sobre la póliza, simulan o ejecutan la anulación, según su origen. |
| ANL / SGO | Circuito que coordina autorizaciones y desbloqueos de anulación; SGO participa en la resolución. |
| SGC / DUE | Gestión comercial y canal corporativo de avisos, respectivamente. |
| NUUMA | Identificador usado para situar al gestor en la estructura comercial. |
| Documentum / SGD | Gestor documental corporativo, distinto del visor que usa el gestor en SCA2. |
| Dietario | Fecha de seguimiento al posponer una gestión; no debe confundirse con el corte de caducidad. |
| PRRA / reserva de prima | Circuito de reserva de prima que puede afectar a la simulación o a la mecanización. |
| Tréboles / regateable | Tréboles son puntos de fidelización; «regateable» es una característica del tipo de argumento, no un sinónimo de tréboles. |
| Mecanizar | Solicitar y registrar la ejecución efectiva de la anulación en el sistema de Emisión. |

## Alcance de la comprobación y fuentes

- Se distinguió el recorrido externo de Decisora (SCA) del buscador manual del piloto (SCA2). En lectura de TEST se contrastaron el piloto activo, el DNI obligatorio desactivado, el proceso periódico de NSE desactivado, la variante de Alta para Vida Riesgo y las opciones publicadas de mantenimiento.
- La visión anterior describía caducidad por nivel y no incluía la visibilidad propia de la compraventa sin traspaso. Se usaron las correcciones posteriores: caducidad por acción, seguimiento nocturno y consulta del adjunto en SCA2. El barrido documentado del 28/11 cerró **197** solicitudes y dejó **26** errores de CORE; no garantiza éxito de todos los cierres.
- No se hizo un alta nueva, no se confirmó una anulación y no se ejecutaron operaciones de negocio para este documento. Quedan sin confirmar el alta completa de Vida en TEST, el circuito específico de vencimiento comercial a un año y el resultado extremo a extremo de un nuevo cierre con compraventa sin traspaso y permisos de negocio. No se describen como comportamientos garantizados ni se extrapolan a producción.
- Referencias internas: visión y guía funcional (01 y 36); decisiones del analista y navegación (43, 49, 56); convivencia (80 y 82); relanzamiento y gestión (70, 75, 77 y 79); caducidad (72 y 81); argumentario, documentación y parámetros (76, 81 y 83–87).
