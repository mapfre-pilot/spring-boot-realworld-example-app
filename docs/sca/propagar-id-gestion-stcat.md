# SCA2: propagación de `id_gestionSTC` con origen `STCAT`

**Appian TEST · 22/12/2026.** Publicado en Appian TEST (`appian-dev-mcp-c90b` y Designer TEST):

- **SCA2** (`SCA2 Mejoras 14-12-2026`, `631885f9-062b-44b1-b54c-9e60581ddcd3`): `SCA2_construirContextoAlta` (v24), `SCA2_AltaSolicitudPage`, `SCA2_Buscador`.
- **SCA clásico (convivencia, paquete aparte)** (`SCA Mejoras 14-12-2026`, `2c00e56c-0418-4193-a97f-9b6387c1b339`): `SCA Decisora` (Web API), `SCA_DecisoraMain` (v7), `SCA_crearUriDecisora`, `SCA_DecidirAccion`.

## Causa y comportamiento

En el alta de SCA2, `SCA2_construirContextoAlta` fijaba `datosNumCod.idGestionSTCAT: null`, aunque `SCA2_PreGenerarStudAnul` ya mapeaba `ri!iniciarProcesoPCA.datosNumCod.idGestionSTCAT` a `studAnul.codTareaStca`. Además, la Web API `SCA Decisora` no recogía `id_gestionSTC` ni `gestionSTCAT`.

Para respetar el límite de 10 parámetros de URL de `SCA_DecidirAccionPagina` (y sin añadir entradas de URL a `SCA2_Buscador`), la propagación se ha implementado únicamente cuando `origen = "STCAT"` y para usuarios piloto en rama de alta:

1. **`SCA Decisora`** (Web API): lee `id_gestionSTC` de `http!request.queryParameters` con respaldo a `gestionSTCAT` y lo pasa a `SCA_DecisoraMain(idGestionSTCAT: ...)`.
2. **`SCA_DecisoraMain`**: incorpora la entrada opcional `idGestionSTCAT` (Text) y pasa `origen` e `idGestionSTCAT` a `SCA_crearUriDecisora`.
3. **`SCA_crearUriDecisora`**: incorpora `origen` e `idGestionSTCAT` (Text). Si `upper(trim(ri!origen)) = "STCAT"` y `SCA_comprobarParametroValido` valida el valor, añade `mensajeError: "SCA2_STCAT:" & valor` únicamente en `local!parametrosPiloto` para la rama de alta (`creacionSolicitud: true`). En `MENU`, en detalle, con valor nulo/inválido o para usuarios no piloto no modifica la URL.
4. **`SCA_DecidirAccion`**: admite el prefijo `"SCA2_STCAT:"` en `ri!mensajeError` al evaluar `local!entradaPiloto` (manteniendo el paso existente `marcaDetalleUrl: ri!mensajeError` hacia `SCA2_Buscador`).
5. **`SCA2_Buscador`**: extrae el identificador tras `"SCA2_STCAT:"` desde `ri!marcaDetalleUrl` y lo pasa a `SCA2_AltaSolicitudPage(idGestionSTCAT: ...)`.
6. **`SCA2_AltaSolicitudPage`**: incorpora la entrada opcional `idGestionSTCAT` (Text) y la pasa a `SCA2_construirContextoAlta`.
7. **`SCA2_construirContextoAlta`**: incorpora la entrada opcional `idGestionSTCAT` (Text), lo valida con `SCA2_comprobarParametroValido` y lo informa en `datosNumCod.idGestionSTCAT` (`null` en caso contrario).

No se modificaron objetos de SCAC, CORE, `SCA_DecidirAccionPagina` (se mantiene en 10 parámetros de URL) ni la base de datos.

## Prueba en TEST

- **`SCA_crearUriDecisora` (`testRule`)**:
  - Piloto (`CFERNA7`) + `STCAT` + `"987654"` y `" stcat "` + `" 123456 "` → URL con `$sp` de 178 caracteres (incluye `mensajeError: "SCA2_STCAT:..."`).
  - Piloto (`CFERNA7`) + `MENU` + `"987654"`, `STCAT` + `null`, y `STCAT` + `"987;654"` (carácter inválido) → URL con `$sp` de 136 caracteres (sin `mensajeError`).
  - No piloto (`JJGONZ2`) + `STCAT` + `"987654"` → idéntica a `MENU` (`$sp` de 240 caracteres, rama SCA clásica).
- **Web API `SCA Decisora`** (`GET /suite/webapi/decisora` en TEST): HTTP 200 sin errores en las combinaciones `STCAT` con `id_gestionSTC` + `gestionSTCAT`, solo `gestionSTCAT`, `MENU` y usuario no piloto.
- **`SCA2_comprobarParametroValido` (`testRule`)**: `"987654"` → `true`, `"ABC-123"` → `true`, `"987;654"` → `false`, `""` → `false`.
- **`SCA2_PreGenerarStudAnul` (`testRule`)**: `datosNumCod.idGestionSTCAT = "987654"` → `studAnul.codTareaStca = "987654"`; con `null` → `null`.
- **Sin verificar:** ejecución en vivo de `SCA2_construirContextoAlta` y alta completa desde interfaz en TEST porque `cmp_gettokenapigw` devolvió `Connection reset` contra `https://apisb.mapfre.net:25003/auth/oauth/v2/token` durante la validación. No se creó ninguna solicitud ni se gastó ninguna póliza.

## Paquetes y reversión

- **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`): añadidos `SCA2_construirContextoAlta`, `SCA2_AltaSolicitudPage` y `SCA2_Buscador` (`success: true, added: 3, failed: 0`).
- **SCA Mejoras 14-12-2026** (`2c00e56c-0418-4193-a97f-9b6387c1b339`): añadidos `SCA Decisora`, `SCA_DecisoraMain`, `SCA_crearUriDecisora` y `SCA_DecidirAccion` (`success: true, added: 4, failed: 0`). No se mezclaron objetos SCA en el paquete de SCA2.

[Diff SAIL](sail/propagar-id-gestion-stcat.patch). Para revertir, restaurar en orden inverso: primero `SCA Decisora`, `SCA_DecisoraMain`, `SCA_crearUriDecisora` y `SCA_DecidirAccion`; después `SCA2_Buscador`, `SCA2_AltaSolicitudPage` y `SCA2_construirContextoAlta`.
