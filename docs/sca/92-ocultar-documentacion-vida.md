# 92 · Ocultar Documentación para pólizas de Vida

En la pantalla de contra anulación de SCA2, las pólizas de Vida ya no muestran el encabezado «Documentación», su separador ni el cuadro «Documentos». El campo «Observaciones» sigue disponible fuera de la sección; conserva el límite de 250 caracteres y el valor que se envía como motivo al posponer. Para los demás ramos, «Observaciones» sigue dentro de «Documentación» y la sección se puede plegar como antes.

## Cambio y paquete

Solo se modificó `SCA2_ContraAnulacionOpciones`, de la v88 a la v89 en Appian TEST. La visibilidad reutiliza `local!polizaVida` y `local!mostrarDocumentacion`, que ya identificaban Vida mediante `cons!SCA2_TXT_VIDA_RIESGO`. No se modificaron las validaciones ni los procesos. Se verificó que la interfaz ya estaba incluida en el paquete parcial **SCA2 Caducidad TM 27-11-2026** y sigue formando parte de él.

## Verificación en TEST

Se ejecutó `testInterface` antes y después con las mismas solicitudes existentes de Vida y Automóviles, sin crear solicitudes ni pulsar botones de gestión.

| Póliza | Documentación y Documentos (v88 → v89) | Observaciones (v89) |
| --- | --- | --- |
| Vida | Visibles → ocultos | Visible fuera de la sección |
| Automóviles | Visibles → visibles | Visible dentro de la sección |

Las cuatro evaluaciones renderizaron sin errores ni truncamiento. Las pruebas no ejecutaron **POSPONER** ni la finalización.
