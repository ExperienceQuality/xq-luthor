# Contract Conventions

Rules for everything under `openapi/`. Contracts are the source of truth; generated code is disposable output.

Database schema and DB clients are **not** owned by this repo. Canonical DDL and DB access code live in [xq-db](https://github.com/ExperienceQuality/xq-db).

## Service naming

- One directory per service: `openapi/<service_name>/`.
- `<service_name>` is lowercase kebab-case (`a-z`, `0-9`, `-`) and must match the consumer-facing service name exactly (e.g., `openapi/routine-service/`).
- Exactly one `openapi.yaml` per service directory.
- `openapi/example/` is a **template only** (illustrates layout and codegen). It is not a production service; do not depend on it for new work (GH #17).

## Versioning

### Layout and immutability

- Generated OpenAPI clients live under `openapi/<service_name>/<version>/`, where `<version>` is semantic versioning with a mandatory `v` prefix: `vX.Y.Z` (e.g., `v1.2.0`).
- `<version>` must equal `info.version` in that service's `openapi.yaml`, plus the `v` prefix. The hand-authored YAML always describes the **current target** version; older targets remain only as frozen dirs under `vX.Y.Z/`.
- **Published version directories are immutable.** Once a `<version>` dir is generated and shipped (merged and/or published as npm/Maven/Python assets), never edit, regenerate, or delete anything under it — including generator upgrades or call-shape changes. Any change that needs new clients is a **new** `<version>` directory.

### Current target

| Service | Current target | Superseded (immutable) |
|---------|----------------|------------------------|
| `routine-service` | **`1.2.0`** | `1.0.0`, `1.1.0` |
| `exercise-service` | **`1.3.0`** | `1.0.0`, `1.1.0`, `1.2.0` |
| `portfolio-service` | **`1.0.0`** | — |
| `example` | *(none — template only)* | `1.0.0` (history only; not a target) |

Supersession: **routine-service** `1.0.0` → `1.1.0` → **`1.2.0` (current)**; **exercise-service** `1.0.0` → `1.1.0` → `1.2.0` → **`1.3.0` (current)**. `1.2.0` is the multi-user JWT target (snapshots, cursor pagination, `exerciseNames`, required fields) plus exercise `POST /api/v1/exercise-logs` **409**. Exercise **`1.3.0`** adds OpenAPI `tags` only (HTTP unchanged); Java **`ExerciseLogsApi`** replaces **`DefaultApi`** from `1.2.0`. **Codegen:** legacy services above keep openapi-fetch / okhttp-gson only for semver **&lt; 1.2.0**; they use [ADR 0002](./adr/0002-openapi-nodejs-hey-api.md) / [ADR 0003](./adr/0003-openapi-java-native.md) from **≥ 1.2.0**. **New services** use ADR 0002 + 0003 from **v1.0.0** (`scripts/openapi-codegen-legacy.mjs`). New work depends on each service’s **current target** row above, not `example` or older dirs.

### Semver bumps (when to cut a new dir)

Bump `info.version` and create `vX.Y.Z/` as follows. Always cut a new dir; never patch an existing published dir in place.

| Bump | Use when |
|------|----------|
| **MAJOR** (`X`) | Breaking HTTP or **client** change for consumers of this contract (see below). Example: requiring JWT on paths that were public, removing `/api/v1/routines/{routineId}`, renaming `operationId` `getRoutine` → `fetchRoutine`. |
| **MINOR** (`Y`) | Backward-compatible additive HTTP change, or a **non-breaking** client/tooling change that still needs a new immutable dir. Example: exercise-service `1.1.0` → `1.2.0` documenting create **409** while keeping the 1.1.0 surface; adding an optional query param. |
| **PATCH** (`Z`) | Documentation-only or non-behavioral contract clarifications that still require regenerated clients for determinism (rare). Prefer MINOR if consumers could notice. Never use PATCH to sneak in breaking changes. |

If unsure whether a change is breaking, bump **MAJOR**.

### What counts as breaking

Treat any of the following as **breaking** for that service’s consumers (→ **MAJOR**, new `vX.Y.Z`):

**HTTP / OpenAPI contract**

- Auth: adding required security (e.g. `bearerAuth`) where none existed; tightening scopes.
- Paths / methods: removing or renaming a path; removing an HTTP method.
- Request: adding a **required** field or parameter; tightening types/enums/patterns in a way that rejects previously valid input.
- Response: removing a field consumers rely on; changing pagination shape (e.g. offset → cursor); changing success status codes; renaming schema or property names that appear in payloads.
- Errors: removing a documented status that clients handle; changing problem `code` semantics without a new version.
- Identifiers: renaming `operationId` or component schema names that generators bind to (affects typed clients even if wire JSON is unchanged).

**Client / generator (language-specific)**

- A **generator or call-shape change** is a **client breaking change for that language**, even when the HTTP contract is unchanged. Example: switching TypeScript from openapi-fetch `client.GET("/path")` to `@hey-api/openapi-ts` flat `getRoutine(...)` ([ADR 0002](./adr/0002-openapi-nodejs-hey-api.md) / issue #10); switching Java from okhttp-gson `setBearerToken` to native `setRequestInterceptor` ([ADR 0003](./adr/0003-openapi-java-native.md) / issue #23).
- **Do not** apply a new generator or call shape in place to a published version dir (`v1.0.0`, `v1.1.0`, …). Ship the new shape only under a new version dir. On **legacy services** (`routine-service`, `exercise-service`, `fitness-bff`, `example`), modern TypeScript/Java toolchains start at semver **≥ 1.2.0**; **new services** use modern toolchains from **v1.0.0** (`scripts/openapi-codegen-legacy.mjs`).

### Deprecation

**Version deprecation**

1. Mark the version superseded in this doc’s [Current target](#current-target) table (and README).
2. Keep the `vX.Y.Z/` tree and published packages/tags; do **not** delete them in the deprecation PR.
3. Point consumers at the current target (e.g. routine-service / exercise-service **1.2.0**).
4. Optionally note the superseded version under [Deprecated releases](#deprecated-releases).

**Operation deprecation**

1. Prefer OpenAPI `deprecated: true` on the operation in a **new** minor/major contract version; do not edit an already-published version dir.
2. Keep the operation until a later MAJOR removes it.
3. Document migration in the PR / release notes (which service, which `operationId`, which replacement).

Example: do not strip `listRoutines` from `openapi/routine-service/v1.1.0/`; introduce replacement or mark deprecated only in a newer target YAML and its new `vX.Y.Z/` clients.

## Authorship

- `openapi/<service_name>/openapi.yaml` is hand-written. It is the source of truth.
- Contract changes go through the same PR review as code. Reviewers check downstream impact on already-published versions.
- AsyncAPI is deferred. Do not add `asyncapi/` directories.

## Generated code

- Everything under `openapi/<service_name>/<version>/{nodejs,java}/` is machine-generated. Never hand-edit it; fix the contract or the generator instead.
- **`python/`** is generated only for services opted into [ADR 0004](./adr/0004-openapi-python-client.md) (`scripts/openapi-codegen-python.mjs`; today **`portfolio-service` ≥ `1.0.0`**).
- Regeneration procedure:
  1. Change the contract (`openapi.yaml`).
  2. Create a new `<version>` directory when immutability requires it (per above).
  3. Rerun the OpenAPI codegen pipeline for every affected language (`scripts/gen-openapi-*.sh`).
  4. Commit the contract change and its regenerated output together in one PR — never one without the other.
- Regeneration must be deterministic: same contract + same pinned tool version = byte-identical output. The validation gate will diff committed output against a fresh regen.

## Distribution

**Operator checklist** (contract+clients PR → tags/workflows → verify install): [client-release-checklist.md](./client-release-checklist.md).

- `nodejs` clients publish as npm packages to GitHub Packages (`npm.pkg.github.com`).
- `java` clients publish as Maven artifacts to GitHub Packages (`maven.pkg.github.com`).
- Published package versions match the contract version dir.
- **Python** — only **`portfolio-service` `1.0.0`** is generated and published from this repo ([ADR 0004](./adr/0004-openapi-python-client.md)): package `xq-portfolio-service-client` / import `xq_portfolio_service_client`, GitHub Release tag `xq-portfolio-service-client-v{semver}` (workflow `.github/workflows/publish-python.yml`). Runtime dependency is **`httpx2`** (not `httpx`); custom transports and timeouts import from `httpx2`. `DecimalString` fields (e.g. `Money.amount`, `PortfolioAssetSummary.units`) arrive as **`str`** — wrap with `decimal.Decimal` for arithmetic. Historical wheels under legacy **`py/…`** tags stay immutable; do not cut new `py/…` tags.
- Tag scheme (one tag → one package version; ecosystems stay independent):

  | Ecosystem | Tag | Example |
  |-----------|-----|---------|
  | npm | `npm/<service>-client/<semver>` | `npm/routine-service-client/1.2.0` |
  | Maven | `maven/<service>-client/<semver>` | `maven/routine-service-client/1.2.0` |
  | Python (GitHub Releases) | `xq-<service>-client-v<semver>` | `xq-portfolio-service-client-v1.0.0` |

  For OpenAPI clients, `<semver>` is the contract version dir minus the `v` prefix. `<service>` is kebab-case (`routine-service`, `exercise-service`). Do **not** put `@experiencequality/` or `com.experiencequality:` in the tag.

- **Default publish allowlist:** `routine-service`, `exercise-service`, and `portfolio-service`. Do not publish `example` (template) or `fitness-bff` via these workflows. Superseded dirs stay immutable history — cut a new version dir instead of re-tagging them.
- Auth for publish: repo `GITHUB_TOKEN` with `permissions: packages: write`. Nothing goes to npmjs or Maven Central.
- **Maven server ids:** generated POMs use `distributionManagement` repository `id` **`github`**. Publish workflows must use that id (`actions/setup-java` `server-id: github`). Consumer install docs use a separate id (`github-xq-luthor`) — that is intentional; do not “fix” one to match the other without a product decision.

### npm / Maven publish procedure (issue #15)

Workflows: `.github/workflows/publish-npm.yml` and `.github/workflows/publish-maven.yml` (thin wrappers). Resolve/inventory logic: `scripts/resolve-client-publish.sh` and `scripts/check-client-package-version.sh`. Trigger is **explicit** only — never a silent publish on every push to `master`.

1. Merge the contract+clients PR for the version you intend to ship.
2. **Inventory before overwrite.** Org Packages already host historical versions (as of 2026-11-30: npm/Maven `exercise-service-client` and `routine-service-client` have `1.0.0` and `1.1.0`; **`1.2.0` was not present**). Confirm with:
   - `gh api orgs/ExperienceQuality/packages/npm/<service>-client/versions --jq '.[].name'`
   - `gh api orgs/ExperienceQuality/packages/maven/com.experiencequality.<service>-client/versions --jq '.[].name'` (URL-encode the Maven package name if needed)
   If the target semver already exists, do **not** re-publish; bump the contract and cut a new version dir.
3. **Dry-run** (default): Actions → `publish-npm` / `publish-maven` → Run workflow with `service`, `version` (e.g. `1.2.0`), `dry_run=true`. npm runs `npm publish --dry-run`; Maven runs `mvn -B -DskipTests package` (no deploy). Both steps list existing Package versions first.
4. **First real publish of the current target** (after dry-run looks good): either re-run dispatch with `dry_run=false`, or push tags after merge:
   - `git tag npm/routine-service-client/1.2.0 && git tag npm/exercise-service-client/1.2.0`
   - `git tag maven/routine-service-client/1.2.0 && git tag maven/exercise-service-client/1.2.0`
   - `git push origin --tags` (or push each tag). Tag pushes always publish for real (not dry-run).
5. Node publishes the committed hey-api `dist/` (JS + `.d.ts`) from `openapi/<service>/v1.2.0/nodejs` — not regenerated `1.1.0` openapi-fetch clients. Java publishes the native (`library=native`) tree under `…/v1.2.0/java`.

## Deprecated releases

Tags and release files below stay for history; do **not** delete them when deprecating (including this issue’s retention of `py/xq-example-client/1.0.0`, `py/xq-routine-service-client/1.0.0`, and `py/xq-exercise-service-client/1.0.0`). Prefer the [current target](#current-target).

| Tag / version | Package or contract | Notes |
|---------------|---------------------|-------|
| `py/xq-db-client/0.1.0` | `xq-db-client` | Deprecated (issue #11). Use DB clients from **xq-db**. |
| `py/xq-example-client/1.0.0` / `openapi/example` | `example` template | **Template only** (GH #17). Not a production target; keep tree and tag; do not treat as current. |
| routine-service / exercise-service **1.0.0** | API contracts + clients | Superseded first by **1.1.0**, then by **1.2.0** (current). Dirs/tags immutable. |
| routine-service / exercise-service **1.1.0** | API contracts + clients | Superseded by **1.2.0** (routine still current; exercise superseded again by **1.3.0**). Dirs/tags immutable. |
| exercise-service **1.2.0** | API contracts + clients | Superseded by **1.3.0** (OpenAPI tags; Java `DefaultApi` → `ExerciseLogsApi`). HTTP unchanged. Dirs/tags immutable. |
| Node under `v1.0.0/` and `v1.1.0/` | TypeScript clients | Stay on the pre–ADR 0002 (openapi-fetch) generator; do **not** regenerate with the ADR 0002 toolchain. |
| Java under `v1.0.0/` and `v1.1.0/` | Java clients | Stay on okhttp-gson `setBearerToken` ([ADR 0001](./adr/0001-codegen-tools.md)); do **not** regenerate with the ADR 0003 native toolchain. |

## Consuming clients

GitHub Packages requires a token to install npm and Maven packages, even public ones. Use:

- locally: a classic personal access token with `read:packages`;
- in a consumer repo's GitHub Actions: the built-in `GITHUB_TOKEN` with `permissions: packages: read`. If a package is private, also grant the consumer repo access under the package's *Package settings → Manage Actions access*.

**Python (portfolio-service `1.0.0` only)** — install the wheel from its GitHub Release ([Distribution](#distribution)). On a public repo, release asset URLs need no token. If the repo is private, use `gh release download` with a token that can read releases, or `GITHUB_TOKEN` / classic PAT with `repo` in CI.

```bash
uv pip install "https://github.com/ExperienceQuality/xq-luthor/releases/download/xq-portfolio-service-client-v1.0.0/xq_portfolio_service_client-1.0.0-py3-none-any.whl"
```

Legacy **`py/…`** wheels are historical only; use the tag scheme above for new portfolio releases.

### Java (Maven)

Coordinates: `com.experiencequality:<service>-client:<semver>` (e.g. current target `routine-service-client:1.2.0`). Do not use `example-client` or superseded `1.0.0` / `1.1.0` for new work.

`pom.xml`:

```xml
<repositories>
  <repository>
    <id>github-xq-luthor</id>
    <url>https://maven.pkg.github.com/ExperienceQuality/xq-luthor</url>
  </repository>
</repositories>

<dependencies>
  <dependency>
    <groupId>com.experiencequality</groupId>
    <artifactId>routine-service-client</artifactId>
    <version>1.2.0</version>
  </dependency>
</dependencies>
```

`~/.m2/settings.xml` (the `<id>` must match the repository id above):

```xml
<settings>
  <servers>
    <server>
      <id>github-xq-luthor</id>
      <username>${env.GITHUB_ACTOR}</username>
      <password>${env.GITHUB_TOKEN}</password>
    </server>
  </servers>
</settings>
```

### Java (Gradle, Kotlin DSL)

```kotlin
repositories {
    maven {
        url = uri("https://maven.pkg.github.com/ExperienceQuality/xq-luthor")
        credentials {
            username = System.getenv("GITHUB_ACTOR")
            password = System.getenv("GITHUB_TOKEN")
        }
    }
}

dependencies {
    implementation("com.experiencequality:routine-service-client:1.2.0")
}
```

### Java auth (ADR 0003 `library=native`)

On **legacy services** (`routine-service`, `exercise-service`, `fitness-bff`, `example`), contract semver **≥ 1.2.0** uses openapi-generator `library=native` ([ADR 0003](./adr/0003-openapi-java-native.md)). **New services** (e.g. portfolio-service **`1.0.0`**) use native from **v1.0.0**. The native client does **not** generate `HttpBearerAuth` or `ApiClient.setBearerToken`. Inject the bearer token with `ApiClient.setRequestInterceptor` and a `Supplier<String>` (request context or `ThreadLocal` for multi-user). Set the interceptor on `ApiClient` **before** constructing `*Api`.

```java
import com.experiencequality.routineservice.api.RoutinesApi;
import com.experiencequality.routineservice.invoker.ApiClient;

import java.util.function.Supplier;

Supplier<String> token = () -> /* request context or ThreadLocal */ System.getenv("XQ_JWT");

ApiClient client = new ApiClient();
client.setRequestInterceptor(builder -> {
  String value = token.get();
  if (value != null && !value.isBlank()) {
    builder.header("Authorization", "Bearer " + value);
  }
});

RoutinesApi routines = new RoutinesApi(client);
```

For a one-off call, leave the interceptor unset and pass a headers map (e.g. `Map.of("Authorization", "Bearer " + jwt)`). Do **not** combine both for `Authorization` and expect the map to win — the interceptor runs after the per-call headers map is copied onto the request builder.

**Coexistence:** you may hold many service clients at once (e.g. routine-service + exercise-service), but only **one version of each** service. Two versions of the same artifact share Maven groupId/artifactId and Java package/class names, so they cannot coexist on one classpath.

**Frozen `v1.0.0` / `v1.1.0` on legacy services:** those Java clients remain okhttp-gson and still use `ApiClient.setBearerToken` / `HttpBearerAuth`. Do not call `setBearerToken` on ADR 0003 native clients — it is not present. Prefer hub docs (this file and the root README) for auth; do not treat generated package READMEs as the source of truth for the interceptor pattern.

### Node.js (npm)

Packages: `@experiencequality/<service>-client` (e.g. current target `@experiencequality/routine-service-client@1.2.0`). Do not depend on `example-client` or superseded `1.0.0` / `1.1.0` for new work.

**Legacy clients** (`openapi/*/v1.0.0/nodejs`, `v1.1.0/nodejs`) expose `createClient(baseUrl)` and path-literal `client.GET(...)` via openapi-fetch ([ADR 0001](./adr/0001-codegen-tools.md)). Those dirs stay on that generator; do not regenerate them with ADR 0002.

**Current target clients** ([ADR 0002](./adr/0002-openapi-nodejs-hey-api.md)): on **legacy services**, semver **≥ 1.2.0**; **new services** from **v1.0.0** (e.g. portfolio-service **`1.0.0`**). They compile to `dist/` and export flat `operationId` functions (e.g. `getRoutine`, `getPortfolioSummary`) plus a shared `client` with `setConfig`:

```ts
import { client, getRoutine, listRoutines } from "@experiencequality/routine-service-client";

client.setConfig({
  baseUrl: process.env.XQ_ROUTINE_BASE_URL!,
  auth: () => process.env.XQ_JWT!,
});

const { data: routine } = await getRoutine({ path: { routineId } });
const { data: page } = await listRoutines({ query: { limit: 20 } });
```

`.npmrc` in the consumer project:

```ini
@experiencequality:registry=https://npm.pkg.github.com
//npm.pkg.github.com/:_authToken=${GITHUB_TOKEN}
```

Then `npm install @experiencequality/routine-service-client@1.2.0`.

### GitHub Actions example

```yaml
permissions:
  contents: read
  packages: read

steps:
  - uses: actions/checkout@v4
  # Maven only: writes ~/.m2/settings.xml with the <server> entry above.
  - uses: actions/setup-java@v4
    with:
      distribution: temurin
      java-version: "21"
      server-id: github-xq-luthor
      server-username: GITHUB_ACTOR
      server-password: GITHUB_TOKEN
  - run: mvn -B verify          # or: ./gradlew build / npm ci
    env:
      GITHUB_ACTOR: ${{ github.actor }}
      GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```
