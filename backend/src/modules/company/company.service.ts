import type pg from 'pg';
import { notFound } from '../../policies/index.js';
import { withScope } from '../../db/scope.js';
import type { TenantContext } from '../../types/request.js';

export interface CompanySettingsView {
  company: {
    id: string;
    name: string;
    slug: string;
    contactPhone: string | null;
    contactEmail: string | null;
    status: string;
  };
  settings: {
    baseFee: string;
    perKmFee: string;
    currency: string;
    maxConcurrentPerDriver: number;
    assignmentTimeoutMin: number;
    openPoolEnabled: boolean;
    webhookUrl: string | null;
  } | null;
}

export function createCompanyService(pool: pg.Pool) {
  return {
    /** The tenant's own company and settings. The company comes only from the tenant context. */
    async getSettings(tenant: TenantContext): Promise<CompanySettingsView> {
      const { rows } = await withScope(pool, { companyId: tenant.companyId }, (c) =>
        c.query(
          `SELECT c.id, c.name, c.slug, c.contact_phone, c.contact_email, c.status,
                s.company_id AS has_settings, s.base_fee, s.per_km_fee, s.currency,
                s.max_concurrent_per_driver, s.assignment_timeout_min, s.open_pool_enabled,
                s.webhook_url
         FROM companies c LEFT JOIN company_settings s ON s.company_id = c.id
         WHERE c.id = $1`,
          [tenant.companyId],
        ),
      );
      const r = rows[0];
      if (!r) throw notFound();
      return {
        company: {
          id: r.id,
          name: r.name,
          slug: r.slug,
          contactPhone: r.contact_phone,
          contactEmail: r.contact_email,
          status: r.status,
        },
        // The webhook secret is never returned.
        settings: r.has_settings
          ? {
              baseFee: r.base_fee,
              perKmFee: r.per_km_fee,
              currency: r.currency,
              maxConcurrentPerDriver: r.max_concurrent_per_driver,
              assignmentTimeoutMin: r.assignment_timeout_min,
              openPoolEnabled: r.open_pool_enabled,
              webhookUrl: r.webhook_url,
            }
          : null,
      };
    },
  };
}

export type CompanyService = ReturnType<typeof createCompanyService>;
