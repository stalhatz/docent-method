---
code: SO02
size: medium
modified_date: 2026-09-05
approaches: [spec-semantics, planning-document-layers]
implemented_git_tag: specs/spec_organization/SO02_spec_semantics_prompt_imposition.md/implemented
---

# Spec-semantics prompt imposition

## Introduction

The system has agreed what a spec *is* — the **"Spec semantics"** working-rule bullet in `VISION.md` (positive definition) with its negative boundary and rationale in `approaches/spec-semantics.md`, plus the size-ground-truth rule in `approaches/planning-document-layers.md` — but the shipped prompts and skills that must *enforce* that meaning in managed projects do not carry it yet. A managed project receiving today's prompts gets no observable-surface requirement, no three-way verdict routing, no QA realism floor, and no size ground-truth discipline; the semantics live in this meta-repo's VISION and approaches only. This spec imposes the agreed semantics on the shipped prompt/skill surface so every managed project drafts, judges, and estimates specs the same way.

## Current state

- `spec.md` (all three variants: `opencode_agentic/spec.md`, `opencode/spec.md`, `pi/prompts/spec.md`) carries no spec-semantics content. Its template frontmatter has the degenerate `size: <small/medium/big>` field and its body has Introduction / Current state / Target state / Open questions / Related specs / Technical details, but nothing requiring an observable surface, a QA exercise, a verdict-aware path, a no-split rule, or a soft siblings-only same-level expectation.
- `roadmap.md` is half done (commit `aeec28d`): `opencode_agentic/roadmap.md` already prohibits planning numbers and states that effort/size ground truth lives in each spec's `size:` frontmatter (link, never duplicate), with the planned-specs table carrying no effort/size column. Whether the `opencode/` and `pi/prompts/` twins carry the identical wording is unverified.
- `orchestrator.md` (two variants: `opencode_agentic/orchestrator.md`, `pi/prompts/orchestrator.md`; the `opencode/` variant has no orchestrator file) routes the build→QA flow through step 12 — the user runs an interactive E2E test to QA — but carries no three-way verdict routing: nothing tells it to send functional specs to user judgement, refactor/testing specs to automatic pass/fail, and documentation changes to explicit precise agreement only.
- `builder.md` (x3) is pure Red-Green-Refactor unit/integration with no QA-realism guard: nothing distinguishes void mocks (fine for unit/regression) from real-as-possible test data (required where a test exercises user-visible behaviour so later user E2E QA rests on something real).
- `planner.md` (x3) has a single-bucket Testing Strategy (unit or integration test per change) with no split between unit/integration (mocks ok) and QA-enabling (real data enabling user E2E, not automatic testing).
- `projectplanner.md` (x2 — orchestrator variants only) has no estimate-source line pointing effort/size ground truth at the spec frontmatter.
- Skills `roadmap-comparison`, `next-specs-candidates`, `best-next-spec` read `size` and reason about effort-vs-value with no spec-semantics guards (no no-split rule, no siblings-only same-level scoping, no verdict awareness).
- Positive/negative sources exist and are settled: the VISION "Spec semantics" bullet and `approaches/spec-semantics.md` (three-way taxonomy, no size-based splits, soft siblings-only same-level, QA realism floor), constrained further by `approaches/planning-document-layers.md` (spec is size ground truth; roadmaps link, never duplicate).

## Target state

The imposition covers the prompt/skill shipment to managed projects — the surface `copyOpencodeToXDG.sh` ships (prompts plus skills). This meta-repo dogfoods the semantics where applicable but is not itself governed by this spec beyond that.

Wording constraints apply to every delta below: say **QA-enabling** / **real-complexity QA exercise** / **enabling good QA** (theme language). Do not write "QA-demonstrating". No framework comparisons.

### 1. `spec.md` template (x3, primary change)

The spec-file template embedded in `spec.md` gains two sections, `## Observable surface` and `## QA`, in all three variants (`opencode_agentic/`, `opencode/`, `pi/prompts/`):

| Template element | Required content |
|---|---|
| `## Observable surface` | What the user (or an external observer) can see change. Absent or "none observable" marks the spec as a refactor/testing or documentation candidate rather than functional. |
| `## QA` | The real-complexity QA exercise that enables good user judgement of the surface above: what is exercised, with test data as real as possible. Void-function mocks are explicitly insufficient here (they remain fine for unit/regression). QA artifacts may be reused at gates but are not automatic testing. |
| `size:` frontmatter | Stays `small/medium/big` — the degenerate ground truth. No richer estimate fields in this spec. The spec is the size ground truth; roadmaps link, never duplicate. |
| No-split rule | A spec is never split to fit a size bucket. Minimization stops at notional conciseness ("what is this spec?" stays concisely answerable) and E2E testability (independently demonstrable surface). |
| Same-level | Soft expectation over siblings in the same roadmap/category only, never a cross-category or cross-roadmap gate. |
| Observable surface self-containment | `## Observable surface` plus `## QA` together must let a low-context reader grasp what the spec does without chasing references. Cross-spec references stay context-only. |
| Technical Details confinement | Concrete code/code-structure references (files, symbols, schemas, call shapes) live only in `## Technical details`. Behavioural sections speak of notional roles at the spec's level. |
| Citation format | Every spec referenced by code is cited at least once by name with code in parenthesis — e.g. Name (XX01) — so the code is greppable without breaking self-containment. |
| Introduction low-context rule | `## Introduction` writes from a VISION.md-level, low-context perspective: reformulating the need in first-principles terms before any project-local framing. |
| Planner-seam rule | The spec never fixes details belonging to the planner (general rule, cf. §8-E); Target-state language avoids naming the very objects code uses unless really needed, speaking instead of their notional role at the level the spec tackles. |

