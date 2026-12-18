import { chromium, test as base, expect, type BrowserContext } from '@playwright/test';
import { authMode, baseURL, paths, storagePath } from './settings.ts';
import { guardRequests, ReadOnlySCA2 } from './read-only.ts';
import { observeBrowser } from './observations.ts';
import { snapshotErrors } from './records.ts';

type Storage = Awaited<ReturnType<BrowserContext['storageState']>>;
const existingChrome = process.env.SCA2_EXISTING_CHROME === '1';

const loginTest = base.extend<{}, { appianState: Storage | string }>({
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
});

export const sessionTest = loginTest.extend({
  ...(existingChrome ? {
    browser: [async ({}, use) => {
      if (authMode !== 'sso') throw new Error('El Chrome existente requiere AUTH_MODE=sso.');
      const browser = await chromium.connectOverCDP('http://localhost:29229', { isLocal: true });
      try {
        await use(browser);
      } finally {
        await browser.close();
      }
    }, { scope: 'worker' }] as const,
    page: async ({ browser }, use, testInfo) => {
      const path = testInfo.tags.some(tag => tag === '@convivencia' || tag === '@bloque2')
        ? paths.convivencia : paths.buscador;
      const tabs = browser.contexts().flatMap(context => context.pages()).filter(page => {
        const url = new URL(page.url());
        return url.origin === baseURL && url.pathname === path;
      });
      if (tabs.length !== 1) throw new Error(`Deja abierta una sola pestaña autenticada en ${path}.`);
      const page = tabs[0];
      const video = testInfo.outputPath('chrome.webm');
      await page.screencast.start({ path: video, size: { width: 1280, height: 800 } });
      try {
        await use(page);
      } finally {
        await page.screencast.stop();
        await testInfo.attach('Vídeo', { path: video, contentType: 'video/webm' });
      }
    },
  } : {}),
});

export const test = sessionTest.extend<{ sca2: ReadOnlySCA2 }>({
  sca2: async ({ page }, use, testInfo) => {
    const violations: string[] = [];
    const extra = testInfo.tags.includes('@anl') ? 'anl' : testInfo.tags.includes('@convivencia') ? 'convivencia' : undefined;
    const before = await snapshotErrors();
    const unguard = await guardRequests(existingChrome ? page : page.context(), violations, extra, testInfo.tags.includes('@detalle-f5'));
    const monitor = observeBrowser(page);
    const sca2 = new ReadOnlySCA2(page, extra);
    try {
      await use(sca2);
      await monitor.finish(testInfo);
    } finally {
      monitor.stop();
      await unguard();
    }
    const after = await snapshotErrors();
    const newErrors = before && after ? [...after].filter(id => !before.has(id)) : null;
    await testInfo.attach('SCA2 Error / Solicitud frente a CORE', {
      body: JSON.stringify({
        nuevosErroresGlobales: newErrors?.length ?? null,
        errores: newErrors ? 'Ventana global; no atribuye errores a la prueba' : 'Sin MCP configurado',
        solicitudCore: 'No aplica: el caso no crea ni tramita solicitudes',
      }),
      contentType: 'application/json',
    });
    if (newErrors) expect.soft(newErrors.length, 'Nuevos errores globales durante la prueba').toBe(0);
    expect(violations, 'La guarda de solo lectura bloqueó peticiones').toEqual([]);
    await sca2.assertNoSailError();
  },
});

export { expect };
