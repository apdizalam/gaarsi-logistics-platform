import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { createApp } from '../src/app.js';
import { APP_VERSION } from '../src/config/version.js';

describe('GET /health', () => {
  it('returns 200 with status and version', async () => {
    const res = await request(createApp()).get('/health');
    expect(res.status).toBe(200);
    expect(res.body.status).toBe('ok');
    expect(res.body.version).toBe(APP_VERSION);
    expect(APP_VERSION).toMatch(/^\d+\.\d+\.\d+/);
  });

  it('sets a request id and security headers', async () => {
    const res = await request(createApp()).get('/health').set('x-request-id', 'test-123');
    expect(res.headers['x-request-id']).toBe('test-123');
    expect(res.headers['x-powered-by']).toBeUndefined();
    expect(res.headers['x-content-type-options']).toBe('nosniff');
  });
});

describe('error handling', () => {
  it('returns a JSON 404 for unknown routes', async () => {
    const res = await request(createApp()).get('/nope');
    expect(res.status).toBe(404);
    expect(res.body.error.code).toBe('NOT_FOUND');
  });

  it('returns 400 for malformed JSON bodies without leaking internals', async () => {
    const res = await request(createApp())
      .post('/health')
      .set('content-type', 'application/json')
      .send('{bad');
    expect(res.status).toBeGreaterThanOrEqual(400);
    expect(JSON.stringify(res.body)).not.toMatch(/SyntaxError|node_modules/);
  });
});
