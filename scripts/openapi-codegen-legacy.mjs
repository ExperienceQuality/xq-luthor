#!/usr/bin/env node
/**
 * Legacy openapi client codegen applies only to named services with semver < 1.2.0.
 * All other services use modern toolchains (ADR 0002 nodejs, ADR 0003 java) from v1.0.0.
 *
 * Usage:
 *   node openapi-codegen-legacy.mjs <service> <bare-semver>
 * Exit 0 when legacy generators apply; exit 1 when modern generators apply.
 */
const LEGACY_SERVICES = new Set([
  'routine-service',
  'exercise-service',
  'fitness-bff',
  'example',
]);

const LEGACY_MAX_EXCLUSIVE = '1.2.0';

function parseBareSemver(v) {
  return v.split(/[.+]/).slice(0, 3).map(Number);
}

function semverGte(a, b) {
  const va = parseBareSemver(a);
  const vb = parseBareSemver(b);
  for (let i = 0; i < 3; i += 1) {
    if (va[i] > vb[i]) return true;
    if (va[i] < vb[i]) return false;
  }
  return true;
}

const service = process.argv[2];
const version = process.argv[3];
if (!service || !version) {
  console.error('usage: openapi-codegen-legacy.mjs <service> <bare-semver>');
  process.exit(2);
}

const useLegacy =
  LEGACY_SERVICES.has(service) && !semverGte(version, LEGACY_MAX_EXCLUSIVE);

process.exit(useLegacy ? 0 : 1);