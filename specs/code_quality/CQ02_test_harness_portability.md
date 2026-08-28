---
code: CQ02
size: small
modified_date: 2026-08-27
---

# Test harness portability

## Introduction

`pi/test.cjs` hardcodes a default `PI_PKG_DIR` pointing at `/home/stalhatz/.local/lib/node_modules/@earendil-works/pi-coding-agent` (L7–9). That path does not exist on this machine, so `npm run test` fails out of the box with MODULE_NOT_FOUND. The harness must locate pi's install directory dynamically so the test suite runs on any machine that has pi installed. Part of the [code quality roadmap](../roadmaps/code_quality.md).

## Current state

`test.cjs` computes `piPkgDir` (L7–9) as `process.env.PI_PKG_DIR || <hardcoded stalhatz path>`. On this machine the fallback is wrong and unresolved, so loading `jiti` (L10) throws. Separately, L12 sets `process.env.PI_PERSONA = process.env.TEST_PERSONA || "planner"` — but this value is immediately overwritten on the first `/persona` switch inside `persona()` (L53–58), making the line redundant dead weight.

## Target state

The harness resolves pi's install directory dynamically and keeps the env override as a fallback:

- resolution chain: `PI_PKG_DIR` env override → `require.resolve`-style resolution (e.g. resolve the `@earendil-works/pi-coding-agent` package path) → `npm root -g`-derived path → clear error if not found;
- the redundant `process.env.PI_PERSONA` line (L12) is removed, since the `/persona` runtime switch owns persona state.

## Open questions

1. **Resolution priority.** Should the env override rank above or below dynamic resolution? (Spec note: keep `PI_PKG_DIR` as an explicit override that beats automatic detection.)
2. **Error message.** What should the failure message be when pi is not found, to guide a user who simply has not installed pi?
3. **`npm root -g` on this box.** Confirm the actual global install location on this machine to validate the chain against a real path.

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
