import { mkdir, writeFile } from 'node:fs/promises';
import { dirname } from 'node:path';
import { chromium } from '@playwright/test';
import { baseURL, paths, storagePath } from './settings.ts';

const browser = await chromium.launch({
  channel: 'chrome',
  headless: false,
  executablePath: process.env.CHROME_EXECUTABLE,
});
try {
  const context = await browser.newContext({ locale: 'es-ES' });
  const page = await context.newPage();
  await page.goto(baseURL + paths.buscador, { waitUntil: 'domcontentloaded' });
  const login = page.getByText('SSO Mapfre NO PRO', { exact: true });
  await login.click();
  console.log('Completa el acceso SSO Mapfre NO PRO en Chrome (incluido MFA si se solicita).');
  await page.waitForURL(baseURL + paths.buscador, { timeout: 300_000, waitUntil: 'commit' });
  await page.getByText('Buscar solicitud por', { exact: true }).waitFor({ timeout: 45_000 });
  await mkdir(dirname(storagePath), { recursive: true, mode: 0o700 });
  await writeFile(storagePath, JSON.stringify(await context.storageState({ indexedDB: true })), {
    flag: 'wx',
    mode: 0o600,
  });
  console.log('Sesión guardada. No compartas ni subas el fichero de estado al repositorio.');
} finally {
  await browser.close();
}
