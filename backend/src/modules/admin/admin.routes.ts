import { Router } from 'express';
import type pg from 'pg';
import { requireAuth, requirePlatformRole } from '../../middleware/auth.js';
import { notFound } from '../../policies/index.js';
import { validate } from '../../utils/validate.js';
import type { AuthService } from '../auth/auth.service.js';
import {
  companyIdSchema,
  emptySchema,
  listCompaniesSchema,
  reasonSchema,
} from './admin.schemas.js';
import { createAdminCompaniesService } from './companies.service.js';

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

  // FR-ADM-02 to 04: companies, applications first; approve, reject, suspend, reactivate.
  const companies = createAdminCompaniesService(pool);
  const companyId = (raw: unknown) => {
    const id = companyIdSchema.safeParse(raw);
    if (!id.success) throw notFound();
    return id.data;
  };

  router.get('/companies', async (req, res) => {
    const filter = validate(listCompaniesSchema, req.query);
    res.json({ data: await companies.list({ status: filter.status, q: filter.q || undefined }) });
  });

  router.get('/companies/:id', async (req, res) => {
    res.json({ company: await companies.get(companyId(req.params.id), req.auth!.userId) });
  });

  for (const action of ['approve', 'reject', 'suspend', 'activate'] as const) {
    const needsReason = action === 'reject' || action === 'suspend';
    router.post(`/companies/:id/${action}`, async (req, res) => {
      const id = companyId(req.params.id);
      const input = needsReason
        ? validate(reasonSchema, req.body ?? {})
        : validate(emptySchema, req.body ?? {});
      res.json({
        company: await companies.changeStatus(id, action, { userId: req.auth!.userId }, input, {
          ip: req.ip,
        }),
      });
    });
  }

  return router;
}
