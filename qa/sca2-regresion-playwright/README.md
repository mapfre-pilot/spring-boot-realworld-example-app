# Regresión de SCA2 en Playwright — guía para QA

Esta suite de **Appian TEST** tiene dos bloques: consultas sin gastar pólizas y recorridos completos asistidos antes de subir. No sustituye el plan funcional de 203 casos ni automatiza las decisiones de negocio.

## 1. Preparar Playwright

Descomprime el ZIP en una carpeta de trabajo y abre una terminal en `sca2-regresion-playwright` (o entra en `qa/sca2-regresion-playwright` en el repositorio). Necesitas Node.js 22 o posterior y acceso a Appian TEST:

```sh
npm ci
npx playwright install chromium
```

En un Linux sin las bibliotecas del navegador, sigue el procedimiento de tu equipo para `npx playwright install --with-deps chromium`. Para el acceso SSO necesitas también Google Chrome de escritorio. Puedes usar `npm test` desde la terminal o abrir la carpeta en VS Code con la extensión **Playwright Test for VSCode**, seleccionando `playwright.config.ts` y lanzando los tests desde *Testing*. En ese caso inicia VS Code desde un entorno que ya tenga cargadas las variables necesarias.

## 2. Elegir cuenta y autenticación

| Variable | Uso |
| --- | --- |
| `BASE_URL` | Opcional. Solo admite `https://mapfrespain-test.appiancloud.com` (el valor por defecto), con o sin barra final. No funciona en PRO. |
| `AUTH_MODE` | `basic` (por defecto) para cuentas de acceso básico, o `sso` para SSO Mapfre NO PRO. |
| `APPIAN_USERNAME`, `APPIAN_PASSWORD` | Credenciales TEST de acceso básico. Inyéctalas desde el gestor de secretos o el ejecutor de QA; no las escribas en el repositorio, en comandos versionados ni en el historial de la terminal. Si `APPIAN_PASSWORD` no está definida, se admite `APPIAN_TEST_DEVIN_PASSWORD`. |
| `SCA2_PROFILE` | `admin` (por defecto) u `operador`. Selecciona qué pestañas se esperan; no concede permisos. El operador no ejecuta las consultas de administración. |
| `STORAGE_STATE` | Fichero de sesión para SSO. Por defecto, `.auth/sca2.json`, relativo a la carpeta de la suite. No se usa en modo básico. |

### Acceso básico

Una vez inyectadas las credenciales, ejecuta `npm test`. La autenticación básica se hace en un contexto separado, sin traza, vídeo ni captura; la sesión se conserva solo en memoria durante la ejecución.

### SSO Mapfre NO PRO

En una terminal con escritorio:

```sh
export AUTH_MODE=sso
export SCA2_PROFILE=operador
export STORAGE_STATE=.auth/operador.json
npm run login
npm test
```

El script abre Chrome y selecciona **SSO Mapfre NO PRO**. Completa tú el inicio de sesión y el MFA si procede. Al volver al buscador, el script guarda la sesión y cierra Chrome. No hace falta volver a pasar por Microsoft en cada test. Si la sesión caduca, elimina el fichero anterior y repite `npm run login`. El script no sobrescribe un fichero existente. Usa un estado separado por cuenta; no lo adjuntes ni lo subas a Git. En PowerShell, usa `$env:AUTH_MODE = 'sso'`, `$env:SCA2_PROFILE = 'operador'` y `$env:STORAGE_STATE = '.auth/operador.json'`.

Para reutilizar una sesión de Chrome de escritorio ya autenticada en el CDP local `29229`, deja una sola pestaña en el buscador SCA2 (o en Decidir Acción para TASK-102 y el Bloque 2). Con `AUTH_MODE=sso SCA2_PROFILE=operador SCA2_EXISTING_CHROME=1`, la prueba usa esa pestaña: no ejecuta el login, no necesita `STORAGE_STATE` para el operador y guarda un vídeo por caso sin cerrar Chrome. Selecciona el caso correspondiente a la cuenta de la pestaña con `--grep`.

## 3. Ejecutar y consultar resultados

```sh
npm test -- --grep '@bloque1'         # Consultas, no gasta pólizas
npm test -- --grep '@smoke'           # Comprobación rápida
npm test -- --grep '@buscador|@errores'
npm test -- --list                   # Inventario sin acceder a TEST
npm run report                       # Informe de la última ejecución
```

También puedes filtrar por `@cuadro`, `@mantenimiento`, `@permisos` y `@sso`. Cada caso que abre la aplicación graba vídeo y adjunta una captura final y el balance de consola/red. No ejecutes dos cuentas a la vez en la misma carpeta: sus informes se sobrescriben. El informe HTML está en `playwright-report/index.html`; conserva la carpeta completa. Esos artefactos pueden contener datos de TEST: revísalos antes de compartirlos y limita su acceso.

