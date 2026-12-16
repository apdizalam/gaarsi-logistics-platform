import { Router } from 'express';
import { requireAuth, requireCompanyRole } from '../../middleware/auth.js';
import type { AuthService } from '../auth/auth.service.js';
import type { CompanyService } from './company.service.js';

/** Company Dashboard routes. Every route acts on the caller's own company only. */
export function createCompanyRouter(auth: AuthService, company: CompanyService): Router {
  const router = Router();
  router.use(requireAuth(auth));

  router.get(
    '/settings',
    requireCompanyRole('COMPANY_ADMIN', 'COMPANY_STAFF'),
    async (req, res) => {
      res.json(await company.getSettings(req.tenant!));
    },
  );

  return router;
}
