# Regresión de SCA2 en Playwright — guía para QA

Esta suite comprueba el site nativo de SCA2 en **Appian TEST** después de cada despliegue. No sustituye el plan funcional de 203 casos: comprueba la navegación y el listado, sin tramitar solicitudes.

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

## 3. Ejecutar y consultar resultados

```sh
npm test                            # Suite completa
npm test -- --grep '@smoke'           # Comprobación rápida
npm test -- --grep '@buscador|@errores'
npm test -- --list                   # Inventario sin acceder a TEST
npm run report                       # Informe de la última ejecución
```

También puedes filtrar por `@cuadro`, `@mantenimiento`, `@permisos` y `@sso`. No ejecutes dos cuentas a la vez en la misma carpeta: sus informes se sobrescriben. El informe HTML está en `playwright-report/index.html`; conserva la carpeta completa. Para diagnóstico, Playwright conserva traza, captura y vídeo de los fallos en `test-results/`. Esos artefactos pueden contener datos de TEST o detalles del navegador: revísalos antes de compartirlos y limita su acceso.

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

## 5. Por qué es de solo lectura

- Solo se navega a las tres pantallas nativas permitidas, sin parámetros de negocio. Los helpers únicamente manipulan filtros locales, paginación y la opción de menú «Variables de la aplicación». No hay clic genérico ni valores de póliza, solicitud o cliente configurables. No se usa la póliza 15788422.
- Durante los tests se bloquea la navegación fuera de esas pantallas, los orígenes ajenos a TEST y las rutas reconocibles de tareas, acciones, procesos, mecanización y Web APIs. Se permiten las peticiones de Appian necesarias para renderizar y filtrar SAIL (también utiliza POST para lecturas). La guarda no distingue qué reglas se ejecutan dentro de un POST SAIL ni puede interceptar llamadas servidor a servidor: no es un sustituto de revisar el SAIL antes de incorporar una vista o interacción nueva.
- No se abre un alta, una tarea, un detalle de solicitud ni `SCA2_MecanizacionPrincipal` (abrirla escribe observaciones). El buscador por póliza/cliente y el detalle pueden consultar CORE desde el servidor. No se abren los recorridos de convivencia `/sca-site` o `/decidir-accion`: este último puede evaluar la rama piloto que consulta las últimas gestiones en CORE, incluso al entrar sin filtros. Tampoco se incluyen argumentos, gestión de conceptos ni configuración legacy que consultan servicios CORE. Sin guardar, decidir, aceptar, autorizar, finalizar, posponer, relanzar, descartar ni modificar constantes.
- Cada escenario comprueba que no ha aparecido un error SAIL con «An error occurred» o «Se ha producido un error». Ver errores históricos en la propia bandeja no cuenta como error de renderizado.
