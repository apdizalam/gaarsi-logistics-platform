import type pg from 'pg';
import type { TenantContext } from '../../types/request.js';
import { AppError } from '../../utils/appError.js';
import { setScope, withScope } from '../../db/scope.js';
import { recordAudit } from '../audit/audit.js';
import { generateTemporaryPassword, hashPassword } from '../auth/password.js';
import type { CreateDriverInput } from './drivers.schemas.js';

/** How long a temporary password works before the admin has to issue a new one. */
export const TEMPORARY_PASSWORD_DAYS = 7;

export interface DriverView {
  id: string;
  userId: string;
  fullName: string;
  phone: string;
  vehicleType: string;
  plateNumber: string | null;
  availability: string;
  membershipStatus: string;
  /** Still using the temporary password (has not logged in and set their own yet). */
  awaitingFirstLogin: boolean;
}

const DRIVER_SELECT = `
  SELECT d.id, d.user_id, u.full_name, u.phone, d.vehicle_type, d.plate_number, d.availability,
         m.status AS membership_status, u.must_change_password
  FROM drivers d
  JOIN users u ON u.id = d.user_id
  JOIN company_members m ON m.company_id = d.company_id AND m.user_id = d.user_id`;

const toView = (r: Record<string, unknown>): DriverView => ({
  id: r.id as string,
  userId: r.user_id as string,
  fullName: r.full_name as string,
  phone: r.phone as string,
  vehicleType: r.vehicle_type as string,
  plateNumber: (r.plate_number as string | null) ?? null,
  availability: r.availability as string,
  membershipStatus: r.membership_status as string,
  awaitingFirstLogin: r.must_change_password as boolean,
});

export function createDriversService(pool: pg.Pool) {
  return {
    /** The tenant's drivers only. */
    async list(tenant: TenantContext): Promise<DriverView[]> {
      const { rows } = await withScope(pool, { companyId: tenant.companyId }, (c) =>
        c.query(`${DRIVER_SELECT} WHERE d.company_id = $1 ORDER BY d.created_at`, [
          tenant.companyId,
        ]),
      );
      return rows.map(toView);
    },

    /**
     * FR-AUTH-03: a Company Admin creates a driver in their own company. The driver gets a
     * temporary password, shown once to the admin, that must be replaced on first login.
     */
    async create(
      tenant: TenantContext,
      actorUserId: string,
      input: CreateDriverInput,
      ctx: { ip?: string } = {},
    ) {
      const temporaryPassword = generateTemporaryPassword();
      const passwordHash = await hashPassword(temporaryPassword);
      const client = await pool.connect();
      try {
        await client.query('BEGIN');
        await setScope(client, { companyId: tenant.companyId, userId: actorUserId });
        let userId: string;
        let expiresAt: Date;
        try {
          const { rows } = await client.query<{ id: string; password_expires_at: Date }>(
            `INSERT INTO users (full_name, phone, password_hash, platform_role, preferred_language,
                                must_change_password, password_expires_at)
             VALUES ($1, $2, $3, 'NONE', $4, true, now() + make_interval(days => $5))
             RETURNING id, password_expires_at`,
            [
              input.fullName,
              input.phone,
              passwordHash,
              input.preferredLanguage ?? 'so',
              TEMPORARY_PASSWORD_DAYS,
            ],
          );
          userId = rows[0]!.id;
          expiresAt = rows[0]!.password_expires_at;
        } catch (err) {
          const e = err as { code?: string; constraint?: string };
          if (e.code === '23505' && e.constraint === 'users_phone_key') {
            throw new AppError(
              409,
              'PHONE_IN_USE',
              'An account with this phone number already exists',
            );
          }
          throw err;
        }
        await client.query(
          `INSERT INTO company_members (company_id, user_id, role) VALUES ($1, $2, 'DRIVER')`,
          [tenant.companyId, userId],
        );
        const { rows: driverRows } = await client.query<{ id: string }>(
          `INSERT INTO drivers (company_id, user_id, vehicle_type, plate_number)
           VALUES ($1, $2, $3, $4) RETURNING id`,
          [tenant.companyId, userId, input.vehicleType, input.plateNumber ?? null],
        );
        await recordAudit(client, {
          action: 'driver.created',
          actor: { userId: actorUserId, role: tenant.role },
          companyId: tenant.companyId,
          target: { type: 'driver', id: driverRows[0]!.id },
          ip: ctx.ip ?? null,
        });
        const { rows } = await client.query(`${DRIVER_SELECT} WHERE d.id = $1`, [
          driverRows[0]!.id,
        ]);
        await client.query('COMMIT');
        return {
          driver: toView(rows[0]),
          // Shown once. Only its hash is stored.
          temporaryPassword,
          temporaryPasswordExpiresAt: expiresAt.toISOString(),
        };
      } catch (err) {
        await client.query('ROLLBACK');
        throw err;
      } finally {
        client.release();
      }
    },
  };
}

export type DriversService = ReturnType<typeof createDriversService>;
