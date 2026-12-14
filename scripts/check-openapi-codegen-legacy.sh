#!/bin/sh
# check-openapi-codegen-legacy.sh — assert openapi-codegen-legacy.mjs service matrix.
set -eu

die() { echo "error: $*" >&2; exit 1; }

SCRIPT_DIR=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
GATE="$SCRIPT_DIR/openapi-codegen-legacy.mjs"
command -v node >/dev/null 2>&1 || die "node not found on PATH"
[ -f "$GATE" ] || die "missing $GATE"

expect_legacy() {
  node "$GATE" "$1" "$2" >/dev/null 2>&1 \
    || die "expected legacy codegen for $1 $2"
}

expect_modern() {
  if node "$GATE" "$1" "$2" >/dev/null 2>&1; then
    die "expected modern codegen for $1 $2"
  fi
}

expect_legacy routine-service 1.0.0
expect_legacy exercise-service 1.1.0
expect_legacy fitness-bff 1.0.0
expect_legacy example 1.0.0

expect_modern routine-service 1.2.0
expect_modern exercise-service 1.3.0
expect_modern portfolio-service 1.0.0