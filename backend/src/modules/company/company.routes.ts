import { Router } from 'express';
import { requireAuth, requireCompanyRole } from '../../middleware/auth.js';
import type { AuthService } from '../auth/auth.service.js';
import { validate } from '../../utils/validate.js';
import type { CompanyService } from './company.service.js';
import { createDriverSchema } from './drivers.schemas.js';
import type { DriversService } from './drivers.service.js';

/** Company Dashboard routes. Every route acts on the caller's own company only. */
export function createCompanyRouter(
  auth: AuthService,
  company: CompanyService,
  drivers: DriversService,
): Router {
  const router = Router();
  router.use(requireAuth(auth));

  router.get(
    '/settings',
    requireCompanyRole('COMPANY_ADMIN', 'COMPANY_STAFF'),
    async (req, res) => {
      res.json(await company.getSettings(req.tenant!));
    },
  );

  // Staff can view drivers; only admins create them (permissions matrix, FR-CMP-04).
  router.get('/drivers', requireCompanyRole('COMPANY_ADMIN', 'COMPANY_STAFF'), async (req, res) => {
    res.json({ data: await drivers.list(req.tenant!) });
  });

  router.post('/drivers', requireCompanyRole('COMPANY_ADMIN'), async (req, res) => {
    const input = validate(createDriverSchema, req.body);
    // The response carries the temporary password: never cache it.
    res.set('Cache-Control', 'no-store');
    res
      .status(201)
      .json(await drivers.create(req.tenant!, req.auth!.userId, input, { ip: req.ip }));
  });

  return router;
}
