# SCA2 — Limpieza de objetos sin uso en Appian TEST (22/12/2026)

- **Entorno:** Appian TEST (`mapfrespain-test.appiancloud.com`)
- **Aplicación:** `SCA2 Sistema Comercial de Anulaciones` (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20050128`)
- **Alcance aprobado:** borrar el **Grupo 1** (18 objetos en SCA2 + 3 Process Models `Designer Candidato` huérfanos fuera de SCA2), **desasociar sin borrar** el **Grupo 4** (14 grupos `SCA_CE_*old` de SCA clásico) y retirar el candidato borrado del paquete `SCA2 Mejoras 14-12-2026`. Los **Grupos 2 y 3** (incluidos el site `SCA2 Anulaciones` y las Web APIs) quedan intactos.
- **Respaldo previo:** copia JSON de los objetos retirados antes del borrado.

## Resumen de cambios

| Acción | Cantidad | Detalle |
|---|---:|---|
| Borrados de SCA2 | 18 | 10 PMs, 5 constantes, 2 interfaces, 1 documento (Process Report) |
| Borrados fuera de SCA2 | 3 | 3 PMs `Designer Candidato` en carpeta `SCA2 Process Models` |
| Desasociados de SCA2 (NO borrados) | 14 | Grupos `SCA_CE_*old` (siguen activos en SCA clásico) |
| Retirado de `SCA2 Mejoras 14-12-2026` | 1 | `SCA2 CMD ProcesarLoteErrores Candidato INBOX38` (paquete: 60 → 59) |
| Total objetos en SCA2 | 837 → 805 | -18 borrados, -14 desasociados |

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

## 2. Grupos desasociados de SCA2 (NO borrados de Appian)

Retirados únicamente de la membresía de la aplicación SCA2 mediante `removeObjectsFromApplication` (permanecen intactos para SCA clásico):
`SCA_CE_CONSULTAold`, `SCA_CE_MF_BK_EXPERTO_SI24old`, `SCA_CE_MF_CENTRAL_ATold`, `SCA_CE_MF_CONTROLold`, `SCA_CE_MF_RECIBOS_CCCold`, `SCA_CE_MF_RECIBOS_CCRold`, `SCA_CE_MF_SI24_CENTRALold`, `SCA_CE_MF_SI24_EXPERTOold`, `SCA_CE_MF_SI24_FRONTold`, `SCA_CE_MF_SI24_SAold`, `SCA_CE_MF_SI24_TECNICOold`, `SCA_CE_RM_AGENTEold`, `SCA_CE_RM_DTold`, `SCA_CE_RM_OFICINAold`.

## 3. Validación en Appian TEST

- Recuento `listApplicationObjects`: **805** objetos en SCA2 (837 − 18 − 14). Paquete `SCA2 Mejoras 14-12-2026`: **59** objetos (60 − 1).
- Grupos 2 y 3 verificados intactos (`SCA2 Anulaciones`, `SCA2_guardarContacto`, `SCA2_refrescarCacheCabecera`, `SCA2 CMD TraspasarArchivoHistorico`, y existencia de `SCA_CE_CONSULTAold` en Appian).
- `validateDesignObjects`: **0 errores y 0 avisos** en los 9 Process Models principales (`SCA2 CMD Alta`, `SCA2 CMD CrearAccion`, `SCA2 CMD Decidir`, `SCA2 CMD CompletarAccion`, `SCA2 CMD Mecanizar`, `SCA2 CMD MecanizarNSE`, `SCA2 CMD ProcesarLoteErrores`, `SCA2 CMD Finalizar`, `SCA2 CMD BarridoCaducidad`).
- `testInterface`: `SCA2_Buscador`, `SCA2_BandejaErrores` y `SCA2_GestionMantenimientoMenu` sin errores (`error: null`).
- `testRule`: `SCA2_pilotoHabilitado` y `SCA2_consultarSolicitudEnCurso` sin errores (`error: null`).
