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

// Company settings and staff (FR-CMP-08, FR-CMP-10), like GET/PATCH /company/settings and
// GET/POST/PATCH /company/staff.
const seedSettings = () => ({
  company: {
    id: 'c-1',
    name: 'Borama Express',
    slug: 'borama-express',
    contactPhone: '+252634000100',
    contactEmail: null,
    status: 'ACTIVE',
  },
  settings: {
    baseFee: '1.50',
    perKmFee: '0.50',
    currency: 'USD',
    maxConcurrentPerDriver: 3,
    assignmentTimeoutMin: 10,
    openPoolEnabled: false,
    webhookUrl: null,
  },
});
let companySettings = seedSettings();
const seedStaff = () => [
  {
    id: '5a7f0c1e-0000-4000-8000-000000000001',
    userId: 'u-admin',
    fullName: 'Hodan Admin',
    phone: '+252630000002',
    role: 'COMPANY_ADMIN',
    status: 'ACTIVE',
    awaitingFirstLogin: false,
  },
  {
    id: '5a7f0c1e-0000-4000-8000-000000000002',
    userId: 'u-staff',
    fullName: 'Ali Staff',
    phone: '+252630000003',
    role: 'COMPANY_STAFF',
    status: 'ACTIVE',
    awaitingFirstLogin: false,
  },
];
let staff = seedStaff();

// Super Admin companies (FR-ADM-02 to 04), like /api/v1/admin/companies. Borama Express is the
// company the company accounts above belong to; the pending applicant is u-pending.
const BORAMA = 'c1000000-0000-4000-8000-000000000001';
const SWIFT = 'c1000000-0000-4000-8000-000000000002';
const day = (n) => new Date(Date.UTC(2026, 11, n, 7, 30)).toISOString();
const seedCompanies = () => [
  {
    id: BORAMA,
    name: 'Borama Express',
    slug: 'borama-express',
    status: 'ACTIVE',
    statusReason: null,
    contactPhone: '+252634000100',
    contactEmail: null,
    createdAt: day(1),
    approvedAt: day(2),
    admin: { fullName: 'Hodan Admin', phone: '+252630000002' },
    drivers: 2,
    staff: 2,
  },
  {
    id: SWIFT,
    name: 'Hargeisa Swift',
    slug: 'hargeisa-swift',
    status: 'PENDING',
    statusReason: null,
    contactPhone: '+252634000200',
    contactEmail: 'hello@swift.example',
    createdAt: day(10),
    approvedAt: null,
    admin: { fullName: 'New Applicant', phone: '+252630000006' },
    drivers: 0,
    staff: 1,
  },
  {
    id: 'c1000000-0000-4000-8000-000000000003',
    name: 'Berbera Couriers',
    slug: 'berbera-couriers',
    status: 'PENDING',
    statusReason: null,
    contactPhone: '+252634000300',
    contactEmail: null,
    createdAt: day(12),
    approvedAt: null,
    admin: { fullName: 'Faisal Applicant', phone: '+252630000031' },
    drivers: 0,
    staff: 1,
  },
  {
    id: 'c1000000-0000-4000-8000-000000000004',
    name: 'Burao Fast',
    slug: 'burao-fast',
    status: 'SUSPENDED',
    statusReason: 'Unpaid platform fees',
    contactPhone: null,
    contactEmail: null,
    createdAt: day(3),
    approvedAt: day(4),
    admin: { fullName: 'Ahmed Owner', phone: '+252630000041' },
    drivers: 4,
    staff: 1,
  },
  {
    id: 'c1000000-0000-4000-8000-000000000005',
    name: 'Erigavo Express',
    slug: 'erigavo-express',
    status: 'REJECTED',
    statusReason: 'We could not verify the business licence.',
    contactPhone: null,
    contactEmail: null,
    createdAt: day(5),
    approvedAt: null,
    admin: { fullName: 'Nimco Applicant', phone: '+252630000051' },
    drivers: 0,
    staff: 1,
  },
];
let companies = seedCompanies();
const companyHistory = new Map();
const ADMIN_ACTIONS = {
  approve: { from: 'PENDING', to: 'ACTIVE', audit: 'company.approved' },
  reject: { from: 'PENDING', to: 'REJECTED', audit: 'company.rejected' },
  suspend: { from: 'ACTIVE', to: 'SUSPENDED', audit: 'company.suspended' },
  activate: { from: 'SUSPENDED', to: 'ACTIVE', audit: 'company.activated' },
};
const historyOf = (c) => [
  ...(companyHistory.get(c.id) ?? []),
  {
    action: 'company.registered',
    at: c.createdAt,
    actor: c.admin ? { fullName: c.admin.fullName, role: 'COMPANY_ADMIN' } : null,
    reason: null,
  },
];
const companyDetail = (c) => {
  const { drivers: d, staff: s, ...rest } = c;
  return {
    ...rest,
    approvedBy: c.approvedAt ? { fullName: 'Platform Admin' } : null,
    members: { admins: 1, staff: s - 1, drivers: d },
    history: historyOf(c),
  };
};
const SETTINGS_FIELDS = {
  name: (v) => typeof v === 'string' && v.trim().length >= 2 && v.length <= 120,
  contactPhone: (v) => v === null || v === '' || /^\+[1-9][0-9]{7,14}$/.test(v),
  contactEmail: (v) => v === null || v === '' || /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(v),
  baseFee: (v) => /^\d{1,8}(\.\d{1,2})?$/.test(String(v)),
  perKmFee: (v) => /^\d{1,8}(\.\d{1,2})?$/.test(String(v)),
  currency: (v) => /^[A-Za-z]{3}$/.test(v),
  maxConcurrentPerDriver: (v) => Number.isInteger(v) && v >= 1 && v <= 20,
  assignmentTimeoutMin: (v) => Number.isInteger(v) && v >= 1 && v <= 120,
  openPoolEnabled: (v) => typeof v === 'boolean',
};

