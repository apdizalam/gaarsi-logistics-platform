import { createApp } from './app.js';
import { ConfigError, loadConfig, loadDotEnv } from './config/env.js';
import { APP_VERSION } from './config/version.js';
import { createDatabaseHealthCheck } from './db/health.js';
import { createPool } from './db/pool.js';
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

const { PORT: port, NODE_ENV: env, DATABASE_URL: databaseUrl } = config;

// DATABASE_URL is required in production (config validation); in development it is optional.
const pool = databaseUrl ? createPool(databaseUrl) : undefined;
pool?.on('error', (err) => logger.error({ err: err.message }, 'Idle database client error'));
if (!pool) logger.warn('DATABASE_URL is not set: running without a database');

const app = createApp({ checkDatabase: pool ? createDatabaseHealthCheck(pool) : undefined });

const server = app.listen(port, () => {
  logger.info(
    { port, env, version: APP_VERSION, database: Boolean(pool) },
    'GAARSI backend listening',
  );
});

for (const signal of ['SIGINT', 'SIGTERM'] as const) {
  process.on(signal, () => {
    logger.info({ signal }, 'Shutting down');
    server.close(() => {
      void (pool ? pool.end() : Promise.resolve()).finally(() => process.exit(0));
    });
  });
}
