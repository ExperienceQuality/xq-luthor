#!/bin/sh
# gen-openapi-java.sh — generate the committed Java client for an OpenAPI contract.
#
# Tooling:
#   * semver < 1.2.0  → ADR 0001: openapi-generator java library=okhttp-gson (7.26.0)
#   * semver ≥ 1.2.0  → ADR 0003: openapi-generator java library=native (7.27.0)
# Consumes openapi/<service>/openapi.yaml directly; no ephemeral database.
#
# Resolved pins (bump only via deliberate upgrade PR):
#   Native (≥ 1.2.0):
#     Generator : openapi-generator-cli 7.27.0
#     Image     : ghcr.io/experiencequality/openapi-generator-cli
#                 @sha256:949efd0d5cf3c093ef169887b2ebe0879ee2e8074b6476264232ce4fd8ef46d0
#                 (mirrored by .github/workflows/mirror-images.yml; see pipeline/java/pins.txt)
#     Jar sha256: db9c4b738727698748746144394cb7ee96512fe50166555baaeeca9311ee1dba
#   Legacy (< 1.2.0):
#     Generator : openapi-generator-cli 7.26.0
#     Image     : ghcr.io/experiencequality/openapi-generator-cli
#                 @sha256:a304ddf1e2e5f24f68fa3153568d6174cea4959d09aa8e3db6d526fd0782326d
#     Jar sha256: 1760050094997b9cc790cc1350be095f15da8c08a996b184d3eadc4ccda5e35e
#   JDK toolchain : verified with OpenJDK 21 (generated native client targets Java 17)
#
# Runner selection: the digest-pinned Docker image is preferred. If no working
# Docker daemon is reachable within 10s, the checksum-verified CLI jar under
# tools/ (gitignored) is used instead.
#
# Output: openapi/<service>/<version>/java/ — Maven-packageable client with
# groupId com.experiencequality, artifactId <service>-client, version <semver>
# and distributionManagement pointing at GitHub Packages.
#
# Usage:
#   gen-openapi-java.sh --service NAME --version vX.Y.Z [--spec PATH]
#
#   --service NAME   kebab-case service name (e.g. example)
#   --version vX.Y.Z v-prefixed semver; must equal info.version + 'v' prefix
#   --spec PATH      optional spec override (default openapi/<service>/openapi.yaml)
set -eu

die() { echo "error: $*" >&2; exit 1; }
usage() { sed -n '2,/^set -eu/p' "$0" | sed 's/^# \{0,1\}//; s/^#$//' | head -n -1; exit "${1:-2}"; }

# --- version gate (ADR 0003; matches HEY_API_MIN in gen-openapi-nodejs.sh) ---
NATIVE_MIN="1.2.0"

# --- legacy pins (ADR 0001 / frozen v1.0.0 + v1.1.0) --------------------------
OGEN_VERSION_LEGACY="7.26.0"
OGEN_IMAGE_LEGACY="ghcr.io/experiencequality/openapi-generator-cli@sha256:a304ddf1e2e5f24f68fa3153568d6174cea4959d09aa8e3db6d526fd0782326d"
OGEN_JAR_SHA256_LEGACY="1760050094997b9cc790cc1350be095f15da8c08a996b184d3eadc4ccda5e35e"

# --- native pins (ADR 0003 / ≥ 1.2.0; from pipeline/java/pins.txt / #24) ------
OGEN_VERSION_NATIVE="7.27.0"
OGEN_IMAGE_NATIVE="ghcr.io/experiencequality/openapi-generator-cli@sha256:949efd0d5cf3c093ef169887b2ebe0879ee2e8074b6476264232ce4fd8ef46d0"
OGEN_JAR_SHA256_NATIVE="db9c4b738727698748746144394cb7ee96512fe50166555baaeeca9311ee1dba"

GH_PACKAGES_URL="https://maven.pkg.github.com/ExperienceQuality/xq-luthor"

# --- args --------------------------------------------------------------------
SERVICE=""
VERSION=""
SPEC_OVERRIDE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --service) [ $# -ge 2 ] || die "--service requires a value"; SERVICE=$2; shift 2 ;;
    --version) [ $# -ge 2 ] || die "--version requires a value"; VERSION=$2; shift 2 ;;
    --spec)    [ $# -ge 2 ] || die "--spec requires a value";    SPEC_OVERRIDE=$2; shift 2 ;;
    -h|--help) usage 0 ;;
    *) die "unknown argument: $1" ;;
  esac
done

[ -n "$SERVICE" ] || die "--service is required"
[ -n "$VERSION" ] || die "--version is required"
command -v node >/dev/null 2>&1 || die "node required for NATIVE_MIN semver compare"
echo "$SERVICE" | grep -qE '^[a-z0-9]+(-[a-z0-9]+)*$' \
  || die "service name '$SERVICE' is not lowercase kebab-case (docs/contracts-conventions.md)"
