# xq-luthor

Contract-first hub repository. OpenAPI documents are hand-authored here as the source of truth, and generated API client code for `nodejs`, `python`, and `java` is committed alongside them so consumers do not need codegen toolchains.

Canonical database schema and DB clients live in [xq-db](https://github.com/ExperienceQuality/xq-db) (see ADR-001 there).

## Contract layout

```text
openapi/<service_name>/openapi.yaml
openapi/<service_name>/<version>/{nodejs,python,java}/
```

Layout rules:

- OpenAPI documents live at `openapi/<service_name>/openapi.yaml`, one document per service. `<service_name>` is the service identifier (for example, `openapi/routine-service/openapi.yaml`).
- Generated API clients live under `openapi/<service_name>/<version>/<lang>/`, where `<version>` is the contract version (for example, `v1.2.0`) and `<lang>` is one of `nodejs`, `python`, or `java`.
- Directories that hold generated code are never hand-edited. Generated output is refreshed by rerunning the codegen pipeline, not by editing files in place.
- Contracts themselves (`openapi.yaml`) are hand-authored and reviewed; only the generated client directories are machine-produced.
- AsyncAPI support is explicitly deferred; do not add an `asyncapi/` directory yet.
- `openapi/example/` is a **template only** (layout / pipeline smoke). It is not a production contract — do not depend on it or its published `1.0.0` clients (see [Deprecated releases](docs/contracts-conventions.md#deprecated-releases), GH #17).

## Current target

Current target contracts: **routine-service `1.2.0`**, **exercise-service `1.3.0`** (`openapi/<service>/openapi.yaml` + matching `vX.Y.Z/{nodejs,python,java}/`). Do not depend on `example` or superseded dirs.

Supersession (dirs and published tags/releases stay; do **not** delete them): routine **`1.0.0` → `1.1.0` → `1.2.0` (current)**; exercise **`1.0.0` → `1.1.0` → `1.2.0` → `1.3.0` (current)**. Exercise `1.3.0` is tag-only vs `1.2.0` (Java `ExerciseLogsApi` instead of `DefaultApi`). Older dirs `v1.0.0` and `v1.1.0` remain published and immutable. Their Node clients stay on the pre–[ADR 0002](docs/adr/0002-openapi-nodejs-hey-api.md) TypeScript generator; Node clients for ≥ 1.2.0 use ADR 0002 (`@hey-api/openapi-ts`). Their Java clients stay on okhttp-gson; Java clients for ≥ 1.2.0 use [ADR 0003](docs/adr/0003-openapi-java-native.md) (`library=native`).

Semver rules, breaking-change definition (including generator/call-shape), and deprecation: [docs/contracts-conventions.md — Versioning](docs/contracts-conventions.md#versioning).

`fitness-bff` is out of this target cut (GH #18). `example` is template-only (GH #17), not a current target.

## Consuming clients

Consumers install **published artifacts**, not this repo's generated sources. Prefer the **current target** packages (**routine-service `1.2.0`**, **exercise-service `1.3.0`**). Do not take a dependency on `example` or on superseded clients for new work.

**Start here:** [How to use clients (Node & Java: routine 1.2.0, exercise 1.3.0)](docs/how-to-use.md) — install, auth, first API call, and errors for both services.

- **Node.js** — npm packages `@experiencequality/<service>-client` on GitHub Packages (`npm.pkg.github.com`). Contract versions **≥ 1.2.0** use flat `operationId` helpers ([ADR 0002](docs/adr/0002-openapi-nodejs-hey-api.md)); older dirs keep openapi-fetch `createClient()`.
- **Java** — Maven artifacts `com.experiencequality:<service>-client` on GitHub Packages (`maven.pkg.github.com`). Contract versions **≥ 1.2.0** use openapi-generator `library=native` ([ADR 0003](docs/adr/0003-openapi-java-native.md)): bearer auth via `ApiClient.setRequestInterceptor` + `Supplier<String>` (not `setBearerToken`). Frozen `v1.0.0` / `v1.1.0` keep okhttp-gson `setBearerToken`. You may use many service clients at once, but only **one version of each** service (shared Maven GA / class names). Auth example and coexistence notes: [docs/contracts-conventions.md — Java auth](docs/contracts-conventions.md#java-auth-120-native).
- **Python** — wheel/sdist assets on per-package GitHub Releases (tags `py/<pkg>/<semver>`); install via `uv pip install '<release-asset-wheel-url>'`.

Nothing is published to public registries — GitHub Packages and GitHub Releases only. Publish npm/Maven via explicit tags or `workflow_dispatch` (`.github/workflows/publish-npm.yml` / `publish-maven.yml`); never on every `master` push. **Release checklist:** [`docs/client-release-checklist.md`](docs/client-release-checklist.md). Full install snippets, token requirements, tag scheme, dry-run, and procedures: `docs/contracts-conventions.md` (Distribution, Consuming clients).
