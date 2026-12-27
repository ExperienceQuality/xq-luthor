#!/bin/sh
# validate.sh -- contract validation gate (Task 8). Single entrypoint for CI
# and local runs; exits non-zero on any failure.
#
# Check 1 -- contract lint:
#   * every openapi/<service>/openapi.yaml is a valid OpenAPI 3.x spec
#     (pinned validator: openapi-spec-validator==0.7.2 via `uv tool run`;
#     pin: SPEC_VALIDATOR_VERSION below)
#   * <service> dir name is lowercase kebab-case
#   * info.version has a matching v<info.version>/ dir containing
#     {nodejs,java}/ subdirectories (and {python}/ when opted in — ADR 0004)
#
# Check 2 -- legacy codegen gate (issue #49):
#   * scripts/check-openapi-codegen-legacy.sh asserts openapi-codegen-legacy.mjs
#
# Check 3 -- OpenAPI breaking-change gate (issue #16):
#   * scripts/check-openapi-breaking.sh compares each current contract to the
#     previously published version (largest v* < info.version) and fails on
#     breaking deltas unless MAJOR was bumped; also guards generator/call-shape
#     immutability on published version dirs.
#
# Check 4 -- regeneration-diff:
#   * re-run all gen-openapi-*.sh pipelines against the current contracts
#     (the v<info.version> dir of each service)
#   * `git diff --exit-code -- openapi/` must be empty and
#     `git status --porcelain` must show no untracked files under openapi/.
#     Any diff or untracked file = committed output drifted from the contract.
#
# Check 5 -- portfolio Python client (issue #58 / ADR 0004):
#   * ruff, mypy --strict, uv build, mock-transport smoke (portfolio-service only)
#
# Check 6 -- Java client compile (issue #26 / ADR 0003):
#   * for each current openapi/<service>/v<info.version>/java tree discovered
#     in check 1, run `mvn -B -DskipTests compile` (JDK 21 in CI)
#   * fails on any compile error; does not patch pom compiler target
#
# Usage: scripts/validate.sh
set -eu

SPEC_VALIDATOR_VERSION="0.7.2"

die() { echo "error: $*" >&2; exit 1; }
say() { echo "==> $*" >&2; }

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(dirname "$SCRIPT_DIR")
cd "$ROOT"

command -v uv >/dev/null 2>&1 || die "uv not found on PATH"
command -v git >/dev/null 2>&1 || die "git not found on PATH"

# --- Check 1: OpenAPI contract lint ------------------------------------------
say "linting OpenAPI contracts"

# service<tab>version pairs to regenerate in check 2.
PAIRS_FILE=$(mktemp "${TMPDIR:-/tmp}/xq-validate.XXXXXX")
trap 'rm -f "$PAIRS_FILE"' EXIT
trap 'exit 1' INT TERM

