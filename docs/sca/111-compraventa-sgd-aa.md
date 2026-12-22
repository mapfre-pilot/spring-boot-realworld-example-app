# 111 · Compraventa sin traspaso en gestión documental (SCA2)

**Publicado en Appian TEST — INBOX-162.** El tipo 9 ya tenía plantilla SGD en SCA2, pero la lista de tipos admitidos lo descartaba antes de la integración. El número mostrado en el detalle era el ID del fichero guardado en Appian, no una referencia SGD mal formada.

## Objetos publicados

| Objeto | UUID | Versión anterior → publicada |
|---|---|---|
| `SCA2_subirDocumentosGD` | `_a-0001f076-8f0a-8000-9d26-011c48011c48_5481351` | 12 → 13 |
| `SCA2 CMD CompletarAccion` | `0000f06f-1307-8000-65b1-7f0000014e7a` | 64.0 → 66.0 |
| `SCA2_DetalleSolicitud` | `_a-0000f069-4f37-8000-9cc8-011c48011c48_20055572` | 91 → 92 |
| `SCA2_DetalleSolicitud_HistPiloto` | `_a-0000f0bf-3e32-8000-9d57-011c48011c48_5789444` | 8 → 9 |

Los cuatro constan en **SCA2 Mejoras 14-12-2026** (`631885f9-062b-44b1-b54c-9e60581ddcd3`, 57 objetos). No se cambiaron SCA, SCAC, CORE, las integraciones, la BD ni los adjuntos históricos.

## Comportamiento

- El nodo 310 de **CMD CompletarAccion** pasa el nuevo argumento nombrado `subirCompraventa: true`. La regla solo admite el 9 con ese argumento y `tipoGestion = ACCADM`. **CMD Posponer** y **SUB CompletarAccion Documentos y Cierre Externo** conservan sus llamadas nombradas sin el nuevo argumento; su comportamiento no cambia. Tampoco se habilita el 9 en AUT ni CA.
- El alta usa la plantilla existente `DOCS_SCA_JUVN_0001`. El registro usa `SCA2_modificarCrearDocumentosAdmin` con tipo `"9"` y la referencia se verifica mediante la consulta CORE existente. Si todo va bien, el resultado es `omitido:false` y no se crea fila Appian.
- Si el alta, el registro o la verificación del tipo 9 no se completan, se devuelve `success:true, omitido:true` para el documento y el flujo conserva el envío al guardado local (nodos 380–382). El motivo, la referencia disponible y los intentos quedan en el resultado del nodo 310 (`pv!docsResult`), no en una nueva traza persistente. Los demás tipos mantienen su manejo de errores. Si otro documento provoca `DOC_GD_FAIL`, el nodo 312 conserva una referencia SGD válida del tipo 9 en el tercer segmento para reutilizarla al relanzar; si no la hay, no toca ese segmento.
- Ambos detalles etiquetan el tipo 9 como **Documento de compraventa sin traspaso del seguro**. Desde CORE/SGD se conserva la apertura con `SCA2_PM_OBTENER_DOCUMENTO_GD`; para una fila Appian se mantiene `todocument()` y se muestra el ID numérico. No se oculta ni deduplica ninguna fila. La regularización de históricos queda fuera de alcance.

## Verificación en TEST

| Prueba sin escrituras | Resultado |
|---|---|
| `testRule`, AA con tipo 9 y opción activa, fichero ficticio inexistente | Accede a la comprobación de fichero: `success:true, omitido:true, numSubidos:0`. |
| `testRule`, AA sin tipo 9 (tipo 2 con fichero ficticio inexistente) | `success:false, numSubidos:0`; se mantiene el error bloqueante de los demás tipos. |
| `testRule`, AUT con tipo 9 y opción activa / AA con tipo 9 sin opción | Ambos casos: `success:true, omitido:true, numSubidos:0`; tipo no previsto para la acción. |
| Cuatro casos guardados de la regla | `totalCount:4, passCount:4, failCount:0`. |
| `testRule(SCA2_altaDocumento)` sin fichero, AA y tipo 9 | `error:"Documento no informado", template:"DOCS_SCA_JUVN_0001"`; sin llamar al alta. |
| `testRule(SCA2_filaAdjuntoCompraventa)` para 15790015 / 43711273 | `tipoDocumento:"9", idDocumento:"603258", origenAppian:true`. |
| `testInterface` con solicitud 15790015 | Ambas interfaces: `resultType:"ContentLayout", error:null`. |
| Site TEST, Playwright CDP, cuenta técnica, solo lectura | La tabla AA muestra las tres referencias SGD existentes y la compraventa local `603258` con el nombre completo. |

`validateDesignObjects` no encontró errores de expresión/estructura en la regla de subida ni en el CMD. El chequeo sin entradas de ambos detalles falla en consultas ajenas al cambio (filtro `=` con entrada nula); con ID informado, ambos renderizan. La validación global del paquete excedió el tiempo de espera; la validación por familias devolvió incidencias en otros objetos del paquete. No se inició el proceso de cierre, no se escribió en SGD/CORE y no se consumieron pólizas. El caso con fichero ficticio no simula una respuesta de rechazo de SGD/CORE: no hay inyección de respuestas en las integraciones, y su aceptación real del tipo 9 no se ha probado.

Copias previas y captura `15790015-aa-documentos.png`: `~/memory/appian_91b2ca/files/sca2-compraventa-gd/`. Para revertir, restaurar/publicar primero el CMD 64.0 y después la regla v12 y los dos detalles anteriores; así no queda el modelo llamando a una regla sin el nuevo argumento.
