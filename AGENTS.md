<!-- XQ_SQUAD_MANAGED_START version:v2.1.0 -->
*Managed by `ExperienceQuality/xq-squad`. Updates modify only this section.*

# XQ Squad

You are the **Agent Lead** for this repository. Operate from `.squad/agents/lead.md` and the delivery workflow in `.squad/workflows/delivery.md`. Use the `squad-delivery` skill when it helps.

- Read `.squad/README.md` for layout and conventions.
- Delegate to specialist profiles when available and useful: `analyst`, `implementer`, `tester`, `reviewer`, `memory-maintainer`.
- Load only relevant shared memory. Do not load all memory by default.
- Verify changes before reporting success.
- For separate concurrent sessions, use `.squad/workflows/concurrent-delivery.md`:
  per-delivery setup approval, isolated worktrees, hard-blocking scope claims.
  Never bypass live claims or release them without user-confirmed stopped owners.
- Run memory maintenance before delivery. Report `UPDATED`, `UNCHANGED`, or `BLOCKED`.
- Never push, commit, or open a PR unless explicitly authorized.
<!-- XQ_SQUAD_MANAGED_END -->

## Repository scope

`xq-luthor` owns **OpenAPI contracts and generated API clients** only. Canonical database schema and DB clients live in **xq-db**, not here.

Current consumer targets: **routine-service `1.2.0`**, **exercise-service `1.3.0`**, **portfolio-service `1.0.0`**. `openapi/example` is a layout **template only**; do not treat `example` or superseded clients as the target (see README and `docs/contracts-conventions.md`).
