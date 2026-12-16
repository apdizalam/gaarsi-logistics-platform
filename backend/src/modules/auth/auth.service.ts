import type pg from 'pg';
import { AppError } from '../../utils/appError.js';
import type { LoginInput, RegisterInput } from './auth.schemas.js';
import { dummyPasswordHash, hashPassword, verifyPassword } from './password.js';
import { ACCESS_TOKEN_TTL_SECONDS, REFRESH_TOKEN_TTL_DAYS, type TokenService } from './tokens.js';

export interface PublicUser {
  id: string;
  fullName: string;
  phone: string;
  email: string | null;
  platformRole: string;
  preferredLanguage: string;
}

export interface AuthResult {
  user: PublicUser;
  accessToken: string;
  accessTokenExpiresIn: number;
  refreshToken: string;
  refreshTokenExpiresAt: string;
}

interface UserRow {
  id: string;
  full_name: string;
  phone: string;
  email: string | null;
  password_hash: string;
  platform_role: string;
  status: string;
  preferred_language: string;
  token_version: number;
}

const USER_COLUMNS = `id, full_name, phone, email, password_hash, platform_role, status,
                      preferred_language, token_version`;

/** Same message for unknown phone, wrong password and disabled account (no account enumeration). */
const invalidCredentials = () =>
  new AppError(401, 'INVALID_CREDENTIALS', 'Phone number or password is incorrect');

const toPublicUser = (u: UserRow): PublicUser => ({
  id: u.id,
  fullName: u.full_name,
  phone: u.phone,
  email: u.email,
  platformRole: u.platform_role,
  preferredLanguage: u.preferred_language,
});

export interface RequestContext {
  ip?: string;
}

export function createAuthService(pool: pg.Pool, tokens: TokenService) {
  /** Issues an access token and stores a new refresh token family for the user. */
  async function issueTokens(client: pg.PoolClient, user: UserRow): Promise<AuthResult> {
    const refresh = tokens.newRefreshToken();
    const { rows } = await client.query<{ expires_at: Date }>(
      `INSERT INTO refresh_tokens (user_id, token_hash, family_id, expires_at)
       VALUES ($1, $2, gen_random_uuid(), now() + make_interval(days => $3))
       RETURNING expires_at`,
      [user.id, refresh.hash, REFRESH_TOKEN_TTL_DAYS],
    );
    const accessToken = await tokens.signAccessToken({
      sub: user.id,
      role: user.platform_role,
      tv: user.token_version,
    });
    return {
      user: toPublicUser(user),
      accessToken,
      accessTokenExpiresIn: ACCESS_TOKEN_TTL_SECONDS,
      refreshToken: refresh.token,
      refreshTokenExpiresAt: rows[0]!.expires_at.toISOString(),
    };
  }

  async function audit(
    client: pg.PoolClient | pg.Pool,
    action: string,
    actor: { id: string; role: string } | null,
    ctx: RequestContext,
  ) {
    await client.query(
      `INSERT INTO audit_logs (actor_user_id, actor_role, action, target_type, target_id, ip)
       VALUES ($1, $2, $3, 'user', $4, $5)`,
      [actor?.id ?? null, actor?.role ?? null, action, actor?.id ?? null, ctx.ip ?? null],
    );
  }

  return {
    /** FR-AUTH-01: customer self-registration. Drivers and admins never come through here. */
    async register(input: RegisterInput, ctx: RequestContext = {}): Promise<AuthResult> {
      const passwordHash = await hashPassword(input.password);
      const client = await pool.connect();
      try {
        await client.query('BEGIN');
        let user: UserRow;
        try {
          const { rows } = await client.query<UserRow>(
            `INSERT INTO users (full_name, phone, email, password_hash, platform_role, preferred_language)
             VALUES ($1, $2, $3, $4, 'CUSTOMER', $5)
             RETURNING ${USER_COLUMNS}`,
            [
              input.fullName,
              input.phone,
              input.email ?? null,
              passwordHash,
              input.preferredLanguage ?? 'so',
            ],
          );
          user = rows[0]!;
        } catch (err) {
          const e = err as { code?: string; constraint?: string };
          if (e.code === '23505' && e.constraint === 'users_phone_key') {
            throw new AppError(
              409,
              'PHONE_IN_USE',
              'An account with this phone number already exists',
            );
          }
          if (e.code === '23505' && e.constraint === 'users_email_lower_key') {
            throw new AppError(409, 'EMAIL_IN_USE', 'An account with this email already exists');
          }
          throw err;
        }
        const result = await issueTokens(client, user);
        await audit(client, 'auth.registered', { id: user.id, role: user.platform_role }, ctx);
        await client.query('COMMIT');
        return result;
      } catch (err) {
        await client.query('ROLLBACK');
        throw err;
      } finally {
        client.release();
      }
    },

    /** FR-AUTH-02: any role logs in with phone and password. */
    async login(input: LoginInput, ctx: RequestContext = {}): Promise<AuthResult> {
      const { rows } = await pool.query<UserRow>(
        `SELECT ${USER_COLUMNS} FROM users WHERE phone = $1`,
        [input.phone],
      );
      const user = rows[0];
      // Always run one Argon2 verification so timing does not reveal whether the phone exists.
      const ok = await verifyPassword(
        user?.password_hash ?? (await dummyPasswordHash()),
        input.password,
      );
      if (!user || !ok || user.status !== 'ACTIVE') {
        await audit(
          pool,
          'auth.login_failed',
          user ? { id: user.id, role: user.platform_role } : null,
          ctx,
        );
        throw invalidCredentials();
      }
      const client = await pool.connect();
      try {
        await client.query('BEGIN');
        const result = await issueTokens(client, user);
        await audit(client, 'auth.login', { id: user.id, role: user.platform_role }, ctx);
        await client.query('COMMIT');
        return result;
      } catch (err) {
        await client.query('ROLLBACK');
        throw err;
      } finally {
        client.release();
      }
    },
  };
}

export type AuthService = ReturnType<typeof createAuthService>;
