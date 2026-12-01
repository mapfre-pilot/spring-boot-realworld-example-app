# SCA2 — Origen del valor «Activo Club Mapfre» (Te Cuidamos) en la cabecera

Appian TEST, 01/12/2026. Análisis en solo lectura del caso del analista: póliza **0731700290884** (Hogar) muestra **Activo Club Mapfre: Sí** en la cabecera, mientras el argumentario ofrece «TU TE QUEDAS HOGAR NO CLUB MAPFRE» y PGM muestra **ClubMAPFRE: No contratado**. No se ha modificado ningún objeto.

## De dónde sale cada valor

| Pantalla | Fuente | Qué devuelve para este cliente en TEST |
|---|---|---|
| Cabecera SCA y SCA2 (`SCA_obtenerDatosCabecera`, `SCA2_obtenerDatosCabeceraLive`) | API Clients (RIC): `client/{clientId}/benefits`, beneficio `teCuidamos` (`SCA2_APIClients_Benefits`, copia de `SCAC_APIClients_Benefits`) | `benefitCode "0"`, `modality "Plata"`, 0 tréboles |
| PGM (ClubMAPFRE) | API Te Cuidamos de GAIA por NIF: `es_mkfd_tc_movil_app_be-web/api/tecuidamos/socios/beneficios` (`PGM_TeCuidamosAPI_ObtenerIdSocio`) | HTTP 400 «No existe socio con el número de documento indicado» → «No contratado» |
| Argumentario («NO CLUB MAPFRE») | Servicio `consultarListadoArgumentos` (BBE) | Argumento para no socios, coherente con PGM |

La cabecera **no usa una fuente distinta a RIC**: SCA y SCA2 leen el dato de API Clients, con la misma expresión carácter a carácter. PGM usa otra fuente (Te Cuidamos por NIF).

## Por qué la captura muestra «Sí»

La regla de cabecera calcula:

```
activoClubMapfre: if(index(local!teCuidamos, "benefitCode", "") = "0", "No", "Sí")
perfilClubMapfre: index(local!teCuidamos, "modality", "")
```

Solo devuelve «No» si RIC contesta expresamente `benefitCode "0"`. Si RIC no devuelve el beneficio `teCuidamos` (cliente sin alta en el programa, `clientId` no encontrado o fallo de la llamada), el valor por defecto es **«Sí»** y el perfil queda vacío («-»). Es exactamente lo que se ve en la captura (Activo «Sí», Perfil «-», Tréboles 0,00).

En TEST el mismo cliente (datos anonimizados, NIF 31211877A) devuelve `benefitCode "0"` y la cabecera de SCA y de SCA2 muestran **«No»**, perfil «Plata». La captura del analista tiene los datos reales del cliente, así que es de otro entorno (PRE): allí RIC no debió devolver el beneficio. Desde Devin no hay acceso a PRE para confirmarlo.

## Propuesta (pendiente de aprobación; cambia lo que se muestra)

En `SCA2_obtenerDatosCabeceraLive` (solo SCA2):

- «Sí» solo cuando `benefitCode = "1"`; «No» cuando sea `"0"`; «-» cuando RIC no devuelva el beneficio.
- Opcional: si RIC no lo devuelve, consultar la API Te Cuidamos por NIF (la de PGM) para alinear ambas pantallas.

SCA mantiene la lógica actual (no se toca). Las filas ya guardadas en la caché de cabecera conservan el valor hasta su caducidad (05:00) o el refresco manual.
