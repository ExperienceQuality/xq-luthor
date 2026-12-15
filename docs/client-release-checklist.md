# Client release checklist

Repeatable steps to ship OpenAPI clients from **xq-luthor**. Prefer the [current target](./contracts-conventions.md#current-target) (**routine-service `1.2.0`**, **exercise-service `1.3.0`**, **portfolio-service `1.0.0`**). Supported publish languages: **Node** and **Java** only — Python clients are not generated from this repo. Detailed install and registry notes: [Distribution](./contracts-conventions.md#distribution) / [Consuming clients](./contracts-conventions.md#consuming-clients).

Related: ADR 0002 (Node hey-api), ADR 0003 (Java native), publish workflows from GH #15.

## Before you cut a release

- [ ] **One PR** ships the contract change and regenerated **Node + Java** clients together — never one without the other.
- [ ] Version dir `openapi/<service>/vX.Y.Z/` matches `info.version` in `openapi/<service>/openapi.yaml` (dir is `v` + semver).
- [ ] Regenerated output matches pinned generators (`scripts/gen-openapi-nodejs.sh`, `scripts/gen-openapi-java.sh`); local or CI `./scripts/validate.sh` is green (regen-diff + Java `mvn -B -DskipTests compile`).
- [ ] You are publishing an **allowlisted** service for npm/Maven: `routine-service`, `exercise-service`, or `portfolio-service` (not `example`, not `fitness-bff` by default).
- [ ] Target semver matches the current cut (**routine `1.2.0`**, **exercise `1.3.0`**, **portfolio `1.0.0`**) or a newer dir that supersedes it, using the **ADR 0002 / ADR 0003** Node/Java shapes for that service (legacy services from **≥ 1.2.0**; new services from **v1.0.0** — see below). Do not cut a “new” release by editing an already-shipped version dir.

## Language shapes (current target: routine 1.2.0, exercise 1.3.0, portfolio 1.0.0)

| Language | Package | Registry / channel | Shape to publish |
|----------|---------|--------------------|------------------|
| Node | `@experiencequality/<service>-client` | GitHub Packages (`npm.pkg.github.com`) | ADR 0002 `@hey-api/openapi-ts`: flat `operationId` helpers; **`package.json` `main` under `dist/`** (committed JS + `.d.ts`). Workflows build, then publish that tree. |
| Java | `com.experiencequality:<service>-client` | GitHub Packages (`maven.pkg.github.com/ExperienceQuality/xq-luthor`) | ADR 0003 `library=native` (HttpClient + Jackson 3); auth via `setRequestInterceptor` + `Supplier<String>` — not `setBearerToken`. |

Nothing goes to **npmjs** or **Maven Central**.

## Tag scheme

One tag → one package version (ecosystems independent):

| Ecosystem | Tag | Example |
|-----------|-----|---------|
| npm | `npm/<service>-client/<semver>` | `npm/routine-service-client/1.2.0` |
| Maven | `maven/<service>-client/<semver>` | `maven/routine-service-client/1.2.0` |

`<semver>` = contract version dir without the `v` prefix.

## Publish steps (after the contract+clients PR is on `master`)

Workflows: `.github/workflows/publish-npm.yml`, `.github/workflows/publish-maven.yml` (helpers: `scripts/resolve-client-publish.sh`, `scripts/check-client-package-version.sh`). Explicit only — never silent publish on every `master` push.

- [ ] Inventory: confirm the target version is **not** already on Packages (`gh api …/versions` or the workflow inventory step). If it exists, bump the contract and cut a new dir — do not overwrite.
- [ ] Dry-run: Actions → `publish-npm` / `publish-maven` → `service` + `version` + `dry_run=true`.
- [ ] Real publish: dispatch with `dry_run=false`, **or** push the matching `npm/…` / `maven/…` tags (tag pushes always publish for real).
- [ ] Verify install (token with `read:packages`):
  - npm: configure `@experiencequality:registry=https://npm.pkg.github.com` and install `@experiencequality/<service>-client@<semver>`.
  - Maven: repository `https://maven.pkg.github.com/ExperienceQuality/xq-luthor` with consumer settings id `github-xq-luthor`; depend on `com.experiencequality:<service>-client:<semver>`.

## Do not

- Mutate, regenerate, or delete a **published** version directory (`v1.0.0`, `v1.1.0`, …) in place — immutability ([contracts conventions](./contracts-conventions.md#versioning)).
- Release clients without the matching contract+regen PR on `master`.
- Publish or regenerate **Python** clients from this repo (removed; historical `py/…` release assets only).
- Publish **`xq-db-client` / `db-client`** from this repo (deprecated here; DB clients live in **xq-db**, GH #11).
- Publish TypeScript clients with the **pre–ADR 0002** openapi-fetch call shape as the current target — on **legacy services**, semver **≥ 1.2.0** ships hey-api compiled **`dist/`** (JS + `.d.ts`); **new services** ship hey-api from **v1.0.0**. Do not treat legacy **`1.1.0`** as the new target for routine/exercise.
- Regenerate or republish **`1.0.0` / `1.1.0` on legacy services** (Node with hey-api, or Java with `library=native`) — those dirs stay on the frozen generators (`scripts/openapi-codegen-legacy.mjs`).
- Publish `example` (template) or treat `fitness-bff` as routine current-target publish without an explicit decision (GH #17 / #18).
- Publish to public registries (npmjs / Maven Central).
