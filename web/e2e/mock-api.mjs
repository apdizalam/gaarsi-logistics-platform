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
const seedDrivers = () => [
  {
    id: '7f1c2a9e-0000-4000-8000-000000000001',
    userId: 'u-driver',
    fullName: 'Omar Driver',
    phone: '+252630000004',
    vehicleType: 'Motorbike',
    plateNumber: 'BRM 1234',
    availability: 'ONLINE',
    membershipStatus: 'ACTIVE',
    awaitingFirstLogin: false,
  },
  {
    id: '7f1c2a9e-0000-4000-8000-000000000002',
    userId: 'u-driver-2',
    fullName: 'Sahra Warsame',
    phone: '+252630000010',
    vehicleType: 'Tuk-tuk',
    plateNumber: null,
    availability: 'OFFLINE',
    membershipStatus: 'ACTIVE',
    awaitingFirstLogin: true,
  },
];
let drivers = seedDrivers();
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

  // Company drivers (GET, POST, PATCH /api/v1/company/drivers), like the real API.
  if (url.pathname.startsWith('/api/v1/company/drivers')) {
    const token = (req.headers.authorization ?? '').replace(/^Bearer /, '');
    const u = byId.get(access.get(token));
    if (!u) return error(res, 401, 'UNAUTHENTICATED', 'Authentication required');
    const role = u.memberships[0]?.role;
    if (role !== 'COMPANY_ADMIN' && role !== 'COMPANY_STAFF')
      return error(res, 403, 'FORBIDDEN', 'You do not have access to this');
    const id = url.pathname.split('/')[5];
    if (req.method === 'GET' && !id) return send(res, 200, { data: drivers });
    if (role !== 'COMPANY_ADMIN')
      return error(res, 403, 'FORBIDDEN', 'You do not have access to this');
    if (req.method === 'POST' && !id) {
      if (!/^\+[1-9][0-9]{7,14}$/.test(body.phone ?? '') || !body.fullName || !body.vehicleType)
        return error(res, 400, 'VALIDATION_ERROR', 'Some fields are missing or invalid');
      if (drivers.some((d) => d.phone === body.phone) || users[body.phone])
        return error(res, 409, 'PHONE_IN_USE', 'An account with this phone number already exists');
      n += 1;
      const driver = {
        id: `7f1c2a9e-0000-4000-8000-${String(100 + n).padStart(12, '0')}`,
        userId: `u-new-${n}`,
        fullName: body.fullName,
        phone: body.phone,
        vehicleType: body.vehicleType,
        plateNumber: body.plateNumber || null,
        availability: 'OFFLINE',
        membershipStatus: 'ACTIVE',
        awaitingFirstLogin: true,
      };
      drivers.push(driver);
      res.setHeader('cache-control', 'no-store');
      return send(res, 201, {
        driver,
        temporaryPassword: 'Kq7m-Xp3r-Hn8w',
        temporaryPasswordExpiresAt: new Date(Date.now() + 7 * 864e5).toISOString(),
      });
    }
    if (req.method === 'PATCH' && id) {
      const driver = drivers.find((d) => d.id === id);
      if (!driver) return error(res, 404, 'NOT_FOUND', 'Not found');
      if (Object.keys(body).length === 0)
        return error(res, 400, 'VALIDATION_ERROR', 'Some fields are missing or invalid');
      if (body.fullName !== undefined) driver.fullName = body.fullName;
      if (body.vehicleType !== undefined) driver.vehicleType = body.vehicleType;
      if (body.plateNumber !== undefined) driver.plateNumber = body.plateNumber || null;
      if (body.status) {
        driver.membershipStatus = body.status;
        if (body.status === 'DISABLED') driver.availability = 'OFFLINE';
      }
      return send(res, 200, { driver });
    }
    return error(res, 404, 'NOT_FOUND', 'Not found');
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
    drivers = seedDrivers();
    Object.assign(stats, { refreshCalls: 0, reuseDetected: 0, logouts: 0 });
    return send(res, 200, { ok: true });
  }
  if (url.pathname === '/__test/stats') return send(res, 200, stats);
  if (url.pathname === '/health') return send(res, 200, { status: 'ok' });
  return error(res, 404, 'NOT_FOUND', 'Not found');
});

const port = Number(process.env.MOCK_API_PORT ?? 4900);
server.listen(port, () => console.log(`mock GAARSI API on http://localhost:${port}`));
