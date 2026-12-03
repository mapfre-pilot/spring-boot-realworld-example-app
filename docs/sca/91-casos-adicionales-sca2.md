# 91 · Casos adicionales de certificación SCA2

[Descargar el Excel de casos adicionales](pruebas/Casos_adicionales_SCA2.xlsx). **24 propuestas, sin ejecutar**: no se modificó Appian, no se invocaron procesos ni Web APIs de negocio y no se usaron pólizas.

## Criterio de cobertura

- Se revisaron los títulos, condiciones y pasos de los [203 casos del libro de Calidad](pruebas/Plan_pruebas_SCA2_resultados_calidad.xlsx), repartidos en diez hojas. Los ID fuente se reinician por plan; los nuevos continúan el **total consolidado**, de `manual_test-204` a `manual_test-227`, sin modificar ni reutilizar los anteriores.
- Los adjuntos reenviados devolvieron HTTP 401. Se utilizaron el Excel versionado con el mismo nombre y las [148 casuísticas de la versión Markdown](89-casuisticas-funcionales-sca2.md). No se pudo cotejar su identidad con los binarios adjuntos.
- Se excluyeron recorridos ya escritos en el plan, incluso si estaban sin ejecutar o en KO. Se añadió una prueba solo si cambia la condición, la rama o el resultado que se acredita: límite exacto, fallo concreto, orden de eventos, combinación de roles, o control de ausencia de efectos. Algunas ramas tienen evidencia aislada de rondas anteriores; el Excel no presenta esa evidencia como ejecución de los nuevos casos.
- Se contrastaron definiciones con Appian Dev MCP en TEST en modo solo lectura: Alta v62, Bandeja de Errores v19, Contraanulación Opciones v88, Tabla Piloto v6, Variables v6, reglas de Decidir y cabecera, constantes, modelos de Decidir, Caducar, Barrido y Batch NSE, grupos Piloto/Administrators/Alertas y metadatos de las Web APIs Decisora (GET) y caché de cabecera (POST). El grafo de Barrido observado despacha a Transaction Manager; esta lectura no acredita su temporizador ni el estado del tipo de trabajo. En el libro, cada caso indica su referencia y el hueco respecto al plan base.

## Casos por área

| Área | Casos | Alta | Media |
| --- | ---: | ---: | ---: |
| Alta | 4 | 3 | 1 |
| Decisión y recuperación | 3 | 3 | 0 |
| Contraanulación | 1 | 1 | 0 |
| Documentación | 3 | 2 | 1 |
| Convivencia y acceso | 4 | 3 | 1 |
| Cabecera y caché | 2 | 1 | 1 |
| Caducidad y batch | 4 | 4 | 0 |
| Histórico y alertas | 2 | 2 | 0 |
| Mantenimiento | 1 | 0 | 1 |
| **Total** | **24** | **19** | **5** |

**Primeras pruebas para Calidad.** Priorizar alta sin catalogación ofrecida y alta desde dos ventanas (204–205), respuesta malformada del motor y relanzamiento obsoleto (208–209), adjunto inválido que no debe permitir continuar (213), separación de la entrada legacy y los permisos de administración (215–216) y barrido paginado que no debe duplicar cierres ni confundir un rechazo CORE con éxito (222). Estas condiciones pueden bloquear o duplicar una gestión, habilitar una operación fuera de su ámbito o dejar un cierre sin acreditar.

## Preparación e importación

- **Casos adicionales** conserva las 12 columnas del Excel de Calidad y añade el área, la prioridad propuesta, el hueco, la referencia y las dos marcas S/N. **Resumen** incluye los recuentos por área.
- **Octane** separa acción y resultado esperado, con un paso por fila. Agrupar por **ID caso** y ordenar dentro del caso por **Nº paso**. La descripción incorpora las condiciones de datos. Validar la correspondencia de campos y prioridades con la plantilla o adaptador de *manual tests* del espacio QA antes de importar; no se ha probado la importación ni se han creado entidades en Octane.
- **Necesita póliza = S** indica que hace falta un contexto de póliza, que puede ser sintético; **no** autoriza consumir una real. Usar datos y usuarios de prueba ya preparados. Los casos que requieren dobles, configuración alternativa, control horario o ejecuciones de batch se reservan para un entorno aislado; no forzar fallos ni cambiar interruptores, grupos o trabajos en Appian TEST compartido.
- **Automatizable en Playwright = S** indica que la evidencia principal es observable en navegador si QA prepara los datos, perfiles y dobles necesarios. **N** indica que la aceptación depende de peticiones capturadas, estado interno, reloj, batch, versiones o trazas; una aserción de pantalla por sí sola no basta. No incluye scripts ni acredita ejecución.
