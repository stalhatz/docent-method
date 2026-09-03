---
modified_date: 2026-08-31
approaches: [atomic_state_changes, skills_location]
---

# Roadmap: code quality & maintainability of the system's own assets

## Long‑term ambition

This repo is a portable agentic development system that ships as "prompts and conventions only" (VISION) — and its own executable code is the first thing a user touches when adopting it. A deployment script that silently copies nothing and a documented `npm test` that fails out of the box directly contradict the "portable, installable" promise. Conversely, the prompt triplication across `opencode/`, `opencode_agentic/`, and `pi/prompts/` is the single largest maintenance risk in the repo: AP01 and MC01 both had to roll out to three variants by hand, and the variants have already drifted semantically (a whole section missing in `opencode/spec.md`; different stub-creation semantics in `opencode/roadmap.md`).

What we are trying to achieve, in order of leverage:

1. **Every code asset runs correctly and verifiably on any machine** — not just the author's (`copyOpencodeToXDG.sh` copies what it claims; `npm test` passes out of the box).
2. **The prompt triplication stops being the top maintenance risk** — a capability is authored once and reaches all three variants without manual copying, with the already-observed divergences reconciled.
3. **The repo's own review loops become its regression net** — the 65-assertion harness and the code-review skills make future capabilities cheap to ship across all variants.

## Assumptions & constraints

- Solo maintainer; **no CI**; git is the sole history mechanism (VISION working rules — no changelogs).
- **Directives over gates** and **"nothing installed"** (VISION): the system must not impose tooling on *managed projects*.
- **Explicit exception to "nothing installed" (user-approved 2026-08-27).** CQ04 introduces a **repo-internal generation tool** (Poetry + Python + Jinja2). This is a deliberate, documented exception to VISION's "nothing installed": the tooling is **maintenance-only and never ships to, nor is installed in, managed projects**. The generated prompt markdown is **committed**, so the repo continues to ship plain prompt files exactly as today — only the repository's own maintainers ever run the tool.
- **Variant parity** working rule: "a capability exists only when present in all variants." CQ04 must preserve parity, not merely reorganize files.
- No hard deadline; horizon of roughly two months.
- The executable surface is small: one bash script, one TypeScript extension, one test harness. No build pipeline exists; none should be introduced beyond the CQ04 generation tooling.

## Planned specs

The four specs below were created as stubs (`CQ01`–`CQ04`, category `CQ` = code quality) in parallel with this roadmap; each stub links back here. **Status as of 2026-08-30:** CQ01 has been elaborated, implemented, and QA-passed; CQ02–CQ04 remain stubs.

| Code | Spec | Scope | Effort | Status |
|---|---|---|---|---|
| [CQ01](../specs/code_quality/CQ01_deployment_script_robustness.md) | Deployment script robustness | `copy_to` file-vs-directory handling, `set -euo pipefail`, truthful copy counts, arg validation, post-copy `test -f` verification. Delivered superset (user-approved 2026-08-28): transactional snapshot/rollback, `--project <dir>` target, `--dry-run` preview | M | **implemented** (2026-08-30, QA-passed) |
| [CQ02](../specs/code_quality/CQ02_test_harness_portability.md) | Test harness portability | Resolve pi's install location dynamically (`require.resolve`-style, `PI_PKG_DIR` env override as fallback); `npm test` works out of the box | S | planned (stub) |
| [CQ03](../specs/code_quality/CQ03_extension_hardening.md) | Extension hardening | Remove the dead `UNRULED_TOOL_DEFAULT === "deny"` branch outright, shared bash-allowlist constants, `normalizePath` path-boundary fix, missing test cases; unknown-persona via env var → fail open with notify; README permission table → follow-up note | S | planned (stub) |
| [CQ04](../specs/code_quality/CQ04_prompt_single_source_of_truth.md) | Prompt single-source-of-truth | Poetry + Python + Jinja2 generation of the three prompt variants from a single source; committed output; `--check` drift detection | L | planned (stub) |

## Selected scenario — quick wins first