echo "$VERSION" | grep -qE '^v[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$' \
  || die "version '$VERSION' is not v-prefixed semver vX.Y.Z"
ARTIFACT_VERSION="${VERSION#v}"

USE_NATIVE=$(node -e "
const v = process.argv[1].split(/[.+]/).slice(0,3).map(Number);
const t = process.argv[2].split('.').map(Number);
const gte = v[0] > t[0] || (v[0] === t[0] && (v[1] > t[1] || (v[1] === t[1] && v[2] >= t[2])));
process.exit(gte ? 0 : 1);
" "$ARTIFACT_VERSION" "$NATIVE_MIN" && echo 1 || echo 0)

if [ "$USE_NATIVE" = 1 ]; then
  OGEN_VERSION="$OGEN_VERSION_NATIVE"
  OGEN_IMAGE="$OGEN_IMAGE_NATIVE"
  OGEN_JAR_SHA256="$OGEN_JAR_SHA256_NATIVE"
  LIBRARY="native"
else
  OGEN_VERSION="$OGEN_VERSION_LEGACY"
  OGEN_IMAGE="$OGEN_IMAGE_LEGACY"
  OGEN_JAR_SHA256="$OGEN_JAR_SHA256_LEGACY"
  LIBRARY="okhttp-gson"
fi
OGEN_JAR_URL="https://repo1.maven.org/maven2/org/openapitools/openapi-generator-cli/${OGEN_VERSION}/openapi-generator-cli-${OGEN_VERSION}.jar"

# --- paths -------------------------------------------------------------------
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
ROOT=$(dirname "$SCRIPT_DIR")
cd "$ROOT"

SERVICE_REL="openapi/$SERVICE"
OUT_REL="$SERVICE_REL/$VERSION/java"
OUT_ABS="$ROOT/$OUT_REL"

if [ -n "$SPEC_OVERRIDE" ]; then
  case "$SPEC_OVERRIDE" in
    /*) SPEC_ABS=$SPEC_OVERRIDE ;;
    *)  SPEC_ABS="$PWD/$SPEC_OVERRIDE" ;;
  esac
else
  SPEC_ABS="$ROOT/$SERVICE_REL/openapi.yaml"
fi
[ -f "$SPEC_ABS" ] || die "spec not found: $SPEC_ABS"
[ -d "$ROOT/$SERVICE_REL" ] || die "service directory not found: $SERVICE_REL"

# contracts-conventions: <version> must equal info.version + 'v' prefix
SPEC_VERSION=$(awk '
  /^info:/ { in_info=1; next }
  in_info && /^[^[:space:]]/ { in_info=0 }
  in_info && /^[[:space:]]+version:[[:space:]]*/ { sub(/^[[:space:]]*version:[[:space:]]*/, ""); gsub(/["'"'"'[:space:]]/, ""); print; exit }
' "$SPEC_ABS")
[ -n "$SPEC_VERSION" ] || die "could not read info.version from $SPEC_ABS"
[ "$SPEC_VERSION" = "$ARTIFACT_VERSION" ] \
  || die "version mismatch: --version $VERSION implies $ARTIFACT_VERSION but spec info.version is $SPEC_VERSION"

if grep -qE '^paths:[[:space:]]*\{[[:space:]]*\}[[:space:]]*$' "$SPEC_ABS"; then
  echo "warning: spec has 'paths: {}' — generated client will contain no API classes" >&2
fi

# java package base: kebab-case service -> alnum segment under com.experiencequality
PKG_SEGMENT=$(echo "$SERVICE" | tr -d '-')
PKG_BASE="com.experiencequality.$PKG_SEGMENT"

# --- runner selection --------------------------------------------------------
docker_usable() {
  command -v docker >/dev/null 2>&1 || return 1
  ( docker info >/dev/null 2>&1 ) &
  pid=$!
  n=0
  while kill -0 "$pid" 2>/dev/null; do
    n=$((n + 1))
    if [ "$n" -ge 10 ]; then
      kill "$pid" 2>/dev/null
      wait "$pid" 2>/dev/null
      return 1
    fi
    sleep 1
  done
  wait "$pid" 2>/dev/null
}

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

JAR=""
ensure_jar() {
  command -v java >/dev/null 2>&1 || die "java (JDK) required for jar mode"
  mkdir -p "$ROOT/tools"
  JAR="$ROOT/tools/openapi-generator-cli-$OGEN_VERSION.jar"
  if [ ! -f "$JAR" ]; then
    command -v curl >/dev/null 2>&1 || die "curl required to fetch the CLI jar"
    echo "downloading $OGEN_JAR_URL" >&2
    curl -fsSL -o "$JAR" "$OGEN_JAR_URL" || die "jar download failed"
  fi
  actual=$(sha256_of "$JAR")
  [ "$actual" = "$OGEN_JAR_SHA256" ] \
    || die "sha256 mismatch for $JAR (expected $OGEN_JAR_SHA256, got $actual)"
}

if docker_usable; then
  MODE="docker"
  GEN_INPUT="/input-openapi.yaml"
  GEN_OUTPUT="/local/$OUT_REL"
else
  MODE="jar"
  ensure_jar
  GEN_INPUT="$SPEC_ABS"
  GEN_OUTPUT="$OUT_ABS"
fi
echo "generator: openapi-generator-cli $OGEN_VERSION via $MODE (library=$LIBRARY)" >&2

ogen() {
  if [ "$MODE" = "docker" ]; then
    docker run --rm --user "$(id -u):$(id -g)" \
      -v "$ROOT:/local" \
      -v "$SPEC_ABS:/input-openapi.yaml:ro" \
      -w /local \
      "$OGEN_IMAGE" "$@"
  else
    java -jar "$JAR" "$@"
  fi
}

# --- additional-properties ---------------------------------------------------
# Shared packaging metadata for both libraries.
COMMON_PROPS="hideGenerationTimestamp=true,dateLibrary=java8,artifactUrl=https://github.com/ExperienceQuality/xq-luthor,artifactDescription=Generated client for $SERVICE (contract $VERSION),developerOrganization=ExperienceQuality,developerOrganizationUrl=https://github.com/ExperienceQuality,scmUrl=https://github.com/ExperienceQuality/xq-luthor,scmConnection=scm:git:git://github.com/ExperienceQuality/xq-luthor.git,scmDeveloperConnection=scm:git:ssh://github.com/ExperienceQuality/xq-luthor.git,licenseName=Apache-2.0,licenseUrl=https://www.apache.org/licenses/LICENSE-2.0.txt"

if [ "$USE_NATIVE" = 1 ]; then
  # ADR 0003 native flags. library=native already emits maven.compiler
  # source/target 17 — do not post-patch the pom to 21.
  ADD_PROPS="${COMMON_PROPS},useJakartaEe=true,useJspecify=true,useJackson3=true,openApiNullable=true,useSingleRequestParameter=false,asyncNative=false"
  # Maven-only tree: skip gradle/sbt/CI/Android scaffolding (GH #25).
  # Legacy okhttp-gson path omits this so frozen <1.2.0 dirs stay unchanged.
  IGNORE_LIST="git_push.sh,build.gradle,build.sbt,settings.gradle,gradle.properties,gradlew,gradlew.bat,gradle/wrapper/gradle-wrapper.jar,gradle/wrapper/gradle-wrapper.properties,src/main/AndroidManifest.xml,.travis.yml,.github/workflows/maven.yml"
else
  ADD_PROPS="$COMMON_PROPS"
  IGNORE_LIST=""
fi

# --- generate ----------------------------------------------------------------
mkdir -p "$OUT_ABS"
# shellcheck disable=SC2086
ogen generate \
  -i "$GEN_INPUT" \
  -g java \
  --library "$LIBRARY" \
  -o "$GEN_OUTPUT" \
  --api-package "$PKG_BASE.api" \
  --model-package "$PKG_BASE.model" \
  --invoker-package "$PKG_BASE.invoker" \
  --group-id com.experiencequality \
  --artifact-id "$SERVICE-client" \
  --artifact-version "$ARTIFACT_VERSION" \
  --additional-properties "$ADD_PROPS" \
  ${IGNORE_LIST:+--openapi-generator-ignore-list "$IGNORE_LIST"}

# --- minimal pom patch: distributionManagement -> GitHub Packages ------------
# The generator pom template has no distributionManagement option; inserting
# this block is the sanctioned post-gen patch. Generated Java sources are never
# edited.
POM="$OUT_ABS/pom.xml"
[ -f "$POM" ] || die "expected $POM was not generated"
if ! grep -q 'distributionManagement' "$POM"; then
  POM_TMP="$POM.tmp"
  awk -v url="$GH_PACKAGES_URL" '
    /^<\/project>/ && !done {
      print "  <distributionManagement>"
      print "    <repository>"
      print "      <id>github</id>"
      print "      <name>GitHub Packages</name>"
      print "      <url>" url "</url>"
      print "    </repository>"
      print "  </distributionManagement>"
      done=1
    }
    { print }
  ' "$POM" > "$POM_TMP" && mv "$POM_TMP" "$POM"
fi

echo "generated: $OUT_REL (library=$LIBRARY)" >&2
