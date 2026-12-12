# SCA2 — Unificar la caché de cabecera por póliza

**Estado:** diagnóstico de solo lectura en TEST. No se publicó el cambio porque unificar directamente las filas puede cambiar los datos mostrados.

## Por qué hay más de una fila

La pantalla de alta consulta la cabecera antes de que haya solicitud y usa la clave `POL-<número de póliza>`. El detalle y el proceso de alta usan el identificador de la solicitud. Se actualiza o inserta por esa clave, no por número de póliza: ambas filas pueden estar vigentes a la vez, y una póliza con varias solicitudes puede tener más de dos. El índice único existente corresponde al identificador de solicitud.

En la muestra de TEST, 63 de 577 pólizas analizadas tenían más de una fila: 54 tenían dos y 9 tenían entre tres y cinco. Una prueba de solo lectura del helper de búsqueda confirmó que ambas claves de una misma póliza devolvían IDs físicos distintos y ninguna tenía sobrantes para su propia clave.

## Por qué no basta con conservar la fila más reciente

La tabla también se consulta por solicitud para mostrar datos y trasladarlos al histórico. Eliminar la fila de una solicitud puede dejar sin datos su cabecera. Además, algunas filas de una misma póliza difieren en campos como tipo de productor o carterización. La carterización usa el contexto del gestor y la renovación obtiene la clave de cliente para «Otras solicitudes» de fuentes distintas en alta y detalle.

## Propuesta y comprobaciones para continuar

Separar la caché compartida de los datos propios de cada solicitud. La caché nueva tendría una clave única por número de póliza textual, conservando ceros iniciales. Antes de migrar, comprobar qué campos se pueden compartir sin cambiar la cabecera y cómo preservar los dependientes del contexto. Mantener el vencimiento a las 05:00 de Madrid del día siguiente y la consulta de «Otras solicitudes» en vivo. Un fallo o una invalidación de caché seguirá pudiendo requerir una carga en vivo.

El nuevo esquema y la migración deben gestionarse con Liquibase y rollback, sin eliminar los datos por solicitud. El corte debe contemplar en conjunto el lector, la renovación, la invalidación, los procesos de alta, reintento y refresco, y el archivo histórico. Para verificarlo, comparar alta y detalle antes y después con pólizas ya cacheadas, comprobar que se mantiene la cabecera para distintos contextos, verificar la invalidación y el archivo y confirmar una única fila en la nueva caché incluso con escrituras concurrentes.
