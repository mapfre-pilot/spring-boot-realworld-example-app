# 88 · Ocultación del campo Vehículo en cabecera de pólizas Hogar

En la pestaña **Datos póliza** de la cabecera (`SCA2_DatosPoliza`), las pólizas de **Hogar** (`NSE-Hogar`, prefijos `073` y `873`) mostraban el campo **Vehículo** con valor `-`, heredado de `SCA_DatosPoliza`. En **Vida** (`cons!SCA2_TXT_VIDA_RIESGO`) ya se ocultaba **Vehículo** y se mostraba **Ramo** en esa columna.

## Implementación en Appian TEST

- **Objeto modificado:** `SCA2_DatosPoliza` (`_a-0000f069-4f37-8000-9cc8-011c48011c48_20053053`, v1 → v2). Reutilizada en `SCA2_AltaSolicitudPage`, `SCA2_DetalleSolicitud`, `SCA2_DetalleSolicitud_HistPiloto` y `SCA2_MilestoneMasDatosAltaSolicitud_Estrategicas` (cabecera de acciones estratégicas).
- **Cambio aplicado** ([diff SAIL](sail/88-cabecera-hogar-vehiculo.patch)): en la columna 3 de la primera fila, cuando `local!tipoPoliza = cons!SCA2_TXT_NSE_HOGAR` o `upper(tostring(index(ri!datosPoliza, "lineaNegocio", ""))) = "HOGAR"`, se renderiza un `a!columnLayout()` vacío (mismo patrón que ya usa la interfaz para ocultar *Fecha último siniestro* en Vida y conservar la alineación de 4 columnas).
- **Sin cambios en otros ramos ni en SCA:** en **Vida** se mantiene **Ramo**, en **Autos** (`NSE-Autos` y `wAutemis`) se mantiene **Vehículo**, y `SCA_DatosPoliza` no se modifica.
- **Paquete parcial:** `SCA2_DatosPoliza` añadida al paquete **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`).

## Verificación en Appian TEST (`testInterface`)

| Caso probado | `numeroPoliza` / `lineaNegocio` | Columna 3 | Resultado |
|---|---|---|---|
| Hogar (`073`) | `0731700290884` / `HOGAR` | `a!columnLayout()` vacío (sin `Vehículo` ni `Ramo`) | OK (0 errores) |
| Hogar (`873`) | `8731700290884` / `HOGAR` | `a!columnLayout()` vacío (sin `Vehículo` ni `Ramo`) | OK (0 errores) |
| Vida | `0000000000000` / `Vida` | `Ramo: 301` (sin `Vehículo`) | OK (0 errores) |
| Autos | `2001234567890` / `AUTOS` | `Vehículo: TURISMO / SEAT IBIZA / 5 años` | OK (0 errores) |
