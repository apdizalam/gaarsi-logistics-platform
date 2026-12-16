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
    // Aggregates only, from a database function: tenant tables stay behind RLS for the app role.
    const { rows } = await pool.query<{
      stats: {
        companies: Record<string, number> | null;
        customers: number;
        drivers: number;
        drivers_online: number;
      };
    }>('SELECT gaarsi_platform_stats() AS stats');
    const r = rows[0]!.stats;
    res.json({
      companies: { PENDING: 0, ACTIVE: 0, SUSPENDED: 0, REJECTED: 0, ...r.companies },
      customers: r.customers,
      drivers: { total: r.drivers, online: r.drivers_online },
    });
  });

  return router;
}