Para comprobar altas nuevas de errores por caso en el Bloque 1, configura `SCA2_MCP_TEST` con la ruta absoluta al launcher STDIO de Appian Dev MCP TEST aprobado por el equipo. Se fuerza TEST y modo `readonly` y solo se usa `listRecordData`. Una variación de `SCA2 Error` es global; no prueba que la haya producido el caso. Si no hay MCP, el informe lo indica y no acredita ese control. No hay tramites que contrastar con CORE en este bloque.

Para TASK-95 ejecuta con el operador SSO y pasa en `SCA2_CORE_ULTIMAS` los IDs separados por comas de la consulta de CORE para el mismo NUUMA, cruzados con los records activo/histórico y el ámbito del listado. No pulses Buscar con una póliza real. Para TASK-102 usa SISANS y `SCA2_NO_PILOTO=1`, tras verificar por MCP que no pertenece a `SCA2 Piloto` ni a `SCA2 Supervisores`. El secreto de JJGONZ2 está caducado; no lo reintentes. En una estación donde Playwright no encuentre Chrome, `CHROME_EXECUTABLE` permite indicar el binario de escritorio.

**Octane:** usa `test-results/junit.xml` como entrada de la integración de resultados de pruebas automatizadas del pipeline de QA (formato JUnit). Si QA usa un publicador de resultados, configúralo para recoger el XML también si Playwright falla y asociarlo al mismo build/despliegue. El informe HTML y el XML son distintos; no se importa el ZIP HTML como JUnit. La suite no envía nada a Octane por sí sola. Los IDs de la tabla son trazabilidad documental, no vinculan automáticamente las pruebas a casos manuales de Octane.

## 4. Cobertura y trazabilidad al Excel

Referencias por **hoja + ID** de `Plan_pruebas_SCA2_resultados_calidad.xlsx`. «Parcial» significa que se verifica solo el paso de consulta indicado; no equivale a acreditar el caso completo.

| Prueba | Comprueba | Caso del Excel |
| --- | --- | --- |
| Entrada al buscador nativo | El site carga y el administrador ve Solicitudes, Errores y Gestiones mantenimiento. | Sin caso directo. |
| Buscador: campos, filtro y columnas | Campos de cliente, botón Buscar sin pulsarlo y columnas de las últimas solicitudes. | **Gestión de solicitudes**: `Sheet1-1` (campos), `Sheet1-2` (presencia del listado), `Sheet1-9` (botón Buscar), todos parciales. |
| Buscador: filtro por Automóviles | El selector aplica Automóviles al listado local; ninguna fila de otra línea queda visible. Puede no haber datos de esa línea. | **Gestión de solicitudes**: `Sheet1-2` (listado), parcial. No es una búsqueda por póliza o NIF. |
| Buscador: paginación | Avanza y vuelve sin abrir filas. Se omite si no existe segunda página. | **Gestión de solicitudes**: `Sheet1-4` (paginación; no compara diseño visual), parcial. |
| Bandeja de errores: filtros y columnas | Encabezado, filtros y columnas de la bandeja, sin seleccionar filas. | Sin caso directo. |
| Bandeja de errores: filtro sin coincidencias | Un texto sintético deja el contador a cero y se puede quitar del filtro. | Sin caso directo. |
| Cuadro de mando | Resumen, indicadores y filtros disponibles, sin exigir cifras concretas. | Sin caso directo. |
| Mantenimiento: variables | Tabla de configuración con grupo, variable, valor vigente y tipo; no abre el editor. | Sin caso directo. No cubre activar/desactivar ni conceptos funcionales de la hoja **Gestión aplicación**. |
| Operador SSO: permisos | El buscador carga con un operador y no muestra pestañas administrativas. Se omite en básico o con perfil admin. | Sin caso directo. No comprueba la autorización para dar de alta. |

## 5. Límite del Bloque 1

- Se navega a las tres pantallas nativas, a Inicio de ANL para cambiar fechas de Reportes y, con el control no piloto explícito, a la entrada limpia de Decidir Acción. No se pasa ninguna póliza ni se abre detalle o tarea. No se usa la póliza 15788422.
- Durante los tests se bloquea la navegación fuera de esas pantallas, los orígenes ajenos a TEST y las rutas reconocibles de tareas, acciones, procesos, mecanización y Web APIs. Se permiten las peticiones de Appian necesarias para renderizar y filtrar SAIL (también utiliza POST para lecturas). La guarda no distingue qué reglas se ejecutan dentro de un POST SAIL ni puede interceptar llamadas servidor a servidor: no es un sustituto de revisar el SAIL antes de incorporar una vista o interacción nueva.
- El buscador nativo y la rama piloto pueden consultar CORE en el servidor; consultar no gasta una póliza. Sin guardar, decidir, aceptar, autorizar, finalizar, posponer, relanzar, descartar ni modificar constantes.
- Cada escenario comprueba que no ha aparecido un error SAIL con «An error occurred» o «Se ha producido un error». Ver errores históricos en la propia bandeja no cuenta como error de renderizado.

