# pipeline/nodejs

Pinned npm toolchain for the OpenAPI → nodejs client pipeline.

| When | ADR | Tools |
|------|-----|-------|
| **Legacy services** (`routine-service`, `exercise-service`, `fitness-bff`, `example`) with semver **&lt; 1.2.0** | [ADR 0001](../../docs/adr/0001-codegen-tools.md) | `openapi-typescript` + `openapi-fetch` → `schema.ts` + `createClient()` |
| Legacy services **≥ 1.2.0**, or **new services** from **v1.0.0** | [ADR 0002](../../docs/adr/0002-openapi-nodejs-hey-api.md) | `@hey-api/openapi-ts` (SDK flat + Fetch client) → `src/` + compiled `dist/` |

Gate: `scripts/openapi-codegen-legacy.mjs` (same service-scoped rule as ADR 0002).

Install with `npm ci` (committed `package-lock.json`). Bump pins only in a deliberate upgrade PR so regeneration stays deterministic.