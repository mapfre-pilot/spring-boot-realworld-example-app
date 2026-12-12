import { readFile } from 'node:fs/promises';
import { join } from 'node:path';
import type { Route } from '@playwright/test';
import { expect, sessionTest as test } from './fixtures.ts';
import { observeBrowser } from './observations.ts';
import { authMode, baseURL, paths, profile } from './settings.ts';

const flows = [
  ['piloto-fin-nivel1', 'TASK-96: Alta piloto → mecanizar → nivel 2 con decisión FIN; finalizar en nivel 1', 'CFERNA7'],
  ['contra-positivo', 'TASK-97/98: Alta → contra anulación positiva → finalizar y comparar argumentos', 'CFERNA7'],
  ['contra-negativo', 'TASK-97/98: Alta → contra anulación negativa → nuevo nivel y cierre', 'CFERNA7'],
  ['posponer', 'Alta → posponer → retomar → cerrar, sin duplicar gestión SGC3', 'CFERNA7'],
  ['administrativa', 'Alta → acción administrativa → finalizar', 'CFERNA7'],
  ['autorizacion', 'Alta piloto → autorización fuera de norma por JJGONZ2 → mecanizar', 'CFERNA7'],
  ['verti', 'Alta de Verti → acción de vencimiento → mecanizar y cerrar', 'CFERNA7'],
  ['cancelar', 'Alta → cancelar la solicitud en curso y confirmar cierre', 'CFERNA7'],
  ['vida', 'Alta de Vida → cierre negativo', 'CFERNA7'],
  ['legacy', 'TASK-102: Alta no piloto en SCA → cerrar por el recorrido clásico', 'JJGONZ2'],
] as const;

const selected = process.env.SCA2_FLUJO;
const folder = '.evidencias';
const validIdentifier = (id: unknown, length: RegExp) =>
  typeof id === 'string' && length.test(id) && id.replace(/^0+/, '') !== '15788422';
const recent = (value: unknown) => {
  const elapsed = Date.now() - Date.parse(String(value));
  return elapsed >= 0 && elapsed <= 30 * 60_000;
};

async function readEvidence(file: string) {
  return JSON.parse(await readFile(join(folder, file), 'utf8'));
}

