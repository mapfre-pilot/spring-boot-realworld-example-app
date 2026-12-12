# SCA2: optimización del perfil del usuario logueado

**Appian TEST · `appian-dev-mcp-c90b`.** Se publicó `SCA2_obtenerInfoUsuarioDTODelNUUMALogueado` v3 (antes v2), UUID `_a-0000f069-4f37-8000-9cc8-011c48011c48_20051578`.

## Cambio

La regla recorre los 29 grupos en una sola pasada y evalúa la pertenencia una vez por entrada. El subperfil sigue saliendo del primer grupo coincidente en el orden anterior, con la misma transformación del nombre y el remapeo de `CE_MF_SI24_FRONT` a `CE_MF_SI24_EXPERTO`. El perfil conserva su prioridad independiente: RM, SI24, Recibos, RM DT, Control y Central AT. Se quitaron 22 comprobaciones repetidas del `a!match` y 30 llamadas a `reduce` (29 para leer las pertenencias y una para recuperar el grupo seleccionado).

No cambian los grupos, las constantes `SCA2_GRP_CE_*`, la firma, el DTO ni la obtención de roles CMP. `SCA2_obtenerInformacionUsuario` v6 ya no duplica la llamada a roles y no se modificó. En el alta, Motivo, Detalle y Causa siguen usando los catálogos y el mismo filtrado por perfil y subperfil.

[Diff SAIL v2 → v3](sail/101-optimizar-infousuario-nuuma.patch).

## Verificación en TEST

Antes de publicar, `testRule` comparó las dos expresiones con pertenencias reales para los ocho usuarios de la tabla y con pertenencias simuladas en los cinco casos restantes. Coincidieron las 13 parejas, sin errores ni truncamiento. Los casos simulados no cambiaron membresías en Appian.

| Caso | `codPerfil` antes y después | `codSubPerfil` antes y después |
| --- | --- | --- |
| devin, GGALV10, CFERNA7, JJGONZ2 | `CE_RM` | `CE_RM_OFICINA` |
| gomaric (CCR y CCC) | `CE_MF_RECIBOS` | `CE_MF_RECIBOS_CCR` |
| VFERNA (NOPRO) | `CE_RM` | `CE_RM_AGENTE` |
| SISANS | `CE_MF_SI24` | `CE_MF_SI24_EXPERTO` |
| cmp.loopback (sin grupos de la regla) | `null` | `null` |
| FRONT (simulado) | `CE_MF_SI24` | `CE_MF_SI24_EXPERTO` |
| FRONT_TEST (simulado) | `CE_MF_SI24` | `CE_MF_SI24_FRONT_TEST` |
| FRONT y Oficina (simulado) | `CE_RM` | `CE_MF_SI24_EXPERTO` |
| Consulta (simulado) | `null` | `CE_CONSULTA` |
| Proceso (simulado) | `null` | `PROCESO` |

Con `devin`, `testRule` antes y después devolvió en ambas reglas el DTO `{codCiaUsuario: 41, nuuma: "devin", codPerfil: "CE_RM", codSubPerfil: "CE_RM_OFICINA"}`. Los roles siguieron siendo `null` en el DTO directo y `["SOLICITUD", "PCACORE", "PCASOA", "CE_RM", "CE_RM_OFICINA", "PROCESO"]` en la regla exterior, por la rama de Supervisor.

## Paquete y reversión

El paquete **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`) pasó de 130 a 131 objetos al añadir el DTO. No se borraron objetos existentes; no hay bajas manuales en PRO. Para revertir la optimización, restaurar la v2 desde el historial de la regla.
