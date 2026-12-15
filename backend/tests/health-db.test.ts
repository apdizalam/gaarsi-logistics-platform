import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { createApp } from '../src/app.js';
import type { DatabaseHealthCheck } from '../src/db/health.js';

const check =
  (result: Awaited<ReturnType<DatabaseHealthCheck>>): DatabaseHealthCheck =>
  async () =>
    result;

describe('GET /health database status', () => {
  it('reports not_configured with 200 when no database is set up', async () => {
    const res = await request(createApp()).get('/health');
    expect(res.status).toBe(200);
    expect(res.body.database).toEqual({ status: 'not_configured' });
  });

  it('reports database ok with versions', async () => {
    const app = createApp({
      checkDatabase: check({ status: 'ok', postgres: '16.16', postgis: '3.5.3', latencyMs: 2 }),
    });
    const res = await request(app).get('/health');
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('ok');
    expect(res.body.database.status).toBe('ok');
  });

  it('returns 503 degraded when the database is unreachable', async () => {
    const app = createApp({ checkDatabase: check({ status: 'error', reason: 'unreachable' }) });
    const res = await request(app).get('/health');
    expect(res.status).toBe(503);
    expect(res.body.status).toBe('degraded');
    expect(res.body.database).toEqual({ status: 'error', reason: 'unreachable' });
  });

  it('returns 503 when PostGIS is missing', async () => {
    const app = createApp({ checkDatabase: check({ status: 'error', reason: 'postgis_missing' }) });
    const res = await request(app).get('/health');
    expect(res.status).toBe(503);
    expect(res.body.database.reason).toBe('postgis_missing');
  });
});
