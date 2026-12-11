# SCA2: API Clients con la autenticación compartida de SCAC y CMP

**Appian TEST · 11/12/2026 · INBOX-131 («Usar los 3 de SCAC y CMP»).** Sin cambios en SCAC, CMP, SCA ni CORE.

## Cambios

| Regla SCA2 (v2) | Integración compartida |
| --- | --- |
| `SCA2_benefitsAPIClients` | `SCAC_APIClients_Benefits` |
| `SCA2_contactMethodAPIClients` | `CMP_APIClients_contactMethod` |
| `SCA2_addressAPIClients` | `SCAC_APIClients_Address` |

Se conservaron los parámetros y la extracción de `result.body`, también en caso de error. La búsqueda activa, el perfil, la integralidad, los checks, SGC3 y Retos no cambian. La búsqueda activa ya consumía CMP. Beneficios y dirección siguen el patrón de autenticación de SCAC; contacto usa el token con caché y renovación de CMP.

Se eliminó el ajuste `USAR_TOKEN_CACHE_APICLIENTS` del catálogo `SCA2_obtenerVariablesAplicacion` (v5) y del nodo y la condición de guardado del modelo **SCA2 CMD Guardar Variable de Aplicación** (v8.0 publicada). Se verificó el grafo de dependencias antes de retirar los once objetos siguientes en TEST:

- `SCA2_APIClients_search`, `SCA2_APIClients_Benefits`, `SCA2_APIClients_contactMethod`, `SCA2_APIClients_Address` y `SCA2_APIClients_Login`.
- `SCA2_obtenerTokenAPIClients`.
- `SCA2_TXT_APICLIENTS_USER`, `SCA2_TXT_APICLIENTS_PASS`, `SCA2_TXT_APICLIENTS_CLIENT_ID`, `SCA2_TXT_APICLIENTS_CLIENT_SECRET` y `SCA2_USAR_TOKEN_CACHE_APICLIENTS`.

**Se conserva `SCA2_HOST_APICLIENTS`** por entorno. No se purgó ninguna caché.

## Verificación en TEST

- Con el fixture de consulta documentado en [test_integraciones_cs.md](analisis/test_integraciones_cs.md), la búsqueda CMP respondió HTTP 200 al enviar el cuerpo JSON como texto en `testRule` (como objeto, el MCP devolvía 500). Se obtuvo cliente y dirección sin modificar la póliza.
- Las tres consultas custom y sus equivalentes compartidas devolvieron HTTP 200 con cuerpos iguales. Las tres reglas SCA2 publicadas devolvieron el mismo cuerpo que sus integraciones custom anteriores.
- IDs de control: beneficios y contacto devolvieron HTTP 404, código `01` y «No se han encontrado registros» en las dos rutas; dirección devolvió HTTP 400, código `00` y el mismo error de validación. El cuerpo de error contiene detalles variables por llamada, por lo que no es idéntico byte a byte. No se localizó una dirección inexistente con un ID de formato válido para probar un 404 separado.
- `SCA2_obtenerDatosCabeceraLive` y `SCA2_construirContextoAlta` devolvieron resultado sin error antes y después en ejecución de solo lectura. No se creó ninguna solicitud. El catálogo actualizado devolvió 38 filas sin el ajuste retirado. En v8.0 se comprobó que solo cambió la rama de ese ajuste y que Start conservó su destino.

## Paquete y despliegue

Paquete parcial **SCA2 Caducidad TM 27-11-2026** (`230be394-bb39-4d0c-bb48-e7966391839f`): las tres reglas v2 se añadieron (3 añadidas, 0 fallos). La regla de catálogo y el modelo ya estaban incluidos; se verificaron los cinco objetos por UUID y que el paquete conserva `SCA2_HOST_APICLIENTS`. Los once objetos retirados no figuraban en el paquete. Total: 121 objetos.

**PRO:** confirmar primero que los tres objetos compartidos están desplegados y accesibles. Importar el parcial, probar las consultas y comprobar que no queden dependencias. **Las eliminaciones no viajan en el paquete**: si los objetos existen en PRO, retirarlos manualmente en el orden anterior, dejando las constantes para el final y conservando `SCA2_HOST_APICLIENTS`. Si hay que revertir, restaurar primero las dependencias custom y sus valores desde el respaldo seguro del entorno, y después las versiones anteriores de las reglas y del modelo. No guardar credenciales en Git.
