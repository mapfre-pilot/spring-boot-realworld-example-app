import { resolve } from 'node:path';

const testOrigin = 'https://mapfrespain-test.appiancloud.com';
const configuredUrl = process.env.BASE_URL ?? testOrigin;
if (configuredUrl !== testOrigin && configuredUrl !== `${testOrigin}/`) {
  throw new Error(`Por seguridad, BASE_URL solo admite ${testOrigin}.`);
}
export const baseURL = testOrigin;

const configuredMode = process.env.AUTH_MODE ?? 'basic';
if (configuredMode !== 'basic' && configuredMode !== 'sso') {
  throw new Error('AUTH_MODE debe ser basic o sso.');
}
export const authMode = configuredMode;

const configuredProfile = process.env.SCA2_PROFILE ?? 'admin';
if (configuredProfile !== 'admin' && configuredProfile !== 'operador') {
  throw new Error('SCA2_PROFILE debe ser admin u operador.');
}
export const profile = configuredProfile;
export const storagePath = resolve(process.env.STORAGE_STATE ?? '.auth/sca2.json');

export const paths = {
  buscador: '/suite/sites/sca2/page/buscador',
  errores: '/suite/sites/sca2/page/errores',
  mantenimiento: '/suite/sites/sca2/page/gestiones-mantenimiento',
  anl: '/suite/sites/anulaciones/page/inicio',
  convivencia: '/suite/sites/decidir-accion/page/decidiraccion',
} as const;
