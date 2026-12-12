# SCA2 — Unificar la caché de cabecera por póliza

**Estado:** se eligió reutilizar la fila del alta al crear la solicitud, sin añadir una tabla. No se publicó en TEST: la promoción debe impedir que una escritura concurrente vuelva a asignar una fila que ya pertenece a una solicitud.

## Por qué hay más de una fila

La pantalla de alta consulta la cabecera antes de que haya solicitud y usa la clave `POL-<número de póliza>`. El detalle y el proceso de alta usan el identificador de la solicitud. Se actualiza o inserta por esa clave, no por número de póliza: ambas filas pueden estar vigentes a la vez, y una póliza con varias solicitudes puede tener más de dos. El índice único existente corresponde al identificador de solicitud.

En la muestra de TEST, 63 de 577 pólizas analizadas tenían más de una fila: 54 tenían dos y 9 tenían entre tres y cinco. Una prueba de solo lectura del helper de búsqueda confirmó que ambas claves de una misma póliza devolvían IDs físicos distintos y ninguna tenía sobrantes para su propia clave.

## Por qué no basta con conservar la fila más reciente

La tabla también se consulta por solicitud para mostrar datos y trasladarlos al histórico. Eliminar la fila de una solicitud puede dejar sin datos su cabecera. Además, algunas filas de una misma póliza difieren en campos como tipo de productor o carterización. La carterización usa el contexto del gestor y la renovación obtiene la clave de cliente para «Otras solicitudes» de fuentes distintas en alta y detalle.

## Diseño elegido y condición para publicarlo

Cuando ya exista la fila de la solicitud, actualizarla. Si no existe, reutilizar el ID físico de la fila `POL-<póliza>` y asignarle el ID definitivo **solo si la fila sigue teniendo la clave provisional en el instante de la escritura**. Mantener el payload de detalle y su vencimiento a las 05:00 de Madrid del día siguiente. No reasignar nunca una fila con un ID de otra solicitud.

El nodo «Write Datos» identifica la fila antes de escribir por su ID físico. Ese nodo no permite exigir que la clave anterior aún sea `POL-<póliza>`. Si dos caminos retienen el mismo ID físico, el segundo puede sobrescribir la clave del primero sin infringir el índice único de solicitud. Esto incluye una renovación del alta iniciada antes de la promoción. Coordinar la promoción y la escritura provisional mediante una operación atómica, gestionada por Liquibase con rollback, sin cambiar de tabla.

Para altas posteriores, no crear una fila provisional si ya existe una fila de solicitud de esa póliza. Si reutilizar su cabecera cambia datos dependientes del contexto, cargar en vivo sin escribir. La garantía de una fila se aplica a la transición del alta provisional a la primera solicitud, no a casos con varias solicitudes reales que deban conservar sus datos.

Antes de empaquetar, comprobar con una póliza ya cacheada que permanece el mismo ID físico y solo cambia su clave, que alta y detalle muestran los datos correctos y que repetir o solapar una renovación con la promoción no revierte la clave. También comprobar que una segunda solicitud real conserva la fila de la primera.
