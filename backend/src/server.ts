import { createApp } from './app.js';
import { ConfigError, loadConfig, loadDotEnv } from './config/env.js';
import { APP_VERSION } from './config/version.js';
import { logger } from './utils/logger.js';

let config;
try {
  loadDotEnv();
  config = loadConfig(process.env);
} catch (err) {
  // Fail fast with a readable message; never print variable values.
  if (err instanceof ConfigError) {
    console.error(err.message);
    process.exit(1);
  }
  throw err;
}

if (config.LOG_LEVEL) logger.level = config.LOG_LEVEL;

const { PORT: port, NODE_ENV: env } = config;
const app = createApp();

const server = app.listen(port, () => {
  logger.info({ port, env, version: APP_VERSION }, 'GAARSI backend listening');
});

for (const signal of ['SIGINT', 'SIGTERM'] as const) {
  process.on(signal, () => {
    logger.info({ signal }, 'Shutting down');
    server.close(() => process.exit(0));
  });
}
