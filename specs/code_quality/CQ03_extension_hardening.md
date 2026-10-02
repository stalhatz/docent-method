---
code: CQ03
size: small
modified_date: 2026-10-01
---

# Extension hardening

## Introduction

The pi persona-permissions extension (`pi/extensions/persona-permissions.ts`, exercised by `pi/test.cjs`) ports the opencode agents' `permission:` blocks into pi's runtime sandbox. Several defects compromise its maintainability and correctness: a dead code branch, duplicated bash allowlists, a path-normalization bug, and gaps in test coverage. Part of the [code quality roadmap](../roadmaps/RM01_code_quality.md).

## Current state

- **Dead branch.** `decide()` has `if (UNRULED_TOOL_DEFAULT === "deny")` at L208–210, but `UNRULED_TOOL_DEFAULT` is hardcoded to `"allow"` (L67), so the branch is unreachable.
- **Duplicated allowlists.** The orchestrator (L74) and debugger (L126) bash allowlists are identical; projectplanner (L83), roadmap (L113), and versionner (L119) all share `["git *","ls *","find *"]`.
- **Path-boundary bug.** `normalizePath` (L166–171) strips `process.cwd()` via a bare `startsWith` (L168), so with cwd `/home/user/proj` the prefix is wrongly stripped from `/home/user/proj2/x`.
- **Test gaps.** `test.cjs` covers the known personas but lacks cases for unknown-persona fail-open, glob edge cases, and deny-only write/edit rules.
- **README drift.** `pi/README.md` L44–53 is a second prose copy of the `PERSONAS` table in `persona-permissions.ts`, at risk of semantic drift.

## Target state

- The dead `UNRULED_TOOL_DEFAULT === "deny"` branch is **removed outright** — the never-used deny semantics are not implemented.
- Repeated bash allowlists are extracted into shared named constants (one for the orchestrator/debugger set, one for the `["git *","ls *","find *"]` set), referenced by all affected personas.
- `normalizePath` strips the cwd prefix only on a path-boundary match (e.g. cwd followed by a `/`), so sibling-prefix paths are not mangled.
- `test.cjs` gains cases for: unknown-persona fail-open (via env var) — **decided behaviour: fail open but with a notify**; glob edge cases (`*` alone, `**` mid-pattern); and deny-only write/edit rules.
- The `pi/README.md` permission table (L44–53) is noted as a follow-up to keep in sync with the `PERSONAS` source.

## Open questions

1. **Fail-open notify shape.** For an unknown persona, should the notify be a `ui.notify` (only when UI present) or a logged notice regardless of UI?
2. **Glob edge expectations.** What exactly must `*` alone and `**` mid-pattern resolve to (e.g. `*` matches across `/`, `**` crosses path segments)? Confirm against `globToRegex` L139–158 current behaviour.
3. **Constant naming.** Are `ORCHESTRATOR_BASH_ALLOW` / `GIT_LS_FIND_ALLOW` (or similar) acceptable names, or is a different grouping preferred?
4. **README scope.** Is the README table sync a hardening item in this spec, or a follow-up note only?
5. **Spawned-session role reach — now load-bearing, not a nice-to-have.** Can a spawned pi session reach a specialist role at all? pi has no in-process subagents, and an unattended child has no user to hand off to, so the documented-handoff route that serves the interactive orchestrator is not available to it; nesting a `pi -p` spawn from the child looks like the same mechanism one level down, but that is unprobed. Why the weight changed: the tester-role spec (AG03) delegates *all* test-running to a specialist role and withdraws the delegating roles' testing permissions to make that delegation mechanical. That architecture works only where a specialist can be dispatched. **If this question does not resolve favourably, pi loses testing entirely** — no tester, and the orchestrator's own runner permissions withdrawn with no replacement. So the two options are now load-bearing rather than cosmetic: either pi gains a way for a spawned session to reach a specialist, or pi keeps its current testing permissions and ships without the capability, and AG03 declares that gap in its own surface rather than working around it. Crossed in from AG03, which declares the gap and does not own the answer. Treat this spec as the parking spot for pi-side unknowns generally, not this question alone — the user is not actively dogfooding that runtime and expects more to surface. RM03's session/child execution surface research already tracks pi nested-spawn limits: the same fact read as research there, as a hardening question here.

## Related specs

### Depends upon (if applicable)
None.

### Enables (if applicable)
None yet.

### Extends (if applicable)
None.

### Supersedes (if applicable)
None.

## Technical details

None yet — stub.
