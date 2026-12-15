# backend

Node.js + Express + TypeScript REST API with Socket.IO, Zod validation and PostgreSQL/PostGIS.
Initialisation is Notion task 39; this folder only holds the planned layout.

| Folder              | Purpose                                                          |
| ------------------- | ---------------------------------------------------------------- |
| `src/config/`       | Environment validation and app configuration                     |
| `src/modules/`      | Domain modules (one folder per domain)                           |
| `src/middleware/`   | HTTP middleware chain (auth, tenant context, validation, errors) |
| `src/services/`     | Cross-module services                                            |
| `src/sockets/`      | Socket.IO server and room authorization                          |
| `src/integrations/` | External integrations (webhooks, AI, push)                       |
| `src/utils/`        | Small shared helpers                                             |
| `tests/`            | Unit and integration tests                                       |

See `docs/` and the Notion "09 System Architecture" page.

## Commands

Run from the repository root (pnpm workspaces):

```sh
pnpm --filter backend dev        # start with auto-reload (PORT, default 4000)
pnpm --filter backend test       # Vitest + Supertest
pnpm --filter backend typecheck  # tsc --noEmit (strict)
pnpm --filter backend build      # compile to backend/dist
```

`GET /health` returns `{ "status": "ok", "version": "<package version>", "uptimeSeconds": n }`.

Implemented so far: Express app factory (`src/app.ts`), Helmet, Pino request logging with request IDs and redaction of auth headers, JSON 404 and central error handler, `/health`. Validated configuration (task 44), database (task 43) and authentication come in later tasks.
