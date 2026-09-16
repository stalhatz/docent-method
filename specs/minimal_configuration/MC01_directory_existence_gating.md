---
code: MC01
size: medium
modified_date: 2026-09-16
implemented_git_tag: specs/MC01_directory_existence_gating.md/implemented
superseded: true
---

# Directory existence as the adoption signal for optional layers

## Introduction

VISION.md principle 7 ("Use what you need") establishes the minimum workflow — a vision document plus specs — and treats everything else (roadmaps, project plans, approaches) as opt-in: agents may propose such documents when directly relevant but must never push. The agent prompts, however, contain routing steps that presuppose the user has adopted layers they never opted into: the orchestrators unconditionally route to the `projectplanner` subagent on every VISION creation, at spec QA wrap-up, and at roadmap acceptance, soliciting planning artifacts from users running the minimal workflow.

This spec closes that gap with a single, simple mechanism: **directory existence is the adoption signal**. If a layer's directory exists, agents may propose artifacts of that layer as they already do; if it does not exist, they do not propose that artifact kind at all. The mechanism is purely a gate on agent-initiated proposals — it never strengthens proposal behaviour into a duty, and it never blocks user-initiated work.

The spec absorbs the former stub `MC01` (minimal-configuration conformance), whose three prompt instances and open questions it answers and generalizes.

## Superseded by

[DM01_discovery_moments](../discovery_moments/DM01_discovery_moments.md) — flag-only discovery moments supersedes this specification in full. Every directory-presence conditional this spec introduced has been deleted and replaced by flag-and-moment governance. The `superseded: true` metadata and this pointer are the only changes to this frozen artifact; its body is otherwise untouched.

## Current state

Verified against the working tree on 2026-08-23.

**The three unconditional `projectplanner` routings**, identical in `opencode_agentic/orchestrator.md` and `pi/prompts/orchestrator.md`:

| # | Workflow | Step | Current wording |
|---|---|---|---|
| 1 | VISION | step 3 | "Check if objectives and ambitions are mature enough to be concretized into a project plan. If that's the case call the `projectplanner` subagent to elaborate a project plan" |
| 2 | Spec | step 14 | "Check with the `projectplanner` subagent if any updates to the project plan are needed" |
| 3 | Roadmap | step 9 | "When the user give you a thumbs up check with the `projectplanner` subagent if any updates to the project plan are needed" |

These fire on every run of their workflow regardless of whether the user has adopted roadmaps or a project plan.

**Audited wording (audit of 2026-08-23).** The systematic audit of principle-7-sensitive wording beyond the three routings surfaced four further change targets, all in the roadmap agent's and project planner's prompts:

| # | Instance(s) | File(s) | Current wording | Issue |
|---|---|---|---|---|
| A | 2 | `projectplanner.md` (both orchestrator variants) | "Force the user to define a hierarchy of short and mid term objectives if VISION.md does not do so" | aggressive verb; reads as pushing into structure (principle 7) |
| B | 5 | `roadmap.md` (all 3 variants) + `projectplanner.md` (both) | "Categorize specs and propose roadmaps especially if there are many specs not belonging to any roadmap" | unconditional proposal, fires even without `roadmaps/` |
| C | 3 | `roadmap.md` (all 3 variants) | "You should have and maintain multiple roadmaps at the same time" | "should" nudges toward a layer the user may not have adopted |
| D | 2 | `projectplanner.md` (both) | "You may also plan work that creates or updates approach documents…" | may propose approach captures even when `approaches/` is unadopted |

**AP01 is implemented** (commit 649deb2, tag `specs/AP01_approaches_directory.md/implemented`). The standing capture directive ("Capture horizontal decisions (approaches layer)") is live and **unconditional**: it sits in the Standing directives section of both orchestrators and is embedded in `opencode/spec.md` and `opencode/roadmap.md` (that variant has no orchestrator file). Agents may propose approach captures even in projects that have never adopted `approaches/`.

**Variant asymmetry stands:** the `opencode/` variant has no orchestrator, so it is unaffected by the three instances above; it carries only the embedded capture directives.

**VISION.md:** principle 7 contains no clause about respecting the user's preference to use only part of the documentation machinery; VISION.md's Future directions (line 51) still references the former MC01 filename.

