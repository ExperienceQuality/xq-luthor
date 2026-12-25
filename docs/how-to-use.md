# How to use OpenAPI clients

Task-oriented guide for service teams consuming **routine-service** (**`1.2.0`**), **exercise-service** (**`1.3.0`**), and **portfolio-service** (**`1.0.0`**) clients — the [current targets](./contracts-conventions.md#current-target). Install from GitHub Packages (npm / Maven), not from paths in this repo.

**On this page:** [Node.js](#nodejs-adr-0002) · [Java](#java-adr-0003-librarynative) · [Python (portfolio)](#python-portfolio-service-adr-0004)

For tag scheme, publish procedures, and full registry snippets, see [contracts-conventions.md](./contracts-conventions.md) ([Distribution](./contracts-conventions.md#distribution), [Consuming clients](./contracts-conventions.md#consuming-clients)). For semver rules when we ship a new contract dir, see [Versioning](./contracts-conventions.md#versioning).

**Do not** start new work on `example-client` or superseded artifacts (including exercise-service **`1.2.0`** Java `DefaultApi`; use **`1.3.0`** `ExerciseLogsApi`).

## Versioning for consumers

| You depend on | Meaning for you |
|---------------|-----------------|
| **routine `1.2.0` / exercise `1.3.0` / portfolio `1.0.0`** (current) | ADR 0002 Node flat helpers + ADR 0003 Java `library=native`. Routine/exercise: multi-user JWT, cursor pagination. Exercise `1.3.0` adds OpenAPI tags (`ExerciseLogsApi`); HTTP matches `1.2.0`. Portfolio `1.0.0` ships hey-api + native from first version (not legacy **&lt; 1.2.0** generators). |
| **Minor** bump (e.g. 1.2.0 → 1.3.0) | Same major: wire-compatible HTTP and/or non-breaking client layout changes. Bump the dependency version for that service. |
| **Major** bump (e.g. 1.x → 2.0.0) | Breaking HTTP or breaking **client** shape (renamed `operationId`, generator switch, required auth on formerly public routes). Plan a coordinated upgrade. |

Details and examples: [contracts-conventions.md — Versioning](./contracts-conventions.md#versioning).

**Python:** **`portfolio-service` `1.0.0` only** ([ADR 0004](./adr/0004-openapi-python-client.md)) — GitHub Release wheel `xq-portfolio-service-client-v1.0.0`. Other services have no Python client here. Legacy **`py/…`** release wheels stay immutable.

## Node.js (ADR 0002)

Packages: `@experiencequality/routine-service-client@1.2.0`, `@experiencequality/exercise-service-client@1.3.0`, and `@experiencequality/portfolio-service-client@1.0.0` on `npm.pkg.github.com`. Requires **Node ≥ 24**. Token with `read:packages` (see [Node.js (npm)](./contracts-conventions.md#nodejs-npm)).

### Install

`.npmrc` in your app:

```ini
@experiencequality:registry=https://npm.pkg.github.com
//npm.pkg.github.com/:_authToken=${GITHUB_TOKEN}
```

```bash
npm install @experiencequality/routine-service-client@1.2.0
npm install @experiencequality/exercise-service-client@1.3.0
npm install @experiencequality/portfolio-service-client@1.0.0
```

### Base URL and bearer auth

Generated clients export flat `operationId` functions (e.g. `listRoutines`, `getExerciseLog`). Each accepts an optional second argument for `baseUrl`, `auth`, and other fetch options. Reuse one object for every call to a given service:

```ts
import {
  getRoutine,
  listRoutines,
  type Problem,
} from "@experiencequality/routine-service-client";
import {
  getExerciseLog,
  listExerciseLogs,
  type Problem as ExerciseProblem,
} from "@experiencequality/exercise-service-client";

const routineClient = {
  baseUrl: process.env.XQ_ROUTINE_BASE_URL!,
  auth: () => process.env.XQ_JWT!,
};

const exerciseClient = {
  baseUrl: process.env.XQ_EXERCISE_BASE_URL!,
  auth: () => process.env.XQ_JWT!,
};
```

`auth` is a callback so you can read a per-request JWT from context. The client adds the `Bearer` prefix ([ADR 0002](./adr/0002-openapi-nodejs-hey-api.md)).

### First call — routine-service

List routines, then fetch one by id (`routineId` is the path parameter name; list items use field `id`):

```ts
const { data: page, error: listError, response: listResponse } =
  await listRoutines({ limit: 20 }, routineClient);

if (listError) {
  const problem = listError as Problem;
  throw new Error(`${listResponse.status}: ${problem.title} (${problem.code})`);
}

const routineId = page?.items?.[0]?.id;
if (!routineId) {
  return;
}

const { data: routine, error } = await getRoutine({ routineId }, routineClient);
if (error) {
  const problem = error as Problem;
  throw new Error(`getRoutine failed: ${problem.code}`);
}

console.log(routine?.name);
```

### First call — exercise-service

List exercise logs for the authenticated user:

```ts
const { data: logPage, error } = await listExerciseLogs(
  { limit: 20, sort: "loggedAt" },
  exerciseClient,
);

if (error) {
  const problem = error as ExerciseProblem;
  throw new Error(`listExerciseLogs failed: ${problem.code}`);
}

console.log(logPage?.items?.length ?? 0);
```

Optional: fetch one log by id:

```ts
const exerciseLogId = logPage?.items?.[0]?.id;
if (exerciseLogId != null) {
  const { data: log } = await getExerciseLog({ exerciseLogId }, exerciseClient);
  console.log(log?.exerciseName);
}
```

### First call — portfolio-service

```ts
import {
  getPortfolioSummary,
  type Problem as PortfolioProblem,
} from "@experiencequality/portfolio-service-client";

const portfolioClient = {
  baseUrl: process.env.XQ_PORTFOLIO_BASE_URL!,
  auth: () => process.env.XQ_JWT!,
};

const { data: summary, error } = await getPortfolioSummary(
  { currency: "USD" },
  portfolioClient,
);
// Omit `currency` or pass `{}` for the API default (VND).

if (error) {
  const problem = error as PortfolioProblem;
  throw new Error(`getPortfolioSummary failed: ${problem.code}`);
}

console.log(summary?.totalValue);
```

### Errors and typed responses

- Default: operations return `{ data, error, response, request }` (`throwOnError` false). Success types live under exported types such as `Routine`, `RoutinePage`, `ExerciseLog`, `Problem`.
- Pass `throwOnError: true` in the client options object to throw on non-2xx instead of filling `error`.
- Problem JSON bodies map to the exported `Problem` type (`code`, `title`, `status`, `detail`, optional `violations`). Exercise `createExerciseLog` can return **409** (duplicate log); handle that status in your domain layer.

Install and CI token notes: [contracts-conventions.md — Node.js](./contracts-conventions.md#nodejs-npm) and [GitHub Actions example](./contracts-conventions.md#github-actions-example).

## Java (ADR 0003, `library=native`)

Maven artifacts `com.experiencequality:routine-service-client:1.2.0`, `com.experiencequality:exercise-service-client:1.3.0`, and `com.experiencequality:portfolio-service-client:1.0.0` from `maven.pkg.github.com`. Requires **Java 17+** (client POM compiles with 17). Classic PAT with `read:packages` for local install; consumer GitHub Actions use `GITHUB_TOKEN` with `packages: read` ([Consuming clients](./contracts-conventions.md#consuming-clients)). Gradle: [Java (Gradle)](./contracts-conventions.md#java-gradle-kotlin-dsl).

### Install

`pom.xml` — repository id **`github-xq-luthor`** must match `settings.xml` below:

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
  <dependency>
    <groupId>com.experiencequality</groupId>
    <artifactId>exercise-service-client</artifactId>
    <version>1.3.0</version>
  </dependency>
  <dependency>
    <groupId>com.experiencequality</groupId>
    <artifactId>portfolio-service-client</artifactId>
    <version>1.0.0</version>
  </dependency>
</dependencies>
```

`~/.m2/settings.xml` (or CI via `actions/setup-java` `server-id: github-xq-luthor` — [GitHub Actions example](./contracts-conventions.md#github-actions-example)):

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

Then resolve dependencies (`mvn -B dependency:resolve` or your usual build).

### Base URL and bearer auth

Native clients do **not** have `setBearerToken`. Use `ApiClient.setRequestInterceptor` with a `Supplier<String>` before constructing API classes. Set the service base URL on the same `ApiClient` with `updateBaseUri` (parses scheme, host, port, and path — not `setBasePath`, which only sets the path segment):

```java
import com.experiencequality.routineservice.api.RoutinesApi;
import com.experiencequality.routineservice.invoker.ApiClient;
import com.experiencequality.routineservice.invoker.ApiException;
import com.experiencequality.routineservice.model.Routine;
import com.experiencequality.routineservice.model.RoutinePage;

import java.util.UUID;
import java.util.function.Supplier;

Supplier<String> token = () -> System.getenv("XQ_JWT");

ApiClient routineHttp = new ApiClient();
routineHttp.updateBaseUri(System.getenv("XQ_ROUTINE_BASE_URL"));
routineHttp.setRequestInterceptor(builder -> {
  String value = token.get();
  if (value != null && !value.isBlank()) {
    builder.header("Authorization", "Bearer " + value);
  }
});

RoutinesApi routines = new RoutinesApi(routineHttp);
```

Interceptor and coexistence rules: [Java auth (ADR 0003 `library=native`)](./contracts-conventions.md#java-auth-adr-0003-native).

### First call — routine-service

```java
try {
  RoutinePage page = routines.listRoutines(20, null, false);
  if (page.getItems() == null || page.getItems().isEmpty()) {
    return;
  }
  UUID routineId = page.getItems().get(0).getId();
  Routine routine = routines.getRoutine(routineId);
  System.out.println(routine.getName());
} catch (ApiException e) {
  System.err.println(e.getCode() + " " + e.getResponseBody());
}
```

### First call — exercise-service

Use a **separate** `ApiClient` (different base URL and package namespace). Only one version of each service artifact may sit on the classpath.

Operations are on **`ExerciseLogsApi`** (OpenAPI tag `Exercise logs` at **`1.3.0`**). **`1.2.0`** generated **`DefaultApi`** instead because those operations had no tags — do not start new work on **`1.2.0`**.

```java
import com.experiencequality.exerciseservice.api.ExerciseLogsApi;
import com.experiencequality.exerciseservice.invoker.ApiClient;
import com.experiencequality.exerciseservice.invoker.ApiException;
import com.experiencequality.exerciseservice.model.ExerciseLogPage;

ApiClient exerciseHttp = new ApiClient();
exerciseHttp.updateBaseUri(System.getenv("XQ_EXERCISE_BASE_URL"));
exerciseHttp.setRequestInterceptor(builder -> {
  String value = token.get();
  if (value != null && !value.isBlank()) {
    builder.header("Authorization", "Bearer " + value);
  }
});

ExerciseLogsApi exercise = new ExerciseLogsApi(exerciseHttp);

try {
  ExerciseLogPage page =
      exercise.listExerciseLogs(null, null, "loggedAt", 20, null);
  System.out.println(page.getItems() != null ? page.getItems().size() : 0);
} catch (ApiException e) {
  if (e.getCode() == 401) {
    // JWT missing or expired — refresh credentials and retry (update your Supplier).
  }
  throw e;
}
```

### First call — portfolio-service

Use another `ApiClient` (separate base URL and package namespace).

```java
import com.experiencequality.portfolioservice.api.PortfolioApi;
import com.experiencequality.portfolioservice.invoker.ApiClient;
import com.experiencequality.portfolioservice.invoker.ApiException;
import com.experiencequality.portfolioservice.model.PortfolioSummary;

ApiClient portfolioHttp = new ApiClient();
portfolioHttp.updateBaseUri(System.getenv("XQ_PORTFOLIO_BASE_URL"));
portfolioHttp.setRequestInterceptor(builder -> {
  String value = token.get();
  if (value != null && !value.isBlank()) {
    builder.header("Authorization", "Bearer " + value);
  }
});

PortfolioApi portfolio = new PortfolioApi(portfolioHttp);

try {
  // Pass null for currency to use the API default (VND), or e.g. "USD".
  PortfolioSummary summary = portfolio.getPortfolioSummary("USD");
  System.out.println(summary.getTotalValue());
} catch (ApiException e) {
  System.err.println(e.getCode() + " " + e.getResponseBody());
}
```

### Errors

`ApiException` carries `getCode()`, `getResponseBody()`, and `getResponseHeaders()`. Map JSON bodies to `com.experiencequality.<service>.model.Problem` with your preferred JSON mapper when you need `code` / `violations`.

Frozen **`1.0.0` / `1.1.0` on legacy services** (`routine-service`, `exercise-service`, `fitness-bff`, `example`) still use okhttp-gson `setBearerToken`; do not use that on ADR 0003 native clients (**routine `1.2.0`**, **exercise `1.3.0`**, **portfolio `1.0.0`**).

## Python (portfolio-service, ADR 0004)

Package **`xq-portfolio-service-client@1.0.0`** (`import xq_portfolio_service_client`). Requires **Python ≥ 3.11** (CI uses 3.13). HTTP runtime is **`httpx2`** — import transports and timeouts from `httpx2`, not `httpx`.

### Install

```bash
uv pip install "https://github.com/ExperienceQuality/xq-luthor/releases/download/xq-portfolio-service-client-v1.0.0/xq_portfolio_service_client-1.0.0-py3-none-any.whl"
```

If this repo is private, download the wheel with `gh release download xq-portfolio-service-client-v1.0.0` and install the local file.

### Sync client

```python
import os
from decimal import Decimal

from xq_portfolio_service_client import AuthenticatedClient
from xq_portfolio_service_client.api.portfolio import get_portfolio_summary
from xq_portfolio_service_client.types import UNSET

client = AuthenticatedClient(
    base_url="https://portfolio.example",
    token=os.environ["XQ_JWT"],  # `prefix` defaults to Bearer
)

with client as client:
    # Omit currency kwarg to send schema default ?currency=VND
    summary = get_portfolio_summary.sync(client=client)
    if summary is None:
        raise RuntimeError("unexpected empty response")
    units = Decimal(summary.assets[0].units)  # DecimalString fields are str on the wire
```

### Async client

```python
from xq_portfolio_service_client import AuthenticatedClient
from xq_portfolio_service_client.api.portfolio import get_portfolio_summary

client = AuthenticatedClient(base_url="https://portfolio.example", token="…")

async with client as client:
    summary = await get_portfolio_summary.asyncio(client=client, currency=UNSET)
```

Health probes (`GET /livez`, `GET /readyz`) use `xq_portfolio_service_client.api.health.liveness` and `.readiness` with a plain `Client` (no auth). Problem JSON (`application/problem+json`) maps to `xq_portfolio_service_client.models.Problem`.

Optional — fetch one log by id:

```java
Long exerciseLogId = 12345L; // id from listExerciseLogs, your DB, or a route param
exercise.getExerciseLog(exerciseLogId);
```

You may use **routine-service**, **exercise-service**, and **portfolio-service** clients together, but only **one version of each** artifact on the classpath ([coexistence](./contracts-conventions.md#java-auth-adr-0003-native)).