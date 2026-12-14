# ADR 0003: OpenAPI → java via openapi-generator `library=native`

Status: Accepted — approved by David Châu 2026-11-27 18:28 Asia/Saigon (GH issue #23 / #28).

Supersedes: ADR 0001, **OpenAPI → java** cell only (`library=okhttp-gson`), wherever modern codegen applies (see version cutoff).

## Context

ADR 0001 selected openapi-generator `java` with `library=okhttp-gson` (OkHttp + Gson, no Spring). That remains correct for immutable dirs under **legacy services** (`routine-service`, `exercise-service`, `fitness-bff`, `example`) with semver **&lt; 1.2.0**.

Elsewhere, consumers benefit from the JDK `HttpClient` + Jackson path (`library=native`): fewer third-party HTTP deps, Jackson 3 alignment, and auth via a request interceptor without Spring or custom templates. New services use native from **v1.0.0**; legacy services use it from **≥ 1.2.0**. Gate: `scripts/openapi-codegen-legacy.mjs` (same rule as ADR 0002 nodejs). The committed `v1.2.0/java` trees from the 1.2.0 cut still used okhttp-gson and were regenerated under this ADR (sibling issues under #23); those 1.2.0 Java artifacts were never published, so immutability is not violated.

## Decision

| Item | Choice |
|------|--------|
| Generator | openapi-generator **java** generator, **`library=native`** (JDK `HttpClient` + Jackson 3) |
| Generator version | **7.27.0** |
| Image pin | `ghcr.io/experiencequality/openapi-generator-cli@sha256:949efd0d5cf3c093ef169887b2ebe0879ee2e8074b6476264232ce4fd8ef46d0` |
| Jar sha256 | `db9c4b738727698748746144394cb7ee96512fe50166555baaeeca9311ee1dba` |
| Version cutoff | **Legacy services** (above) with semver **&lt; 1.2.0** → ADR 0001 okhttp-gson / **7.26.0**; otherwise → native. Gate: `scripts/openapi-codegen-legacy.mjs`. |
| Generator flags | `useJakartaEe`, `useJspecify`, `useJackson3`, `openApiNullable`, `hideGenerationTimestamp`, `dateLibrary=java8` |
| Target / CI JDK | Generated client targets **Java 17**; CI compiles with **JDK 21** |
| Auth | `setRequestInterceptor` + `Supplier<String>` bearer injection — **no Spring**, **no custom templates** |
| Dependencies | **No Spring** dependencies |
| Build trim | Non-Maven build files trimmed via `--openapi-generator-ignore-list` |
| Package coordinates | Unchanged: `com.experiencequality:<service>-client` on GitHub Packages |

Tool pins live in `scripts/gen-openapi-java.sh` (image digest + jar hash) once sibling epic issues land.

## Consequences

**Positive**

- Native HttpClient + Jackson 3 reduces OkHttp/Gson coupling for ≥ 1.2.0 consumers.
- Interceptor-based auth stays framework-agnostic (no Spring RestClient / WebClient lock-in).
- Older immutable version dirs stay on okhttp-gson / 7.26.0; validation gate unchanged for `v1.0.0` / `v1.1.0`.
- Cutoff matches ADR 0002 (`openapi-codegen-legacy.mjs` / nodejs hey-api gate).

**Negative**

- Two java output layouts coexist until old dirs are deprecated.
- Generator 7.27.0 + native templates churn regen diffs vs frozen okhttp-gson trees.
- Cutoff `1.2.0` is fixed here; never regenerate published `v1.0.0` / `v1.1.0` java with the native toolchain.

## Alternatives considered

- **Amend ADR 0001 in place** — rejected (issue #23 / #28); supersession via this ADR only.
- **Keep okhttp-gson for ≥ 1.2.0** — rejected; ADR 0001 already noted `native` as the attractive zero-HTTP-dep option; approved path for new minors is native.
- **Spring RestClient / spring-http-interface** — rejected; couples shared hub clients to Spring.
- **Kiota** — rejected; new toolchain and ecosystem for this hub without clear gain over pinned openapi-generator native.
- **Regenerate `v1.0.0` / `v1.1.0` java with native** — rejected; violates immutability and released-client expectations.
- **Custom templates for auth** — rejected; request interceptor covers bearer injection without template forks.
