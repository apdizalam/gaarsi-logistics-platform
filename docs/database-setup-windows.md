# Database setup on Windows (native PostgreSQL + PostGIS)

GAARSI does **not** use Docker or containers. PostgreSQL with the PostGIS extension is installed directly on Windows and runs as a Windows service. This guide matches the database design in [11 · Database Design](11-database-design.md): PostgreSQL 16 + PostGIS 3, SRID 4326.

> Status: guide written for Notion task 43. Versions and installer names are checked again at install time; update this page if they change.

## 1. Install PostgreSQL 16

Use the official EDB installer. It needs a Windows administrator prompt.

```powershell
winget install --id PostgreSQL.PostgreSQL.16 -e
```

Or download "PostgreSQL 16 for Windows x86-64" from https://www.postgresql.org/download/windows/.

During setup:

- Keep the default components: **PostgreSQL Server**, **pgAdmin 4**, **Stack Builder**, **Command Line Tools**.
- Choose a password for the `postgres` superuser. Keep it in a password manager; it never goes in the repository.
- Port `5432`, default locale.

The installer registers a Windows service named `postgresql-x64-16` that starts automatically.

## 2. Install PostGIS 3

1. Open **Stack Builder** from the Start menu (installed with PostgreSQL).
2. Select the `PostgreSQL 16 on port 5432` installation.
3. Under **Spatial Extensions**, choose the latest **PostGIS 3.x Bundle for PostgreSQL 16**.
4. Accept the defaults. You don't need the bundle's sample spatial database.

## 3. Add the command-line tools to PATH (optional)

So `psql` works in any new terminal, add this folder to your user PATH:

```
C:\Program Files\PostgreSQL\16\bin
```

## 4. Create the GAARSI role and databases

Open **SQL Shell (psql)** or run `psql -U postgres`, then:

```sql
-- Owner role used by migrations. Pick your own strong password.
CREATE ROLE gaarsi_owner WITH LOGIN PASSWORD 'choose-a-strong-password';

CREATE DATABASE gaarsi_dev  OWNER gaarsi_owner;
CREATE DATABASE gaarsi_test OWNER gaarsi_owner;

-- PostGIS needs a superuser to install, so enable it once per database here.
\c gaarsi_dev
CREATE EXTENSION IF NOT EXISTS postgis;
\c gaarsi_test
CREATE EXTENSION IF NOT EXISTS postgis;
```

The first migration also runs `CREATE EXTENSION IF NOT EXISTS postgis`, which is a no-op once this step is done. UUIDs use PostgreSQL's built-in `gen_random_uuid()`. The runtime role `gaarsi_app` (not the table owner, used with row-level security) is created by a later migration task.

## 5. Point the backend at the database

In the repo-root `.env` (copied from `.env.example`, never committed):

```
DATABASE_URL=postgresql://gaarsi_owner:YOUR_PASSWORD@localhost:5432/gaarsi_dev
```

Tests use `gaarsi_test`, so test runs never touch development data.

## 6. Check it works

```powershell
psql -U gaarsi_owner -d gaarsi_dev -c "SELECT postgis_full_version();"
```

## Start, stop and status

The service starts with Windows. To control it, use the **Services** app (`services.msc`, service `postgresql-x64-16`) or an administrator terminal:

```powershell
Get-Service postgresql-x64-16
Stop-Service postgresql-x64-16
Start-Service postgresql-x64-16
```

Stopping it while you work on the mobile app frees memory for the Android emulator.

## CI

GitHub Actions installs PostgreSQL and PostGIS on the Ubuntu runner with `apt`. No service containers are used.

## Troubleshooting

| Symptom                                         | Check                                                              |
| ----------------------------------------------- | ------------------------------------------------------------------ |
| `connection refused` on port 5432               | The `postgresql-x64-16` service is running                         |
| `password authentication failed`                | The user and password in `DATABASE_URL` match the role you created |
| `could not open extension control file postgis` | PostGIS bundle installed for **PostgreSQL 16** (step 2)            |
| `permission denied to create extension postgis` | Run `CREATE EXTENSION postgis` as `postgres` (step 4)              |