## Target state

### Core rule: directory existence is the adoption signal

| Layer | Adoption signal | Gate open ⇒ agents MAY propose | Gate closed ⇒ agents |
|---|---|---|---|
| Approaches | `approaches/` exists | new approach captures (theme documents) | do not propose approach captures |
| Roadmaps | `roadmaps/` exists | new roadmaps | do not propose roadmaps |
| Project plan | `roadmaps/` exists | a project plan (`PROJECT_PLAN.md`) | do not propose a project plan |

The gate is **purely negative**: it subtracts agent-initiated proposals when a layer is unadopted. It does not (a) strengthen "may propose when directly relevant" into a duty, (b) alter the hard rule that nothing is written without explicit user confirmation, or (c) affect user-initiated work — a user who pitches a roadmap, asks to start capturing approaches, or asks for a project plan is always served, whatever the gate. The "no constant solicitation, no nudging" guardrails of principle 7 remain in force whenever a gate is open.

### The three instances become conditional

1. **VISION workflow step 3 — the one-time discovery proposal.** The unconditional maturity check is replaced by a single, bounded discovery proposal: once, right after the VISION document is created, the orchestrator proposes the project-plan layer (a project plan, which entails the roadmaps layer — a project plan is made of roadmaps). The proposal must be presented as a single, clearly-marked offer in a salient markdown format (e.g. a bolded line or blockquote) so it stands out from routine workflow text — added on 2026-08-23 from a QA finding. If the user declines, the orchestrator never raises it again unless a `roadmaps/` folder appears or the user initiates. This is the only discovery exception within MC01's scope; the extended-discovery idea is stubbed separately as [DM01_discovery_moments](../discovery_moments/DM01_discovery_moments.md).

2. **Spec workflow step 14 — conditional on `roadmaps/`.** Both the `roadmap` update check and the `projectplanner` check run only when a `roadmaps/` folder exists. Otherwise both are skipped silently — no `roadmap` or `projectplanner` invocation, no mention of roadmaps or the project plan. The sibling `spec` update check in the same step stays unconditional — specs are part of the minimal configuration (audit finding F-03/F-04).

3. **Roadmap workflow step 9 — conditional on `roadmaps/`.** Same condition. (In practice the roadmap workflow is reached through a user roadmap pitch, so the folder exists by then; the condition keeps the step consistent with step 14 and guards the edge case where the folder was later removed.)

### Audit findings folded in (audit of 2026-08-23)

Four wording changes across the roadmap agent's and project planner's prompts, all accepted by the user:

1. **"Force" → "Invite" (F-18/F-19).** In both `projectplanner.md` instances, the step "Force the user to define a hierarchy of short and mid term objectives if VISION.md does not do so" is softened to "Invite the user to define a hierarchy of short and mid term objectives if VISION.md does not do so" (equivalently "Propose a hierarchy…"). Only the verb softens: the surrounding roadmap discussion, the proposed roadmaps, and the user's right to defer remain unchanged.

2. **Conditional categorization step (F-13…F-17).** The step "Categorize specs and propose roadmaps especially if there are many specs not belonging to any roadmap" becomes "If `roadmaps/` exists, categorize specs and propose new roadmaps, especially if there are many specs not belonging to any roadmap." Applies to all five copies: `roadmap.md` (all three variants) and `projectplanner.md` (both instances). When `roadmaps/` does not exist, the categorization/proposal part is skipped silently; the surrounding landscape scan (read `VISION.md`, scan `specs/`, scan `roadmaps/`) stays — scanning is not proposing.

3. **"You should have and maintain" → "You may maintain" (F-20…F-22).** In all three `roadmap.md` variants, "You should have and maintain multiple roadmaps at the same time" becomes "You may maintain multiple roadmaps at the same time."

4. **Gate on planning for approaches (F-23/F-24).** In both `projectplanner.md` instances, the "Planning for approaches" clause gains the gate: the project planner may plan work that creates or updates approach documents "when `approaches/` exists or the user asks to start capturing." This mirrors the capture-directive gate (AP01 conditionality below) and preserves AP01's lazy materialization of `approaches/`.

Variant parity for these wording changes:

| Wording change | `opencode_agentic/` | `pi/prompts/` | `opencode/` |
|---|---|---|---|
| "Force" → "Invite" (projectplanner) | `projectplanner.md` | `projectplanner.md` | n/a — no projectplanner file |
| Conditional categorization (step 1) | `roadmap.md` + `projectplanner.md` | `roadmap.md` + `projectplanner.md` | `roadmap.md` |
| "should have and maintain" → "may maintain" | `roadmap.md` | `roadmap.md` | `roadmap.md` |
| Planning-for-approaches gate | `projectplanner.md` | `projectplanner.md` | n/a — no projectplanner file |

### The approaches capture directive becomes conditional (AP01 conditionality)

The standing capture directive (both orchestrators) and its embedded copies (`opencode/spec.md`, `opencode/roadmap.md`) fire only when `approaches/` exists — or when the user explicitly asks to start capturing, which then materializes the folder lazily on first confirmed capture per AP01. When the layer is unadopted, agents do not propose approach captures. User-initiated capture is unaffected: a user who states a horizontal decision and asks to keep it is always served.

### Bootstrap paths

- **approaches/**: user-initiated — the user creates the folder or asks to start capturing.
- **roadmaps/**: user-pitched roadmap (the roadmap workflow is already user-initiated) or the one-time discovery proposal.
- **Project plan**: the one-time discovery proposal or user initiation.

### VISION.md amendment (generic)

Principle 7 gains a generic closing clause: agents "must respect user preference to only use part of the documentation machinery." The amendment is deliberately generic — it mentions no directories, folders, or mechanisms. The directory-existence gating is a mechanism that lives in the agent prompts (this spec's target state), not in the constitution.

### Variant parity

| Variant | VISION step 3 (discovery) | Spec step 14 | Roadmap step 9 | Capture directive gate |
|---|---|---|---|---|
| `opencode_agentic/` | rewrite as one-time proposal | gate `roadmap` + `projectplanner` checks on `roadmaps/` | gate on `roadmaps/` | gate on `approaches/` |
| `pi/prompts/` | rewrite as one-time proposal | gate `roadmap` + `projectplanner` checks on `roadmaps/` | gate on `roadmaps/` | gate on `approaches/` |
| `opencode/` | n/a — no orchestrator, no VISION workflow | n/a | n/a | gate embedded copies in `spec.md` + `roadmap.md`, kept in sync |

The `opencode/` variant has no VISION workflow and no orchestrated spec/roadmap workflows, so there is no equivalent step to gate and no discovery proposal there. Parity holds in the sense that every step that exists in a variant carries the gate; the one-time discovery proposal lives only in the two orchestrator-bearing variants.

## Open questions

None — all open questions were resolved by the user on 2026-08-23. The resolutions are folded into the target state above:

1. **Full audit** — completed on 2026-08-23; all findings (F-03/F-04, F-13…F-17, F-18/F-19, F-20…F-22, F-23/F-24) are accepted and folded into the target state.
2. **Extended discovery mechanism** — moved to the new stub [DM01_discovery_moments](../discovery_moments/DM01_discovery_moments.md); the one-time project-plan proposal remains the only discovery exception in MC01's scope.
3. **Discovery proposal scope** — confirmed: the one-time proposal is project-plan-only (which entails roadmaps) and does not mention approaches.
4. **Naming** — confirmed: keep "Directory existence as the adoption signal for optional layers" and the filename `MC01_directory_existence_gating.md`.

## Related specs

### Depends upon (if applicable)
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) — implemented (commit 649deb2); provides the capture directive that this spec gates, and the lazy-creation rule preserved here. The three prompt instances this spec corrects exist in the current orchestrators.

### Enables (if applicable)
- [DM01_discovery_moments](../discovery_moments/DM01_discovery_moments.md) — stub; extends MC01's one-time discovery proposal with additional one-shot discovery moments at natural junctures across the optional layers.

### Extends (if applicable)
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) — makes its standing capture directive conditional on `approaches/` existing (or the user asking to start capturing). A deliberate extension of implemented behaviour through a distinct scope (gating), not a modification of AP01's capture mechanics.

### Supersedes (if applicable)
- The former stub `specs/MC01_minimal_configuration_conformance.md` (code MC01) is absorbed into this document: its file is renamed to the present filename and its content replaced. Its open questions are answered here: adoption signal = directory existence; AP01 conditionality = yes; rollout coordination = moot (AP01 already landed); naming and full audit = resolved on 2026-08-23 (see Open questions).

[DC01_document_coherence](../document_coherence/DC01_document_coherence.md) is unaffected — document coherence is orthogonal to proposal gating.

## Technical details

Gotchas for the implementation planner:

- **File manifest.** `opencode_agentic/orchestrator.md`, `pi/prompts/orchestrator.md` (three routings, dual step-14 gate, capture-directive gate); `opencode_agentic/projectplanner.md`, `pi/prompts/projectplanner.md` ("Invite" hierarchy wording, conditional categorization, planning-for-approaches gate); `opencode_agentic/roadmap.md`, `pi/prompts/roadmap.md`, `opencode/roadmap.md` (conditional categorization, "may maintain" wording — note that the two orchestrator-variant roadmaps are newly in scope); `opencode/spec.md` (embedded capture-directive gate, kept in sync with `opencode/roadmap.md`). Nothing else changes; `planner`, `builder`, `debugger`, `versionner` prompts are untouched (negative requirement, easy to miss).
- **Gate phrasing.** The gate must be phrased as directory existence (`roadmaps/`), never as "if the user has adopted a project plan" or "if a project plan exists" — per the user's decision, `roadmaps/` is the single adoption signal for both roadmaps and project plans.
- **Spec step 14 / Roadmap step 9 wording.** When the gate is closed, the step is skipped silently — no `roadmap`/`projectplanner` mention, no parenthetical hint. When open, keep current behaviour.
- **Step-14 dual gating (F-03/F-04).** In step 14 both the `roadmap` update check and the `projectplanner` check share the single `roadmaps/` gate; the sibling `spec` update check in the same step stays **unconditional** — specs are part of the minimal workflow, gating them would break it. Easy to over-gate: change only the two sibling lines.
- **"Invite" wording scope (F-18/F-19).** Only the verb softens in the hierarchy step. The surrounding roadmap discussion, the proposed roadmaps, and the user's right to defer are preserved verbatim; do not reword or drop neighbouring lines.
- **Conditional categorization phrasing (F-13…F-17).** The gate is directory existence (`roadmaps/` exists), matching the core rule. When closed, skip the categorization/proposal silently — the "read `VISION.md`", "scan `specs/`", "scan `roadmaps/`" lines in the same step stay unconditional (scanning is not proposing).
- **Planning-for-approaches gate (F-23/F-24).** Same condition as the capture-directive gate ("`approaches/` exists or the user asks to start capturing"), preserving AP01's lazy materialization. Phrase both gates identically so the planner does not introduce divergence.
- **One-time discovery proposal wording.** Must be explicitly bounded: "once, right after VISION creation"; "if declined, never again unless `roadmaps/` appears or the user initiates". Avoid a maturity-check frame that could read as re-triggerable. Present the proposal as a clearly-marked, salient offer (bolded line or blockquote), never buried in routine workflow text — a one-time proposal that is easily missed defeats its purpose.
- **Capture directive gate placement.** In the orchestrators, the gate belongs inside the existing Standing directives section (non-procedural), phrased as a condition on the directive. In `opencode/`, the two embedded copies must be updated identically and their sync notes kept accurate.
- **VISION amendment constraint.** The clause is generic ("must respect user preference to only use part of the documentation machinery") — no directories, no mechanisms in VISION.md. VISION.md is a preliminary draft (not yet ratified), so the amendment is a text change to a draft, not a ratified-constitution change.
- **VISION.md Future directions.** Line 51 references `specs/MC01_minimal_configuration_conformance.md` (stub); after this spec lands, that entry should point to the renamed file or be dropped. Handle in the same commit as the principle-7 amendment.
- **Don't over-correct.** The roadmap workflow's nudging toward stub specs stays out of scope — specs and stub specs are part of the minimal configuration (recorded in the absorbed MC01). AP01's consult-and-comply mechanics are not re-litigated here.
- **No strengthening.** No variant, step, or directive converts "may propose when directly relevant" into a duty. The gate only subtracts.