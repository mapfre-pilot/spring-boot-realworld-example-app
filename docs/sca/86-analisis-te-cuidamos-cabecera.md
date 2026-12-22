# SCA2 — Origen del valor «Activo Club Mapfre» (Te Cuidamos) en la cabecera

Appian TEST, 01/12/2026. Análisis en solo lectura del caso del analista: póliza **0731700290884** (Hogar) muestra **Activo Club Mapfre: Sí** en la cabecera, mientras el argumentario ofrece «TU TE QUEDAS HOGAR NO CLUB MAPFRE» y PGM muestra **ClubMAPFRE: No contratado**. No se ha modificado ningún objeto.

## De dónde sale cada valor

| Pantalla | Fuente | Qué devuelve para este cliente en TEST |
|---|---|---|
| Cabecera SCA y SCA2 (`SCA_obtenerDatosCabecera`, `SCA2_obtenerDatosCabeceraLive`) | API Clients (RIC): `client/{clientId}/benefits`, beneficio `teCuidamos` (`SCA2_APIClients_Benefits`, copia de `SCAC_APIClients_Benefits`) | `benefitCode "0"`, `modality "Plata"`, 0 tréboles |
| PGM (ClubMAPFRE) | El mismo servicio de beneficios de API Clients por `clientId`, por la pasarela Mediation: `api_negocioclientes_int-web/api/1.0/client/{clientId}/benefits` (`PGM_ClientsMediation_BeneficiosClientePorId`, usado en `PGM_R_getInfoCliente`) | Ningún beneficio con código "1" → «No contratado» |
| Argumentario («NO CLUB MAPFRE») | Servicio `consultarListadoArgumentos` (BBE) | Argumento para no socios, coherente con PGM |

La cabecera **no usa una fuente distinta a RIC**: SCA, SCA2 y PGM leen los beneficios del cliente en API Clients. Lo que cambia es el criterio: PGM marca Club MAPFRE contratado solo si algún beneficio tiene `benefitCode "1"`; la cabecera decía «Sí» salvo que `teCuidamos` trajera `"0"`. (La integración `PGM_TeCuidamosAPI_ObtenerIdSocio`, por NIF, existe pero ningún objeto la usa.)

## Por qué la captura muestra «Sí»

La regla de cabecera calcula:

```
activoClubMapfre: if(index(local!teCuidamos, "benefitCode", "") = "0", "No", "Sí")
perfilClubMapfre: index(local!teCuidamos, "modality", "")
```

Solo devuelve «No» si RIC contesta expresamente `benefitCode "0"`. Si RIC no devuelve el beneficio `teCuidamos` (cliente sin alta en el programa, `clientId` no encontrado o fallo de la llamada), el valor por defecto es **«Sí»** y el perfil queda vacío («-»). Es exactamente lo que se ve en la captura (Activo «Sí», Perfil «-», Tréboles 0,00).

En TEST el mismo cliente (datos anonimizados, NIF 31211877A) devuelve `benefitCode "0"` y la cabecera de SCA y de SCA2 muestran **«No»**, perfil «Plata». La captura del analista tiene los datos reales del cliente, así que es de otro entorno (PRE): allí RIC no debió devolver el beneficio. Desde Devin no hay acceso a PRE para confirmarlo.

## Cambio aplicado en TEST (01/12/2026, aprobado por ggalv10)

`SCA2_obtenerDatosCabeceraLive` versión 3 → 4 (solo SCA2; SCA sin tocar):

```
activoClubMapfre: a!match(
  value: tostring(index(local!teCuidamos, "benefitCode", null)),
  equals: "1", then: "Sí",
  equals: "0", then: "No",
  default: null   /* SCA2_DatosCliente pinta "-" */
)
```

Prueba: póliza 0731700290884 en vivo → «No», perfil «Plata». Las filas ya guardadas en la caché de cabecera conservan el valor anterior hasta su caducidad (05:00) o el refresco.

## Criterio de PGM aplicado en TEST (01/12/2026, decidido por ggalv10)

`SCA2_obtenerDatosCabeceraLive` versión 4 → 5, en el paquete «SCA2 Caducidad TM 27-11-2026»:

```
activoClubMapfre: if(
  a!isNullOrEmpty(index(local!benefitsAPI, "benefitName", {})),
  null,  /* sin respuesta o error: "-" */
  if(contains(touniformstring(a!flatten(index(local!benefitsAPI, "benefitCode", {}))), "1"), "Sí", "No")
)
```

| Respuesta de API Clients | Valor |
|---|---|
| Algún beneficio con código "1" | Sí |
| Responde sin ningún código "1" (con o sin teCuidamos) | No |
| Sin respuesta, vacía o con error | - |

Prueba sin gastar pólizas: 7 casos simulados correctos; póliza 0731700290884 en vivo → «No».
