import pg from 'pg';

/** Creates a connection pool. Callers own its lifecycle and must call `end()` on shutdown. */
export function createPool(connectionString: string): pg.Pool {
  return new pg.Pool({
    connectionString,
    max: 10,
    connectionTimeoutMillis: 3000,
    idleTimeoutMillis: 30_000,
  });
}
