import { expect, type ConsoleMessage, type Page, type Request, type Response, type TestInfo } from '@playwright/test';
import { baseURL } from './settings.ts';

export function observeBrowser(page: Page) {
  let consoleErrors = 0;
  let javascriptErrors = 0;
  const networkErrors: string[] = [];
  const onConsole = (message: ConsoleMessage) => {
    if (message.type() !== 'error') return;
    const source = message.location().url;
    if (!source || source === baseURL || source.startsWith(baseURL + '/')) consoleErrors++;
  };
  const onPageError = () => javascriptErrors++;
  const onResponse = (response: Response) => {
    if (response.url().startsWith(baseURL + '/') && response.status() >= 400) {
      networkErrors.push(`HTTP ${response.status()} (${response.request().resourceType()})`);
    }
  };
  const onRequestFailed = (request: Request) => {
    const failure = request.failure()?.errorText;
    if (request.url().startsWith(baseURL + '/') && failure !== 'net::ERR_ABORTED') {
      networkErrors.push(`Petición fallida (${request.resourceType()})`);
    }
  };
  page.on('console', onConsole);
  page.on('pageerror', onPageError);
  page.on('response', onResponse);
  page.on('requestfailed', onRequestFailed);

  return {
    stop() {
      page.off('console', onConsole);
      page.off('pageerror', onPageError);
      page.off('response', onResponse);
      page.off('requestfailed', onRequestFailed);
    },
    async finish(testInfo: TestInfo) {
      if (!page.isClosed() && page.url().startsWith(baseURL + '/suite/sites/')) {
        await testInfo.attach('Captura final', { body: await page.screenshot(), contentType: 'image/png' });
      }
      await testInfo.attach('Consola y red', {
        body: JSON.stringify({ consoleErrors, javascriptErrors, networkErrors }),
        contentType: 'application/json',
      });
      expect.soft(consoleErrors, 'Errores de consola en TEST').toBe(0);
      expect.soft(javascriptErrors, 'Excepciones JavaScript').toBe(0);
      expect.soft(networkErrors, 'Errores de red en TEST').toEqual([]);
    },
  };
}
