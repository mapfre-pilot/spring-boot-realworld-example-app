# 93 · Grupo de supervisores de SCA2

En Appian TEST, los permisos funcionales de supervisión pasan de `SCA2 Administrators` a `SCA2 Supervisores` mediante la constante Group `SCA2_GRP_SUPERVISORES`. La constante anterior se conserva; Appian solo enumera la aplicación SCA2 como dependiente. No se han cambiado las ACL de diseño.

## Objetos y versiones en TEST

| Objeto | Antes → después | Cambio |
| --- | --- | --- |
| `SCA2 Supervisores` | Nuevo (ID 1608) | Cinco miembros directos copiados de Administrators. Miembro directo de `SCA2 Users` y administrado por `SCA2 Administrators`. |
| `SCA2_GRP_SUPERVISORES` | Nueva → 1 | Constante Group en la carpeta de reglas y constantes de SCA2, con valor `SCA2 Supervisores`. |
| `SCA2_DetalleSolicitud` | 83 → 84 | Trazabilidad técnica y permisos funcionales del detalle. |
| `SCA2_DetalleSolicitud_HistPiloto` | 5 → 6 | Trazabilidad técnica y permisos funcionales en el detalle de histórico/piloto. |
| `SCA2_GestionVariablesAplicacion` | 6 → 7 | Control funcional de Variables de la aplicación. |
| `SCA2_CatMantenimiento` | 9 → 10 | Secciones de mantenimiento por grupo. |
| `SCA2_CuadroMando_HistPiloto` | 3 → 4 | Control funcional del cuadro de mando de histórico/piloto. |
| `SCA2_BandejaErrores` | 19 → 20 | Control funcional de la bandeja de errores. |
| `SCA2_AltaSolicitudPage` | 62 → 63 | Excepción funcional de alta. |
| `SCA2_SolicitudAnulacion` | 14 → 15 | Excepción funcional de solicitud de anulación. |
| `SCA2_obtenerInformacionUsuario` | 4 → 5 | Perfil funcional especial; se conserva la condición de `SCA2 Alertas`. |
| `SCA2_puedeGestionarTarea` | 7 → 8 | Excepción de supervisión a las restricciones de asignación y perfil. |
| `SCA2 CMD Guardar Variable de Aplicación` | 6.0 → 7.0 (publicada) | Compuerta que comprueba el grupo del iniciador. |
| `SCA2 CMD GenerarPdf` | 4.0 → 5.0 (publicada) | Entrada `Administrators` de Modify Process Security: seguridad de la instancia, no del modelo. |
| `SCA2 CMD ObtenerDocumentoGD` | 6.0 → 7.0 (publicada) | Entrada `Administrators` de Modify Process Security: seguridad de la instancia, no del modelo. |
| `SCA2 Anulaciones` | 9 → 10 | Visibilidad de Errores y Gestiones mantenimiento. |
| `SCA_Site` | 13 → 14 | Visibilidad de errores y mantenimiento de SCA2; se conserva el requisito de piloto. |
| `SCA Decidir Accion` | 13 → 14 | Visibilidad de errores y mantenimiento de SCA2; se conserva el requisito de piloto. |

El grupo y la constante figuran en la aplicación SCA2. **SCA2 Caducidad TM 27-11-2026** contiene los 16 objetos SCA2 nuevos o modificados (nueve añadidos; siete ya presentes). **SCA Convivencia piloto SCA2 30-11-2026** ya contenía los dos sites de SCA, y se verificó que siguen en él.

## Verificación en TEST

- Se compararon los cuerpos de las ocho interfaces y dos reglas, las páginas de los tres sites, los nodos de los tres modelos y las ACL de esos 16 objetos antes y después. Las diferencias funcionales corresponden a la sustitución de la constante. Appian también normalizó valores vacíos de las entradas de Modify Process Security en GenerarPdf.
- La validación de diseño no encontró errores en 14 objetos. La evaluación genérica de los dos detalles sin identificador devolvió un error de filtro por valor nulo; ambos casos guardados pasaron y ambos detalles renderizaron sin error ni truncamiento al probarlos con un identificador existente.
- Con `devin`, `testRule` devolvió el perfil `CE_RM` / `CE_RM_OFICINA` y permitió gestionar una tarea simulada asignada a otra cuenta. En el site SCA2 se comprobaron Trazabilidad técnica, Gestiones mantenimiento, Variables de la aplicación y Bandeja de errores, sin cambiar datos.
- Los dos sites de SCA cargaron. Con `devin` no se mostraron las pestañas de SCA2 condicionadas al piloto; se comprobó que ambos sites conservan la expresión de piloto, pero no se probó la navegación con una cuenta que cumpla ambos requisitos.
- Guardar Variable finalizó con un código no reconocido que no coincide con ninguna rama de escritura: `COMPLETED`, `guardado: false`. No se cambió ningún valor real.

No se probó con un Supervisor que no sea también Administrador, ni se comprobó con ese perfil el inicio del modelo o la escritura de una variable. Tampoco se ejecutaron los flujos de PDF/GD, un caso archivado real, el alta, la reasignación de tareas ni el relanzamiento o descarte de errores.
