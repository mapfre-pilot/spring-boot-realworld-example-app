# SCA2 Batch Reserva Prima — corrección de instancia fallida 16701872 (TEST)

**Fecha:** 22/12/2026  
**Entorno:** Appian TEST (`mapfrespain-test.appiancloud.com`)  
**Modelo de proceso:** `SCA2 Batch Reserva Prima` (`0001f0c0-dcb4-8000-db76-7f0000014e7a`, ID `6075`)  
**Paquete parcial:** `SCA2 Mejoras 14-12-2026` (`631885f9-062b-44b1-b54c-9e60581ddcd3`, ya contenía el modelo)

## Diagnóstico de la instancia 16701872 (v7.0)

Al publicar la v7.0 (reconectando `Inicio` → `Modify Process Security`), el temporizador de inicio (00:10 diario) disparó la instancia `16701872`, que falló en el nodo `#104` (`Get Reservas Prima`):

```text
Get Reservas Prima: An error occurred while evaluating expression:
numReservas:length(ac!reservasPrima)
(Expression evaluation error at function 'length': A null parameter has been passed.) (Data Outputs)
```

Causa raíz:
1. El parámetro de actividad `ac!reservasPrima` del nodo `#104` estaba definido como valor único (no múltiple). Cuando `rule!SCA2_buscarReservasPrimaPendientes()` devolvía `{}` (cola vacía), `ac!reservasPrima` se evaluaba a `null` y `length(ac!reservasPrima)` lanzaba excepción (y con más de 1 reserva tampoco habría propagado la lista completa).
2. Además, al revisar el resto del modelo se detectaron dos fallos latentes en los nodos `Start Process` (`start-process-6`) de Transaction Manager:
   - `#105` (`Subprocess - TM Add Transactions to Job Type`) y `#106` (`Subprocess - TM Mark Transaction as Complete`) tenían `ProcessParameters` vacío y pasaban `transactions`/`transaction` en `customInputs` (que `start-process-6` no transmite al proceso hijo).
   - `#106` invocaba `TM Mark Transaction as Complete` (ID `2375`, parámetro `transaction` obligatorio) incluso cuando el batch arrancaba por temporizador o manualmente con `pv!transaction = null`, lo que provocaba error de parámetro requerido al iniciar el proceso.

## Cambios publicados en TEST (v7.0 → v14.0)

Respaldo previo guardado de la v7.0 antes de editar.

- **Nodo `#104` (`Get Reservas Prima`):** eliminado el `customInput` `ac!reservasPrima` y la salida `length(ac!reservasPrima)`; la salida escribe directamente `rule!SCA2_buscarReservasPrimaPendientes()` en la variable de proceso múltiple `pv!reservasPrima` (y `1` en `pv!countReservas`).
- **Nodo `#102` (`reservas = 0?`):** condición actualizada a `count(pv!reservasPrima) = 0` (segura frente a lista vacía o nula) y etiquetas añadidas en ambas ramas (`Sin reservas` → `#107`, `Con reservas` → `#118`).
- **Nodo `#105` (`Subprocess - TM Add Transactions to Job Type`):** movido `transactions` de `customInputs` a `ProcessParameters` (`={transactions: {'type!{urn:com:appian:types:TM}TM_QueueTransaction'(modelUuid: cons!SCA2_PM_BATCH_RESERVA_PRIMA, context: {}, scheduled: addminutes(now(), 10))}}`).
- **Nodo `#106` (`Subprocess - TM Mark Transaction as Complete`):** movido `transaction` de `customInputs` a `ProcessParameters` (`={transaction: pv!transaction}`).
- **Nuevo nodo `#119` (`¿Transacción TM?`, XOR):** interpuesto entre `#105`/`#107` y `#106`. Si `a!isNullOrEmpty(pv!transaction)`, salta `#106` y va directo a `#2` (`Fin`); en caso contrario ejecuta `#106` para cerrar la transacción TM.

## Verificación

- `validateDesignObjects` sobre `0001f0c0-dcb4-8000-db76-7f0000014e7a`: **0 errores y 0 advertencias de check**.
- Instancia `13571645` (v14.0, 22/12/2026 09:57 CET): recorrida de extremo a extremo (`Inicio` → `Modify Process Security` → `¿Reserva Prima SCA2 habilitada?` → `Get Reservas Prima` → `reservas = 0?` → `Enviar Reporte` → `¿Transacción TM?` → `Fin`) con estado **`COMPLETED`** (`reservasPrima=[]`, `countReservas=1`, sin errores).
