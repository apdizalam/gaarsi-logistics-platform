import type pg from 'pg';

export type DatabaseHealth =
  | { status: 'ok'; postgres: string; postgis: string; latencyMs: number }
  | { status: 'error'; reason: 'unreachable' | 'postgis_missing' }
  | { status: 'not_configured' };

export type DatabaseHealthCheck = () => Promise<DatabaseHealth>;

/**
 * Checks that the database answers and PostGIS is enabled. Never exposes connection details or
 * driver error text to the caller; the error is logged by the caller if needed.
 */
export function createDatabaseHealthCheck(pool: pg.Pool, timeoutMs = 2000): DatabaseHealthCheck {
  return async () => {
    const started = performance.now();
    let timer: NodeJS.Timeout | undefined;
    try {
      const query = pool.query<{ postgres: string; postgis: string | null }>(
        `SELECT current_setting('server_version') AS postgres,
                (SELECT extversion FROM pg_extension WHERE extname = 'postgis') AS postgis`,
      );
      const timeout = new Promise<never>((_, reject) => {
        timer = setTimeout(() => reject(new Error('database health check timed out')), timeoutMs);
      });
      const { rows } = await Promise.race([query, timeout]);
      const row = rows[0];
      if (!row?.postgis) return { status: 'error', reason: 'postgis_missing' };
      return {
        status: 'ok',
        postgres: row.postgres,
        postgis: row.postgis,
        latencyMs: Math.round(performance.now() - started),
      };
    } catch {
      return { status: 'error', reason: 'unreachable' };
    } finally {
      clearTimeout(timer);
    }
  };
}

export const databaseNotConfigured: DatabaseHealthCheck = async () => ({
  status: 'not_configured',
});
