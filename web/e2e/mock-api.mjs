// A stand-in for the GAARSI backend's auth endpoints, with one account per role, so the
// dashboards' route protection can be tested without a database. Behaves like the real API:
// rotating refresh tokens with reuse detection, 401 for unknown tokens, the same error shapes.
import { createServer } from 'node:http';

const PASSWORD = 'passphrase 1';
const company = { companyId: 'c-1', companyName: 'Borama Express', companyStatus: 'ACTIVE' };
const users = {
  '+252630000001': {
    id: 'u-super',
    fullName: 'Platform Admin',
    platformRole: 'SUPER_ADMIN',
    memberships: [],
  },
  '+252630000002': {
    id: 'u-admin',
    fullName: 'Hodan Admin',
    platformRole: 'NONE',
    memberships: [{ ...company, role: 'COMPANY_ADMIN' }],
  },
  '+252630000003': {
    id: 'u-staff',
    fullName: 'Ali Staff',
    platformRole: 'NONE',
    memberships: [{ ...company, role: 'COMPANY_STAFF' }],
  },
  '+252630000004': {
    id: 'u-driver',
    fullName: 'Omar Driver',
    platformRole: 'NONE',
    memberships: [{ ...company, role: 'DRIVER' }],
  },
  '+252630000005': {
    id: 'u-customer',
    fullName: 'Amina Customer',
    platformRole: 'CUSTOMER',
    memberships: [],
  },
  '+252630000006': {
    id: 'u-pending',
    fullName: 'New Applicant',
    platformRole: 'NONE',
    memberships: [],
    pending: true,
  },
};
const byId = new Map(Object.entries(users).map(([phone, u]) => [u.id, { ...u, phone }]));

let n = 0;
const access = new Map(); // token -> user id
const refresh = new Map(); // token -> { userId, used }
const stats = { refreshCalls: 0, reuseDetected: 0, logouts: 0 };

function issue(userId) {
  n += 1;
  const a = `a.${userId}.${n}`;
  const r = `r.${userId}.${n}`;
  access.set(a, userId);
  refresh.set(r, { userId, used: false });
  return {
    accessToken: a,
    accessTokenExpiresIn: 900,
    refreshToken: r,
    refreshTokenExpiresAt: new Date(Date.now() + 30 * 864e5).toISOString(),
  };
}

const send = (res, status, body) => {
  res.writeHead(status, { 'content-type': 'application/json' });
  res.end(body === undefined ? '' : JSON.stringify(body));
};
const error = (res, status, code, message) => send(res, status, { error: { code, message } });

const server = createServer(async (req, res) => {
  let raw = '';
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : {};
  const url = new URL(req.url, 'http://localhost');

  if (url.pathname === '/api/v1/auth/login' && req.method === 'POST') {
    const u = users[body.phone];
    if (!u || body.password !== PASSWORD) {
      return error(res, 401, 'INVALID_CREDENTIALS', 'Phone number or password is incorrect');
    }
    if (u.pending) {
      return error(res, 403, 'COMPANY_SUSPENDED', 'Your company is waiting for approval by GAARSI');
    }
    return send(res, 200, { user: { id: u.id }, ...issue(u.id) });
  }
  if (url.pathname === '/api/v1/auth/refresh' && req.method === 'POST') {
    stats.refreshCalls += 1;
    const entry = refresh.get(body.refreshToken);
    if (!entry)
      return error(res, 401, 'UNAUTHENTICATED', 'Your session has expired. Please log in again.');
    if (entry.used) {
      // Reuse detection, like the real API: the whole session ends.
      stats.reuseDetected += 1;
      for (const [t, e] of refresh) if (e.userId === entry.userId) refresh.delete(t);
      for (const [t, id] of access) if (id === entry.userId) access.delete(t);
      return error(res, 401, 'UNAUTHENTICATED', 'Your session has expired. Please log in again.');
    }
    entry.used = true;
    return send(res, 200, issue(entry.userId));
  }
  if (url.pathname === '/api/v1/auth/logout' && req.method === 'POST') {
    stats.logouts += 1;
    const entry = refresh.get(body.refreshToken);
    if (entry) for (const [t, e] of refresh) if (e.userId === entry.userId) refresh.delete(t);
    return send(res, 204);
  }
  if (url.pathname === '/api/v1/me' && req.method === 'GET') {
    const token = (req.headers.authorization ?? '').replace(/^Bearer /, '');
    const id = access.get(token);
    if (!id) return error(res, 401, 'UNAUTHENTICATED', 'Authentication required');
    const u = byId.get(id);
    return send(res, 200, {
      user: {
        id: u.id,
        fullName: u.fullName,
        phone: u.phone,
        email: null,
        platformRole: u.platformRole,
        preferredLanguage: 'so',
        mustChangePassword: false,
      },
      memberships: u.memberships,
    });
  }

  // Test controls (this mock only).
  if (url.pathname === '/__test/expire-access') {
    access.clear();
    return send(res, 200, { ok: true });
  }
  if (url.pathname === '/__test/suspend-company') {
    company.companyStatus = 'SUSPENDED';
    for (const u of Object.values(users))
      for (const m of u.memberships) m.companyStatus = 'SUSPENDED';
    return send(res, 200, { ok: true });
  }
  if (url.pathname === '/__test/reset') {
    for (const u of Object.values(users)) for (const m of u.memberships) m.companyStatus = 'ACTIVE';
    company.companyStatus = 'ACTIVE';
    Object.assign(stats, { refreshCalls: 0, reuseDetected: 0, logouts: 0 });
    return send(res, 200, { ok: true });
  }
  if (url.pathname === '/__test/stats') return send(res, 200, stats);
  if (url.pathname === '/health') return send(res, 200, { status: 'ok' });
  return error(res, 404, 'NOT_FOUND', 'Not found');
});

const port = Number(process.env.MOCK_API_PORT ?? 4900);
server.listen(port, () => console.log(`mock GAARSI API on http://localhost:${port}`));
