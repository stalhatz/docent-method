---
modified_date: 2026-12-25
approaches: [atomic-state-changes, skills-location, runtime-idiom-parity, planning-document-layers]
---

# Project Plan

## Objective hierarchy

_Why do we want this?_ This repo is a portable agentic development system that is **agentic by default**: orchestration is first-class, and the same role-separated team runs in each of its two runtime variants (VISION): `opencode_v2/` and `pi/`. Its own executable assets are the first thing any adopter touches, and they have been undermining the product promise: a deployment script that silently copied nothing (**repaired — CQ01 implemented**; its mapping was re-scoped by CQ06 and CQ07 and by CQ08's retirement of the former V1 tree) and a documented `npm test` that failed out of the box (**repaired — CQ02 implemented**). At the same time, the planning machinery is operational — `roadmaps/` now carries two roadmaps — so the project has a layer that sequences this repair work and everything after it.

_What are we trying to achieve?_ Two strands, in order of leverage:

1. **Restore trust in the system's own executable assets** (RM01 — code quality & maintainability): the deploy script becomes truthful, `npm test` works out of the box, the extension is hardened against its known findings, and the prompt duplication across `opencode_v2/` and `pi/prompts/` is single-sourced so two-variant rollouts stop being the repo's top maintenance risk. The parity pair is `opencode_v2/` and `pi/`.
2. **Make the planning machinery operational** — partly fulfilled 2026-09-04: the machinery now carries two roadmaps (RM01 active; RM02 roadmapped via the accepted document-coherence roadmap, sequenced in its own file). The next sequencing act is executing RM02. **DM01** (discovery moments) landed implemented 2026-09-10 outside roadmaps — deliberately not part of RM02 — so capabilities keep shipping through a roadmapped pipeline rather than accumulating unsequenced.

### Assumptions & constraints

- Solo maintainer; **no CI**; git is the sole history mechanism (VISION working rules — no changelogs).
- No hard deadline; horizon of roughly two months from the RM01 kickoff (2026-08-31), extended to mid-November 2026 by this plan's best-effort calendar projections over RM02's dependency sequence (projections are observability, never commitments — VISION principle 6).
- **CQ04's mechanism is reopened (2026-09-16).** Its Poetry + Python + Jinja2 generator was the user-approved repo-internal tool when the mechanism was decided (2026-08-27); VISION's new **Capability sourcing** working rule now makes it a required first step to check rung (a) — whether either runtime already provides prompt composition or inheritance — and rung (b), a maintained plugin, before the shipped-code generator is kept (decision D3). It remains repo-internal, maintenance-only, never shipped to or installed in managed projects, with the generated prompt markdown committed.
- **Variant parity** must survive CQ04 — a capability exists only when present in both runtime variants, each realised in its runtime's native idiom (see [runtime-idiom-parity](approaches/runtime-idiom-parity.md)). Parity is owed over the two runtime variants, `opencode_v2/` and `pi/`.
- VISION.md is a **preliminary draft** (not yet ratified); this plan projects against it and may need revision if ratification changes the hierarchy.
- The `approaches/` layer exists (since 2026-08-28) and constrains this plan via three horizontal principles — **atomic state changes**, **skills location**, and, since 2026-09-16, **runtime-idiom parity** (all declared in the frontmatter). CQ01 was the first implementation of the deployment principles; runtime-idiom parity now governs the two-variant surface (`opencode_v2/`, `pi/`) and capability sourcing.

## Roadmaps

### RM01 — code quality & maintainability (active; CQ01–CQ02 implemented)

[roadmaps/RM01_code_quality.md](roadmaps/RM01_code_quality.md) carries four specs in its selected "quick wins first" scenario:

| Code | Spec | Scope (one line) | Effort | Status |
|---|---|---|---|---|
| CQ01 | Deployment script robustness | file-vs-directory `copy_to`, `set -euo pipefail`, arg validation + `--dry-run`, atomic snapshot/rollback deployment, `--project <dir>` target, post-copy verification with truthful counts | M | **implemented** (2026-08-30, QA-passed) |
| CQ02 | Test harness portability | dynamic install-location resolution; `npm test` works out of the box | S | **implemented** (2026-09-04, verified 66/66) |
| CQ03 | Extension hardening | dead-branch removal, allowlist dedup, `normalizePath` fix, unknown-persona fail-open-with-notify, test growth | S | stub |
| CQ04 | Prompt single-source-of-truth | Generation of the **two** runtime prompt trees from one source; committed output; mechanism reopened under Capability sourcing rung (a) | L | stub |

CQ01's effort was bumped **S → M** mid-flight (user-approved 2026-08-28) when the spec grew to include transactional deployment, the project target, and `--dry-run` — the plan's scope line above reflects the delivered surface, not the original stub.

Dependencies within RM01: **CQ02 done** (its runnable-harness prerequisite for CQ03 is now satisfied, so CQ03 is next); **CQ04 last** (a regression net must exist before the large restructure; internal staging: audit → restructure → verify), preserving **DM01's flag-and-moment governance** — not the now-superseded MC01's. **CQ05** (frozen-fixture QA harness, implemented 2026-09-06) supplies that regression net's fixture layer and **CQ06** retires the non-agentic tree and migrates that harness; both sit outside this table's original four rows (see "Newly created and un-roadmapped specs" below).

### RM02 — document coherence (active-candidate: roadmapped, not yet started; accepted 2026-09-04; first bars open 2026-09-07)

[roadmaps/RM02_document_coherence.md](roadmaps/RM02_document_coherence.md) carries five specs as stubs (DC01–DC05) and hosts **EL01** (project event log — a deferred stub, deliberately scoped beyond coherence). Its selected scenario A: DC01 → DC02 → DC04 → DC03 (after CQ04) → DC05. DC03's rollout is now **two-variant** (`opencode_v2/`, `pi/prompts/`). The plan does not redescribe the roadmap's content (VISION principle 4) — read it there.

With D2 resolved, the old "document coherence & discovery" candidate **splits**: the coherence strand is this roadmap; **DM01** (discovery moments) is explicitly *not* part of RM02 (the roadmap's relationship section says so) — it remains un-roadmapped by design, implemented 2026-09-10 outside any roadmap, and it now **supersedes MC01** (flag-and-moment governance replaces directory-existence gating). **SO01** (spec directory organization) likewise stays an un-roadmapped convention stub.

### RM03 — runtime harnesses (stub; research-only)

[roadmaps/RM03_runtime_harnesses.md](roadmaps/RM03_runtime_harnesses.md) is a research stub (provision survey + watchpoints; CQ06 variant-set limb and PI01 pi-limb inscribed, no testable specs yet).

### Newly created and un-roadmapped specs (2026-09-16)

The VISION repositioning created three specs. None is scheduled by this plan; their placement is pending (CQ06's placement relative to CQ04 is decision D5 below).

| Code | Spec | Scope (one line) | Where it sits | Status |
|---|---|---|---|---|
| CQ06 | Agentic-by-default deployment | Retire the non-agentic `opencode/` tree; make the orchestrated tree the default install; migrate CQ05's frozen-fixture harness | `specs/code_quality/` — not yet in RM01's table | new |
| PI01 | pi method parity | Automatic orchestration in pi's idiom + a model-readable capability catalogue, every gap sourced down the ladder | `specs/pi_parity/` — un-roadmapped | new |
| DO02 | Front-door repositioning | Remove the "nothing to install" / "leave your setup untouched" claims from `README.md` | `specs/outward_docs/` — un-roadmapped | new |

## Sequencing & dependencies

- **CQ01** — independent; immediate trust fix for the deploy story.
- **CQ02** — **implemented 2026-09-04** (verified 66/66); its runnable-harness prerequisite for CQ03 is now satisfied.
- **CQ03** — depends on CQ02 (now satisfied — unblocked, next); the repo's security-sensitive file, mitigated by growing the test suite in the same spec.
- **CQ04** — last within RM01; practically depends on a working harness; internally staged audit → restructure → verify, preserving **DM01's flag-and-moment governance** verbatim (**MC01 is superseded by DM01**; target corrected 2026-09-16). Its mechanism is reopened under Capability sourcing rungs (a)/(b) (decision D3).
- **RM02 economic core (DC01 → DC02 → DC04)** — conventions/markdown/template work; runs **before and alongside CQ04** (DC01 opens 2026-09-07), paying the cross-variant rollout tax on prompt/template edits — the accepted cost of the roadmap's scenario A.
- **DC03 (coherence subagent)** — the only RM02 item hard-gated on **CQ04's verify stage** (heaviest prompt surface; cheapest to author once prompts are single-sourced); DC05 follows. *(Tension surfaced 2026-09-16: DC03's own spec now calls this dependency "soft, advisory sequencing (not prerequisite)"; the plan retains the roadmap's hard gate pending the user's call.)*
- **SO01 / EL01** — no sequence: un-roadmapped loose stubs (EL01 hosted by RM02, deferred); each awaits its own elaboration decision. **DM01** — no sequence, closed: implemented 2026-09-10 outside roadmaps, and it supersedes MC01.
- **CQ06 / PI01 / DO02** — no sequence yet: created 2026-09-16 and un-roadmapped. CQ06's placement relative to CQ04 is an open decision (D5), not a scheduled change.
- **CQ08b** — no sequence: implemented 2026-12-25 as an un-roadmapped amendment to CQ08a (destination-side install manifest, pre-write transition report, bounded read-only drift warning; minor bump 0.29.0 → 0.30.0), claiming no roadmap row; no dependency, milestone, or decision point changes.

## Decision points

| # | Decision | Status |
|---|---|---|
| D1 | Adopt the project-plan layer | **Resolved 2026-08-27** — accepted (this document) |
| D2 | **DC01/DM01: own roadmap (RM02), fold into RM01, or stay un-roadmapped?** | **Resolved 2026-09-04** — the coherence strand got its own roadmap (RM02 = document coherence, supplanting the old DC01 stub); DM01 stays un-roadmapped by design — implemented 2026-09-10 outside roadmaps, explicitly not part of RM02 |
| D3 | CQ04 mechanism | **Reopened 2026-09-16** — the 2026-08-27 resolution (Poetry+Python+Jinja2, repo-internal, committed output) must be checked against Capability sourcing rungs (a) and (b) before the generator is kept; the preservation target is now **DM01's flag-and-moment governance** (**MC01 superseded by DM01**) |
| D4 | CQ04 defer vs. do (roadmap scenario A/C judgment) | **Recurring** — currently "do", scenario A selected |
| D5 | **Placement of CQ06 relative to CQ04** | **Open (raised 2026-09-16)** — proposal: retire the non-agentic tree before CQ04's restructure so the generator targets the final two-variant set; the plan's sequence is deliberately unchanged pending the user's call |

## Alternative scenarios

*Resolved 2026-09-04: A* — RM02 got its own roadmap; the coherence strand is roadmapped, DM01 stayed un-roadmapped (git holds the full history; this table is kept only as the historical form-view). RM02's internal sequence is governed by the roadmap's own scenario A, not by this table.

| Scenario | Roadmap sequence | Risk score |
|---|---|---|
| **A. RM02 as its own roadmap after CQ04** (recommended) | RM01: CQ01→CQ02→CQ03→CQ04, then RM02: DC01→DM01 | Low |
| B. RM01 only; DC01/DM01 stay un-roadmapped | RM01: CQ01→CQ02→CQ03→CQ04 | Low–medium |
| C. DC01/DM01 folded into RM01 | CQ01→CQ02→CQ03→CQ04→DC01→DM01 | Medium |

### Risks

- **Single-maintainer bandwidth vs CQ04's 3–5 weeks**, now also carrying RM02's economic core (DC01/DC02/DC04) in the same window — the accepted trade of the roadmap's scenario A; slippage on CQ04 pushes only DC03, the gated item.
- **No CI.** CQ04's `--check` drift detection is local-only unless a future CI appears; drift can slip in between runs. Scenario A's verify stage is the mitigation.
- **Unratified VISION.** A ratification change could ripple into this objective hierarchy; the plan is a snapshot and will be revised if so.
- **CQ03 is the security-sensitive file.** Its changes (dead-branch removal, unknown-persona fail-open-with-notify) carry security-relevant behavior; mitigated by growing tests in the same spec.
- **Prompt-file churn (old scenario-C concern, now partly accepted by design):** DC01/DC02/DC04 edit the same prompt/template surface CQ04 restructures and may be redone in its audit; bounded because those specs are small convention work and only DC03 waits for CQ04's verify stage.
- **CQ04's mechanism is reopened (D3).** If either runtime already provides prompt composition (sourcing rung (a)), the generator is not built and M3's single-source/`--check` framing changes shape; the reopening is a decision, and M3 is contingent on its outcome.
- **Non-agentic-tree retirement overlaps CQ04's audit.** CQ06 retires `opencode/`, whose per-variant divergences CQ04's audit currently reconciles; if CQ06 lands first that audit work is avoided, if it lands later the reconciled tree is deleted. Sequencing proposal raised (D5), not acted on.

## Selected scenario

**A — quick wins first; RM02's economic core alongside CQ04.** RM01 runs exactly as its roadmap already sequences it: CQ01→CQ02→CQ03 restore the two trust-building workflows (deployment, tests) within the first week, CQ03 grows the regression net, and CQ04 executes the large restructure against that net. RM02 (accepted 2026-09-04) starts its economic core — DC01, DC02, DC04, cheap convention work — before and alongside CQ04, and gates only its heaviest prompt-surface item, the DC03 coherence subagent, on CQ04's verify stage; DC05 follows. Internal sequencing is the roadmap's job — the plan defers to it (VISION principle 4).

This serves the vision directly: the "portable, installable" promise is repaired before the structural debt is paid, and the planning machinery proves itself twice — sequencing RM01's repair work, and maturing the coherence ambition from a loose stub into a full roadmap instead of letting it accumulate. RM01 remains the crucial roadmap being pushed now; RM02's execution is the next sequencing act.

**Progress (2026-08-30):** CQ01 is **implemented and QA-passed** — the sandboxed integration suite `tests/test_deployAgentSystem.sh` passes 54/54 assertions — completing ahead of its planned window (baseline start 2026-08-31). It delivered the expanded, user-approved scope (atomic snapshot/rollback deployment, `--project` target, `--dry-run`; effort S→M) and is the first implementation of both `approaches/` principles (atomic state changes; skills location). The scenario's next spec is CQ02; M1's deploy-script half is already achieved.

**Progress (2026-09-04):** the document-coherence roadmap was **accepted** as RM02 — superseding the old DC01 stub; six stubs created (DC01–DC05 plus EL01, hosted and deferred). VISION principle 3 was amended the same day to its advisory-machinery form; the roadmap's assumptions cite it. CQ01 status unchanged — implemented, QA-passed. **CQ02 is implemented and verified 66/66** — `npm test` works out of the box with zero knobs — so **M1's both halves are achieved** (deploy script via CQ01 2026-08-30 + `npm test` via CQ02 2026-09-04); the scenario's next spec is CQ03.

**Progress (2026-09-16):** VISION was repositioned to **agentic by default** and trimmed to **two variants** (`opencode_agentic/`, now `opencode_v2/`; `pi/`); the "nothing installed" positioning was retired; **MC01 is superseded by DM01**; **CQ04's mechanism is reopened** for Capability-sourcing rung (a); the `variant-scope` approach theme was replaced by **runtime-idiom parity**; and three specs were created — **CQ06** (agentic-by-default deployment), **PI01** (pi method parity), **DO02** (front-door repositioning). This plan has been re-synced to those facts; its sequence is unchanged, with two proposals (D5 and the DC03 gating tension) recorded for the user.

**Progress (2026-12-25):** **CQ08b is implemented** (minor bump 0.29.0 → 0.30.0; implementation tag `specs/code_quality/CQ08b_deploy_install_manifest.md/implemented`) — `deployAgentSystem.sh` now writes one destination-side install manifest per deployment root inside the atomic snapshot/verify/rollback boundary, prints a pre-write transition report from the prior manifest (with a Git-history pointer when versions differ), and emits a bounded read-only drift warning for prior-inventory files modified outside this deployer; the deployment integration harness grew to 542 assertions. The amendment claims no roadmap row, so the sequence, selected scenario, calendar bars, milestones, and decision points are unchanged.

### Milestones

| Milestone | Date | Content |
|---|---|---|
| M1 | 2026-09-04 | Deploy script truthful (**achieved 2026-08-30** via CQ01) + `npm test` restored (**achieved 2026-09-04** via CQ02) — **both halves achieved** |
| M2 | 2026-09-10 | Extension hardened, tests grown |
| M3 | 2026-10-08 | Prompts single-sourced, `--check` clean, DM01 governance preserved (contingent on D3) |
| M4 | ~2026-10-09 | RM02 economic core live — relation graph + coherence protocol + staleness stamps |
| M5 | ~2026-11-02 | Coherence detector live in both variants (DC03) |
| M6 | ~2026-11-16 | Section contracts — coherence checks read paragraphs, not files |

> M4–M6 are best-effort calendar projections over RM02's dependency sequence — observability, never commitments (VISION principle 6).

### Diagrams

```mermaid
gantt
    title Project Plan
    dateFormat YYYY-MM-DD
    axisFormat %b %d
    section RM01 (Code quality)
    CQ01 deployment script                    :done, cq1, 2026-08-31, 3d
    CQ02 test harness portability             :done, cq2, after cq1, 2d
    CQ03 extension hardening                  :cq3, after cq2, 4d
    M1 deploy + npm test restored             :milestone, m1, 2026-09-04, 0d
    M2 extension hardened, tests grown        :milestone, m2, 2026-09-10, 0d
    CQ04 audit (divergence reconciliation)    :cq4a, after cq3, 1w
    CQ04 restructure (templates + generate)   :cq4b, after cq4a, 2w
    CQ04 verify (--check clean, DM01 governance preserved) :cq4c, after cq4b, 1w
    M3 prompts single-sourced                 :milestone, m3, 2026-10-08, 0d
    section RM02 economic core (alongside CQ04)
    DC01 relation graph                       :dc1, 2026-09-07, 2w
    DC02 coherence duties and bounding        :dc2, after dc1, 2w
    DC04 staleness stamps                     :dc4, after dc2, 1w
    M4 graph + protocol + stamps live         :milestone, m4, 2026-10-09, 0d
    section RM02 machinery (gated on CQ04 verify)
    DC03 coherence subagent (2 variants)      :dc3, 2026-10-12, 3w
    M5 detector live in both variants          :milestone, m5, 2026-11-02, 0d
    DC05 section contracts                    :dc5, after dc3, 2w
    M6 checks read paragraphs not files       :milestone, m6, 2026-11-16, 0d
```