# Client release checklist

Repeatable steps to ship OpenAPI clients from **xq-luthor**. Prefer the [current target](./contracts-conventions.md#current-target) (`routine-service` / `exercise-service` **1.2.0**). Detailed install and registry notes: [Distribution](./contracts-conventions.md#distribution) / [Consuming clients](./contracts-conventions.md#consuming-clients).

Related: ADR 0002 (Node hey-api), ADR 0003 (Java native), publish workflows from GH #15.

## Before you cut a release

- [ ] **One PR** ships the contract change and all regenerated clients (`nodejs` / `python` / `java`) together — never one without the other.
- [ ] Version dir `openapi/<service>/vX.Y.Z/` matches `info.version` in `openapi/<service>/openapi.yaml` (dir is `v` + semver).
- [ ] Regenerated output matches pinned generators (`scripts/gen-openapi-*.sh`); local or CI `./scripts/validate.sh` is green (regen-diff + Java `mvn -B -DskipTests compile`).
- [ ] You are publishing an **allowlisted** service for npm/Maven: `routine-service` or `exercise-service` only (not `example`, not `fitness-bff` by default).
- [ ] Target semver is **≥ 1.2.0** for the new Node/Java shapes (see below). Do not cut a “new” release by editing an already-shipped version dir.

## Language shapes (current target ≥ 1.2.0)

| Language | Package | Registry / channel | Shape to publish |
|----------|---------|--------------------|------------------|
| Node | `@experiencequality/<service>-client` | GitHub Packages (`npm.pkg.github.com`) | ADR 0002 `@hey-api/openapi-ts`: flat `operationId` helpers; **`package.json` `main` under `dist/`** (committed JS + `.d.ts`). Workflows build, then publish that tree. |
| Java | `com.experiencequality:<service>-client` | GitHub Packages (`maven.pkg.github.com/ExperienceQuality/xq-luthor`) | ADR 0003 `library=native` (HttpClient + Jackson 3); auth via `setRequestInterceptor` + `Supplier<String>` — not `setBearerToken`. |
| Python | `xq-<service>-client` (see `pyproject.toml` `name`) | GitHub Release assets on tag `py/<pkg>/<semver>` | Wheel + sdist from `uv build` (no PyPI / no GitHub Packages Python endpoint). |

Nothing goes to **npmjs** or **Maven Central**.

## Tag scheme

One tag → one package version (ecosystems independent):

| Ecosystem | Tag | Example |
|-----------|-----|---------|
| Python | `py/<pyproject-name>/<semver>` | `py/xq-routine-service-client/1.2.0` |
| npm | `npm/<service>-client/<semver>` | `npm/routine-service-client/1.2.0` |
| Maven | `maven/<service>-client/<semver>` | `maven/routine-service-client/1.2.0` |

`<semver>` = contract version dir without the `v` prefix.

## Publish steps (after the contract+clients PR is on `master`)

### npm / Maven (GitHub Packages)

Workflows: `.github/workflows/publish-npm.yml`, `.github/workflows/publish-maven.yml` (helpers: `scripts/resolve-client-publish.sh`, `scripts/check-client-package-version.sh`). Explicit only — never silent publish on every `master` push.

- [ ] Inventory: confirm the target version is **not** already on Packages (`gh api …/versions` or the workflow inventory step). If it exists, bump the contract and cut a new dir — do not overwrite.
- [ ] Dry-run: Actions → `publish-npm` / `publish-maven` → `service` + `version` + `dry_run=true`.
- [ ] Real publish: dispatch with `dry_run=false`, **or** push the matching `npm/…` / `maven/…` tags (tag pushes always publish for real).
- [ ] Verify install (token with `read:packages`):
  - npm: configure `@experiencequality:registry=https://npm.pkg.github.com` and install `@experiencequality/<service>-client@<semver>`.
  - Maven: repository `https://maven.pkg.github.com/ExperienceQuality/xq-luthor` with consumer settings id `github-xq-luthor`; depend on `com.experiencequality:<service>-client:<semver>`.

### Python (GitHub Releases)

- [ ] Tag `py/<package-name>/<semver>` and push it.
- [ ] `uv build --out-dir <dist-dir> <package-dir>`
- [ ] `gh release create <tag> <dist-dir>/* --title "<package-name> <semver>" --generate-notes`
- [ ] Verify: `uv pip install '<release-asset-wheel-url>'` in a scratch venv.

## Do not

- Mutate, regenerate, or delete a **published** version directory (`v1.0.0`, `v1.1.0`, …) in place — immutability ([contracts conventions](./contracts-conventions.md#versioning)).
- Release clients without the matching contract+regen PR on `master`.
- Publish **`xq-db-client` / `db-client`** from this repo (deprecated here; DB clients live in **xq-db**, GH #11).
- Publish TypeScript clients with the **pre–ADR 0002** openapi-fetch call shape as the current target — for ≥ **1.2.0** ship hey-api compiled **`dist/`** (JS + `.d.ts`). ADR 0002 / #10 already landed; do not treat 1.1.0 as the new target.
- Regenerate or republish **`1.0.0` / `1.1.0` Node** clients with the hey-api toolchain (or **`1.0.0` / `1.1.0` Java** with `library=native`) — those dirs stay on the frozen generators.
- Publish `example` (template) or treat `fitness-bff` as routine current-target publish without an explicit decision (GH #17 / #18).
- Publish to public registries (npmjs / Maven Central).
