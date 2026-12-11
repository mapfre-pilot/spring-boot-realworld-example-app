# Cierre negativo Vida: enlace a Gesvida y finalización

## Alcance

Appian TEST, sólo objetos SCA2. En Contra Anulación Vida, la respuesta `MECANIZAR` ya se convertía en `REDIRECCION_VIDA`, pero `SCA2 CMD Decidir` terminaba tras guardar `PDTE_REDIRECCION_VIDA`. Se cerraba la gestión, no la solicitud; la solicitud podía entrar después en el barrido nocturno.

La referencia es el camino `Decidir Mecanizar → REDIRECCION VIDA → Finalizar Solicitud` de `SCA Alta Solicitud Anulacion Particionado` v26. Gesvida es un enlace voluntario y el cierre se inicia sin pulsarlo, tras una espera de un minuto. La finalización SOAP remite la solicitud y el perfil de usuario; no envía el código de cierre negativo ni anula la póliza.

## Objetos publicados

| Objeto | UUID | Versión anterior → publicada |
|---|---|---|
| `SCA2 CMD Decidir` | `0000f06f-0eab-8000-6595-7f0000014e7a` | 33.0 → 40.0 |
| `SCA2 CMD Finalizar` | `0000f06f-1309-8000-65b3-7f0000014e7a` | 26.0 → 28.0 |
| `SCA2_DetalleTareas` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20055554` | 49 → 51 |
| `SCA2_RedirigirGesvida` | `_a-0000f0bf-3e32-8000-9d57-011c48011c48_5857997` | Nueva, v1 |

Los cuatro están en **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`). Antes de editar se copiaron las cuatro versiones vigentes candidatas a cambio y los tres borradores. No había cambios funcionales pendientes en esos borradores. `SCA2 CMD MarcarErrorRelanzado` v39.0 no se modificó: al relanzar, `Finalizar` recupera el estado de destino desde la marca de la rama.

## Comportamiento

- `Decidir` registra `PDTE_REDIRECCION_VIDA` y `procesoActivo = REDIRECCION_VIDA`. La transición usa una clave estable por solicitud, protegida por la restricción UNIQUE existente. La ruta 14 → 206 → 207 espera un minuto y llama a `Finalizar`.
- `DetalleTareas` distingue la rama en curso por su marca y la finalizada por su transición. `SCA2_RedirigirGesvida` sustituye `*poliza*` en `SCA2_TXT_LINK_GESVIDA` sin convertir la póliza en número. Si falla el cierre, muestra que no se ha podido confirmar en CORE.
- `Finalizar` consulta CORE antes de enviar el SOAP de cierre para esta rama. Si CORE ya devuelve `4`, continúa a la finalización local sin repetir el SOAP; si devuelve `1` o `2`, sigue el cierre existente. Si no se puede confirmar un estado aplicable, registra un error. El destino local es `FINALIZADA_NEG_CONTRA` («Solicitud Finalizada sin anular»); la bandeja sigue priorizando CORE.
- No se modifican las reglas del batch, SCA, SCAC ni CORE. `REDIRECCION_VIDA` no figura entre los procesos activos elegibles para caducidad, y el cierre local limpia la marca. No se regularizan históricos.

## Verificación en TEST

- Comparación de los modelos publicados: 23 nodos preexistentes de `Decidir` idénticos, y condiciones, destino por defecto y aristas de las demás ramas del nodo 14 sin cambios. Se comprobó la arista física a 206, el temporizador y el subproceso en la **versión publicada**.
- `testInterface` de `SCA2_RedirigirGesvida`: sin error y `stNumPoliza=0001234567`. Vista de Designer con esa póliza sintética: enlace correcto; captura fuera del repositorio en `~/sca2-gesvida.png`. No se abrió Gesvida. `testInterface` de `DetalleTareas` v51: la vista sin acción abierta se evaluó sin errores.
- `testRule`: la clave de la rama para el histórico `15789516` es `SCA2 CMD Decidir REDIRECCION_VIDA|15789516|0`. `SCA2_consultarDetalleSolicitud` devuelve `codEstSolicitud = 4`, `codLineaNegocio = 3` en ese histórico **tras el batch previo**, y estado `3` en el control positivo `15789517`. No son ejecuciones del nuevo flujo.
- **Pendiente de una solicitud o póliza Vida autorizada:** ejecutar Contra Anulación negativa + `MECANIZAR`, comprobar la pantalla en la aplicación, el cierre sin abrir Gesvida, un único envío a CORE, estado `4` / `FINALIZADA_NEG_CONTRA` y etiqueta en bandeja. Antes del ensayo hay que comprobar reglas, API de clientes y CORE. No se dio de alta ninguna solicitud ni se gastó ninguna póliza en esta verificación.