test.describe('Bloque 2 · Flujos completos asistidos', { tag: '@bloque2' }, () => {
  test.skip(!selected, 'Bloque 2 no habilitado: faltan selección del flujo y póliza precomprobada.');
  for (const [id, title, account] of flows) {
    test(`${id}: ${title}`, async ({ browser, page }, testInfo) => {
      test.skip(selected !== id, 'No se seleccionó este flujo ni se reservó una póliza para él.');
      test.skip(authMode !== 'sso' || profile !== 'operador' || process.env.PWDEBUG !== '1',
        'Requiere Chrome de escritorio, sesión del operador y Playwright Inspector (PWDEBUG=1).');

      const before = await readEvidence(`${id}.antes.json`);
      expect(before.site).toBe(baseURL);
      expect(before.flujo).toBe(id);
      expect(before.usuario).toBe(account);
      expect(recent(before.comprobadoEn), 'Comprobaciones de los últimos 30 minutos').toBe(true);
      expect(validIdentifier(before.poliza, /^\d{8,20}$/), 'Póliza de prueba válida y no excluida').toBe(true);
      expect(before.fuente).toMatch(/^(Polizasgeneral|Plan_pruebas_SCA2_resultados_calidad)\.xlsx$/);
      expect(before.precontroles).toEqual({
        reglas: 'OK', clientes: 'OK', core: 'OK', sinSolicitudEnCurso: true, piloto: account === 'CFERNA7',
      });
      const approver = id === 'autorizacion' ? process.env.SCA2_APPROVER_STATE : undefined;
      if (id === 'autorizacion') {
        expect(approver, 'La autorización requiere además la sesión SSO de JJGONZ2').toBeTruthy();
        expect(before.autorizador).toBe('JJGONZ2');
      }

      const monitor = observeBrowser(page);
      const start = Date.now();
      const scope = async (route: Route) => {
        if (new URL(route.request().url()).origin === baseURL) await route.continue();
        else await route.abort('blockedbyclient');
      };
      try {
        await page.route('**/*', scope);
        if (process.env.SCA2_EXISTING_CHROME !== '1') {
          await page.goto(baseURL + paths.convivencia, { waitUntil: 'domcontentloaded' });
        }
        await expect(page.getByText('Buscar solicitud por', { exact: true })).toBeVisible();
        console.log(`Completa «${title}» solo con la póliza precomprobada. Guarda ${id}.despues.json antes de reanudar.`);
        if (approver) console.log('En esta primera pausa, deja la solicitud SCA2 a la espera de autorización.');
        await page.pause();

        if (approver) {
          const context = await browser.newContext({
            baseURL, locale: 'es-ES', serviceWorkers: 'block',
            storageState: approver, recordVideo: { dir: testInfo.outputPath('autorizacion') },
          });
          const approverPage = await context.newPage();
          const approverMonitor = observeBrowser(approverPage);
          try {
            await context.route('**/*', scope);
            await approverPage.goto(paths.buscador, { waitUntil: 'domcontentloaded' });
            await expect(approverPage.getByText('Buscar solicitud por', { exact: true })).toBeVisible();
            console.log('En la segunda pausa, JJGONZ2 autoriza la solicitud SCA2, completa la mecanización y registra los resultados.');
            await approverPage.pause();
          } finally {
            try {
              await approverMonitor.finish(testInfo);
            } finally {
              await context.close();
              const video = approverPage.video();
              if (video) await testInfo.attach('Vídeo · sesión autorizadora', { path: await video.path(), contentType: 'video/webm' });
            }
          }
        }

        const after = await readEvidence(`${id}.despues.json`);
        expect(after.flujo).toBe(id);
        expect(after.poliza).toBe(before.poliza);
        expect(Date.parse(after.comprobadoEn)).toBeGreaterThanOrEqual(start);
        expect(Date.parse(after.comprobadoEn)).toBeLessThanOrEqual(Date.now());
        expect(validIdentifier(after.solicitud, /^\d{8,20}$/)).toBe(true);
        expect(after.nuevosErrores).toEqual([]);
        expect(after.core).toMatchObject({ solicitud: after.solicitud, poliza: before.poliza });
        expect(after.core.estado, 'Estado de CORE normalizado').toMatch(/^[A-Z0-9_]+$/);
        expect(after.core.nivel).toBeGreaterThanOrEqual(1);
        expect(after.core.nivel).toBeLessThanOrEqual(3);
        if (id === 'legacy') {
          expect(after.sca2, 'El recorrido clásico no crea una solicitud SCA2').toBeNull();
        } else {
          expect(after.sca2, 'SCA2 Solicitud frente a CORE (estado normalizado)').toEqual(after.core);
        }
        if (id === 'piloto-fin-nivel1') {
          expect(after.core).toMatchObject({ estado: 'FINALIZADA_ANULACION_REALIZADA', nivel: 1 });
          expect(after.decisionNivel2).toBe('FIN');
          await expect(page.getByText('Finalizada. Anulación realizada', { exact: true }).first()).toBeVisible();
        }
        if (id.startsWith('contra-')) {
          expect(Array.isArray(after.argumentosCORE)).toBe(true);
          expect(Array.isArray(after.argumentosConsulta)).toBe(true);
          expect(after.argumentosCORE.length).toBeGreaterThan(0);
          expect([...after.argumentosConsulta].sort()).toEqual([...after.argumentosCORE].sort());
          expect(after.nuumaVacioComoGuion).toBe(true);
        }
        if (id === 'posponer') expect(after.gestionesSGC3).toBe(1);
        if (id === 'cancelar') expect(after.core.estado).toBe('CANCELADA');
        await testInfo.attach('Verificación asistida · SCA2 Error / Solicitud frente a CORE', {
          body: JSON.stringify({ flujo: id, nuevosErrores: 0, core: after.core, sca2: after.sca2 }),
          contentType: 'application/json',
        });
      } finally {
        try {
          await monitor.finish(testInfo);
        } finally {
          monitor.stop();
          await page.unroute('**/*', scope);
        }
      }
    });
  }
});
