# ADR 0004: OpenAPI → python via openapi-python-client (portfolio-service)

Status: Accepted — approved by David Châu (25 Dec 2026).

Date: 2026-12-25

Approved by: David Châu (25 Dec 2026)

Supersedes: ADR 0001, **OpenAPI → python** cell for **`portfolio-service` ≥ 1.0.0** only.

Related: [ADR 0001](./0001-codegen-tools.md) (historical python cell), [ADR 0002](./0002-openapi-nodejs-hey-api.md), [ADR 0003](./0003-openapi-java-native.md), `docs/contracts-conventions.md` (Distribution).

Repo state cited: `ExperienceQuality/xq-luthor` `master` @ `9e47d17e934e0ccfbae57e7a74c6b5d3329c5a6e`; contract `openapi/portfolio-service/openapi.yaml` (`info.version` **1.0.0**).

## Context

On 2026-12-14, [PR #53](https://github.com/ExperienceQuality/xq-luthor/pull/53) removed committed Python clients and Python codegen from this hub; Node.js and Java clients stayed. Historical **`py/…`** GitHub Release wheels remain immutable.

On 2026-12-25, David reversed that removal for **`portfolio-service` ≥ 1.0.0** only: Python consumers need a generated, typed HTTP client with **sync and async** calls, published as **wheel + sdist on GitHub Releases** (not GitHub Packages — Python has no org registry slot here). Node and Java publishing for **routine-service**, **exercise-service**, and **portfolio-service** are unchanged.

The live contract is `openapi/portfolio-service/openapi.yaml` (**1.0.0**): JWT bearer on portfolio routes, unauthenticated `/livez` and `/readyz`, `operationId`s `liveness`, `readiness`, and `getPortfolioSummary`, `DecimalString` / `PositiveDecimalString` as decimal text, `ExchangeRate.from` as a JSON `"from"` property, RFC 7807 `Problem` on errors, and default query `currency=VND` on the summary endpoint.

XQ Luthor - Solution Architect evaluated generators against this contract on **CPython 3.13.5** with **`uv` 0.13.8** before issues were filed. David approved Option A and the packaging decisions below on 2026-12-25.

## Decision drivers

1. **Typed client with methods** — consumers need generated `sync` / `asyncio` call sites per operation, not models-only codegen plus hand-written transport.
2. **Deterministic regen** — same `openapi.yaml` + pinned generator ⇒ byte-identical committed output (Task 8 / `scripts/validate.sh`).
3. **Portfolio-only scope** — restore Python for one current target service; do not regenerate Python for **routine-service**, **exercise-service**, **fitness-bff**, or **example**.
4. **GitHub Releases distribution** — explicit manual publish via org reusable workflow `ExperienceQuality/.github/.github/workflows/python-publish.yml` with `{tag-prefix}v{version}` tags; never cut new **`py/…`** tags.
5. **Modern httpx stack** — generator **0.30.0** emits **`httpx2`** (not legacy `httpx`); custom transports and timeouts import from `httpx2`.
6. **Immutability** — adding `openapi/portfolio-service/v1.0.0/python/` beside existing committed Node/Java trees must not regenerate those sibling dirs.

## Options considered

Options A, B, and C were run live against `openapi/portfolio-service/openapi.yaml` on 2026-12-25. Option D was evaluated from generator docs and a trial run; it was not selected.

### Option A: `openapi-python-client==0.30.0` with `--meta uv` (**chosen**)

- **Generator pin:** `openapi-python-client==0.30.0` via `uv tool run` (`scripts/gen-openapi-python.sh`, `pipeline/python/requirements-pins.txt`).
- **Runtime deps emitted:** `httpx2>=2.13.1,<3` and `attrs>=22.2.0`; `py.typed` present.
- **Live verification (portfolio-service 1.0.0):**
  - `Client` (unauthenticated) and `AuthenticatedClient` (bearer); each operation exposes `sync`, `sync_detailed`, `asyncio`, and `asyncio_detailed`.
  - `DecimalString` / `PositiveDecimalString` map to **`str`** (wrap with `decimal.Decimal` for arithmetic).
  - `ExchangeRate.from` → Python attribute **`from_`**; JSON `"from"` preserved on serialize.
  - `asOf` → timezone-aware `datetime`.
  - `asset.id` → `uuid.UUID`.
  - Two generator runs are **byte-identical** after dropping `.ruff_cache`; `ruff check` and **`mypy --strict`** are clean on the emitted package.

**Pros:** Purpose-built OpenAPI client generator; self-contained `pyproject.toml` per service version; sync + async; small hand-authored glue (script + validate gate).

**Cons:** Generator upgrades can churn regen diffs; `httpx2` naming differs from older `httpx` wheels consumers may remember.

### Option B: `openapi-python-client==0.29.1` with `--meta uv` (Rejected)

- Same toolchain as pre–PR #53 history but pins **`httpx>=0.23.1,<0.29.0`**, not **`httpx2`**.
- **Rejected:** David approved **0.30.0** + **httpx2** for new portfolio releases; 0.29.1 matches removed historical output, not the target stack.

### Option C: `datamodel-code-generator==0.116.0` + hand-written httpx wrapper (Rejected)

- Emits **models only**; every service would need maintained transport/auth code.
- **Rejected:** Violates generated-only convention under `openapi/…/python/` (ADR 0001 rationale).

### Option D: `openapi-generator` **7.28.0** `python` generator (Rejected)

- Verbose, dated Python style; JVM dependency in an otherwise uv-first Python cell; larger diffs.
- **Rejected:** Same reasons as ADR 0001; `openapi-python-client` quality wins for this hub.

## Decision

| Item | Choice |
|------|--------|
| Generator | **`openapi-python-client==0.30.0`** (`uv tool run`, `--meta uv`) |
| Scope gate | **`portfolio-service` only**, semver **≥ 1.0.0** (`scripts/openapi-codegen-python.mjs`) |
| Output path | `openapi/portfolio-service/v1.0.0/python/` (committed, like Node/Java) |
| Distribution name | **`xq-portfolio-service-client`** (`project_name_override`) |
| Import package | **`xq_portfolio_service_client`** (`package_name_override`) |
| Package version | **`1.0.0`** (matches `info.version`) |
| Python floor | **`requires-python = ">=3.11"`** in package metadata |
| CI Python | **3.13** (matches `.python-version`) |
| Runtime deps | `httpx2>=2.13.1,<3`, `attrs>=22.2.0` |
| Hosting | GitHub Releases via `ExperienceQuality/.github/.github/workflows/python-publish.yml@v2` |
| Tag prefix | **`xq-portfolio-service-client-`** → first release **`xq-portfolio-service-client-v1.0.0` |
| Historical tags | **`py/<pkg>/<semver>`** wheels stay immutable; do not move or recreate |

Tool pins live in `pipeline/python/requirements-pins.txt` and `scripts/gen-openapi-python.sh`.

## Decisions (David Châu, 25 Dec 2026)

1. **Package and release tag:** Distribution **`xq-portfolio-service-client`**, module **`xq_portfolio_service_client`**, first version **`1.0.0`**, tag prefix **`xq-portfolio-service-client-`** → release tag **`xq-portfolio-service-client-v1.0.0`**. Historical immutable **`py/<pkg>/<semver>`** tags and releases stay untouched.
2. **Python version floor:** **`requires-python = ">=3.11"`** in package metadata; CI validates and builds on Python **`3.13`** (matching `.python-version`).
3. **Org publish workflow prerequisite:** `ExperienceQuality/.github` **`python-publish.yml`** must be callable at **`@v2`** and must parse `pyproject.toml` on Python 3.11+. On `main` (`c81246d5`) the workflow exists, but tag **`v2`** (`aff99dc`) does not include it; and line **64** uses `tomllib.loads(Path("pyproject.toml").read_bytes())`, which raises **`TypeError`** (needs `.read_text(encoding="utf-8")` or `tomllib.load(...)`). **No change to `ExperienceQuality/.github` from xq-luthor**; publish work in this repo waits for org fix (`v2` moved or **`v2.1.0`** tagged).
4. **Other services:** **`routine-service`**, **`exercise-service`**, **`fitness-bff`**, and **`example`** stay **Node.js + Java** only unless a future Python consumer needs them.

## Consequences

**Positive**

- Portfolio Python consumers install a versioned wheel from GitHub Releases without cloning this repo.
- Committed generated output keeps PR review and regen-diff gates aligned with Node/Java.
- **`httpx2`** + strict typing (`mypy --strict`) catches contract drift early.

**Negative**

- Two Python distribution stories coexist: historical **`py/…`** wheels vs new **`xq-portfolio-service-client-v*`** tags.
- Only portfolio ships Python; cross-service Python monolith consumers must mix this wheel with other install paths for other APIs.
- Publish pipeline depends on org reusable workflow tag and `tomllib` fix outside this repository.

**Risks**

- Regenerating **Node/Java** trees while adding Python — gate must call **only** `gen-openapi-python.sh` for opted-in services.
- Consumers importing **`httpx`** instead of **`httpx2`** for custom transports — document in consumer guides (#59).
- **`DecimalString` as `str`** — consumers must wrap with **`Decimal(...)`** for precision math.

## Alternatives considered (whole-approach)

- **Keep Python removed** — rejected; portfolio consumer needs approved 2026-12-25.
- **Git-only `uv` install without Releases** — rejected; David chose GitHub Releases + org `python-publish.yml`.
- **Regenerate Python for all services** — rejected; scope limited to **portfolio-service ≥ 1.0.0**.