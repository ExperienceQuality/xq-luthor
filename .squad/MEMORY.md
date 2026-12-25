# Squad Memory

This file holds canonical, human-readable knowledge for the repository. Update it during memory maintenance when durable conventions, architecture, or decisions are discovered.

## Repository map

`xq-luthor` is a contract-first hub for **OpenAPI only**. Hand-authored contracts are the source of truth; generated API clients for `nodejs` and `java` are committed alongside them so consumers need no codegen toolchain. **Python** is generated and published for **`portfolio-service` ≥ 1.0.0** only ([ADR 0004](docs/adr/0004-openapi-python-client.md), epic GH #60); other services stay Node + Java. Legacy `py/…` GitHub Release wheels remain immutable. Database schema and DB clients live in **xq-db** (decision 2026-11-25, GH issue #11).

- `openapi/<service_name>/openapi.yaml` — hand-authored OpenAPI contract per service (e.g. `openapi/example/openapi.yaml`).
- `openapi/<service_name>/<vX.Y.Z>/{nodejs,java}/` — generated clients, versioned per contract version.
- `docs/contracts-conventions.md` — contract naming/versioning/authorship rules.
- `docs/adr/0001-codegen-tools.md` — OpenAPI codegen tool selection ADR.
- `tasks/plan.md`, `tasks/todo.md` — historical implementation plan (includes retired DB pipeline tasks).
- `.squad/` — squad config, agent profiles, workflows, memory.

## Conventions

From `docs/contracts-conventions.md`:

- Service names: lowercase kebab-case, matching the consumer-facing service name; exactly one `openapi.yaml` per service dir.
- Version dirs: `vX.Y.Z` (mandatory `v` prefix) equal to `info.version`; immutable once published — any contract change gets a new version dir.
- Everything under generated dirs is machine-generated — never hand-edit; fix the contract or generator.
- Contract change + regenerated output are committed together in one PR — never one without the other.
- Regeneration must be deterministic: same contract + same pinned tool version = byte-identical output (Task 8 gate diffs fresh regen vs committed output).
- AsyncAPI is deferred — do not create `asyncapi/` dirs.
- Deprecated: `py/xq-db-client/0.1.0` — use **xq-db** for DB clients.

Squad rules:

- Lead never commits/pushes/PRs without explicit authorization (`.squad/agents/lead.md`, `AGENTS.md`).
- `analyst` profile is read-only — it returns findings; the Lead writes the docs.

## Architecture

- OpenAPI contracts authored and versioned in this repo — not synced from elsewhere.
- OpenAPI codegen pipelines: **nodejs** and **java**, parameterized by service and version dir.
- Codegen tool picks:
  - OpenAPI → nodejs **&lt; 1.2.0** (legacy services only): ADR 0001 — `openapi-typescript` + `openapi-fetch`, `createClient()`.
  - OpenAPI → nodejs **≥ 1.2.0** (and new services from v1.0.0): ADR 0002 — `@hey-api/openapi-ts` flat SDK + compiled `dist/`.
  - OpenAPI → java: ADR 0001 okhttp-gson on legacy-service dirs **&lt; 1.2.0**; ADR 0003 `library=native` otherwise (`scripts/openapi-codegen-legacy.mjs`).
- Current targets include **routine-service `1.2.0`**, **exercise-service `1.3.0`**, **portfolio-service `1.0.0`**. `v1.0.0` / `v1.1.0` dirs immutable. `example` template-only; `fitness-bff` out of default publish cut.
- Versioning policy (GH #13): MAJOR/MINOR/PATCH + breaking list in `docs/contracts-conventions.md`; generator/call-shape change is client-breaking and never applied in place to a published version dir.
- Determinism requires pinning: tool version (lockfiles/manifests), Node and JDK versions.
- Distribution: nodejs → npm on GitHub Packages; java → Maven on GitHub Packages.

## Testing strategy

- Task 8: contract validation gate — lint OpenAPI contracts on change and diff a fresh regeneration against committed output (`scripts/validate.sh`, CI `validate.yml`).
- Generated nodejs clients verified by compile (`npm`/`tsc`); java by `mvn -B -DskipTests compile` in CI.

## Lessons

- Prefer boring, maintained codegen tools for OpenAPI → client generation.
- Detailed structured records live in `.squad/memory/*.ndjson`; supersede stale DB-pipeline records when updating memory.