# database

PostgreSQL + PostGIS.

- `migrations/` - numbered, reversible SQL migrations run by node-pg-migrate (`-- Up Migration` / `-- Down Migration` sections). Run them with `pnpm db:migrate` and `pnpm db:rollback`.
- `seeds/` - synthetic demo data only; never real customer data.
- `documentation/` - schema notes.

Setup: [docs/database-setup-windows.md](../docs/database-setup-windows.md). Migration 001 only checks that PostGIS and PostgreSQL 16+ are present; tables arrive with task 50. The planned design is in the Notion "11 Database Design" page.
