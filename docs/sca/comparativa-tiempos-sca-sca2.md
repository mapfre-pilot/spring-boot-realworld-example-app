# Comparativa de tiempos de pantalla: SCA y SCA2

**Appian TEST · 3 de diciembre de 2026 · usuario funcional SISANS (SSO Mapfre NO PRO).** La serie actual compara pantallas antes de guardar o tramitar. No se consumió ninguna póliza ni se cambió la aplicación.

## Mediciones actuales

Los tiempos se expresan en segundos: **mediana [mínimo–máximo]**, con tres repeticiones por aplicación y recorrido. La diferencia es **SCA2 − SCA**: un valor negativo indica que SCA2 tardó menos.

| Pantalla o transición | SCA (s) | SCA2 (s) | Diferencia (s) |
|---|---:|---:|---:|
| Buscador y listado inicial | 2,720 [2,677–3,213] | 1,201 [1,161–1,208] | −1,519 |
| Consulta por póliza | 1,485 [1,458–1,544] | 2,192 [2,190–2,192] | +0,707 |
| Alta: abrir el selector sin informar póliza | 0,812 [0,811–0,836] | 0,812 [0,811–0,820] | 0,000 |

En esta serie, SCA2 mostró antes el listado inicial, pero tardó más en la consulta por póliza desde que se empezó a teclear. Abrir el selector vacío de alta dio la misma mediana en ambas aplicaciones.

### Qué se cronometró

- **Buscador y listado inicial:** desde el inicio de navegación de Chrome hasta que el botón «Buscar solicitud» y la primera fila están visibles. El listado mostraba 155 elementos en SCA y 445 en SCA2: la comparación refleja lo que ve el usuario, no una consulta a dos conjuntos idénticos.
- **Consulta por póliza:** desde la primera tecla del número (intervalo fijo de 12 ms entre teclas, seguido de Tab) hasta confirmar, tras pulsar «Buscar solicitud», que las filas pertenecen solo a la póliza `0002729307321` (solicitudes `15787875`, `15787874` y `15787871`). En SCA2 hay dos tablas y una solicitud de SCA aparece aparte. SCA2 ya mostraba las filas filtradas al pulsar; empezar el cronómetro ahí excluiría parte de su espera. La selección previa de «NO VIDA» en SCA2 no se cronometra. Se eligió una póliza con varios resultados para no abrir el detalle automáticamente.
- **Selector de alta:** desde el clic en «Alta solicitud anulación» hasta que se muestran «Número póliza» vacío y «Cancelar». Se canceló sin introducir póliza. **No mide la carga de cabecera.**

Las mediciones se hicieron en Chrome de escritorio con Playwright CDP, en la misma sesión autenticada y alternando el orden de SCA y SCA2 entre rondas. Se usaron el [buscador legacy de SCA](https://mapfrespain-test.appiancloud.com/suite/sites/sca-site/page/b-squeda) y el [buscador nativo de SCA2](https://mapfrespain-test.appiancloud.com/suite/sites/sca2/page/buscador), verificados con `getSite` del MCP de Appian TEST. Se usó el reloj monotónico de Chrome, sin incluir el inicio de sesión ni limpiar la caché del navegador. El Excel adjunto incluye las muestras con su hora UTC y los criterios de cada medición.

## Mediciones históricas de TEST

| Fecha y método | Póliza / solicitud | SCA (s) | SCA2 (s) | Lectura |
|---|---|---:|---:|---|
| 23/09/2026 · Navegador · Apertura del formulario de alta | `2001900000007` | ≈40 | ≈10 | ≈30 s menos en SCA2; una ejecución por lado, sin estado de caché consignado. [Doc. 10](https://github.com/mapfre-pilot/spring-boot-realworld-example-app/blob/de479e1/docs/sca/10-plan-despliegue-test.md) |
| 27/11/2026 · MCP `testInterface` · Cabecera de alta de SCA2 v61 | `2002100194588` | — | 9,4 primera evaluación / 2,3 siguiente | **7,1 s menos con caché en SCA2**, no una comparación SCA–SCA2. Una evaluación por condición; no fue navegación en el sitio. La primera evaluación creó una fila de caché. [Doc. 43-I, §4](https://github.com/mapfre-pilot/spring-boot-realworld-example-app/blob/676f662/docs/sca/43-I-cache-cabecera-alta.md#4-pruebas-en-test-sin-gastar-p%C3%B3lizas-solo-lectura-de-la-cabecera-con-testrule) |
| 21/10/2026 · Navegador · Cabecera de detalle en SCA2 | `2002000008470` / `15787530` | — | 5,86 primera apertura / 1,81 F5 / 0,74 reentrada | Una observación por tipo de apertura. La primera creó caché; no hay par SCA. [Doc. 43-D, §11.8](https://github.com/mapfre-pilot/spring-boot-realworld-example-app/blob/3528ae165349df7f421e7f0c1900276f9cc5abe9/docs/sca/43-D-cache-cabecera.md) |

## Límites y cobertura pendiente

- **Cabecera de alta y detalle con caché fría o caliente:** no se midieron de nuevo. SCA2 puede escribir una fila de caché de servidor al cargar una cabecera sin fila vigente. En la consulta de solo lectura a `SCA2 Datos Cabecera` no se encontraron filas con vigencia para la serie. No se forzó el refresco, no se abrió una cabecera SCA2 sin caché y no se pulsó «Guardar», «Aceptar», «Decidir» ni ninguna acción de gestión. El resultado histórico de 9,4/2,3 s queda separado de la medición de navegador.
- **Bandeja y tareas:** no se identificó una pareja de bandejas funcionales accesibles desde estos sitios con SISANS. La página administrativa «Errores» de SCA2 no equivale a una bandeja de trabajo de SCA. No se abrió ni tomó ninguna tarea activa.
- Tres muestras por escenario sirven para orientar la revisión de calidad, no para estimar un SLA ni extrapolar a PRO. Para cerrar la comparativa de cabecera y detalle, usar una póliza/solicitud de control ya cacheada en SCA2 para la medida en caliente, y acordar aparte si se permite la escritura automática de caché para medir en frío.