The surrounding `spec.md` guidance states the **three-way taxonomy** (not a dichotomy): functional specs carry observable surface plus real-complexity QA and are user-judged; refactor/testing specs are automatic pass/fail; documentation changes happen only on explicit precise agreement. Tests and docs are not functional — they keep their own verdicts.

### 2. Orchestrator verdict routing (x2) plus `opencode/` embedded twins

Both orchestrators (`opencode_agentic/orchestrator.md`, `pi/prompts/orchestrator.md`) gain verdict routing on the spec workflow: functional specs close through user QA judgement (existing step-12 interactive E2E moment, unchanged in shape); refactor/testing specs close on automatic pass/fail; documentation changes close only on explicit precise agreement. The routing is a directive over the existing steps, not a new gate or artifact.

The `opencode/` variant has no orchestrator file, so its embedded copies (`opencode/spec.md`, `opencode/roadmap.md`) carry the twin wording in their embedded directives, kept in sync with each other per existing convention.

### 3. `roadmap.md` (x3): verify plus effort reword

Verify all three `roadmap.md` variants carry the `aeec28d` wording (no planning numbers; effort/size ground truth lives in each spec's `size:` frontmatter — link, never duplicate; planned-specs table carries no effort/size column). Where a twin diverges, reword to match. No new roadmap semantics beyond this verification.

### 4. `projectplanner.md` (x2): estimate-source line

Both projectplanner prompts (`opencode_agentic/projectplanner.md`, `pi/prompts/projectplanner.md`; no `opencode/` twin exists) gain a single estimate-source line: effort/size ground truth belongs to each spec's frontmatter; the project plan links, never duplicates. No other projectplanner change.

### 5. Builder (x3) and planner (x3): narrow guards

- **Builder** does not auto-build any E2E harness. It stays Red-Green-Refactor unit/integration only. Its sole behavioral rule / output shape is narrow: where the plan's test exercises user-visible behaviour, it prefers real-as-possible test data over void mocks, so the later user E2E QA rests on something real. This is a managed-builder output shape motivated by a meta-approach, imposing no managed-approach reading duty. The interactive E2E QA itself stays user-in-loop per orchestrator step 12 — never builder-built, never automatic.
- **Planner's** Testing Strategy section splits in two: unit/integration (mocks acceptable) vs QA-enabling (real data enabling the user's E2E exercise, explicitly not automatic testing).
- No AP01 conflict: this is a baked-in output shape, not a consult-and-comply duty. The managed-planner/managed-builder remain approach-free (no managed-approaches read, no citation). Meta-planner stays excluded per AP01.

### 6. Skills guards

`roadmap-comparison`, `next-specs-candidates`, and `best-next-spec` each gain a short guard: respect the no-split rule (never recommend splitting a spec to fit a size bucket), scope same-level comparisons to siblings in the same roadmap/category only, and treat the spec's `size:` frontmatter as ground truth (link, never duplicate). No scoring-formula changes.

### 7. Sequencing and parity

Hand-roll the deltas across the three variant trees now; migrate them into the CQ04 prompt generator if and when CQ04 lands (CQ04 is mechanism, not content — it must preserve these semantics unchanged). Variant parity is required: a delta exists only when present in all applicable variants (x3 for spec/roadmap/builder/planner/skills; x2 for orchestrator/projectplanner plus the `opencode/` embedded twins where no orchestrator exists).

### 8. Self-contained notional targeting (A–E)

The `spec.md` guidance (x3, plus the `opencode/` embedded twins) gains a self-contained notional-targeting rule: a spec is intelligible on its own and fixes only what belongs at its level, leaving planner-owned details to the planner. This constrains the spec the user already writes and adds no new mandatory artifact, per the linked themes. The rule has five limbs, imposed as template guidance plus surrounding prose:

