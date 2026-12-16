import express, { type Express } from 'express';
import helmet from 'helmet';
import { pinoHttp } from 'pino-http';
import { randomUUID } from 'node:crypto';
import { errorHandler } from './middleware/errorHandler.js';
import { notFound } from './middleware/notFound.js';
import type { DatabaseHealthCheck } from './db/health.js';
import { createAuthRouter } from './modules/auth/auth.routes.js';
import type { AuthService } from './modules/auth/auth.service.js';
import { createHealthRouter } from './modules/health/health.routes.js';
import { logger } from './utils/logger.js';

export interface AppDeps {
  /** Database health check. Defaults to "not configured" (no database). */
  checkDatabase?: DatabaseHealthCheck;
  /** Auth endpoints are mounted only when a database-backed auth service is provided. */
  auth?: AuthService;
}

/** App factory: builds a fresh Express app so tests can create isolated instances. */
export function createApp(deps: AppDeps = {}): Express {
  const app = express();
  app.disable('x-powered-by');

  app.use(helmet());
  app.use(
    pinoHttp({
      logger,
      genReqId: (req, res) => {
        const incoming = req.headers['x-request-id'];
        const id = typeof incoming === 'string' && incoming.length <= 100 ? incoming : randomUUID();
        res.setHeader('x-request-id', id);
        return id;
      },
    }),
  );
  app.use(express.json({ limit: '100kb' }));

  app.use(createHealthRouter(deps.checkDatabase));
  if (deps.auth) app.use('/api/v1/auth', createAuthRouter(deps.auth));

  app.use(notFound);
  app.use(errorHandler);
  return app;
}
