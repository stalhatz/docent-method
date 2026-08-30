---
modified_date: 2026-08-30
approaches: [atomic_state_changes, skills_location]
---

# Project Plan

## Objective hierarchy

_Why do we want this?_ This repo is a portable agentic development system that ships as "prompts and conventions only" (VISION). Its own executable assets are the first thing any adopter touches, and they have been undermining the product promise: a deployment script that silently copied nothing (**repaired — CQ01 implemented**) and a documented `npm test` that still fails out of the box. At the same time, the planning machinery itself has just become operational — `roadmaps/` now exists — so the project gains a layer that can sequence this repair work and everything after it.

_What are we trying to achieve?_ Two strands, in order of leverage:

1. **Restore trust in the system's own executable assets** (RM01 — code quality & maintainability): the deploy script becomes truthful, `npm test` works out of the box, the extension is hardened against its known findings, and the prompt triplication across `opencode/`, `opencode_agentic/`, and `pi/prompts/` is single-sourced so multi-variant rollouts stop being the repo's top maintenance risk.
2. **Make the planning machinery operational**: sequence the two un-roadmapped stubs — DC01 (document coherence) and DM01 (discovery moments) — behind RM01's restructure, so future capabilities ship through a coherent, roadmapped pipeline rather than accumulating as loose stubs.

### Assumptions & constraints

- Solo maintainer; **no CI**; git is the sole history mechanism (VISION working rules — no changelogs).
- No hard deadline; horizon of roughly two months from the RM01 kickoff (2026-08-31).
- **CQ04 generation tool** (Poetry + Python + Jinja2) is the user-approved exception to VISION's "nothing installed": maintenance-only, never ships to or installs in managed projects; the generated prompt markdown is committed.
- **Variant parity** must survive CQ04 — a capability exists only when present in all variants.
- VISION.md is a **preliminary draft** (not yet ratified); this plan projects against it and may need revision if ratification changes the hierarchy.
- The `approaches/` layer exists (since 2026-08-28) and constrains this plan's deployment-related work via two horizontal principles — **atomic state changes** and **skills location** (declared in the frontmatter). CQ01 was their first implementation.

## Roadmaps

### RM01 — code quality & maintainability (active; the repo's only roadmap; CQ01 implemented)

[roadmaps/code_quality.md](roadmaps/code_quality.md) carries four specs in its selected "quick wins first" scenario:

| Code | Spec | Scope (one line) | Effort | Status |
|---|---|---|---|---|
| CQ01 | Deployment script robustness | file-vs-directory `copy_to`, `set -euo pipefail`, arg validation + `--dry-run`, atomic snapshot/rollback deployment, `--project <dir>` target, post-copy verification with truthful counts | M | **implemented** (2026-08-30, QA-passed) |
| CQ02 | Test harness portability | dynamic install-location resolution; `npm test` works out of the box | S | stub |
| CQ03 | Extension hardening | dead-branch removal, allowlist dedup, `normalizePath` fix, unknown-persona fail-open-with-notify, test growth | S | stub |
| CQ04 | Prompt single-source-of-truth | Poetry+Python+Jinja2 generation of the three prompt variants from one source; committed output | L | stub |

CQ01's effort was bumped **S → M** mid-flight (user-approved 2026-08-28) when the spec grew to include transactional deployment, the project target, and `--dry-run` — the plan's scope line above reflects the delivered surface, not the original stub.

Dependencies within RM01: **CQ02 before CQ03** (the new assertions need a runnable harness); **CQ04 last** (a regression net must exist before the large restructure; internal staging: audit → restructure → verify).

### RM02 — document coherence & discovery (candidate, pending D2)

