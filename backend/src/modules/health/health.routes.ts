import { Router } from 'express';
import { APP_VERSION } from '../../config/version.js';
import { databaseNotConfigured, type DatabaseHealthCheck } from '../../db/health.js';

export function createHealthRouter(checkDatabase: DatabaseHealthCheck = databaseNotConfigured) {
  const router = Router();

  router.get('/health', async (_req, res) => {
    const database = await checkDatabase();
    const healthy = database.status !== 'error';
    res.status(healthy ? 200 : 503).json({
      status: healthy ? 'ok' : 'degraded',
      version: APP_VERSION,
      uptimeSeconds: Math.round(process.uptime()),
      database,
    });
  });

  return router;
}
