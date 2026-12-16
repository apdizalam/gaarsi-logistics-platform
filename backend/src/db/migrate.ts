// Runs SQL migrations from database/migrations with node-pg-migrate.
// Usage: pnpm --filter backend db:migrate [up|down] [count]
// Reads DATABASE_URL through the validated config (repo-root .env is loaded first).
import { fileURLToPath } from 'node:url';
import { runner } from 'node-pg-migrate';
import { ConfigError, loadConfig, loadDotEnv } from '../config/env.js';

export const MIGRATIONS_DIR = fileURLToPath(
  new URL('../../../database/migrations', import.meta.url),
);

export async function migrate(
  databaseUrl: string,
  direction: 'up' | 'down',
  count?: number,
  log: (msg: string) => void = () => {},
): Promise<string[]> {
  const ran = await runner({
    databaseUrl,
    dir: MIGRATIONS_DIR,
    migrationsTable: 'pgmigrations',
    direction,
    count: count ?? (direction === 'up' ? Infinity : 1),
    checkOrder: true,
    singleTransaction: true,
    log,
  });
  return ran.map((m) => m.name);
}

async function main(): Promise<void> {
  const [dirArg = 'up', countArg] = process.argv.slice(2);
  if (dirArg !== 'up' && dirArg !== 'down') {
    console.error('Usage: db:migrate [up|down] [count]');
    process.exit(2);
  }
  loadDotEnv();
  const config = loadConfig(process.env);
  if (!config.DATABASE_URL) {
    console.error('DATABASE_URL is not set. Add it to the repo-root .env (see .env.example).');
    process.exit(1);
  }
  const count = countArg === undefined ? undefined : Number(countArg);
  const names = await migrate(config.DATABASE_URL, dirArg, count, (m) => console.log(m));
  console.log(names.length ? `${dirArg}: ${names.join(', ')}` : `${dirArg}: nothing to run`);
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  main().catch((err: unknown) => {
    // Driver errors can include the host and user, but never the password; still keep it short.
    console.error(
      err instanceof ConfigError ? err.message : `Migration failed: ${(err as Error).message}`,
    );
    process.exit(1);
  });
}
