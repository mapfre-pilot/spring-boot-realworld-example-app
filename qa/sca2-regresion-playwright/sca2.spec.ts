import { expect, test } from './fixtures.ts';
import { authMode, baseURL, paths, profile } from './settings.ts';

const lastRequests = 'Últimas solicitudes gestionadas';
const errorHeading = /^Bandeja de errores \(\d+\)$/;

test.describe('Bloque 1 · Sin gastar pólizas', { tag: '@bloque1' }, () => {
test('Entrada al buscador nativo y navegación de administrador', { tag: ['@smoke', '@permisos'] }, async ({ sca2, page }) => {
  test.skip(profile !== 'admin', 'La cuenta de esta ejecución no es administradora.');
  await sca2.open('buscador');
  await expect(page.getByText('Buscar solicitud por', { exact: true })).toBeVisible();
  for (const [name, path] of [
    ['Solicitudes anulación', paths.buscador],
    ['Errores', paths.errores],
    ['Gestiones mantenimiento', paths.mantenimiento],
  ]) {
    const link = page.getByRole('banner').getByRole('link', { name, exact: true });
    await expect(link).toBeVisible();
    await expect(link).toHaveAttribute('href', baseURL + path);
  }
});

test('Buscador: campos de cliente, filtro y columnas del listado', { tag: ['@smoke', '@buscador'] }, async ({ sca2, page }) => {
  await sca2.open('buscador');
  await expect(page.getByText(lastRequests, { exact: true })).toBeVisible();
  for (const name of [/^Nombre o razón social/, /^Primer apellido/, /^Segundo apellido/, /^Número documento/]) {
    await expect(page.getByRole('textbox', { name })).toBeVisible();
  }
  await expect(page.getByRole('combobox', { name: 'Tipo documento', exact: true })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Buscar solicitud', exact: false })).toBeVisible();
  for (const name of ['Número solicitud', 'Estado', 'Fecha solicitud', 'Número póliza', 'Línea negocio', 'Causa anulación', 'Fecha resolución', 'Observaciones']) {
    await expect(page.getByRole('columnheader', { name, exact: true })).toBeVisible();
  }
});

test('Buscador: filtra las últimas solicitudes por Automóviles', { tag: '@buscador' }, async ({ sca2, page }) => {
  await sca2.open('buscador');
  await expect(page.getByText(lastRequests, { exact: true })).toBeVisible();
  await sca2.selectLine();
  await expect(page.getByRole('combobox', { name: 'Línea de negocio', exact: true })).toHaveText('Automóviles');
  const dataRows = page.getByRole('row').filter({ has: page.getByRole('cell') });
  const wrongRows = dataRows.filter({ hasNot: page.getByRole('cell', { name: 'Automóviles', exact: true }) });
  await expect(wrongRows).toHaveCount(0);
});

test('Buscador: avanza y vuelve en el listado sin abrir ninguna fila', { tag: '@buscador' }, async ({ sca2, page }) => {
  await sca2.open('buscador');
  await expect(page.getByText(lastRequests, { exact: true })).toBeVisible();
  const next = page.getByRole('button', { name: 'Página siguiente', exact: true });
  await expect(page.getByRole('columnheader', { name: 'Número solicitud', exact: true })).toBeVisible();
  test.skip(!(await next.count()) || !(await next.isEnabled()), 'La cuenta no tiene una segunda página de solicitudes.');
  const firstRow = page.getByRole('row').filter({ has: page.getByRole('cell') }).first();
  const firstRequest = firstRow.getByRole('cell').first();
  const initial = (await firstRequest.innerText()).trim();
  expect(initial).not.toBe('');
  await sca2.paginate('siguiente');
  await expect(firstRequest).not.toHaveText(initial);
  await sca2.paginate('anterior');
  await expect(firstRequest).toHaveText(initial);
});

test.describe('Consultas de administrador', () => {
  test.skip(profile !== 'admin', 'Errores y Gestiones mantenimiento requieren el perfil administrador.');

  test('Bandeja de errores: filtros y columnas', { tag: ['@smoke', '@errores'] }, async ({ sca2, page }) => {
    await sca2.open('errores');
    await expect(page.getByRole('heading', { name: errorHeading })).toBeVisible();
    for (const name of ['Estado', 'Comando', 'Nodo', 'Código']) {
      await expect(page.getByRole('combobox', { name, exact: true })).toBeVisible();
    }
    for (const name of ['Solicitud', 'Comando', 'Nodo', 'Código', 'Mensaje', 'Intentos', 'Fecha', 'Relanzamiento']) {
      await expect(page.getByRole('columnheader', { name, exact: true })).toBeVisible();
    }
  });

  test('Bandeja de errores: filtra un texto de control y limpia el filtro', { tag: '@errores' }, async ({ sca2, page }) => {
    await sca2.open('errores');
    await expect(page.getByRole('heading', { name: errorHeading })).toBeVisible();
    await sca2.filterErrors();
    await expect(page.getByRole('heading', { name: 'Bandeja de errores (0)', exact: true })).toBeVisible();
    await sca2.clearErrorFilters();
    await expect(page.getByRole('textbox', { name: 'Mensaje contiene', exact: true })).toHaveValue('');
    await expect(page.getByRole('heading', { name: errorHeading })).toBeVisible();
  });

  test('Cuadro de mando: abre el resumen y muestra sus indicadores', { tag: ['@smoke', '@cuadro', '@mantenimiento'] }, async ({ sca2, page }) => {
    await sca2.open('mantenimiento');
    for (const text of ['Altas en el periodo', 'Pendientes de gestión', 'Finalizadas, canceladas o caducadas']) {
      await expect(page.getByText(text, { exact: true })).toBeVisible();
    }
    await expect(page.getByRole('combobox', { name: 'Línea de negocio', exact: true })).toBeVisible();
    await expect(page.getByRole('combobox', { name: 'Origen de la póliza', exact: true })).toBeVisible();
  });

  test('TASK-96: el cuadro distingue las solicitudes con anulación realizada', { tag: '@cuadro' }, async ({ sca2, page }) => {
    await sca2.open('mantenimiento');
    await expect(page.getByText('Finalizada. Anulación realizada', { exact: true }).first()).toBeVisible();
  });

  test('Mantenimiento: consulta la tabla de variables sin editar', { tag: '@mantenimiento' }, async ({ sca2, page }) => {
    await sca2.open('mantenimiento');
    await sca2.openVariables();
    for (const name of ['Grupo', 'Variable', 'Valor vigente', 'Tipo']) {
      await expect(page.getByRole('columnheader', { name, exact: true })).toBeVisible();
    }
  });
});

test('Operador SSO: el buscador no ofrece pestañas de administración', { tag: ['@permisos', '@sso'] }, async ({ sca2, page }) => {
  test.skip(authMode !== 'sso' || profile !== 'operador', 'Requiere sesión SSO de un usuario sin rol administrador.');
  await sca2.open('buscador');
  await expect(page.getByText(lastRequests, { exact: true })).toBeVisible();
  const header = page.getByRole('banner');
  const navigation = header.getByRole('button', { name: 'Navegación', exact: true });
  const collapsed = await navigation.isVisible();
  if (collapsed) await navigation.click();
  try {
    await expect(page).toHaveTitle(/Solicitudes anulación/);
    if (!collapsed) await expect(header.getByRole('link', { name: 'Solicitudes anulación', exact: true })).toBeVisible();
    await expect(page.getByRole('link', { name: 'Errores', exact: true })).toHaveCount(0);
    await expect(page.getByRole('link', { name: 'Gestiones mantenimiento', exact: true })).toHaveCount(0);
    await expect(page.locator(`a[href$="${paths.errores}"], a[href$="${paths.mantenimiento}"]`)).toHaveCount(0);
  } finally {
    if (collapsed) await navigation.click();
  }
});

test('TASK-99: Refrescar mantiene el filtro Automóviles sin navegar', { tag: '@buscador' }, async ({ sca2, page }) => {
  await sca2.open('buscador');
  await sca2.selectLine();
  const filter = page.getByRole('combobox', { name: 'Línea de negocio', exact: true });
  await expect(filter).toHaveText('Automóviles');
  await page.getByRole('button', { name: 'Refrescar', exact: true }).click();
  await expect(filter).toHaveText('Automóviles');
  await expect(page).toHaveURL(baseURL + paths.buscador);
  await expect(page.getByRole('row').filter({ has: page.getByRole('cell') })
    .filter({ hasNot: page.getByRole('cell', { name: 'Automóviles', exact: true }) })).toHaveCount(0);
});

test('TASK-95: las solicitudes visibles del NUUMA coinciden con CORE', { tag: ['@buscador', '@sso'] }, async ({ sca2, page }) => {
  const reference = process.env.SCA2_CORE_ULTIMAS;
  test.skip(authMode !== 'sso' || !reference, 'Requiere SSO y los IDs de CORE para el mismo NUUMA, cruzados con SCA2.');
  const expected = new Set(reference?.split(',').map(id => id.trim()));
  expect(expected.size).toBeGreaterThan(0);
  expect([...expected].every(id => /^\d{8,20}$/.test(id))).toBe(true);
  await sca2.open('buscador');
  await expect(page.getByRole('columnheader', { name: 'Número solicitud', exact: true })).toBeVisible();
  const rows = page.getByRole('row').filter({ has: page.getByRole('cell') });
  const actual = new Set<string>();
  const next = page.getByRole('button', { name: 'Página siguiente', exact: true });
  for (;;) {
    const first = rows.first().getByRole('cell').first();
    await expect(first).toBeVisible();
    for (const row of await rows.all()) actual.add((await row.getByRole('cell').first().innerText()).trim());
    if (!(await next.count()) || !(await next.isEnabled())) break;
    const initial = await first.innerText();
    await sca2.paginate('siguiente');
    await expect(first).not.toHaveText(initial);
  }
  expect([...actual].filter(id => !expected.has(id)).length, 'Solicitudes ajenas al NUUMA').toBe(0);
  expect([...expected].filter(id => !actual.has(id)).length, 'Solicitudes esperadas ausentes').toBe(0);
});

test('TASK-102: el operador no piloto abre el buscador clásico sin parámetros', { tag: ['@convivencia', '@sso'] }, async ({ sca2, page }) => {
  test.skip(authMode !== 'sso' || process.env.SCA2_NO_PILOTO !== '1',
    'Requiere SSO de un operador y comprobar que no pertenece a SCA2 Piloto ni a SCA2 Supervisores.');
  await sca2.open('convivencia');
  await expect(page.getByText('Buscar solicitud por', { exact: true })).toBeVisible();
  await expect(page.getByRole('button', { name: 'Refrescar', exact: true })).toHaveCount(0);
  await expect(page.getByRole('banner').getByRole('link', { name: 'Errores SCA2', exact: true })).toHaveCount(0);
  await expect(page.getByRole('banner').getByRole('link', { name: 'Gestión de mantenimiento SCA2', exact: true })).toHaveCount(0);
});

test('El detalle piloto sobrevive a F5 sin salir de Decidir Acción', { tag: ['@convivencia', '@sso', '@detalle-f5'] }, async ({ sca2, page }) => {
  test.skip(authMode !== 'sso' || process.env.SCA2_PILOTO_F5 !== '1', 'Requiere SSO de un operador piloto con solicitudes SCA2 activas.');
  test.setTimeout(90_000);
  await sca2.open('convivencia');
  const origin = page.getByRole('columnheader', { name: 'Origen', exact: true });
  await expect(origin).toBeVisible();
  await expect(page.getByRole('banner').getByRole('link', { name: 'Detalle solicitud SCA2', exact: true })).toHaveCount(0);
  const row = page.getByRole('row').filter({ has: page.getByRole('cell', { name: 'SCA2', exact: true }) }).first();
  const link = row.getByRole('cell').first().getByRole('link');
  await expect(link).toBeVisible();
  const policy = (await row.getByRole('cell').allInnerTexts()).map(text => text.trim()).find(text => /^\d{10,13}$/.test(text));
  expect(policy, 'Póliza de la fila SCA2').toBeDefined();
  const detail = page.getByText(new RegExp(`^${policy}\\s+-.*NIF:`)).first();
  const initialUrl = page.url();
  const initialTabs = page.context().pages().length;
  await link.click();
  await expect(detail).toBeVisible();
  await expect(page).toHaveURL(url => url.pathname === paths.convivencia && url.href !== initialUrl && url.searchParams.has('$sp'));
  expect(page.context().pages()).toHaveLength(initialTabs);
  await page.reload();
  await expect(detail).toBeVisible();
  await page.locator(`a[href="${paths.convivencia}"]`).last().click();
  await expect(origin).toBeVisible();
  await page.reload();
  await expect(origin).toBeVisible();
  await expect(detail).toBeHidden();
});

test('TASK-100: Reportes ANL acepta rango e impide uno invertido', { tag: '@anl' }, async ({ sca2, page }) => {
  await sca2.open('anl');
  await page.getByText('Reportes', { exact: true }).click();
  await expect(page.getByText('Recibidas vs Concluidas', { exact: true })).toBeVisible();
  await page.getByText('Desde/Hasta', { exact: true }).click();
  const desde = page.getByRole('textbox', { name: /^Desde/ });
  const hasta = page.getByRole('textbox', { name: /^Hasta/ });
  await expect(desde).not.toHaveValue('');
  await expect(hasta).not.toHaveValue('');
  await expect(page.getByText('Recibidas vs Concluidas', { exact: true })).toBeVisible();
  await hasta.fill('13/11/2026');
  await hasta.press('Tab');
  await desde.fill('14/11/2026');
  await desde.press('Tab');
  await expect(page.getByText('Indica un rango de fechas válido para ver los reportes.', { exact: true })).toBeVisible();
  await expect(page.getByText('Recibidas vs Concluidas', { exact: true })).toBeHidden();
});
});