The three quick-win fixes (CQ01–CQ03) are independent of each other and of CQ04, small, and immediately verifiable by the user's own workflow. CQ04 is the only large item, so it is sequenced last, with its internal staging (audit → restructure → verify) shown in the Gantt. **Update (2026-08-30):** CQ01 is implemented and QA-passed — one day ahead of its planned window — so the sequence now resumes at CQ02.

| Scenario | Sequence | Benefits | Costs / risks |
|---|---|---|---|
| **A. Quick wins first** (selected) | CQ01 → CQ02 → CQ03, then CQ04 | `npm test` + deployment unblocked within ~1 week; regression tests exist *before* the big restructure; each change small and independently reversible | CQ04's payoff (cheap multi-variant rollouts) arrives last (~2 months) |
| B. Structural first | CQ04, then CQ01–CQ03 | Stops drift sooner | Broken test/deploy stays broken ~1 month; an L spec with no working test harness to verify against; restructure still needs the same divergence audit |
| C. Quick wins only, CQ04 deferred | CQ01 → CQ02 → CQ03 | Smallest investment; all *code* findings fixed | Accepts ongoing drift; every future capability re-pays the 3-variant rollout tax; observed divergences widen |

A fourth option — splitting CQ04 into a convention-only spec plus a deferred drift-checker — was considered and is **moot since 2026-08-27**: the generation-tooling mechanism is decided, CQ04 stays one coherent spec, and its built-in `--check` mode provides the drift detection.

**Rationale for A:** the blocking findings are about *trust* — the deploy script and the test workflow are the two things a new adopter runs first. Fixing them is days of work. CQ03 then hardens the extension and — critically — grows the test suite *before* CQ04, so the large restructure is executed against a working regression net. CQ04 is last not because it is least important but because it is the only large, restructure-heavy item, and its mechanism decision is already resolved.

```mermaid
gantt
    title Code Quality Roadmap
    dateFormat YYYY-MM-DD
    axisFormat %b %d
    section Quick wins
    CQ01 deployment script            :done, cq1, 2026-08-31, 3d
    CQ02 test harness portability     :cq2, after cq1, 2d
    CQ03 extension hardening          :cq3, after cq2, 4d
    section Milestones
    M1 deploy + npm test restored     :milestone, m1, 2026-09-04, 0d
    M2 extension hardened, tests grown :milestone, m2, 2026-09-10, 0d
    section Structural debt
    CQ04 audit (divergence reconciliation) :cq4a, after cq3, 1w
    CQ04 restructure (templates + generate) :cq4b, after cq4a, 2w
    CQ04 verify (--check clean, MC01 preserved) :cq4c, after cq4b, 1w
    M3 prompts single-sourced, no drift :milestone, m3, 2026-10-08, 0d
```

## Spec-by-spec assessment

