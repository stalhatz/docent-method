---
code: CQ02
size: small
modified_date: 2026-09-04
implemented_git_tag: specs/code_quality/CQ02_test_harness_portability.md/implemented
---

# Test harness portability

## Introduction

`pi/test.cjs` hardcodes a machine-specific absolute default for `PI_PKG_DIR`. On any machine where that path does not exist, the documented workflow (`npm test`, `pi/README.md` lines 67–71) fails out of the box with `MODULE_NOT_FOUND`. The harness must locate pi's install directory dynamically so the test suite runs on any machine that has pi installed. Part of the [code quality roadmap](../roadmaps/RM01_code_quality.md); completes the `npm test` half of M1 in [PROJECT_PLAN.md](../PROJECT_PLAN.md).

## Current state

`test.cjs` computes `piPkgDir` (L7–9) as `process.env.PI_PKG_DIR` or a hardcoded absolute fallback. Because the fallback points at a single machine's install location, it is inherently non-portable: on any machine where that path does not exist it is wrong and unresolved, so loading `jiti` (L10) throws. Separately, L12 sets `process.env.PI_PERSONA` from `process.env.TEST_PERSONA` or `"planner"` — but this value is never observed: every assertion runs inside a `persona()` block (L53–58) that switches via the `/persona` command handler before any `check()` runs, immediately overwriting whatever L12 set. L12 is redundant dead weight, including its `TEST_PERSONA` knob.

## Target state

The harness resolves pi's install directory dynamically at startup and keeps the env override as the highest-priority explicit opt-out. The redundant L12 line is removed in the same change.

Scope is exactly as confirmed 2026-08-27: dynamic resolution plus the L12 removal. No CQ03/CQ04 items.

**Resolution contract.** At harness startup, the harness determines `piPkgDir` by the following ordered chain, accepting the first candidate that validates:

| Priority | Candidate source | Validation before acceptance |
|---|---|---|
| 1 | `PI_PKG_DIR` env var, when set | Directory exists and the `jiti` loader entry beneath it is resolvable/loadable. When set but invalid, the harness fails immediately with an override-specific error (it does not silently fall through to auto-detection, which would mask a typo). |
| 2 | `require.resolve`-style lookup of the `@earendil-works/pi-coding-agent` package path from the harness's own module scope | Same validation: resolved directory exists and `jiti` entry resolvable. On failure, continue to the next step. |
| 3 | `npm root -g`-derived path: shell out to `npm root -g` at runtime and join with the package name | Same validation. On failure, continue to the error path. |
| — | Clear error when nothing validates | Error path below. |

Note on priority wording: the roadmap's Scope line calls the env override a "fallback". That phrasing is retained as "the override is retained", not as "ranked last". Explicit-beats-auto is the decided priority (2026-09-04): it preserves current behaviour (`env || default`) and matches standard explicit-overrides-automatic practice.

**Configuration surface (unchanged shape).** `PI_PKG_DIR` remains the sole supported override knob and keeps its current meaning (explicit install directory). `TEST_PERSONA` ceases to be a supported knob: it only fed the removed L12 line, which was never observed, so its removal has no behavioural change. Persona selection in tests is owned exclusively by the `persona()` runtime switch.

**L12 removal.** Delete the `process.env.PI_PERSONA = ...` assignment. Reason: `persona()` owns persona state — the extension initialises `activePersona` from the environment at load, but the first `persona()` switch overwrites it before any assertion executes, so the initial value is unobservable across all personas. No test expectation may depend on the pre-switch value.

**Error path behaviour.** When no candidate validates (pi simply not installed, or override invalid):

- print a single guiding message to stderr and exit non-zero;
- no stack dump (`MODULE_NOT_FOUND` / `jiti` throw must not leak to the user);
- the message covers both remedy paths: installing pi globally, or pointing `PI_PKG_DIR` at an existing install.

Provisional wording (needs user sign-off, see Open questions): pi package '@earendil-works/pi-coding-agent' not found. Install it with: npm i -g @earendil-works/pi-coding-agent — or set PI_PKG_DIR to its install directory (e.g. export PI_PKG_DIR=$(npm root -g)/@earendil-works/pi-coding-agent).

**No hardcoded paths.** The spec fixes no expected `npm root -g` output and retains no machine-specific default. The global-root step is runtime-determined on whatever machine runs the harness. Rationale: hardcoded defaults are inherently non-portable; the global install location varies by platform, package manager, and prefix configuration, so it must be resolved at runtime. This explicitly closes former Q3.

**Out of scope.** CQ03's new assertions and hardening, CQ04's restructure, and any change to what the 66 existing assertions assert about personas. This spec makes the harness runnable and portable; it does not change permission semantics.

## Open questions

1. **Error-message wording (provisional, needs sign-off).** Is the Target-state wording above acceptable, or is a shorter/differently-toned variant preferred? Constraint: whatever is chosen must keep both remedies (install vs override). Once confirmed, this question closes with no further elaboration.

Resolved during elaboration (2026-09-04):

- **Resolution priority → env override ranks above dynamic resolution.** Decided per orchestrator answer; roadmap "fallback" wording interpreted as "retained", not "ranked last".
- **Global-root location → resolved at runtime on the installing machine; no fixed path is specified.** No machine-specific absolute path is specified or retained.

## Related specs

### Depends upon (if applicable)

None.

### Enables (if applicable)

- [CQ03_extension_hardening](./CQ03_extension_hardening.md) – prerequisite: CQ03's added tests are only runnable once `npm test` works portably.

### Extends (if applicable)

None.

### Supersedes (if applicable)

None.

## Technical details

- **Ordered resolution with per-step validation.** For each candidate directory in the Target-state chain, the planner/builder must define "valid" as at minimum: the directory exists, and the `jiti` loader entry beneath it resolves and loads (so a stale directory that exists but contains no usable loader is rejected and either falls through for auto-detected steps or errors for the explicit override). The explicit-override step errors immediately on invalid rather than falling through.
- **Runtime global-root step.** Shell out to `npm root -g` at harness startup (builder persona can run npm), trim output, join with the `@earendil-works/pi-coding-agent` package name, then apply the same validation. The implementation must contain no machine-specific absolute paths, in code or in comments as expected values.
- **L12 removal mechanics.** Removal is a pure deletion with no replacement initialisation. Rationale for safety: the extension's load-time read of `PI_PERSONA` is superseded by the first `persona()` switch in every test flow before any `check()` observes state; verified across all persona blocks (orchestrator through off). `TEST_PERSONA` becomes inert and must not be reintroduced elsewhere in the harness.
- **Error path mechanics.** All resolution failures converge on one failure site that writes the guiding message to stderr and exits non-zero without rethrowing the underlying loader exception. An invalid `PI_PKG_DIR` names the override value as the culprit; a fully-unresolved lookup uses the provisional install-vs-override message.
- **Test plan.** The 66 existing assertions must still pass unmodified in expectation (only the loader preamble changes). Added portability cases, at minimum: env override respected when set to a valid directory; invalid override produces the override-specific error rather than silent fallback; missing pi (all steps fail) produces the guiding error on stderr with non-zero exit and no stack dump; L12 removal shows no behavioural change across personas (full suite green with and without the line, all personas exercised). The `npm root -g` step is verified with a mocked/stubbed global root plus a live happy-path run on any machine with pi installed.
