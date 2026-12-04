import { test as base, expect, type BrowserContext } from '@playwright/test';
import { authMode, baseURL, paths, storagePath } from './settings.ts';
import { guardRequests, ReadOnlySCA2 } from './read-only.ts';

type Storage = Awaited<ReturnType<BrowserContext['storageState']>>;

export const test = base.extend<{ sca2: ReadOnlySCA2 }, { appianState: Storage | string }>({
  appianState: [async ({ browser }, use) => {
    if (authMode === 'sso') {
      await use(storagePath);
      return;
    }

    const username = process.env.APPIAN_USERNAME;
    const password = process.env.APPIAN_PASSWORD ?? process.env.APPIAN_TEST_DEVIN_PASSWORD;
    if (!username || !password) {
      throw new Error('Acceso básico: configura APPIAN_USERNAME y APPIAN_PASSWORD antes de ejecutar.');
    }

    const context = await browser.newContext({ locale: 'es-ES', serviceWorkers: 'block' });
    let state: Storage;
    try {
      const page = await context.newPage();
      const target = baseURL + paths.buscador;
      await page.goto(target, { waitUntil: 'domcontentloaded' });
      await page.getByText(/Acceso Básico/).click();
      if (new URL(page.url()).origin !== baseURL) throw new Error('El formulario no pertenece a Appian TEST.');
      await page.locator('input[name="un"]').fill(username);
      await page.locator('input[name="pw"]').fill(password);
      await page.locator('[type="submit"]').click();
      await expect(page.getByText('Buscar solicitud por', { exact: true })).toBeVisible();
      state = await context.storageState({ indexedDB: true });
    } finally {
      await context.close();
    }
    await use(state);
  }, { scope: 'worker', timeout: 60_000 }],

  storageState: async ({ appianState }, use) => use(appianState),

  sca2: async ({ page, context }, use) => {
    const violations: string[] = [];
    await guardRequests(context, violations);
    const sca2 = new ReadOnlySCA2(page);
    await use(sca2);
    expect(violations, 'La guarda de solo lectura bloqueó peticiones').toEqual([]);
    await sca2.assertNoSailError();
  },
});

export { expect };
