# 43-J — Formato de fechas y antigüedad en la cabecera (`SCA2_obtenerDatosCabeceraLive`)

Entorno: **Appian TEST** (`mapfrespain-test`), aplicación `SCA2 Sistema Comercial de Anulaciones`, MCP `appian-dev-mcp-c90b`. Fecha: 2026-12-02. Paquete: **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`).

## 1. Problema y decisión

ggalv10 preguntó por qué la cabecera no formateaba bien las fechas y la antigüedad. Había tres fallos en la carga en vivo; la caché (43-D, 43-I) solo guarda lo que esta devuelve:

1. **Antigüedad del vehículo.** En wAutemis se mostraba el decimal del servicio sin formatear («AUDI A3 / 1,666», «A3 / ,8333»). En NSE se cogía solo el primer carácter (`left(…, 1)`): un vehículo de 12 años salía «1 años».
2. **Antigüedad de la póliza.** Era `year(hoy) - year(fecha de efecto inicial)`, sin mes ni día: hasta un año de más.
3. **Fechas de efecto y vencimiento.** Se sacaban con `left(valor del servicio, 10)`, que depende del idioma del usuario que ejecuta la carga. Con un usuario en inglés salían «1/20/2026 » o «12/2/2024» (2 filas de caché del 21/10, escritas por el proceso de refresco).

ggalv10 decidió el 02/12 **aplicar las tres correcciones**.

## 2. Cambios

| Objeto | UUID | Antes → después | Cambio |
|---|---|---|---|
| `SCA2_fechaCabecera` (nueva) | `_a-0000f0bf-3e32-8000-9d57-011c48011c48_5838734` | — → v1 | Convierte el valor del servicio (Date, Date and Time o texto `aaaa-mm-dd…` / `dd/mm/aaaa`) en Date sin depender del idioma; null si no lo reconoce. |
| `SCA2_obtenerDatosCabeceraLive` | `_a-0000f093-2064-8000-9d36-011c48011c48_5603393` | v5 → v6 | Vehículo: años enteros (parte entera de `ANTIGUEDAD_VEHIC`) + « años», en wAutemis y NSE. Póliza (también Vida): años cumplidos con mes y día, mínimo 0. Fechas de efecto y vencimiento (también Vida): `text(fecha, "dd/mm/yyyy")`; si el valor no se reconoce, se deja como antes (`left(…, 10)`). |

No cambia nada más de la cabecera. Vuelta atrás: restaurar la v5 de `SCA2_obtenerDatosCabeceraLive` (la regla nueva queda sin uso).

Las filas que ya están en la caché conservan el formato anterior hasta que caducan (05:00 del día siguiente) o se pulsa «Actualizar datos».

## 3. Pruebas en TEST (solo lectura con `testRule`, sin crear solicitudes)

| Póliza | Tipo | Vehículo antes → después | Antigüedad | Fechas |
|---|---|---|---|---|
| 2002300300497 | NSE-Autos | «… / 1 años» → «… / 12 años» | 3 años | 06/08/2026 – 06/08/2027 |
| 2002600009083 | NSE-Autos | (caché: «2 años») → «21 años» | 0 años | 20/01/2026 – 20/01/2027 |
| 0001047017079 | wAutemis | «AUDI A3 / 1,670» → «AUDI A3 / 1 años» | 0 años | 02/06/2026 – 02/06/2027 |
| 0000253500300 | wAutemis | «AUDI A3 / ,8370» → «AUDI A3 / 0 años» | 0 años | 17/02/2026 – 17/02/2027 |
| 0002729326376 | wAutemis | (caché: «2,310») → «2 años» | 2 años | 28/08/2024 – 28/08/2028 |
| 8739204450170 | NSE-Hogar | «-» sin cambios | 34 años | 05/03/2026 – 05/03/2027 |
| 0006000495 | Vida | sin cambios | 0 años | 24/04/2026 – 24/04/2027 |

En las pólizas con salida previa, el resto de la cabecera es idéntico. `SCA2_fechaCabecera` probada con `2026-01-20T00:00:00`, `20/01/2026`, `2024-12-02` (→ Date), y `1/20/2026`, `abc`, null (→ null, se conserva el valor original).
