import { expect, type BrowserContext, type Page, type Route } from '@playwright/test';
import { baseURL, paths } from './settings.ts';

type Screen = keyof typeof paths;
const allowedScreens = new Set<string>([paths.buscador, paths.errores, paths.mantenimiento]);
const blockedEndpoint = /(?:\/|^)(?:webapi|process-models?|processes?|tasks?|actions?|start-?process|start-?action|mecaniz[^/?]*)(?=\/|$)/i;
const noBusinessData = 'sca2-playwright-control-sin-coincidencia';
const sailError = /^(?:An error occurred|Se ha producido un error)(?:[.!:]|\s|$)/i;

export async function guardRequests(target: BrowserContext | Page, violations: string[], extra?: Screen, detalleF5 = false) {
  const handle = async (route: Route) => {
    const request = route.request();
    const url = new URL(request.url());
    const path = decodeURIComponent(url.pathname);
    const document = request.isNavigationRequest();
    const detailReload = detalleF5 && extra === 'convivencia' && path === paths.convivencia &&
      url.searchParams.size === 1 && Boolean(url.searchParams.get('$sp'));
    const optionalAsset = !document && request.method() === 'GET' && (
      (url.origin === 'https://fonts.gstatic.com' && request.resourceType() === 'font') ||
      (url.origin === 'https://js-cdn.dynatrace.com' && request.resourceType() === 'script')
    );
    if (
      url.origin !== baseURL ||
      blockedEndpoint.test(path) ||
      (document && (request.method() !== 'GET' ||
        !(allowedScreens.has(path) || (extra && path === paths[extra])) || (url.search !== '' && !detailReload)))
    ) {
      if (!optionalAsset) {
        violations.push(document ? 'Navegación fuera de las pantallas de consulta' : 'Petición fuera del sitio o a un endpoint no permitido');
      }
      await route.abort('blockedbyclient');
      return;
    }
    await route.continue();
  };
  await target.route('**/*', handle);
  return () => target.unroute('**/*', handle);
}

export class ReadOnlySCA2 {
  constructor(private readonly page: Page, private readonly extra?: Screen) {}

  async open(screen: Screen) {
    const path = paths[screen];
    if (!(allowedScreens.has(path) || screen === this.extra)) {
      throw new Error('Pantalla no autorizada.');
    }
    await this.page.goto(baseURL + path, { waitUntil: 'domcontentloaded' });
    await expect(this.page).toHaveURL(baseURL + path);
  }

  async selectLine() {
    await this.page.getByRole('combobox', { name: 'Línea de negocio', exact: true }).click();
    await this.page.getByRole('option', { name: 'Automóviles', exact: true }).click();
  }

  async paginate(direction: 'anterior' | 'siguiente') {
    await this.page.getByRole('button', { name: `Página ${direction}`, exact: true }).click();
  }

  async filterErrors() {
    const input = this.page.getByRole('textbox', { name: 'Mensaje contiene', exact: true });
    await input.fill(noBusinessData);
    await input.press('Tab');
  }

  async clearErrorFilters() {
    await this.page.getByRole('button', { name: 'Limpiar filtros', exact: true }).click();
  }

  async openVariables() {
    await this.page.getByText('Variables de la aplicación', { exact: true }).click();
  }

  async assertNoSailError() {
    await expect(this.page.getByText(sailError).first()).toBeHidden();
  }
}
