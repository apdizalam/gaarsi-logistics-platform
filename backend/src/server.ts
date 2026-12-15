import { createApp } from './app.js';
import { APP_VERSION } from './config/version.js';
import { logger } from './utils/logger.js';

// PORT handling is intentionally minimal; validated configuration arrives with task 44.
const port = Number(process.env['PORT'] ?? 4000);
const app = createApp();

const server = app.listen(port, () => {
  logger.info({ port, version: APP_VERSION }, 'GAARSI backend listening');
});

for (const signal of ['SIGINT', 'SIGTERM'] as const) {
  process.on(signal, () => {
    logger.info({ signal }, 'Shutting down');
    server.close(() => process.exit(0));
  });
}
