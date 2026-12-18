# SCA2 — Constantes SCA2_GRP_CE_* apuntando a los grupos sin «old» (Appian TEST, 12/12/2026)

## Problema

14 de las 28 constantes `SCA2_GRP_CE_*` de la aplicación SCA2 apuntaban a los grupos antiguos `SCA_CE_*old`. Los grupos buenos son los de mismo nombre sin el sufijo `old` (aplicación SCA). Las 14 variantes `_TEST` ya apuntaban a `SCA_CE_*_TEST` y no se tocan.

## Cambio (Update Constant vía MCP de TEST)

| Constante | Antes | Ahora |
|---|---|---|
| SCA2_GRP_CE_CONSULTA | SCA_CE_CONSULTAold | SCA_CE_CONSULTA |
| SCA2_GRP_CE_MF_BK_EXPERTO_SI24 | SCA_CE_MF_BK_EXPERTO_SI24old | SCA_CE_MF_BK_EXPERTO_SI24 |
| SCA2_GRP_CE_MF_CENTRAL_AT | SCA_CE_MF_CENTRAL_ATold | SCA_CE_MF_CENTRAL_AT |
| SCA2_GRP_CE_MF_CONTROL | SCA_CE_MF_CONTROLold | SCA_CE_MF_CONTROL |
| SCA2_GRP_CE_MF_RECIBOS_CCC | SCA_CE_MF_RECIBOS_CCCold | SCA_CE_MF_RECIBOS_CCC |
| SCA2_GRP_CE_MF_RECIBOS_CCR | SCA_CE_MF_RECIBOS_CCRold | SCA_CE_MF_RECIBOS_CCR |
| SCA2_GRP_CE_MF_SI24_CENTRAL | SCA_CE_MF_SI24_CENTRALold | SCA_CE_MF_SI24_CENTRAL |
| SCA2_GRP_CE_MF_SI24_EXPERTO | SCA_CE_MF_SI24_EXPERTOold | SCA_CE_MF_SI24_EXPERTO |
| SCA2_GRP_CE_MF_SI24_FRONT | SCA_CE_MF_SI24_FRONTold | SCA_CE_MF_SI24_FRONT |
| SCA2_GRP_CE_MF_SI24_SA | SCA_CE_MF_SI24_SAold | SCA_CE_MF_SI24_SA |
| SCA2_GRP_CE_MF_SI24_TECNICO | SCA_CE_MF_SI24_TECNICOold | SCA_CE_MF_SI24_TECNICO |
| SCA2_GRP_CE_RM_AGENTE | SCA_CE_RM_AGENTEold | SCA_CE_RM_AGENTE |
| SCA2_GRP_CE_RM_DT | SCA_CE_RM_DTold | SCA_CE_RM_DT |
| SCA2_GRP_CE_RM_OFICINA | SCA_CE_RM_OFICINAold | SCA_CE_RM_OFICINA |

Antes de cambiar se comprobó que los 14 grupos destino existen en TEST. Copia previa de las constantes guardada.

## Despliegue

Las 14 constantes se añadieron al paquete parcial `SCA2 Caducidad TM 27-11-2026`. Los grupos no se añaden: son objetos de SCA y deben existir ya en el destino con el mismo nombre.

## Rollback

Volver a poner en cada constante el valor de la columna «Antes».
