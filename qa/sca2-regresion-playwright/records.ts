import { spawn } from 'node:child_process';
import { createInterface } from 'node:readline';
import { baseURL } from './settings.ts';

const errorRecord = 'd7111f93-55f3-4b43-b921-aedadd2af7c3';

export function errorIds(csv: string): string[] {
  const ids: string[] = [];
  let start = 0;
  let inQuotes = false;
  for (let i = 0; i <= csv.length; i++) {
    if (csv[i] === '"') {
      if (inQuotes && csv[i + 1] === '"') i++;
      else inQuotes = !inQuotes;
    } else if (!inQuotes && (csv[i] === '\n' || i === csv.length)) {
      const line = csv.slice(start, i).trimEnd();
      if (start === 0) {
        if (!line.startsWith('id,idSolicitud,')) throw new Error('Cabecera de SCA2 Error inesperada');
      } else if (line) {
        const id = /^([0-9]+),/.exec(line)?.[1];
        if (!id) throw new Error('Fila de SCA2 Error inesperada');
        ids.push(id);
      }
      start = i + 1;
    }
  }
  if (inQuotes) throw new Error('CSV truncado de SCA2 Error');
  return ids;
}

export async function snapshotErrors(): Promise<Set<string> | undefined> {
  const launcher = process.env.SCA2_MCP_TEST;
  if (!launcher) return undefined;
  const child = spawn(launcher, [], {
    env: {
      ...process.env,
      LCP_URL: baseURL,
      LCP_TOOL_MODE: 'readonly',
      LCP_AUTH_METHOD: 'basic',
      USERNAME: process.env.APPIAN_USERNAME,
      PASSWORD: process.env.APPIAN_PASSWORD ?? process.env.APPIAN_TEST_DEVIN_PASSWORD,
    },
    stdio: ['pipe', 'pipe', 'ignore'],
  });
  const lines = createInterface({ input: child.stdout })[Symbol.asyncIterator]();
  const write = (message: object) => child.stdin.write(JSON.stringify({ jsonrpc: '2.0', ...message }) + '\n');
  const fail = new Promise<never>((_, reject) => {
    child.once('error', () => reject(new Error('No se pudo iniciar el launcher de MCP TEST')));
    child.stdin.on('error', () => reject(new Error('El launcher de MCP TEST cerró la entrada')));
  });
  const request = async (id: number, method: string, params: object) => {
    write({ id, method, params });
    for (;;) {
      const line = await Promise.race([lines.next(), fail]);
      if (line.done) throw new Error('El launcher de MCP TEST no devolvió respuesta');
      const reply = JSON.parse(line.value);
      if (reply.id !== id) continue;
      if (reply.error || reply.result?.isError) throw new Error(`MCP TEST no pudo completar ${method}`);
      return reply.result;
    }
  };

  const timeout = setTimeout(() => child.kill(), 15_000);
  try {
    await request(1, 'initialize', {
      protocolVersion: '2024-11-05',
      capabilities: {},
      clientInfo: { name: 'regresion-sca2', version: '1.0' },
    });
    write({ method: 'notifications/initialized' });
    const ids = new Set<string>();
    const limit = 100;
    for (let offset = 0; offset <= 5000; offset += limit) {
      const reply = await request(2 + offset, 'tools/call', {
        name: 'listRecordData',
        arguments: { uuid: errorRecord, limit, offset },
      });
      const csv = reply.structuredContent?.result ?? reply.content?.find((item: { type: string }) => item.type === 'text')?.text;
      if (typeof csv !== 'string') throw new Error('MCP TEST no devolvió CSV para SCA2 Error');
      const page = errorIds(csv);
      for (const id of page) ids.add(id);
      if (page.length < limit) return ids;
    }
    throw new Error('La instantánea de SCA2 Error superó el límite de paginación');
  } finally {
    clearTimeout(timeout);
    child.kill();
  }
}