### CQ01 — Deployment script robustness (M) — implemented (2026-08-30)
- **Status:** implemented and QA-passed — integration suite [`tests/test_copyOpencodeToXDG.sh`](../tests/test_copyOpencodeToXDG.sh), 9 test groups / 54 assertions, 54/54 green (2026-08-30). Implemented at commit 2415b1a (tagged `specs/code_quality/CQ01_deployment_script_robustness.md/implemented`). The implementation conforms to the two approaches captured along the way: [atomic state changes](../approaches/atomic_state_changes.md) and [skills location](../approaches/skills_location.md) (declared in this roadmap's frontmatter).
- **Value:** fixed a real, user-visible failure (`./opencode.jsonc` was never deployed; the script lied about it — bug introduced in commit 44c7604, now fixed). The repo's "deploy me" story is restored.
- **Risk:** was trivial; realized trivially — bug provenance known, fix test-covered.
- **Effort / worthiness:** ~half a day budgeted; the delivered superset took ≈3 days (2026-08-28 → 08-30). Worth it.
- **Maintainability:** strict mode + truthful counts + snapshot/rollback make future edits fail loudly (or roll back) instead of silently.
- **Dependencies:** none.
- **Scope (confirmed 2026-08-27):** post-copy `test -f` verification is **in scope**; stale-file cleanup (rsync-style sync semantics) is **explicitly out of scope** — the script remains a copy, not a sync.
- **Delivered scope (expanded 2026-08-28, user-approved):** beyond the confirmed scope above, the rewrite added **transactional snapshot/rollback deployment** (destination always ends at its initial or intended target state, never partially deployed), a **`--project <dir>`** target following each runtime's project-local conventions, and a **`--dry-run`** preview. The snapshot/rollback mechanism **supersedes** the earlier stale-file note: sync is still not performed — atomicity is achieved through rollback, not deletion. Size bump S→M recorded in the spec's Notes.
- **Roadmap impact:** this is the "deploy restored" half of milestone M1; M1 completes once CQ02 lands `npm test`.

### CQ02 — Test harness portability (S)
- **Value:** restores the *documented* workflow (`npm test`, `pi/README.md` lines 67–71). The hardcoded `/home/stalhatz/.local/...` default is the portability antithesis of this repo's promise.
- **Risk:** low; the env-var override proves the mechanics work — only the default resolution is wrong.
- **Effort:** ~half a day.
- **Maintainability:** removes a machine-specific dependency from a package meant to be `pi install`-ed anywhere.
- **Dependencies:** none. **Prerequisite for CQ03's added tests to be runnable**, hence ordered before it.
- **Scope (confirmed 2026-08-27):** resolve pi's install location via `require.resolve`-style lookup, keeping the existing `PI_PKG_DIR` env override as fallback. Also fold in the redundant `process.env.PI_PERSONA` line (test.cjs L12) — the initial value is immediately overwritten by the first `/persona` switch.

### CQ03 — Extension hardening (S)
- **Value:** removes a misleading dead branch (the `UNRULED_TOOL_DEFAULT === "deny"` check at L208–210 is unreachable while the constant is hardcoded to `"allow"`, and the comment promises "ask"/"deny" semantics that silently don't work), dedups the 4 duplicated bash allowlists (orchestrator & debugger identical; projectplanner/roadmap/versionner share `["git *","ls *","find *"]`), fixes a `normalizePath` boundary bug (`/home/user/proj2/x` is incorrectly stripped when cwd is `/home/user/proj`), and closes real test gaps — unknown-persona **fail-open** via env var is a security-relevant finding.
- **Risk:** low–medium; it is the security-sensitive file in the repo. Mitigated by growing the test suite in the same spec.
- **Effort:** 2–4 days.
- **Maintainability:** the PERSONAS table is already advertised as "the whole maintenance surface" (header comment); dedup makes it actually true.
- **Dependencies:** CQ02 (tests must be runnable before new assertions are added).
- **Scope (confirmed 2026-08-27):**
  - The dead `UNRULED_TOOL_DEFAULT === "deny"` branch is **removed outright** — the never-used "ask"/"deny" semantics are not implemented.
  - Unknown persona set via env var (e.g. misspelled `PI_PERSONA`) → **fail open but notify**, consistent with the current `off` behavior; covered by a new test case.
  - The README permission table (a second prose copy of the same PERSONAS data) is **out of scope for CQ03 proper**; recorded as a follow-up note so it does not silently re-drift.

### CQ04 — Prompt single-source-of-truth (L)
- **Value:** highest long-term leverage. The drift is already semantic, not cosmetic; every future capability (AP01/MC01-style) currently pays a 3-variant rollout tax, and MC01's "variant parity" checklist is exactly the kind of manual process this should automate.
- **Risk:** highest of the four — it restructures the system's own *product*. Contained by doing it last (after CQ03's regression net exists) and by its internal staging below.
- **Effort:** L (≈3–5 weeks solo, dominated by the audit and reconciliation).
- **Maintainability:** the entire point — but only if the generated output stays authoritative, which is what `--check` enforces.
- **Dependencies:** none technically; practically on CQ02/CQ03 for a working harness. The audit stage is an internal dependency of the restructure stage.

**Mechanism (decided 2026-08-27): Poetry + Python + Jinja2 generation tool, repo-internal only.**

- `pyproject.toml` — project metadata; sole dependency `jinja2`.
- `generate.py` — the manifest (which templates render to which variant paths) and the render loop; `--check` mode diffs freshly generated output against the committed files (drift detection, usable locally and in any future CI).
- `templates/` — a tree of **base templates** with `{% block %}` slots for the shared prompt body, **per-variant child templates** (`opencode_agentic`, `opencode`, `pi`) expressing only their deltas (e.g. `mode: subagent` vs `primary`, frontmatter shapes, the `opencode/` embedded capture directive + its sync notes, pi's frontmatter-less headers), and **shared partials** for reused fragments.
- **Canonical variant: `opencode_agentic/` is the single source of truth** (fullest variant); `opencode/` and `pi/prompts/` are Jinja2 children expressing only their deltas.
- **Generated files are committed** — the repo still ships plain markdown; managed projects are unaffected.
- This tool is the **explicit, user-approved exception to VISION's "nothing installed"** recorded in the constraints above.

**Staging (internal to the spec):**

1. **Audit** — reconcile the observed divergences per prompt kind against `opencode_agentic/` as canonical: restore the missing "Creating a stub spec" section in `opencode/spec.md`, unify the step-7 stub-creation semantics in `opencode/roadmap.md`, and settle the wording drift ("through the orchestrator and the `approach` subagent" vs "directing the user to switch to the `approach` agent", punctuation drift, etc.).
2. **Restructure** — author base templates + child templates + partials; generate and commit all three variants; delete the now-redundant manual sync notes.
3. **Verify** — `--check` is clean; a working-tree diff shows no unintended semantic changes; **MC01's gating behavior is preserved verbatim**.

## Relationship to existing specs

Overlap check against all existing/planned specs and git history (2026-08-27) — **no overlap requiring merge or re-scoping**:

- **[AP01](../specs/approaches/AP01_approaches_directory.md) (implemented)** — no overlap with the planned specs; touchpoint only: AP01's `approaches/` layer now exists, and two theme documents it hosts directly constrain this roadmap's deployment work — [atomic_state_changes](../approaches/atomic_state_changes.md) and [skills_location](../approaches/skills_location.md), both realized by CQ01 and declared in this roadmap's frontmatter.
- **[MC01](../specs/minimal_configuration/MC01_directory_existence_gating.md) (implemented)** — touchpoint only: MC01 edited the same prompt files CQ04 restructures. **CQ04 must preserve MC01's implemented gating** (directory-existence gates in the orchestrators, spec/roadmap workflow steps, capture-directive gating) — a constraint on CQ04's spec, not duplicated scope.
- **[document coherence roadmap](document_coherence.md) (new, 2026-08-31)** — conceptual neighbour, not overlap: the old DC01 stub was superseded 2026-08-31 and its coherence *duties across managed project document kinds* (vision↔roadmap↔spec↔plan↔approach) are now DC02 of that roadmap; CQ04 = eliminating this repo's *own prompt-file triplication*. They meet at one point: CQ04 makes DC-style manual syncing unnecessary for prompt files, and DC03 sequences its rollout after CQ04. Cross-referenced both ways.
- **[DM01](../specs/discovery_moments/DM01_discovery_moments.md) (stub)** — no overlap.
- **[SO01](../specs/spec_organization/SO01_spec_directory_organization.md) (stub, new 2026-08-27)** — no overlap; documents the spec-directory-organization convention (specs grouped into category directories) that this roadmap's spec links now follow.
- **Git history** — no prior code-quality/refactor work; all findings verified at HEAD (8cd7f3a); the `copy_to` bug originates in 44c7604 and is fixed by CQ01, landed at commit 2415b1a (script, spec, test suite, `approaches/`).

## Defer/drop candid assessment

**Update (2026-08-30):** CQ01 is delivered — the judgement below is confirmed for it; it stands unchanged for the remaining three.

All four specs are warranted. The only one that could be **deferred** is CQ04 — but the already-observed semantic divergence (missing section, changed step-7 semantics) is concrete evidence that deferral means accepting progressive drift. If no further multi-variant rollouts are expected, Scenario C is defensible; if they are (and AP01/MC01 suggest they will keep coming), CQ04 is the highest-leverage item on this roadmap.