- **A. Self-containment.** References to other specs are context-only: helpful for tracing (via `## Related specs` links) but never essential to understanding what the spec does. The `## Observable surface` plus `## QA` pair carries the whole demonstrable claim, so the real-complexity QA exercise that enables good user judgement is legible without opening a second spec.
- **B. Technical Details confinement.** Concrete code/code-structure references (file paths, symbols, schemas, call shapes) are constrained to `## Technical details`. `## Current state`, `## Target state`, `## Observable surface`, and `## QA` speak of behaviour and properties in notional terms at the level the spec tackles; where a concrete anchor is really needed for the QA exercise to stay real-as-possible, it is named in `## Technical details` and alluded to notionally above.
- **C. Citation format.** All specs referenced by code are referenced at least once by name with code in parenthesis — e.g. Name (XX01) — so codes stay greppable and traceable while prose stays readable. `## Related specs` link syntax is unchanged.
- **D. Low-context Introduction.** `## Introduction` writes from a VISION.md-level, low-context perspective: an introductory reformulation of the need in first-principles terms (who it serves, what problem or opportunity motivates it) before any project-local framing. It links the governing theme where one applies, never pastes it.
- **E. Planner seam.** The spec never fixes details belonging to the planner. Target-state language avoids touching the very objects code uses unless really needed, speaking instead of their notional role at the level the spec tackles. Anything the planner must still decide stays open or appears under `## Open questions`, so deliberation outside the spec flows back into it rather than pre-empting it.

Variant parity (§7) applies to this delta like the others: it lands in all three `spec.md` variants, with the `opencode/` twin carrying it inside its existing embedded directives.

## Open questions

1. **Single spec vs split with DC01-Q5?** Should this imposition stay one spec, or split so that the estimate/size-ground-truth half joins the DC01 open question on estimates (DC01-Q5) while the verdict/QA half stays here?
2. **Sections vs frontmatter verdict?** Should the three-way verdict live only in the `## Observable surface` / `## QA` sections (a spec with no surface is self-marking as non-functional), or also as an explicit frontmatter marker for greppability?
3. **Size richer deferral host?** Given this spec keeps `size: small/medium/big` with no richer estimate fields, which future spec should own richer estimate frontmatter fields beyond the degenerate `size`, and where should that deferral be recorded per the planning-document-layers theme?
4. **Planner conflict route?** Closed — No conflict — shape-only; managed-planner carries no reading duty per AP01; meta-planner exclusion untouched.
5. **Dogfood QA method?** This meta-repo dogfoods the semantics where applicable — what QA exercise demonstrates this spec (e.g. a real managed-project prompt render, a real skill run over real specs), given void checks are insufficient for QA?
6. **Roadmap host?** Which roadmap hosts this spec, given it imposes horizontal semantics rather than delivering a vertical capability?

## Related specs

### Depends upon (if applicable)

None — the VISION bullet and `approaches/spec-semantics.md` sources are settled user decisions, not specs.

### Enables (if applicable)

- Future richer spec-level estimate fields (deferred work named by the planning-document-layers theme): this spec locks `size:` as the degenerate ground truth they will extend.

### Extends (if applicable)

- [SO01_spec_directory_organization](../spec_organization/SO01_spec_directory_organization.md) – same `SO` category; SO01 fixed where specs live, this spec fixes what the spec template and its enforcing prompts require.

### Supersedes (if applicable)

None.

### Touchpoints / constraints

- [CQ04_prompt_single_source_of_truth](../code_quality/CQ04_prompt_single_source_of_truth.md) – mechanism, not content: CQ04's generator must preserve these semantics unchanged when it absorbs the hand-rolled x3 deltas. Sequencing constraint only.
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) – No conflict — shape-only; managed-planner carries no reading duty per AP01; meta-planner exclusion untouched.
- [MC01_directory_existence_gating](../minimal_configuration/MC01_directory_existence_gating.md) – locked touchpoint: MC01 edited the same orchestrator/spec/roadmap files; this spec must preserve its gating unchanged.
- [DC01_document_coherence](../document_coherence/DC01_document_coherence.md) (Q5 estimate question) – possible merge/split partner for the size-ground-truth half; see Open questions.

## Technical details

- **Parity map.** x3 means `opencode_agentic/`, `opencode/`, `pi/prompts/`; x2 means the two orchestrator-bearing variants. The `opencode/` variant's lack of orchestrator and projectplanner files is structural, not a gap: cover it through the embedded twins in `opencode/spec.md` and `opencode/roadmap.md`, kept mutually in sync.
- **`opencode/` placement.** Embedded twin wording belongs inside the existing embedded directives (cf. the AP01 capture-directive precedent), not as new top-level sections, to avoid reshaping that variant's prompt architecture.
- **Grep verification.** Each delta must be verifiable by grepping the shipped trees for its marker phrase (observable-surface heading, QA-enabling split, verdict-routing line, estimate-source line, skill guard) across all applicable variants; a missing variant is a failed imposition.
- **No new artifact.** Per the spec-semantics theme, these are directives over existing prompts and skills: no new mandatory document, gate, or harness. The builder guard in particular must not be misread as authorizing an auto-built E2E suite.
