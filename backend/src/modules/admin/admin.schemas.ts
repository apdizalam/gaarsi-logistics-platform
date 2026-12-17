import { z } from 'zod';

export const companyStatus = z.enum(['PENDING', 'ACTIVE', 'SUSPENDED', 'REJECTED']);

/** FR-ADM-02: filter by status and search name, slug, phone or the admin's name. */
export const listCompaniesSchema = z.strictObject({
  status: companyStatus.optional(),
  q: z.string().trim().max(100).optional(),
});

export const companyIdSchema = z.uuid();

/** FR-ADM-03/04: rejecting and suspending need a reason the company is shown. */
export const reasonSchema = z.strictObject({
  reason: z.string().trim().min(3, 'is required').max(500),
});

/** Approving and reactivating take no input. */
export const emptySchema = z.strictObject({});