// Company deliveries: the contract the dashboard is built against (doc 12) until the real
// endpoints land (Notion tasks 60-63). 23 seeded deliveries, so the list has two pages.
const PLACES = [
  ['Hargeisa Market', 9.5616, 44.0651],
  ['Jigjiga Yar', 9.5802, 44.0553],
  ['26 June District', 9.5521, 44.0712],
  ['Airport Road', 9.5181, 44.0887],
  ['New Hargeisa', 9.5402, 44.1025],
];
const STATUSES = [
  'PENDING',
  'ASSIGNED',
  'ACCEPTED',
  'PICKED_UP',
  'IN_TRANSIT',
  'DELIVERED',
  'FAILED',
  'CANCELLED',
];
const LIFECYCLE = ['PENDING', 'ASSIGNED', 'ACCEPTED', 'PICKED_UP', 'IN_TRANSIT', 'DELIVERED'];
const metres = (a, b) => {
  const r = (x) => (x * Math.PI) / 180;
  const h =
    Math.sin(r(b.lat - a.lat) / 2) ** 2 +
    Math.cos(r(a.lat)) * Math.cos(r(b.lat)) * Math.sin(r(b.lng - a.lng) / 2) ** 2;
  return Math.round(2 * 6371000 * Math.asin(Math.sqrt(h)));
};
const fee = (m) => (1.5 + 0.5 * (m / 1000)).toFixed(2);
const staffActor = { fullName: 'Ali Staff', role: 'COMPANY_STAFF' };
function eventsFor(status, start) {
  const path =
    status === 'CANCELLED'
      ? ['PENDING', 'CANCELLED']
      : status === 'FAILED'
        ? ['PENDING', 'ASSIGNED', 'ACCEPTED', 'PICKED_UP', 'FAILED']
        : LIFECYCLE.slice(0, LIFECYCLE.indexOf(status) + 1);
  return path.map((to, i) => ({
    id: `e-${start}-${i}`,
    fromStatus: i === 0 ? null : path[i - 1],
    toStatus: to,
    createdAt: new Date(start + i * 600_000).toISOString(),
    actor:
      i === 0
        ? { fullName: 'Amina Customer', role: 'CUSTOMER' }
        : ['ASSIGNED', 'CANCELLED'].includes(to)
          ? staffActor
          : { fullName: 'Omar Driver', role: 'DRIVER' },
    note:
      to === 'FAILED'
        ? 'Recipient not reachable'
        : to === 'CANCELLED'
          ? 'Customer changed plans'
          : null,
  }));
}
function seedDeliveries() {
  const base = Date.parse('2026-12-17T06:00:00Z');
  return Array.from({ length: 23 }, (_, i) => {
    const status = STATUSES[i % STATUSES.length];
    const [pickupText, plat, plng] = PLACES[i % PLACES.length];
    const [dropoffText, dlat, dlng] = PLACES[(i + 2) % PLACES.length];
    const pickup = { lat: plat, lng: plng };
    const dropoff = { lat: dlat, lng: dlng };
    const distanceM = metres(pickup, dropoff);
    const created = base - i * 3_600_000;
    return {
      id: `d1e1a7e0-0000-4000-8000-${String(i + 1).padStart(12, '0')}`,
      trackingCode: `GRS${(7_340_000_000 + i * 7919).toString(36).toUpperCase()}`,
      status,
      pickupText,
      dropoffText,
      pickup,
      dropoff,
      pickupLandmark: i % 2 ? 'Near the big mosque' : null,
      dropoffLandmark: null,
      recipientName: i === 0 ? 'Khadar Jama' : `Recipient ${i + 1}`,
      recipientPhone: `+2526300${String(1000 + i).padStart(5, '0')}`,
      customer: { fullName: 'Amina Customer', phone: '+252630000005' },
      driver:
        status === 'PENDING' || status === 'CANCELLED'
          ? null
          : { id: 'drv-omar', fullName: 'Omar Driver' },
      feeAmount: fee(distanceM),
      currency: 'USD',
      createdAt: new Date(created).toISOString(),
      parcelDescription: 'Documents',
      sizeCategory: 'SMALL',
      notes: null,
      distanceM,
      paymentMethod: 'CASH',
      failureReason: status === 'FAILED' ? 'Recipient not reachable' : null,
      events: eventsFor(status, created),
    };
  });
}
let deliveries = seedDeliveries();
let deliveriesOff = false;
const idempotency = new Map();
const SUMMARY_FIELDS = [
  'id',
  'trackingCode',
  'status',
  'pickupText',
  'dropoffText',
  'recipientName',
  'recipientPhone',
  'customer',
  'driver',
  'feeAmount',
  'currency',
  'createdAt',
];
const DETAIL_FIELDS = [
  ...SUMMARY_FIELDS,
  'pickup',
  'dropoff',
  'pickupLandmark',
  'dropoffLandmark',
  'parcelDescription',
  'sizeCategory',
  'notes',
  'distanceM',
  'paymentMethod',
  'failureReason',
];
const pick = (fields) => (d) => Object.fromEntries(fields.map((f) => [f, d[f]]));
const summary = pick(SUMMARY_FIELDS);
const detail = pick(DETAIL_FIELDS);
// The same objects as `users`, so a change (an approved applicant) shows in /me at once.
const byId = new Map(
  Object.entries(users).map(([phone, u]) => [u.id, Object.assign(u, { phone })]),
);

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
    // BR-10, like the real API: a suspended or rejected company's people cannot sign in.
    const blocked = u.memberships.find((m) => m.companyStatus !== 'ACTIVE');
    if (blocked && u.memberships.every((m) => m.companyStatus !== 'ACTIVE')) {
      return error(
        res,
        403,
        'COMPANY_SUSPENDED',
        blocked.companyStatus === 'REJECTED'
          ? 'Your company application was not approved'
          : 'Your company account has been suspended',
      );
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

  // Super Admin companies (GET list and one; POST approve, reject, suspend, activate).
  if (url.pathname.startsWith('/api/v1/admin/companies')) {
    const token = (req.headers.authorization ?? '').replace(/^Bearer /, '');
    const u = byId.get(access.get(token));
    if (!u) return error(res, 401, 'UNAUTHENTICATED', 'Authentication required');
    if (u.platformRole !== 'SUPER_ADMIN')
      return error(res, 403, 'FORBIDDEN', 'You do not have access to this');
    const [, , , , , id, action] = url.pathname.split('/');
    if (req.method === 'GET' && !id) {
      const q = (url.searchParams.get('q') ?? '').toLowerCase();
      const match = (c) =>
        !q ||
        [c.name, c.slug, c.contactPhone, c.admin?.fullName, c.admin?.phone].some((v) =>
          (v ?? '').toLowerCase().includes(q),
        );
      const order = (a, b) =>
        (b.status === 'PENDING') - (a.status === 'PENDING') ||
        (a.status === 'PENDING' ? a.createdAt.localeCompare(b.createdAt) : 0) ||
        a.name.localeCompare(b.name);
      return send(res, 200, { data: companies.filter(match).sort(order) });
    }
    const c = companies.find((x) => x.id === id);
    if (!c) return error(res, 404, 'NOT_FOUND', 'Not found');
    if (req.method === 'GET' && !action) return send(res, 200, { company: companyDetail(c) });
    const t = ADMIN_ACTIONS[action];
    if (req.method !== 'POST' || !t) return error(res, 404, 'NOT_FOUND', 'Not found');
    const needsReason = action === 'reject' || action === 'suspend';
    if (needsReason && (typeof body.reason !== 'string' || body.reason.trim().length < 3))
      return error(res, 400, 'VALIDATION_ERROR', 'Some fields are missing or invalid');
    if (c.status !== t.from)
      return error(
        res,
        409,
        'INVALID_TRANSITION',
        `A ${c.status.toLowerCase()} company cannot be changed this way`,
      );
    stats.companyActions = (stats.companyActions ?? 0) + 1;
    c.status = t.to;
    c.statusReason = needsReason ? body.reason.trim() : null;
    if (action === 'approve') c.approvedAt = new Date().toISOString();
    companyHistory.set(c.id, [
      {
        action: t.audit,
        at: new Date().toISOString(),
        actor: { fullName: u.fullName, role: 'SUPER_ADMIN' },
        reason: needsReason ? c.statusReason : null,
      },
      ...(companyHistory.get(c.id) ?? []),
    ]);
    // What the company's people see, like the real API.
    if (c.id === SWIFT && action === 'approve') {
      const applicant = users['+252630000006'];
      applicant.pending = false;
      applicant.memberships = [
        { companyId: SWIFT, companyName: c.name, companyStatus: 'ACTIVE', role: 'COMPANY_ADMIN' },
      ];
    }
    if (c.id === BORAMA) {
      company.companyStatus = c.status;
      for (const person of Object.values(users))
        for (const m of person.memberships) if (m.companyId === 'c-1') m.companyStatus = c.status;
      if (action === 'suspend') {
        // Every session of the company's people ends at once.
        const ids = new Set(
          Object.values(users)
            .filter((p) => p.memberships.some((m) => m.companyId === 'c-1'))
            .map((p) => p.id),
        );
        for (const [t2, uid] of access) if (ids.has(uid)) access.delete(t2);
        for (const [t2, e] of refresh) if (ids.has(e.userId)) refresh.delete(t2);
      }
    }
    return send(res, 200, { company: companyDetail(c) });
  }

  // Company settings and staff accounts, like the real API: settings readable by both company
  // roles, everything else Company Admin only.
  if (
    url.pathname === '/api/v1/company/settings' ||
    url.pathname.startsWith('/api/v1/company/staff')
  ) {
    const token = (req.headers.authorization ?? '').replace(/^Bearer /, '');
    const u = byId.get(access.get(token));
    if (!u) return error(res, 401, 'UNAUTHENTICATED', 'Authentication required');
    const role = u.memberships[0]?.role;
    const forbidden = () => error(res, 403, 'FORBIDDEN', 'You do not have access to this');
    if (role !== 'COMPANY_ADMIN' && role !== 'COMPANY_STAFF') return forbidden();
    const invalid = () => error(res, 400, 'VALIDATION_ERROR', 'Some fields are missing or invalid');
    if (url.pathname === '/api/v1/company/settings') {
      if (req.method === 'GET') return send(res, 200, companySettings);
      if (req.method !== 'PATCH') return error(res, 404, 'NOT_FOUND', 'Not found');
      if (role !== 'COMPANY_ADMIN') return forbidden();
      const keys = Object.keys(body);
      if (!keys.length || keys.some((k) => !SETTINGS_FIELDS[k]?.(body[k]))) return invalid();
      stats.settingsSaves = (stats.settingsSaves ?? 0) + 1;
      for (const k of keys) {
        let v = body[k];
        if (k === 'contactPhone' || k === 'contactEmail') v = v || null;
        if (k === 'currency') v = v.toUpperCase();
        if (k === 'baseFee' || k === 'perKmFee') v = Number(v).toFixed(2);
        if (k in companySettings.company) companySettings.company[k] = v;
        else companySettings.settings[k] = v;
      }
      return send(res, 200, companySettings);
    }
    if (role !== 'COMPANY_ADMIN') return forbidden();
    const view = (m) => ({ ...m, isYou: m.userId === u.id });
    const id = url.pathname.split('/')[5];
    if (req.method === 'GET' && !id) return send(res, 200, { data: staff.map(view) });
    if (req.method === 'POST' && !id) {
      if (!/^\+[1-9][0-9]{7,14}$/.test(body.phone ?? '') || !body.fullName) return invalid();
      if (!['COMPANY_ADMIN', 'COMPANY_STAFF'].includes(body.role ?? 'COMPANY_STAFF'))
        return invalid();
      if (
        staff.some((m) => m.phone === body.phone) ||
        drivers.some((d) => d.phone === body.phone) ||
        users[body.phone]
      )
        return error(res, 409, 'PHONE_IN_USE', 'An account with this phone number already exists');
      n += 1;
      const member = {
        id: `5a7f0c1e-0000-4000-8000-${String(100 + n).padStart(12, '0')}`,
        userId: `u-new-${n}`,
        fullName: body.fullName,
        phone: body.phone,
        role: body.role ?? 'COMPANY_STAFF',
        status: 'ACTIVE',
        awaitingFirstLogin: true,
      };
      staff.push(member);
      res.setHeader('cache-control', 'no-store');
      return send(res, 201, {
        member: view(member),
        temporaryPassword: 'Wt4n-Rc8z-Lm2q',
        temporaryPasswordExpiresAt: new Date(Date.now() + 7 * 864e5).toISOString(),
      });
    }
    if (req.method === 'PATCH' && id) {
      const member = staff.find((m) => m.id === id);
      if (!member) return error(res, 404, 'NOT_FOUND', 'Not found');
      if (member.userId === u.id)
        return error(
          res,
          409,
          'CANNOT_CHANGE_SELF',
          'You cannot change your own role or deactivate yourself',
        );
      if (!body.role && !body.status) return invalid();
      if (body.role) member.role = body.role;
      if (body.status) member.status = body.status;
      return send(res, 200, { member: view(member) });
    }
    return error(res, 404, 'NOT_FOUND', 'Not found');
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

  // Deliveries (company list, detail, create; shared quote, events and cancel).
  const deliveryRoute =
    url.pathname.startsWith('/api/v1/company/deliveries') ||
    url.pathname.startsWith('/api/v1/deliveries');
  if (deliveryRoute) {
    if (deliveriesOff) return error(res, 404, 'NOT_FOUND', 'Not found');
    const token = (req.headers.authorization ?? '').replace(/^Bearer /, '');
    const u = byId.get(access.get(token));
    if (!u) return error(res, 401, 'UNAUTHENTICATED', 'Authentication required');
    const role = u.memberships[0]?.role;
    if (role !== 'COMPANY_ADMIN' && role !== 'COMPANY_STAFF')
      return error(res, 403, 'FORBIDDEN', 'You do not have access to this');
    const parts = url.pathname.split('/'); // ['', 'api', 'v1', 'company'|'deliveries', ...]
    const find = (id) => deliveries.find((d) => d.id === id);

    if (url.pathname === '/api/v1/company/deliveries' && req.method === 'GET') {
      const q = (url.searchParams.get('q') ?? '').toLowerCase();
      const status = url.searchParams.get('status');
      const limit = Math.min(Number(url.searchParams.get('limit') ?? 20), 50);
      const offset = Number(url.searchParams.get('cursor') ?? 0) || 0;
      const rows = deliveries
        .filter((d) => !status || d.status === status)
        .filter(
          (d) =>
            !q ||
            [d.trackingCode, d.recipientName, d.recipientPhone, d.customer?.phone ?? '']
              .join(' ')
              .toLowerCase()
              .includes(q),
        )
        .sort((a, b) => b.createdAt.localeCompare(a.createdAt));
      const page = rows.slice(offset, offset + limit);
      return send(res, 200, {
        data: page.map(summary),
        nextCursor: offset + limit < rows.length ? String(offset + limit) : null,
      });
    }
    if (url.pathname === '/api/v1/company/deliveries' && req.method === 'POST') {
      const key = req.headers['idempotency-key'];
      if (key && idempotency.has(key))
        return send(res, 201, { delivery: detail(idempotency.get(key)) });
      const b = body;
      const ok =
        b.customer?.fullName &&
        /^\+[1-9][0-9]{7,14}$/.test(b.customer?.phone ?? '') &&
        b.pickup?.text &&
        Number.isFinite(b.pickup?.lat) &&
        b.dropoff?.text &&
        Number.isFinite(b.dropoff?.lat) &&
        b.recipientName &&
        /^\+[1-9][0-9]{7,14}$/.test(b.recipientPhone ?? '') &&
        b.parcelDescription &&
        ['SMALL', 'MEDIUM', 'LARGE'].includes(b.sizeCategory) &&
        !('feeAmount' in b) &&
        !('companyId' in b);
      if (!ok) return error(res, 400, 'VALIDATION_ERROR', 'Some fields are missing or invalid');
      const created = (stats.deliveriesCreated ?? 0) + 1;
      const pickup = { lat: b.pickup.lat, lng: b.pickup.lng };
      const dropoff = { lat: b.dropoff.lat, lng: b.dropoff.lng };
      const distanceM = metres(pickup, dropoff);
      const now = new Date().toISOString();
      const delivery = {
        id: `d1e1a7e0-0000-4000-8000-${String(900 + created).padStart(12, '0')}`,
        trackingCode: `GRSNEW${String(created).padStart(4, '0')}`,
        status: 'PENDING',
        pickupText: b.pickup.text,
        dropoffText: b.dropoff.text,
        pickup,
        dropoff,
        pickupLandmark: b.pickup.landmark ?? null,
        dropoffLandmark: b.dropoff.landmark ?? null,
        recipientName: b.recipientName,
        recipientPhone: b.recipientPhone,
        customer: { fullName: b.customer.fullName, phone: b.customer.phone },
        driver: null,
        feeAmount: fee(distanceM),
        currency: 'USD',
        createdAt: now,
        parcelDescription: b.parcelDescription,
        sizeCategory: b.sizeCategory,
        notes: b.notes ?? null,
        distanceM,
        paymentMethod: 'CASH',
        failureReason: null,
        events: [
          {
            id: `e-new-${created}`,
            fromStatus: null,
            toStatus: 'PENDING',
            createdAt: now,
            actor: { fullName: u.fullName, role },
            note: null,
          },
        ],
      };
      deliveries.unshift(delivery);
      if (key) idempotency.set(key, delivery);
      stats.deliveriesCreated = created;
      return send(res, 201, { delivery: detail(delivery) });
    }
    if (parts[3] === 'company' && parts[5] && !parts[6] && req.method === 'GET') {
      const d = find(parts[5]);
      return d
        ? send(res, 200, { delivery: detail(d) })
        : error(res, 404, 'NOT_FOUND', 'Not found');
    }
    if (url.pathname === '/api/v1/deliveries/quote' && req.method === 'POST') {
      const p = body.pickup;
      const d = body.dropoff;
      if (!Number.isFinite(p?.lat) || !Number.isFinite(d?.lat))
        return error(res, 400, 'VALIDATION_ERROR', 'Some fields are missing or invalid');
      const distanceM = metres(p, d);
      return send(res, 200, { distanceM, feeAmount: fee(distanceM), currency: 'USD' });
    }
    if (parts[3] === 'deliveries' && parts[5] === 'events' && req.method === 'GET') {
      const d = find(parts[4]);
      return d ? send(res, 200, { data: d.events }) : error(res, 404, 'NOT_FOUND', 'Not found');
    }
    if (parts[3] === 'deliveries' && parts[5] === 'cancel' && req.method === 'POST') {
      const d = find(parts[4]);
      if (!d) return error(res, 404, 'NOT_FOUND', 'Not found');
      if (!['PENDING', 'ASSIGNED', 'ACCEPTED'].includes(d.status))
        return error(res, 409, 'INVALID_TRANSITION', 'Delivery status change not allowed');
      d.events.push({
        id: `e-cancel-${d.id}`,
        fromStatus: d.status,
        toStatus: 'CANCELLED',
        createdAt: new Date().toISOString(),
        actor: { fullName: u.fullName, role },
        note: body.reason ?? null,
      });
      d.status = 'CANCELLED';
      d.driver = null;
      return send(res, 200, { delivery: detail(d) });
    }
    return error(res, 404, 'NOT_FOUND', 'Not found');
  }

  // Test controls (this mock only).
  if (url.pathname === '/__test/deliveries-off') {
    deliveriesOff = true;
    return send(res, 200, { ok: true });
  }
  if (url.pathname === '/__test/pick-up') {
    const d = deliveries.find((x) => x.id === url.searchParams.get('id'));
    if (d) d.status = 'PICKED_UP';
    return send(res, 200, { ok: true });
  }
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
    companySettings = seedSettings();
    companies = seedCompanies();
    companyHistory.clear();
    stats.companyActions = 0;
    Object.assign(users['+252630000006'], { pending: true, memberships: [] });
    staff = seedStaff();
    stats.settingsSaves = 0;
    deliveries = seedDeliveries();
    deliveriesOff = false;
    idempotency.clear();
    stats.deliveriesCreated = 0;
    Object.assign(stats, { refreshCalls: 0, reuseDetected: 0, logouts: 0 });
    return send(res, 200, { ok: true });
  }
  if (url.pathname === '/__test/stats') return send(res, 200, stats);
  if (url.pathname === '/health') return send(res, 200, { status: 'ok' });
  return error(res, 404, 'NOT_FOUND', 'Not found');
});

const port = Number(process.env.MOCK_API_PORT ?? 4900);
server.listen(port, () => console.log(`mock GAARSI API on http://localhost:${port}`));