for SPEC in openapi/*/openapi.yaml; do
    [ -f "$SPEC" ] || die "no contracts found matching openapi/*/openapi.yaml"
    SERVICE_DIR=$(dirname "$SPEC")
    SERVICE=${SERVICE_DIR#openapi/}

    case "$SERVICE" in
        *[!a-z0-9-]*|*--*|''|-*|*-)
            die "service directory '$SERVICE' is not lowercase kebab-case (docs/contracts-conventions.md)" ;;
    esac

    say "validating $SPEC"
    uv tool run --from "openapi-spec-validator==$SPEC_VALIDATOR_VERSION" \
        openapi-spec-validator --schema detect "$SPEC" \
        || die "OpenAPI validation failed: $SPEC"

    INFO_VERSION=$(awk '
        /^info:/ { in_info=1; next }
        in_info && /^[^[:space:]]/ { in_info=0 }
        in_info && /^[[:space:]]+version:[[:space:]]*/ { sub(/^[[:space:]]*version:[[:space:]]*/, ""); gsub(/["'"'"'[:space:]]/, ""); print; exit }
    ' "$SPEC")
    [ -n "$INFO_VERSION" ] || die "could not read info.version from $SPEC"

    VERSION_DIR="$SERVICE_DIR/v$INFO_VERSION"
    [ -d "$VERSION_DIR" ] \
        || die "info.version $INFO_VERSION in $SPEC has no matching dir $VERSION_DIR"
    for lang in nodejs java; do
        [ -d "$VERSION_DIR/$lang" ] \
            || die "missing generated dir $VERSION_DIR/$lang"
    done
    if node "$SCRIPT_DIR/openapi-codegen-python.mjs" "$SERVICE" "$INFO_VERSION"; then
        [ -d "$VERSION_DIR/python" ] \
            || die "missing generated dir $VERSION_DIR/python (Python opted in)"
    fi

    printf '%s\t%s\n' "$SERVICE" "v$INFO_VERSION" >> "$PAIRS_FILE"
done

# --- Check 2: legacy codegen gate matrix -------------------------------------
say "checking openapi-codegen-legacy gate matrix"
"$SCRIPT_DIR/check-openapi-codegen-legacy.sh"

# --- Check 3: OpenAPI breaking-change gate -----------------------------------
say "checking OpenAPI breaking changes"
"$SCRIPT_DIR/check-openapi-breaking.sh"

# --- Check 4: regeneration-diff ----------------------------------------------
say "regenerating clients (regen-diff check)"

while IFS="$(printf '\t')" read -r SERVICE VERSION; do
    [ -n "$SERVICE" ] || continue
    ./scripts/gen-openapi-nodejs.sh --service "$SERVICE" --version "$VERSION"
    if node "$SCRIPT_DIR/openapi-codegen-python.mjs" "$SERVICE" "${VERSION#v}"; then
        ./scripts/gen-openapi-python.sh --service "$SERVICE" --version "$VERSION" --force
    fi
    ./scripts/gen-openapi-java.sh --service "$SERVICE" --version "$VERSION"
done < "$PAIRS_FILE"

say "checking for committed/generated drift"
DIFF_FILE=$(mktemp "${TMPDIR:-/tmp}/xq-validate-diff.XXXXXX")
STATUS=0
git diff --exit-code -- openapi/ > "$DIFF_FILE" || STATUS=$?
if [ "$STATUS" -ne 0 ]; then
    cat "$DIFF_FILE" >&2
    rm -f "$DIFF_FILE"
    die "generated output drifted from contracts; re-run the gen-openapi-*.sh pipelines and commit the result (diff above)"
fi
rm -f "$DIFF_FILE"

UNTRACKED=$(git status --porcelain -- openapi/ | grep '^??' || true)
if [ -n "$UNTRACKED" ]; then
    printf '%s\n' "$UNTRACKED" >&2
    die "untracked files under openapi/; commit regenerated output or remove strays"
fi

# --- Check 5: portfolio Python client ----------------------------------------
say "checking portfolio-service Python client (ruff, mypy, build, smoke)"

PYTHON_DIR=""
while IFS="$(printf '\t')" read -r SERVICE VERSION; do
    [ -n "$SERVICE" ] || continue
    if node "$SCRIPT_DIR/openapi-codegen-python.mjs" "$SERVICE" "${VERSION#v}"; then
        PYTHON_DIR="openapi/$SERVICE/$VERSION/python"
        break
    fi
done < "$PAIRS_FILE"

if [ -n "$PYTHON_DIR" ]; then
    [ -f "$PYTHON_DIR/pyproject.toml" ] || die "missing $PYTHON_DIR/pyproject.toml"
    say "uv sync (workspace + dev tools for portfolio Python checks)"
    uv sync --all-packages --group dev
    say "ruff check $PYTHON_DIR"
    (cd "$PYTHON_DIR" && uv run --project "$ROOT" ruff check .) || die "ruff check failed: $PYTHON_DIR"
    say "mypy --strict $PYTHON_DIR"
    (
        cd "$PYTHON_DIR"
        uv run --project "$ROOT" mypy --strict xq_portfolio_service_client
    ) || die "mypy failed: $PYTHON_DIR"
    say "uv build $PYTHON_DIR"
    (cd "$PYTHON_DIR" && uv build) || die "uv build failed: $PYTHON_DIR"
    say "portfolio Python smoke"
    (
        cd "$PYTHON_DIR"
        uv run --project "$ROOT" python "$ROOT/scripts/validate-python-portfolio-smoke.py"
    ) || die "portfolio Python smoke failed"
fi

# --- Check 6: Java client compile (JDK 21 in CI) -----------------------------
say "compiling Java clients (mvn -B -DskipTests compile)"
command -v mvn >/dev/null 2>&1 || die "mvn not found on PATH"

while IFS="$(printf '\t')" read -r SERVICE VERSION; do
    [ -n "$SERVICE" ] || continue
    JAVA_DIR="openapi/$SERVICE/$VERSION/java"
    [ -f "$JAVA_DIR/pom.xml" ] || die "missing pom.xml: $JAVA_DIR/pom.xml"
    say "mvn compile $JAVA_DIR"
    (cd "$JAVA_DIR" && mvn -B -DskipTests compile) \
        || die "Java compile failed: $JAVA_DIR"
done < "$PAIRS_FILE"
rm -f "$PAIRS_FILE"

say "contract validation passed"
