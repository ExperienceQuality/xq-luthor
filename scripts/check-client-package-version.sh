#!/bin/sh
# check-client-package-version.sh — list existing GH Packages versions; fail if
# target version already exists and this is not a dry-run.
#
# Usage:
#   check-client-package-version.sh --ecosystem npm --name @experiencequality/foo-client --version 1.2.0 --dry-run true
#   check-client-package-version.sh --ecosystem maven --name com.experiencequality.foo-client --version 1.2.0 --dry-run false
set -eu

die() { echo "error: $*" >&2; exit 1; }
usage() {
  sed -n '2,/^set -eu/p' "$0" | sed 's/^# \{0,1\}//; s/^#$//' | head -n -1
  exit "${1:-2}"
}

ECOSYSTEM=""
NAME=""
VERSION=""
DRY_RUN="true"
while [ $# -gt 0 ]; do
  case "$1" in
    --ecosystem) [ $# -ge 2 ] || die "--ecosystem requires a value"; ECOSYSTEM=$2; shift 2 ;;
    --name)      [ $# -ge 2 ] || die "--name requires a value"; NAME=$2; shift 2 ;;
    --version)   [ $# -ge 2 ] || die "--version requires a value"; VERSION=$2; shift 2 ;;
    --dry-run)   [ $# -ge 2 ] || die "--dry-run requires a value"; DRY_RUN=$2; shift 2 ;;
    -h|--help)   usage 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

[ -n "$ECOSYSTEM" ] || die "--ecosystem is required"
[ -n "$NAME" ] || die "--name is required"
[ -n "$VERSION" ] || die "--version is required"
command -v gh >/dev/null 2>&1 || die "gh required"
command -v node >/dev/null 2>&1 || die "node required"

case "$ECOSYSTEM" in
  npm)
    SHORT=${NAME#@experiencequality/}
    [ "$SHORT" != "$NAME" ] || die "npm name must be @experiencequality/<artifact> (got '$NAME')"
    API_PATH="orgs/ExperienceQuality/packages/npm/${SHORT}/versions"
    LABEL="npm $SHORT"
    ;;
  maven)
    ENC=$(node -e 'console.log(encodeURIComponent(process.argv[1]))' "$NAME")
    API_PATH="orgs/ExperienceQuality/packages/maven/${ENC}/versions"
    LABEL="maven $NAME"
    ;;
  *) die "--ecosystem must be npm or maven" ;;
esac

echo "Existing org versions for $LABEL:"
VERSIONS=$(gh api "$API_PATH" --jq '.[].name' 2>/dev/null || true)
if [ -z "$VERSIONS" ]; then
  echo "(none or package not found yet)"
else
  printf '%s\n' "$VERSIONS"
fi

if printf '%s\n' "$VERSIONS" | grep -qx "$VERSION"; then
  MSG="Version $VERSION already exists on GitHub Packages; bump contract version instead of overwriting."
  if [ "$DRY_RUN" = "true" ]; then
    echo "::warning::$MSG" >&2
  else
    die "$MSG"
  fi
fi
