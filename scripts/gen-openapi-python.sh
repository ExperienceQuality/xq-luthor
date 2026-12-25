#!/bin/sh
# gen-openapi-python.sh -- regenerate the Python client for one OpenAPI
# service/version into openapi/<service>/<version>/python/ (ADR 0004).
#
# Tool: openapi-python-client==0.30.0 (pinned in pipeline/python/requirements-pins.txt)
#   Emits a complete httpx2-based package with its own pyproject.toml (`--meta uv`).
#
# Usage: gen-openapi-python.sh --service NAME --version vX.Y.Z [--force]
#
# Only services opted into Python via scripts/openapi-codegen-python.mjs are
# allowed (today: portfolio-service >= 1.0.0).
set -eu

TOOL_VERSION="0.30.0"

usage() {
    sed -n '2,/^set -eu/p' "$0" | sed 's/^# \{0,1\}//; /^set -eu/d' >&2
    exit 2
}

SERVICE=""
VERSION=""
FORCE=0

while [ $# -gt 0 ]; do
    case "$1" in
        --service)
            [ $# -ge 2 ] || usage
            SERVICE=$2
            shift 2
            ;;
        --version)
            [ $# -ge 2 ] || usage
            VERSION=$2
            shift 2
            ;;
        --force)
            FORCE=1
            shift
            ;;
        *)
            usage
            ;;
    esac
done

[ -n "$SERVICE" ] && [ -n "$VERSION" ] || usage

SCRIPT_DIR=$(CDPATH='' cd -P "$(dirname "$0")" && pwd)
REPO_ROOT=$(dirname "$SCRIPT_DIR")
cd "$REPO_ROOT"

printf '%s' "$SERVICE" | grep -Eq '^[a-z0-9]+(-[a-z0-9]+)*$' || {
    echo "error: --service '$SERVICE' must be lowercase kebab-case" >&2
    exit 1
}

printf '%s' "$VERSION" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$' || {
    echo "error: --version '$VERSION' must be semver with a v prefix (vX.Y.Z)" >&2
    exit 1
}

BARE_VERSION=${VERSION#v}
if ! node "$SCRIPT_DIR/openapi-codegen-python.mjs" "$SERVICE" "$BARE_VERSION"; then
    echo "error: Python codegen is not enabled for $SERVICE $VERSION (see ADR 0004 / openapi-codegen-python.mjs)" >&2
    exit 1
fi

SPEC="openapi/$SERVICE/openapi.yaml"
[ -f "$SPEC" ] || {
    echo "error: contract not found: $SPEC" >&2
    exit 1
}

command -v uv >/dev/null 2>&1 || {
    echo "error: uv not found on PATH" >&2
    exit 1
}

SPEC_VERSION=$(sed -n '/^info:/,/^[a-z]/p' "$SPEC" \
    | sed -n 's/^  *version:[[:space:]]*//p' \
    | head -n 1 | tr -d "\"'")
if [ -z "$SPEC_VERSION" ]; then
    echo "warning: could not parse info.version from $SPEC; skipping version check" >&2
elif [ "v$SPEC_VERSION" != "$VERSION" ]; then
    echo "error: --version $VERSION does not match info.version $SPEC_VERSION (+v) in $SPEC" >&2
    exit 1
fi

OUT_DIR="openapi/$SERVICE/$VERSION/python"
PKG_MODULE=$(printf '%s' "$SERVICE" | tr '-' '_')

if [ -f "$OUT_DIR/pyproject.toml" ] && [ "$FORCE" -ne 1 ]; then
    echo "error: $OUT_DIR already contains a generated client." >&2
    echo "       Version dirs are immutable once published; pass --force only for pre-release regen." >&2
    exit 1
fi

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT INT TERM

cat > "$TMP_DIR/config.yaml" <<EOF
project_name_override: xq-$SERVICE-client
package_name_override: xq_${PKG_MODULE}_client
EOF

uv tool run --from "openapi-python-client==$TOOL_VERSION" \
    openapi-python-client generate \
    --path "$SPEC" \
    --meta uv \
    --config "$TMP_DIR/config.yaml" \
    --output-path "$TMP_DIR/gen"

rm -rf "$TMP_DIR/gen/.ruff_cache"

rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR"
cp -R "$TMP_DIR/gen/." "$OUT_DIR/"

README="$OUT_DIR/README.md"
if [ -f "$README" ]; then
    SEMVER=${VERSION#v}
    RELEASE_TAG="xq-$SERVICE-client-v${SEMVER}"
    WHEEL="xq_${PKG_MODULE}_client-${SEMVER}-py3-none-any.whl"
    WHEEL_CMD="uv pip install \"https://github.com/ExperienceQuality/xq-luthor/releases/download/${RELEASE_TAG}/${WHEEL}\""
    awk -v wheel_cmd="$WHEEL_CMD" '
        !inserted && /^## / {
            print "<!-- Generated packaging glue: emitted by scripts/gen-openapi-python.sh; keep in sync with docs/contracts-conventions.md and ADR 0004. -->"
            print "## Install"
            print "Install the published wheel from its GitHub Release via `uv`:"
            print ""
            print "```bash"
            print wheel_cmd
            print "```"
            print ""
            inserted = 1
        }
        { print }
        END {
            if (!inserted) {
                print "<!-- Generated packaging glue: emitted by scripts/gen-openapi-python.sh; keep in sync with docs/contracts-conventions.md and ADR 0004. -->"
                print "## Install"
                print "Install the published wheel from its GitHub Release via `uv`:"
                print ""
                print "```bash"
                print wheel_cmd
                print "```"
                print ""
            }
        }
    ' "$README" > "$README.tmp"
    mv "$README.tmp" "$README"
fi

echo "generated xq-$SERVICE-client ($VERSION) -> $OUT_DIR"