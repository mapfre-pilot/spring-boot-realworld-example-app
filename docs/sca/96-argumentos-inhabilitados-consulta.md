# 96 · Contra anulación: la consulta de la solicitud muestra argumentos que no se mostraron

> Origen: `Analisis SCA2.docx` (analistas, 11/12/2026), punto «En la contra anulación salen N argumentos, al consultar la solicitud salen M argumentos» — póliza 2002500167713, solicitud 15789684.
> Entorno: Appian TEST. Paquete: `SCA2 Caducidad TM 27-11-2026`.

## Qué pasaba [Observado]

- Reglas devuelve 10 argumentos; 3 son de tipos inhabilitados en el catálogo (`D2139004.MCA_INH = 'S'`, en Appian `SCA2 Cat Tipo Argumento.codEstado = 'S'`): 26 «ME HA SUBIDO MUCHO LA PRIMA», 52 «SUBIDA PRIMA IMPUESTO IPS 8%», 295 «OPORTUNIDAD DE DESCUENTOS».
- El listado del BBE (`consultarListadoArgumentos`, doc [70](70-argumentario-en-appian-viabilidad.md) §8) borra los pendientes e **inserta en `A2139006` todos los recomendados**, también los inhabilitados, y al leer filtra `MCA_INH = 'N'`: la contra anulación muestra 7.
- La consulta (`SCA2_DetalleSolicitud`) lee `listadoContraAnul` de `IConsultarGestionesPCA.consultaDetalleGestion`, que no filtra: muestra 10. Comprobado en la gestión 43710425: CORE devuelve los 10, los 3 de más en estado 0 (pendiente).

## Grabar en CORE solo los mostrados [Observado]

No se puede con los servicios actuales:

| Operación | Qué hace | Sirve |
|---|---|---|
| `IContraAnularPCA.generarCntrAnu` | Upsert por PK; no borra filas de `A2139006` | No |
| `IGestionarArgumentosPCA.guardarEjecuArg` | Ejecuta un argumento que ya existe | No |
| `IGestionarArgumentosPCA.modificarArgumento` | Modifica el **tipo** de argumento (mantenimiento) | No |
| Listado del BBE | Borra pendientes y vuelve a insertar los inhabilitados en cada apertura/recarga | Es el origen |

Aunque Appian borrase los 3, el listado los volvería a insertar al abrir o recargar. La corrección en origen es del BBE (`GestionarArgumentosBLImp.consultarListadoArgumentos`: no insertar recomendados con `MCA_INH = 'S'`), compartido con SCA y fuera del alcance de SCA2.

## Cambio en Appian TEST

`SCA2_DetalleSolicitud` v84 → **v85** (copia previa en `pruebas/backups-96/`):

- `local!argsCACore` = `listadoContraAnul` de CORE (lo de antes).
- `local!codArgsInhabilitados` = códigos de esos argumentos con `codEstado = 'S'` en `SCA2 Cat Tipo Argumento` (una consulta, solo al abrir la gestión de contra anulación).
- `local!argsCA` quita los **pendientes** de tipos inhabilitados; los ejecutados (`codTpEstArgumento` 1 positivo / 2 negativo) se muestran siempre, porque se mostraron al gestor.

Así la consulta pinta lo mismo que la pantalla de contra anulación. No cambia la contra anulación ni lo grabado en CORE.

## Verificación en TEST

- Solicitud 15789684, gestión Contra Anulación: antes 10 argumentos, ahora **7** (INCREMENTO PRIMA SINIESTROS positivo + 6 pendientes), los mismos que en la contra anulación.
- `testInterface` sin errores.

## Pendiente

- Si se quiere que `A2139006` (y la copia a monitorización `A2139032`) solo tenga los mostrados: cambio en el BBE (equipo de `es_pca_gestionartareas_bbe-web`).
