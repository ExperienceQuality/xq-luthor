#!/usr/bin/env node
/**
 * Python OpenAPI client codegen applies only to opted-in services (ADR 0004).
 *
 * Usage:
 *   node openapi-codegen-python.mjs <service> <bare-semver>
 * Exit 0 when Python codegen applies; exit 1 otherwise.
 */
const PYTHON_MIN_BY_SERVICE = new Map([
  ['portfolio-service', '1.0.0'],
]);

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
  console.error('usage: openapi-codegen-python.mjs <service> <bare-semver>');
  process.exit(2);
}

const min = PYTHON_MIN_BY_SERVICE.get(service);
const applies = min !== undefined && semverGte(version, min);

process.exit(applies ? 0 : 1);