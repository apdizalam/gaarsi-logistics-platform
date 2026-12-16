# database

PostgreSQL + PostGIS.

- `migrations/` - numbered, reversible SQL migrations run by node-pg-migrate (`-- Up Migration` / `-- Down Migration` sections). Run them with `pnpm db:migrate` and `pnpm db:rollback`.
- `seeds/` - synthetic demo data only; never real customer data.
- `documentation/` - schema notes.

Setup: [docs/database-setup-windows.md](../docs/database-setup-windows.md). Migrations: 001 checks PostGIS and PostgreSQL 16+; 002 creates the identity and tenancy tables (users, companies, company_members, company_settings, drivers, refresh_tokens, audit_logs); 003 adds temporary passwords to users (`must_change_password`, `password_expires_at`) for accounts that admins create. Row-level security comes with the tenant isolation task. The planned design is in the Notion "11 Database Design" page.
