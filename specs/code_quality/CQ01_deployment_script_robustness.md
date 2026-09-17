---
code: CQ01
size: M
modified_date: 2026-08-30
implemented_git_tag: specs/code_quality/CQ01_deployment_script_robustness.md/implemented
approaches: [atomic-state-changes, skills-location]
---

# Deployment script robustness

## Introduction

`copyOpencodeToXDG.sh` deploys this repo's agent config to the XDG user directories. Its `copy_to` helper uses `cp -r "$src/." "$dst/"`, which fails for file sources: `copy_to ./opencode.jsonc ~/.config/opencode/` expands to `cp -r "opencode.jsonc/." ...`, which errors with ENOTDIR and silently copies nothing. The bug was introduced in commit 44c7604 and means the `opencode.jsonc` config is never actually deployed. This was the core defect the spec set out to fix; the script has since been rewritten (see Current state).

Beyond the bug, the scope is now expanded (user-approved) to make the deployment **robust and safe**:

- **Atomic / transactional deployment** — every affected destination is snapshotted before any write, and on any verification failure the snapshot is restored, so the destination is always either at its *initial* state or at the *intended target* state, never partially deployed.
- **Project target** — a `--project <dir>` mode deploys the agent system into a specific project directory, following each runtime's project-local conventions, so a project can locally "adopt" the agent system.
- **`--dry-run` preview** — prints the planned mappings and intended changes without writing or snapshotting.

Part of the [code quality roadmap](../../roadmaps/RM01_code_quality.md).

## Current state

The script (`copyOpencodeToXDG.sh`) is **implemented** and satisfies the Target state described below. As it now stands:

- `copy_to(src, dst_dir, kind)` distinguishes file vs directory sources — files via `cp -r "$src" "$dst/"` (basename preserved), directories via `cp -r "$src/." "$dst/"`. The historical ENOTDIR failure that left `opencode.jsonc` undeployed is gone.
- The script runs under `set -euo pipefail`.
- The CLI is validated before any work: a variant positional (`agentic` / `pi`, at most one), `--project <dir>` (requires an existing directory), `--dry-run`, and `--help`/`-h` — help is pre-scanned across all arguments before any validation and exits 0 regardless of its position. Anything else prints an error to stderr and exits non-zero.
- Deployment is transactional: every affected destination is snapshotted into `${TMPDIR:-/tmp}/copyOpencodeToXDG.$$` **before** any write, and an `EXIT` trap restores all snapshotted destinations on any failure and always removes the snapshot root (exact semantics under Technical details).
- Each target is verified after copying (`test -f` for files; `test -d` plus a `find … | wc -l` tally for directories) and the printed copy count is derived from that post-copy verification — it can never overstate what was deployed. A zero verification prints an error and triggers rollback (exit non-zero).
- Project targets are supported: `--project <dir>` deploys `./skills` → `<dir>/.agents/skills`, `./opencode.jsonc` → `<dir>/.opencode/opencode.jsonc`, agents → `<dir>/.opencode/agents`, and `./pi` → `<dir>/.pi`, with the same variant scoping as user-config mode (see the mappings below).
- Behaviour is covered by the integration test suite `tests/test_copyOpencodeToXDG.sh` — fully sandboxed (temp `HOME` and per-case project fixtures; source trees copied per case so negative tests never touch the repo), 9 test groups with 50+ assertions, passing fully.

## Target state

The script must satisfy all of the following.

### Core bug fix

`copy_to` must distinguish file vs directory sources:

- For a **file** source: `cp -r "$src" "$dst/"` (preserves basename).
- For a **directory** source: `cp -r "$src/." "$dst/"`.

This fixes the ENOTDIR failure for `./opencode.jsonc`.

### Runtime robustness

- The script runs with `set -euo pipefail`.
- Arguments are validated (see CLI below); anything invalid prints an error message and exits non-zero.
- After copying each target, verify it with `test -f` (for a file target) or `test -d` (for a directory target).
- The printed copy count must be derived from the post-copy verification:
  - For a directory: count files actually present at the destination **after** the copy.
  - For a file: `1` if `test -f` passes, else `0`.
  - The printed count can **never** overstate what was actually deployed.

### Transactional / atomic deployment

- Before any write, snapshot each affected destination to `${TMPDIR:-/tmp}/copyOpencodeToXDG.$$/`.
- After copying, verify each target (see above).
- On **any** verification failure: restore the snapshot and exit non-zero. The destination returns to its **initial** state.
- On full success: remove the snapshot and exit 0.
- Consequently the destination is always at its *initial state* **or** at the *intended target state* — never partially deployed.

**No `--delete` / sync semantics.** The script copies; it does not sync. Stale files already present in the destination are **not** removed. Atomicity is achieved through snapshot/restore, not deletion. (This mechanism **supersedes** the earlier "stale-file cleanup out of scope" note: sync is still not performed, but rollback via snapshot is.)

### `--dry-run` flag

- With `--dry-run`, the script prints the planned source→destination mappings and what would change, **without** writing anywhere and **without** snapshotting, then exits 0.

### Project target

- A `--project <dir>` mode deploys the agent system into a specific project, following each runtime's project-local conventions (researched below), so the project locally "adopts" the agent system.

### Destination mappings (user config — existing behavior, kept)

| Source | Destination | Variant |
| --- | --- | --- |
| `./skills` | `~/.agents/skills` | all (always) |
| `./opencode.jsonc` | `~/.config/opencode/opencode.jsonc` | default, agentic |
| `./opencode` | `~/.config/opencode/agents` | default |
| `./opencode_agentic` | `~/.config/opencode/agents` | agentic |
| `./pi` | `~/.pi` | pi |