A proposed second roadmap would carry **DC01** (document coherence duties across managed-project document kinds) and **DM01** (extended discovery moments beyond MC01's one-time proposal). **SO01** (spec directory organization, new stub 2026-08-27) is likewise un-roadmapped and could join RM02 or a later conventions roadmap. RM02 is sequenced **after CQ04**: CQ04 restructures the very prompt files DC01/DM01-style work touches, and DC01's manual-syncing pain is partly eliminated by CQ04. RM02 is not created until the user decides (D2).

## Sequencing & dependencies

- **CQ01** — independent; immediate trust fix for the deploy story.
- **CQ02** — independent; prerequisite for CQ03's new tests, hence ordered before it.
- **CQ03** — depends on CQ02; the repo's security-sensitive file, mitigated by growing the test suite in the same spec.
- **CQ04** — last within RM01; practically depends on a working harness; internally staged audit → restructure → verify, with MC01's gating preserved verbatim.
- **DC01 / DM01** (RM02, pending D2) — after CQ04's verify stage, on the same prompt files CQ04 just unified.

## Decision points

| # | Decision | Status |
|---|---|---|
| D1 | Adopt the project-plan layer | **Resolved 2026-08-27** — accepted (this document) |
| D2 | **DC01/DM01: own roadmap (RM02), fold into RM01, or stay un-roadmapped?** | **OPEN — waiting on the user** |
| D3 | CQ04 mechanism | **Resolved 2026-08-27** — Poetry+Python+Jinja2, repo-internal, committed output; MC01 gating preserved verbatim |
| D4 | CQ04 defer vs. do (roadmap scenario A/C judgment) | **Recurring** — currently "do", scenario A selected |

> **Open question (D2):** Once RM01 lands, do DC01 and DM01 deserve their own roadmap (RM02), fold into RM01, or stay un-roadmapped stubs? Recommendation: separate RM02 after CQ04 — each roadmap keeps one coherent theme and the restructure window stays uncontaminated.

## Alternative scenarios

| Scenario | Roadmap sequence | Risk score |
|---|---|---|
| **A. RM02 as its own roadmap after CQ04** (recommended) | RM01: CQ01→CQ02→CQ03→CQ04, then RM02: DC01→DM01 | Low |
| B. RM01 only; DC01/DM01 stay un-roadmapped | RM01: CQ01→CQ02→CQ03→CQ04 | Low–medium |
| C. DC01/DM01 folded into RM01 | CQ01→CQ02→CQ03→CQ04→DC01→DM01 | Medium |

### Risks

- **Single-maintainer bandwidth vs CQ04's 3–5 weeks.** All scenarios concentrate on the L spec; slippage there pushes M3 and any RM02 window. Scenario A absorbs this best because RM02 never overlaps the restructure.
- **No CI.** CQ04's `--check` drift detection is local-only unless a future CI appears; drift can slip in between runs. Scenario A's verify stage is the mitigation.
- **Unratified VISION.** A ratification change could ripple into this objective hierarchy; the plan is a snapshot and will be revised if so.
- **CQ03 is the security-sensitive file.** Its changes (dead-branch removal, unknown-persona fail-open-with-notify) carry security-relevant behavior; mitigated by growing tests in the same spec.
- **Scenario C specifically:** coherence work landing inside the CQ04 restructure window conflicts with the same prompt files; risk of scope creep and merge/rework churn.

## Selected scenario

**A — quick wins first, RM02 after CQ04.** RM01 runs exactly as its roadmap already sequences it: CQ01→CQ02→CQ03 restore the two trust-building workflows (deployment, tests) within the first week, CQ03 grows the regression net, and CQ04 executes the large restructure against that net. RM02 (pending D2) then picks up DC01 and DM01 on the now-single-sourced prompt files, so coherence and discovery work starts from clean ground.

This serves the vision directly: the "portable, installable" promise is repaired before the structural debt is paid, and the planning machinery proves itself by sequencing two loose stubs into a coherent pipeline. RM01 is the crucial roadmap being pushed now; RM02 is its natural continuation, contingent only on D2.

**Progress (2026-08-30):** CQ01 is **implemented and QA-passed** — the sandboxed integration suite `tests/test_copyOpencodeToXDG.sh` passes 54/54 assertions — completing ahead of its planned window (baseline start 2026-08-31). It delivered the expanded, user-approved scope (atomic snapshot/rollback deployment, `--project` target, `--dry-run`; effort S→M) and is the first implementation of both `approaches/` principles (atomic state changes; skills location). The scenario's next spec is CQ02; M1's deploy-script half is already achieved.

### Milestones

| Milestone | Date | Content |
|---|---|---|
| M1 | 2026-09-04 | Deploy script truthful (**achieved 2026-08-30** via CQ01) + `npm test` restored (pending CQ02) |
| M2 | 2026-09-10 | Extension hardened, tests grown |
| M3 | 2026-10-08 | Prompts single-sourced, `--check` clean, MC01 preserved |
| M4 (pending D2) | 2026-10-29 | DC01 + DM01 elaborated and roadmapped |

### Diagrams

```mermaid
gantt
    title Project Plan
    dateFormat YYYY-MM-DD
    axisFormat %b %d
    section RM01 (Code quality)
    CQ01 deployment script                    :done, cq1, 2026-08-31, 3d
    CQ02 test harness portability             :cq2, after cq1, 2d
    CQ03 extension hardening                  :cq3, after cq2, 4d
    M1 deploy + npm test restored             :milestone, m1, 2026-09-04, 0d
    M2 extension hardened, tests grown        :milestone, m2, 2026-09-10, 0d
    CQ04 audit (divergence reconciliation)    :cq4a, after cq3, 1w
    CQ04 restructure (templates + generate)   :cq4b, after cq4a, 2w
    CQ04 verify (--check clean, MC01 preserved) :cq4c, after cq4b, 1w
    M3 prompts single-sourced                 :milestone, m3, 2026-10-08, 0d
    section RM02 (Document coherence / discovery — pending D2)
    DC01 elaboration                          :dc1, after cq4c, 2w
    DM01 elaboration                          :dm1, after dc1, 1w
    M4 coherence + discovery roadmapped       :milestone, m4, 2026-10-29, 0d
```