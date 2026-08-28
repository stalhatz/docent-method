---
code: CQ01
size: small
modified_date: 2026-08-27
---

# Deployment script robustness

## Introduction

`copyOpencodeToXDG.sh` deploys this repo's agent config to the XDG user directories. Its `copy_to` helper uses `cp -r "$src/." "$dst/"`, which fails for file sources: `copy_to ./opencode.jsonc ~/.config/opencode/` expands to `cp -r "opencode.jsonc/." ...`, which errors with ENOTDIR and silently copies nothing. The bug was introduced in commit 44c7604 and means the `opencode.jsonc` config is never actually deployed. Part of the [code quality roadmap](../roadmaps/code_quality.md).

## Current state

`copy_to` (copyOpencodeToXDG.sh L3–15) unconditionally copies `"$src/."`, which only works for directory sources. The file-source call sites (L21, L24 — `./opencode.jsonc`) fail silently. The script has no `set -euo pipefail`, no argument validation, and its copy count (`find ... | wc -l`, or `1` for a file) is not verified against reality.

## Target state

`copy_to` correctly distinguishes file from directory sources (`cp -r "$src"` vs `cp -r "$src/."`), reports truthful copy counts, and the script:

- runs with `set -euo pipefail`;
- validates its single optional argument (accepted: default/`agentic`/`pi`, rejecting anything else);
- verifies each deployment with a post-copy `test -f` (or `test -d`) check, failing loudly on mismatch.

Stale-file cleanup is **explicitly out of scope**: the script copies, it does not sync.

## Open questions

1. **Failure semantics.** Should a failed `test -f` abort the whole script, or continue deploying remaining targets and report a summary?
2. **`cp -r "$src"` filename collision.** For file sources, `cp -r "$src" "$dst/"` preserves the basename; confirm this is the desired destination naming.
3. **Count verification.** Should the printed count be derived from the `cp` result (e.g. `find` after copy), or is a `test -f`/`test -d` per target sufficient?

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
