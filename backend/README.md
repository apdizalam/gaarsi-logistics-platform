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