Note: the `pi` variant deploys only `./skills` + `./pi` — it does **not** deploy `opencode.jsonc`, which is opencode-specific. This preserves the script's existing variant semantics.

### Destination mappings (project target — new, rooted at `<dir>`)

| Source | Project destination | Variant |
| --- | --- | --- |
| `./skills` | `<dir>/.agents/skills` | all (always) |
| `./opencode.jsonc` | `<dir>/.opencode/opencode.jsonc` | default, agentic |
| `./opencode` | `<dir>/.opencode/agents` | default |
| `./opencode_agentic` | `<dir>/.opencode/agents` | agentic |
| `./pi` | `<dir>/.pi` | pi |

Note: same variant scoping as the user-config table — the `pi` variant deploys only `./skills` + `./pi` into the project, not `opencode.jsonc`.

### CLI

```
copyOpencodeToXDG.sh                         # user config, default variant
copyOpencodeToXDG.sh agentic|pi              # user config, chosen variant
copyOpencodeToXDG.sh --project <dir>         # project target, default variant
copyOpencodeToXDG.sh --project <dir> agentic # project target, chosen variant
copyOpencodeToXDG.sh --dry-run [...]         # preview only (any of the above forms)
copyOpencodeToXDG.sh --help                  # print usage and exit 0
```

Argument rules:

- The optional positional argument is one of `{agentic, pi, empty=default}`.
- The optional `--project <dir>` requires an existing directory.
- `--dry-run` previews without writing or snapshotting.
- `--help` (or `-h`) prints usage to stdout and exits 0; it may appear alone or alongside other flags and short-circuits before any validation or deploy.
- Anything else → error message + non-zero exit.
- Skills are **always** deployed (unconditional, as today), for both user and project targets and for all variants, to the cross-harness `.agents/skills` location (the Agent Skills convention shared by opencode, pi, Codex, Cursor, and Copilot — not a runtime-specific path).

### Researched runtime conventions (for project-target mapping)

- **opencode project-local:** config file `opencode.jsonc` at project root OR (preferred, overrides) `.opencode/opencode.jsonc`; agents in `.opencode/agents/` (markdown files); skills discovered in `.opencode/skills/` AND agent-compatible `.agents/skills/` (walked up from cwd to git worktree root); global equivalents `~/.config/opencode/...` and `~/.agents/skills`.
- **pi project-local:** `.pi/` directory (settings.json + resources); global equivalent `~/.pi`. pi also loads project-local `.agents/skills` (it appears in pi's project-trust prompt).
- **`.agents/skills` is the cross-harness Agent Skills location:** beyond opencode and pi, it is read natively by OpenAI Codex, Cursor, and GitHub Copilot (and VS Code via config). Deploying skills there — rather than to a runtime-specific path — keeps them portable across harnesses and prevents per-runtime forking. This is the Agent Skills convention (see `agentskills.io`); the `.agents/` parent directory is a de-facto/emerging standard (the Agent Skills spec itself scopes to the skill *format*, not the parent folder).

## Open questions

None (resolved):

1. **Failure semantics** → answered by snapshot/rollback: the destination is returned to its initial state and the script exits non-zero (initial-or-target, never partial).
2. **Basename preservation** → confirmed: `cp -r "$src" "$dst/"` for files preserves the basename at the destination.
3. **Count verification** → derived from post-copy `test -f`/`test -d` verification per target (directory → count files actually present; file → 1 if `test -f` passes, else 0).

## Related specs

### Depends upon (if applicable)
None.

### Enables (if applicable)
None.

### Extends (if applicable)
None.

### Supersedes (if applicable)
None.

## Technical details

- **Snapshot directory formula:** `${TMPDIR:-/tmp}/copyOpencodeToXDG.$$` — one snapshot root per invocation, keyed by PID, so concurrent runs use disjoint roots.
- **Snapshot before write:** each affected destination is snapshotted into the snapshot root before any deployment `cp`; destinations that did not exist initially are recorded as such, so rollback returns them to non-existent.
- **Trap registered early:** the `EXIT` trap is registered **immediately after the snapshot root is created — before the snapshot loop** — so even a failure *during* snapshotting is caught: the trap runs, the snapshot root is removed, and nothing is left behind.
- **Bookkeeping committed per target only after a full snapshot copy:** the per-target restore arrays (final destination path, snapshot key, existed-flag) are appended once that target's snapshot copy has completed. A mid-snapshot `cp` failure therefore leaves only fully-captured targets recorded — and since no deployment write has started yet, the trap's restore over them is a no-op-equivalent, never a partial restore.
- **Per-target verification:** after copying, run `test -f` (file target) or `test -d` (directory target) on each destination.
- **Restore on any verification failure:** a failed verification prints `error: verification failed …; restoring snapshot` and exits 1. Because cleanup lives in the `EXIT` trap, this and any `set -e`-triggered failure route through the same path: every recorded destination is returned to its initial state (recreated from its snapshot if it existed, removed if it did not) and no further writes proceed.
- **Snapshot root always removed on exit:** cleanup unconditionally ends by removing the snapshot root, on success and failure alike; the `SUCCESS` flag (set only after all verifications pass) is what distinguishes "cleanup only" from "restore + cleanup".
- **`--help`/`-h` pre-scan:** help is detected by scanning all arguments *before* any parsing or validation, so it short-circuits to usage + exit 0 regardless of its position — even when accompanied by otherwise-invalid arguments.
- The verification result is also what drives the truthful copy count reported to the user.

## Notes

- Size bumped **S → M** because the scope grew to include the project target, atomic snapshot/rollback, and `--dry-run` preview (each non-trivial).