## 6. Bloque 2: ejecutar un flujo asistido con una póliza reservada

1. Obtén una póliza de prueba reservada para **un solo** flujo de `Polizasgeneral.xlsx` o, si no está disponible, una póliza OK de `Plan_pruebas_SCA2_resultados_calidad.xlsx` aprobada para reutilizar. **Nunca uses 15788422.** Comprueba con el MCP de TEST que CFERNA7 sigue en `SCA2 Piloto` y JJGONZ2 fuera. No cambies grupos.
2. Antes de cualquier alta o acción, valida **esa póliza** en reglas, API clientes y CORE. Con el MCP de TEST, pasa a Clientes el criterio como objeto JSON serializado, no como mapa de entrada. Justo antes del alta, comprueba en CORE y en `SCA2 Solicitud` que no haya una solicitud en curso. Si falla un servicio, no hay credenciales o la póliza no produce el flujo esperado, no inicies la prueba o deja el caso como no ejecutado. No fuerces la ruta ni reutilices la póliza cuando una escritura se haya enviado.
3. Elige el nombre del caso con `npm test -- --grep '@bloque2' --list`. Prepara `.evidencias/<flujo>.antes.json` con esta estructura (reemplaza los marcadores y registra el resultado en UTC):

   ```json
   {"site":"https://mapfrespain-test.appiancloud.com","flujo":"piloto-fin-nivel1","usuario":"CFERNA7","poliza":"<reservada>","fuente":"Polizasgeneral.xlsx","comprobadoEn":"<ISO-8601 UTC>","precontroles":{"reglas":"OK","clientes":"OK","core":"OK","sinSolicitudEnCurso":true,"piloto":true}}
   ```

4. Abre el Inspector desde el escritorio con la sesión SSO del usuario correcto, no en headless. El script valida los precontroles declarados, abre Decidir Acción y pausa para que un analista haga **solo** el recorrido indicado con la póliza reservada:

   ```sh
   AUTH_MODE=sso SCA2_PROFILE=operador STORAGE_STATE=.auth/piloto.json \
     PWDEBUG=1 SCA2_FLUJO=piloto-fin-nivel1 npm test -- --grep '@bloque2.*piloto-fin-nivel1|piloto-fin-nivel1'
   ```

5. Antes de pulsar **Resume**, consulta CORE y los records `SCA2 Error` y `SCA2 Solicitud` por el ID y desde el inicio del caso, mediante MCP TEST sin DML. Anota los resultados reales en `.evidencias/<flujo>.despues.json`. Normaliza el estado con la misma convención en los dos sistemas, conserva los códigos originales en tus notas y documenta cualquier diferencia. No rellenes «OK» a partir del resultado esperado. Para `legacy`, usa `sca2:null` únicamente si el record no existe. Deja la pantalla final visible al reanudar.

   ```json
   {"flujo":"piloto-fin-nivel1","poliza":"<reservada>","solicitud":"<id>","comprobadoEn":"<ISO-8601 UTC>","nuevosErrores":[],"core":{"solicitud":"<id>","poliza":"<reservada>","estado":"FINALIZADA_ANULACION_REALIZADA","nivel":1},"sca2":{"solicitud":"<id>","poliza":"<reservada>","estado":"FINALIZADA_ANULACION_REALIZADA","nivel":1},"decisionNivel2":"FIN"}
   ```

   En `contra-positivo` y `contra-negativo`, añade `argumentosCORE` (lista de códigos activos y ejecutados de la gestión en CORE), `argumentosConsulta` (lista equivalente en la interfaz) y `nuumaVacioComoGuion`. En `posponer`, añade `gestionesSGC3` (debe ser 1). Para `autorizacion`, usa `SCA2_APPROVER_STATE=.auth/no-piloto.json` con la sesión de JJGONZ2 y añade `"autorizador":"JJGONZ2"` a los precontroles como campo del objeto raíz: con CFERNA7 deja la solicitud pendiente de autorización y reanuda para hacer la acción y completar las evidencias desde la segunda sesión. Las consultas CORE y la interacción de negocio del Bloque 2 son manuales; Playwright verifica el formato/coherencia del contraste y registra la sesión. Un flujo omitido o una comprobación no disponible no es un pase.
