#!/bin/sh
# resolve-client-publish.sh — resolve service/version/pkg path for client publish.
#
# Used by .github/workflows/publish-{npm,maven}.yml. Prefer this script over
# embedding long shell in workflow YAML (testable locally, one place to edit).
#
# Inputs (env):
#   ECOSYSTEM       npm | maven
#   EVENT_NAME      workflow_dispatch | push (or other tag-driven events)
#   REF_NAME        github.ref_name (tag name when EVENT_NAME != workflow_dispatch)
#   INPUT_SERVICE   dispatch input (workflow_dispatch only)
#   INPUT_VERSION   dispatch input (workflow_dispatch only)
#   INPUT_DRY_RUN   true | false (workflow_dispatch only; tags always false)
#
# Outputs:
#   Writes key=value lines to $GITHUB_OUTPUT when set; always prints a Resolved
#   line on stderr. Exit 0 on success.
#
# Usage (Actions):
#   ECOSYSTEM=npm EVENT_NAME=... REF_NAME=... ./scripts/resolve-client-publish.sh
set -eu

die() { echo "error: $*" >&2; exit 1; }

ECOSYSTEM=${ECOSYSTEM:-}
[ -n "$ECOSYSTEM" ] || die "ECOSYSTEM is required (npm|maven)"
case "$ECOSYSTEM" in
  npm|maven) ;;
  *) die "ECOSYSTEM must be npm or maven (got '$ECOSYSTEM')" ;;
esac

EVENT_NAME=${EVENT_NAME:-}
REF_NAME=${REF_NAME:-}
INPUT_SERVICE=${INPUT_SERVICE:-}
INPUT_VERSION=${INPUT_VERSION:-}
INPUT_DRY_RUN=${INPUT_DRY_RUN:-}

if [ "$EVENT_NAME" = "workflow_dispatch" ]; then
  SERVICE=$INPUT_SERVICE
  VERSION=$INPUT_VERSION
  DRY_RUN=$INPUT_DRY_RUN
else
  PREFIX="$ECOSYSTEM/"
  case "$REF_NAME" in
    ${PREFIX}*-client/*) ;;
    *) die "tag '$REF_NAME' does not match ${ECOSYSTEM}/<service>-client/<semver>" ;;
  esac
  REST=${REF_NAME#"$PREFIX"}
  ARTIFACT=${REST%/*}
  VERSION=${REST##*/}
  case "$ARTIFACT" in
    *-client) SERVICE=${ARTIFACT%-client} ;;
    *) die "artifact '$ARTIFACT' must end in -client" ;;
  esac
  DRY_RUN=false
fi

case "$SERVICE" in
  routine-service|exercise-service|portfolio-service) ;;
  *) die "service '$SERVICE' is not on the publish allowlist" ;;
esac

echo "$VERSION" | grep -qE '^[0-9]+\.[0-9]+\.[0-9]+$' \
  || die "version '$VERSION' is not X.Y.Z"

# Legacy publishable services: refuse superseded dirs below 1.2.0 (see openapi-codegen-legacy.mjs).
SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
if node "$SCRIPT_DIR/openapi-codegen-legacy.mjs" "$SERVICE" "$VERSION" >/dev/null 2>&1; then
  die "refusing version '$VERSION' for legacy service '$SERVICE' (< 1.2.0); cut a new contract dir instead"
fi

case "$ECOSYSTEM" in
  npm)
    PKG_DIR="openapi/${SERVICE}/v${VERSION}/nodejs"
    [ -d "$PKG_DIR" ] || die "missing $PKG_DIR"
    [ -f "$PKG_DIR/package.json" ] || die "missing $PKG_DIR/package.json"

    EXPECT_NAME="@experiencequality/${SERVICE}-client"
    ACTUAL_NAME=$(node -p "require('./${PKG_DIR}/package.json').name")
    ACTUAL_VER=$(node -p "require('./${PKG_DIR}/package.json').version")
    [ "$ACTUAL_NAME" = "$EXPECT_NAME" ] \
      || die "package name '$ACTUAL_NAME' != '$EXPECT_NAME'"
    [ "$ACTUAL_VER" = "$VERSION" ] \
      || die "package.json version '$ACTUAL_VER' != tag/input '$VERSION'"

    # Prefer compiled hey-api output (ADR 0002 / ≥ 1.2.0)
    MAIN=$(node -p "require('./${PKG_DIR}/package.json').main || ''")
    case "$MAIN" in
      ./dist/*|dist/*) ;;
      *) die "refusing to publish non-dist main='$MAIN' (expected hey-api dist/ for current target)" ;;
    esac

    if [ -n "${GITHUB_OUTPUT:-}" ]; then
      {
        echo "service=$SERVICE"
        echo "version=$VERSION"
        echo "pkg_dir=$PKG_DIR"
        echo "package=$EXPECT_NAME"
        echo "dry_run=$DRY_RUN"
      } >> "$GITHUB_OUTPUT"
    fi
    echo "Resolved: $EXPECT_NAME@$VERSION from $PKG_DIR (dry_run=$DRY_RUN)" >&2
    ;;
  maven)
    PKG_DIR="openapi/${SERVICE}/v${VERSION}/java"
    POM="$PKG_DIR/pom.xml"
    [ -f "$POM" ] || die "missing $POM"

    # Project-level coords only (stop at first nested GAV-bearing section).
    GROUP=$(node -e '
const fs = require("fs");
const text = fs.readFileSync(process.argv[1], "utf8");
const mproj = text.match(/<project\b[^>]*>([\s\S]*?)<\/project>/);
if (!mproj) { console.error("could not find <project> in pom"); process.exit(1); }
let body = mproj[1];
body = body.split(/\n\s*<(?:dependencies|dependencyManagement|build|profiles|parent|reporting)\b/)[0];
function first(tag) {
  const m = body.match(new RegExp("<" + tag + ">([^<]+)</" + tag + ">"));
  if (!m) { console.error("missing project <" + tag + ">"); process.exit(1); }
  return m[1].trim();
}
console.log([first("groupId"), first("artifactId"), first("version")].join("\n"));
' "$POM")
    GROUP_ID=$(printf '%s\n' "$GROUP" | sed -n '1p')
    ARTIFACT_ID=$(printf '%s\n' "$GROUP" | sed -n '2p')
    POM_VER=$(printf '%s\n' "$GROUP" | sed -n '3p')
    EXPECT_ARTIFACT="${SERVICE}-client"
    [ "$GROUP_ID" = "com.experiencequality" ] \
      || die "groupId '$GROUP_ID' != com.experiencequality"
    [ "$ARTIFACT_ID" = "$EXPECT_ARTIFACT" ] \
      || die "artifactId '$ARTIFACT_ID' != '$EXPECT_ARTIFACT'"
    [ "$POM_VER" = "$VERSION" ] \
      || die "pom version '$POM_VER' != tag/input '$VERSION'"

    if [ -n "${GITHUB_OUTPUT:-}" ]; then
      {
        echo "service=$SERVICE"
        echo "version=$VERSION"
        echo "pkg_dir=$PKG_DIR"
        echo "coordinates=${GROUP_ID}:${ARTIFACT_ID}:${VERSION}"
        echo "maven_package=com.experiencequality.${ARTIFACT_ID}"
        echo "dry_run=$DRY_RUN"
      } >> "$GITHUB_OUTPUT"
    fi
    echo "Resolved: ${GROUP_ID}:${ARTIFACT_ID}:${VERSION} from $PKG_DIR (dry_run=$DRY_RUN)" >&2
    ;;
esac
