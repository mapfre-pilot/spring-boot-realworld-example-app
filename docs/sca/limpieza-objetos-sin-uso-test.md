# SCA2 — Limpieza de objetos sin uso en Appian TEST (22/12/2026)

- **Entorno:** Appian TEST (`mapfrespain-test.appiancloud.com`)
- **Aplicación:** `SCA2 Sistema Comercial de Anulaciones` (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20050128`)
- **Alcance aprobado:**
  - **Tanda 1:** borrar el **Grupo 1** (18 objetos en SCA2 + 3 Process Models `Designer Candidato` huérfanos fuera de SCA2), **desasociar sin borrar** el **Grupo 4** (14 grupos `SCA_CE_*old` de SCA clásico) y retirar el candidato borrado del paquete `SCA2 Mejoras 14-12-2026`.
  - **Tanda 2:** borrar los **8 objetos aprobados del Grupo 2** (confirmando antes 0 dependientes), manteniendo intactos `SCA2 CMD TraspasarArchivoHistorico` y todo el **Grupo 3** (incluido el site `SCA2 Anulaciones` y las Web APIs).
- **Respaldo previo:** copia JSON de los objetos retirados antes del borrado.

## Resumen de cambios

| Acción | Cantidad | Detalle |
|---|---:|---|
| Borrados de SCA2 (Tanda 1 — Grupo 1) | 18 | 10 PMs, 5 constantes, 2 interfaces, 1 documento (Process Report) |
| Borrados fuera de SCA2 (Tanda 1) | 3 | 3 PMs `Designer Candidato` en carpeta `SCA2 Process Models` |
| Borrados de SCA2 (Tanda 2 — Grupo 2) | 8 | 4 expression rules, 3 constantes, 1 record type |
| Desasociados de SCA2 (NO borrados) | 14 | Grupos `SCA_CE_*old` (siguen activos en SCA clásico) |
| Retirado de `SCA2 Mejoras 14-12-2026` | 1 | `SCA2 CMD ProcesarLoteErrores Candidato INBOX38` (paquete: 60 → 59) |
| Total objetos en SCA2 | 837 → 797 | -26 borrados (-18 T1, -8 T2), -14 desasociados |

## 1. Objetos borrados (Grupo 1: 18 en SCA2 + 3 fuera)

### Bloque INBOX-38 / Designer Candidato
- `SCA2 CMD CrearAccion Designer Candidato` (`0028f0c1-8e2f-8000-dc23-7f0000014e7a`, PM fuera de SCA2)
- `SCA2 CMD Mecanizar Designer Candidato IN` (`002ff0c4-c606-8000-dcf8-7f0000014e7a`, PM fuera de SCA2)
- `SCA2 CMD MecanizarNSE Designer Candidato` (`001ff0c1-883a-8000-dc1a-7f0000014e7a`, PM fuera de SCA2)
- `SCA2 SUB CrearAccion Alta CORE y Registro de Acción` (`0004f0c1-8ce4-8000-dc1f-7f0000014e7a`, PM)
- `SCA2 SUB Mecanizar Espera y Gestión ANL` (`0001f0c4-c656-8000-dcf9-7f0000014e7a`, PM)
- `SCA2 SUB MecanizarNSE Crear y Registrar Autorización` (`0004f0c1-850d-8000-dc0a-7f0000014e7a`, PM)
- `SCA2_INBOX38_AccionesAdministrativasPrueba` (`_a-0000f0bf-3e32-8000-9d57-011c48011c48_5791933`, Interface)
- `SCA2_PM_INBOX38_COMPLETAR_PRUEBA` (`_a-0000f0bf-3e32-8000-9d57-011c48011c48_5791927`, Constant)
- `SCA2 CMD CompletarAccion Designer Candid` (`002ef0c1-8dfb-8000-dc22-7f0000014e7a`, PM)
- `SCA2 SUB CompletarAccion Documentos y Cierre Externo` (`0001f0c1-8ce4-8000-dc1f-7f0000014e7a`, PM)
- `SCA2 CMD ProcesarLoteErrores Candidato INBOX38` (`0001f0c1-84b7-8000-dc08-7f0000014e7a`, PM — retirado antes de `SCA2 Mejoras 14-12-2026`)
- `SCA2_PM_CMD_PROCESAR_LOTE_ERRORES_CANDIDATO_INBOX38` (`_a-0000f0bf-3e32-8000-9d57-011c48011c48_5791751`, Constant)
- `SCA2 CMD MecanizarNSE Candidato INBOX38` (`0001f0c1-850d-8000-dc0a-7f0000014e7a`, PM)

### Sondas, regularizaciones puntuales y piloto histórico
- `SCA2 TEST Resultado Hijo 6bee8155` (`0001f0cc-123c-8000-ddfc-7f0000014e7a`, PM)
- `SCA2 CMD Regularizar caducidad 15789198` (`0001f0c6-0efd-8000-dd43-7f0000014e7a`, PM)
- `SCA2 CMD SimularArchivoHistorico_HistPiloto` (`0001f0c1-2afa-8000-dbd2-7f0000014e7a`, PM)
- `SCA2 Procesos por Solicitud HistPiloto` (`_a-0000f0bf-3e32-8000-9d57-011c48011c48_5791585`, Document)

### Interfaces y constantes obsoletas
- `SCA2_DetalleSolicitudPagina` (`_a-0000f0bf-3e32-8000-9d57-011c48011c48_5878946`, Interface)
- `SCA2_TXT_EJEMPLO_NUUMA` (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20050629`, Constant)
- `SCA2_GRP_ADMINISTRADORES` (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20050329`, Constant)
- `SCA2_HOST_APICLIENTS` (`_a-0000f09f-42ed-8000-9d42-011c48011c48_5650537`, Constant)

## 2. Objetos borrados (Tanda 2 — Grupo 2: 8 objetos en SCA2)

Confirmados previamente con **0 dependientes reales** antes del borrado:
- `SCA2_omitirAltaBajasPorEmision` (`_a-0000f0bf-3e32-8000-9d57-011c48011c48_5854038`, Expression Rule)
- `SCA2_USAR_CACHE_CABECERA_ALTA` (`_a-0000f0bf-3e32-8000-9d57-011c48011c48_5822445`, Constant)
- `SCA2_PM_CMD_PROCESAR_RESERVA_PRIMA` (`_a-0000f0bf-3e32-8000-9d57-011c48011c48_5787530`, Constant)
- `SCA2_INT_CADUCIDAD_TM_CONCURRENCIA` (`_a-0000f0bf-3e32-8000-9d57-011c48011c48_5804188`, Constant)
- `SCA2 Reintento Finalizacion Config` (`dfb264ed-de1a-4da1-9745-8132605aee29`, Record Type)
- `SCA2_esSolicitudSCA2` (`_a-0000f09c-d8f4-8000-9d41-011c48011c48_5632107`, Expression Rule)
- `SCA2_esUsuarioPiloto` (`_a-0000f09c-d8f4-8000-9d41-011c48011c48_5632101`, Expression Rule)
- `SCA2_contarErroresPendientes` (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20054966`, Expression Rule)

