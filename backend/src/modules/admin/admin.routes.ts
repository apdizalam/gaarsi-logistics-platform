import { Router } from 'express';
import type pg from 'pg';
import { requireAuth, requirePlatformRole } from '../../middleware/auth.js';
import type { AuthService } from '../auth/auth.service.js';

/**
 * Super Admin API (FR-ADM, separate dashboard). The guard sits on the whole router, so every
 * /admin path, including ones added later, is SUPER_ADMIN only.
 */
export function createAdminRouter(auth: AuthService, pool: pg.Pool): Router {
  const router = Router();
  router.use(requireAuth(auth), requirePlatformRole('SUPER_ADMIN'));

  // FR-ADM-06 (first part): platform counts. Delivery and AI figures join as those modules land.
  router.get('/stats', async (_req, res) => {
    const { rows } = await pool.query<{
      companies: Record<string, number> | null;
      customers: number;
      drivers: number;
      drivers_online: number;
    }>(
      `SELECT
         (SELECT json_object_agg(status, n) FROM
            (SELECT status, count(*)::int AS n FROM companies GROUP BY status) s) AS companies,
         (SELECT count(*)::int FROM users WHERE platform_role = 'CUSTOMER') AS customers,
         (SELECT count(*)::int FROM drivers) AS drivers,
         (SELECT count(*)::int FROM drivers WHERE availability = 'ONLINE') AS drivers_online`,
    );
    const r = rows[0]!;
    res.json({
      companies: { PENDING: 0, ACTIVE: 0, SUSPENDED: 0, REJECTED: 0, ...r.companies },
      customers: r.customers,
      drivers: { total: r.drivers, online: r.drivers_online },
    });
  });

  return router;
}