## 3. Grupos desasociados de SCA2 (NO borrados de Appian)

Retirados únicamente de la membresía de la aplicación SCA2 mediante `removeObjectsFromApplication` (permanecen intactos para SCA clásico):
`SCA_CE_CONSULTAold`, `SCA_CE_MF_BK_EXPERTO_SI24old`, `SCA_CE_MF_CENTRAL_ATold`, `SCA_CE_MF_CONTROLold`, `SCA_CE_MF_RECIBOS_CCCold`, `SCA_CE_MF_RECIBOS_CCRold`, `SCA_CE_MF_SI24_CENTRALold`, `SCA_CE_MF_SI24_EXPERTOold`, `SCA_CE_MF_SI24_FRONTold`, `SCA_CE_MF_SI24_SAold`, `SCA_CE_MF_SI24_TECNICOold`, `SCA_CE_RM_AGENTEold`, `SCA_CE_RM_DTold`, `SCA_CE_RM_OFICINAold`.

## 4. Validación en Appian TEST

- Recuento `listApplicationObjects`: **797** objetos en SCA2 (837 − 18 − 14 − 8). Paquete `SCA2 Mejoras 14-12-2026`: **59** objetos (60 − 1).
- Verificados intactos: `SCA2 CMD TraspasarArchivoHistorico`, Grupo 3 completo (`SCA2 Anulaciones`, `SCA2_guardarContacto`, `SCA2_refrescarCacheCabecera`, `SCA2 Application Documentation`) y los grupos `SCA_CE_*old` en Appian.
- `validateDesignObjects`: **0 errores y 0 avisos** en los 11 Process Models principales (`SCA2 CMD Alta`, `SCA2 CMD CrearAccion`, `SCA2 CMD Decidir`, `SCA2 CMD CompletarAccion`, `SCA2 CMD Mecanizar`, `SCA2 CMD MecanizarNSE`, `SCA2 CMD ProcesarLoteErrores`, `SCA2 CMD Finalizar`, `SCA2 CMD BarridoCaducidad`, `SCA2 Batch Reserva Prima`, `SCA2 Batch Reintentar Finalizaciones`).
- `testInterface`: `SCA2_Buscador`, `SCA2_BandejaErrores` y `SCA2_GestionMantenimientoMenu` sin errores (`error: null`).
- `testRule`: `SCA2_pilotoHabilitado` y `SCA2_consultarSolicitudEnCurso` sin errores (`error: null`).
