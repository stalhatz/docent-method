---
code: SO04
size: medium
maturity: 8
modified_date: 2026-12-04
approaches: [spec-semantics, planning-document-layers, meta-managed-separation]
implemented_git_tag: specs/spec_organization/SO04_spec_maturity_score.md/implemented
---

# Spec maturity score

## Introduction

A spec is a statement of intention, and intentions start vague. One spec is a one-line note that a need exists; another has had its scope and behaviour argued out line by line; a third still carries a question only the user can answer. Anyone deciding what to work on next — the person choosing what to tackle and the agents recommending candidates — currently has to reread the text and re-derive how ready each spec is. The cost lands both ways: planning a spec whose feasibility is still unknown spends effort on questions only the user can settle, while treating a ready spec as unfinished leaves a safe slot unused.

This spec gives every non-implemented spec a **maturity score** it must carry: a small, user-readable judgement held in its frontmatter, running from 1 (feasibility unknown; unclear that this is a good spec or a good use of resources) to 10 (a great spec, ready for planning). The score serves whoever selects work — the user choosing what to tackle, the agents recommending candidates, and the unattended sessions of Non-interactive Sessions (NS01), whose selection already reads a maturity field for its elaboration axis and waits only on the field itself. It adds a field, not a document and not a gate: the [Spec Semantics](../../approaches/spec-semantics.md) theme's discipline applies — no new mandatory artifact, only a constraint on the spec the user already writes. The [Planning Document Layers](../../approaches/planning-document-layers.md) theme already houses a spec's effort and estimate ground truth in its frontmatter, where the size field is the degenerate form; maturity is a different kind of datum and sits beside size without replacing or subsuming it.

## Current state

Specs carry an identity code, a size, a modification date, an optional list of constraining themes, and an implementation marker once implemented. None of these states how ready a spec is to be planned. The only maturity proxy is format: a spec is either a stub, which "must first be elaborated", or a full spec, which selection treats as plannable. That conflates shape with readiness — a full spec can still contain questions only the user can settle, and a well-elaborated stub can be closer to planning than a sprawling full spec with an unresolved feasibility question.

Selection therefore re-derives readiness by reading. The candidate-listing skill classifies specs, computes dependency readiness from the declared dependencies, notes the size and counts open questions while scoring its rationale, and presents a table of code, name, dependencies, and rationale. The single-pick skill shortlists and weighs those signals and names one of three terminal next actions — plan this spec, elaborate the stub first, or answer its open questions before planning. Nothing in the spec states readiness directly, and nothing anchors an elaboration proposal to how far the spec's deliberation has actually come.

The non-interactive sessions draft, Non-interactive Sessions (NS01), already declares this spec as a dependency and already reads a maturity field in its elaboration axis; only the field itself is outstanding on disk.

Nothing today stops a spec whose feasibility is unknown from being planned, and nothing gives the user an at-a-glance answer to "is this ready?" other than rereading the whole document. Implemented specs are frozen with their content and carry no readiness record from their planning days.

## Target state

### 1. The field

Every non-implemented spec carries a **maturity** field: an integer from 1 to 10 inclusive, written in the spec's YAML frontmatter alongside its size. There are no half values and no stored labels — the endpoint anchors are documentation the drafting agent judges against, not values written into the file.

The field records the spec's **intrinsic planning readiness** as judged at its last write: how far its deliberation has come, how confidently it can be planned, and how sound its feasibility and resource attribution look. It is not an effort estimate (that is size), not a priority signal, and not dependency readiness — the last is an external, computed axis derived from the dependencies a spec declares, and the field is named maturity rather than readiness precisely to keep the two apart. Size and maturity are orthogonal and reported separately: a small spec with unknown feasibility is immature, and a large spec with every decision fixed is mature. Neither value may be derived from the other, and the system takes no position on how a consumer weighs the two together.

The field is mandatory for non-implemented specs. The drafting agent computes and writes it as part of every spec write, the same way it writes size; a non-implemented spec without the field means the drafting agent failed that duty. The duty is a directive, never a mechanical gate: nothing blocks a write, and no writer may treat the field as a precondition. Implemented specs are outside the mandate and keep whatever score they froze with.

### 2. The scale

The scale is a plain integer from 1 to 10 plus criteria. There are no grouped ranges and no intermediate qualifications; the model interpolates across the scale between the endpoints.

| Score | Meaning |
|---|---|
| 1 | Feasibility unknown, or unclear that this is a good spec or a good use of resources — nothing to plan from. |
| 10 | A great spec, ready for planning: no question requiring the user is left open, the observable surface and the QA exercise are clear, and feasibility and resource attribution are sound. |

The scale is a judgement, not a measurement: adjacent scores may be equally defensible for the same spec, and the anchors exist so different agents and different sessions stay consistent about what the numbers mean. Scores may move down as well as up — elaboration that uncovers a new unknown lowers the score, and that is the field working as intended, not a defect.

Consumers may apply cut-offs over the score. Those cut-offs are operational and sit outside the scale, never part of what a number means; they are described under selection below.

### 3. Who sets and updates it

The **spec agent** assigns and updates the score as part of a spec write. The **user may set or override any value at any time**, and the user's value wins — the score is advisory metadata, never a decision taken away from the user. There is no separate confirmation round: the spec write itself is the confirmation.

- **At creation.** Every new non-implemented spec, stub or full, receives an initial score chosen against the anchors. The agent states the score and a one-line rationale in its report, so the user can correct it in the same turn.
- **On elaboration.** Whenever an elaboration session changes the spec's substance, the score is revisited and updated in that same write, the way the modification date is refreshed: one write, one current judgement. The score may rise or fall. It never changes on its own — no sweep, no timer, no background rescoring.
- **At implementation.** The score freezes with the spec as part of its historical record. An implemented spec keeps its last score; it is not updated afterwards, and no live selection treats it as a current judgement.
- **Freshness.** The field states the current judgement, not a history of judgements — Git owns history, and no score history is written into the file. Freshness rests on three cheap mechanisms: the update duty above; the currency-not-history rule; and an advisory read-time check — a consumer that finds the score contradicted by what is visible, such as a score of 10 beside a listed question requiring the user, surfaces the discrepancy to the user instead of silently trusting or correcting the number. Nothing about this check blocks, and nothing recomputes the score mechanically.

```mermaid
flowchart LR
    S["Stub or fresh spec"] --> E["Elaboration"]
    E --> R["Ready for planning"]
    R --> F["Implemented<br/>score frozen"]
    E -. "new unknowns can lower it" .-> S
```

### 4. How selection uses it

A selection surface may use a **threshold** over the score. The threshold is chosen by the consumer and stated where the selection happens — never implied — and it is the user who approves it. Specs at or above the threshold are offered as planning candidates; specs below it are offered for elaboration or for answering their open questions, never silently dropped. These proposals stay inside a selection the user initiated: no new discovery moment or solicitation is created, and Discovery Moments (DM01) continues to govern optional-layer offers only.

The threshold shapes recommendations only. A user who chooses to plan a below-threshold spec is always served — the score never blocks, gates, or freezes anything, in keeping with the system's directives-over-gates working rule. Selection listings show the score and its rationale beside the other signals, including the computed dependency readiness.

For non-interactive sessions, the field concretizes the session selection's elaboration-maturity axis: the per-session threshold is part of the user-approved mandate, specs below it are excluded from the approved set with stated reasons, and they may be surfaced for elaboration at selection time. Session mechanics — set approval, separate lines of work, the return judgment — remain owned by Non-interactive Sessions (NS01); this spec supplies the input only. The default readings are operational cut-offs, outside the scale and explicitly overridable: interactive planning recommendations favour 7 and above, while unattended admission treats 10 as satisfying the no-user-decisions floor outright, with the user free to admit lower scores by judgment. A consumer's stated threshold overrides the default.

### 5. Scope and lifecycle

The convention applies to specs drafted under the shipped prompts in managed projects, and this meta-repo dogfoods it for its own planned specs: the meta-managed-separation theme puts the shipped prompts in the instrument role, and this repository dogfoods the system where applicable. Implemented specs are **not backfilled** — a readiness judgement that was never made is not invented. Living planned specs gain the field lazily when next written, and stubs are scored when next touched; the same lazy migration applies to this meta-repo.

The field adds no new document, section, or gate: it is frontmatter plus drafting and selection guidance. The QA reuses the existing frozen-fixture harness, extended by one bounded mechanism change so it can carry this spec's own exercise and select the age that exercise covers; that extension stays inside this spec, flagged for the future testing roadmap, and is described under QA and Technical details.

## Observable surface

What the user sees:

- A spec draft or update arrives with a maturity line in its frontmatter and, in the agent's report, the score with a one-line rationale; the user can correct it in the same turn. This holds for new stubs as well as for elaborated full specs. A non-implemented spec written without the field is a drafting failure, not a tolerated state.
- Selection surfaces show the score beside the other signals; recommendations separate planning from elaboration or from answering open questions; below-threshold specs surface one of those non-planning proposals instead of disappearing; a user who overrides and chooses to plan a below-threshold spec is served anyway.
- A non-interactive session's proposed set excludes below-threshold specs with stated reasons, and the below-threshold ones may be offered for elaboration at selection time.
- An implemented spec shows its score frozen at implementation, and no live selection treats it as a current judgement.
- What does not happen is part of the surface too: no score changes without a spec write the user has seen; no background rescoring; no score blocks a planning decision. **(superseded by SO09 — retained as this feature's boundary; non-occurrence is no longer part of the observable surface)**

## QA

The exercise enabling good user judgement runs through the frozen-fixture harness defined by Frozen-Fixture QA (CQ05), on real fixture material rather than mocks. This spec covers one frozen toy age — the Init age, the empty, creation-time fixture where a project starts from nothing — and states that coverage explicitly, as CQ05 requires of every exercise owner.

Two bounded pieces are needed from the harness. The first is content: this spec ships its own exercise against the Init age. The second is a bounded mechanism extension, because the harness today carries a single hardcoded exercise owner and a fixed pair of ages; it must be able to carry more than one owner's exercise and to select the ages an owner covers. That is a mechanism change, not a rewrite of the harness contract: the self-containment, auto-run, auto-check, report, and no-blocking-gate rules of Frozen-Fixture QA (CQ05) stay exactly as they are. Exact anchors are under Technical details.

The exercise starts from the bare Init fixture and drafts three specs through the shipped drafting prompt: a stub, a lightly specified spec, and a fully specified spec. It compares their assigned scores and checks that the stub scores below the lightly specified spec, which scores below the fully specified one. It then elaborates the lightly specified spec — settling a question only the user could answer, filling in the observable surface and the QA exercise — and checks that the score rises in the same write that changes the substance, and falls when the elaboration uncovers a new unknown. It exercises selection: the fully specified spec is offered as a planning candidate, while the below-threshold specs are offered for elaboration or for answering their open questions instead of being silently dropped, and an explicit user instruction to plan a below-threshold spec is served. It injects a deliberate contradiction — a spec claims the top score while openly carrying a question only the user can answer — and checks that the consumer surfaces the contradiction rather than trusting the number. Finally it implements the fully specified spec and checks that its score freezes and drops out of live selection.

The human judge reads the assigned scores against the published anchors and rules whether the judgement held. The harness replays the mechanical checks — field present and in range, score updated in the write that changed the spec, no change after implementation. Void-function mocks are insufficient: the fixture project, its drafted specs, and the live prompt behaviour are the real material, and the user's judgement is the verdict. Because the implementation touches shipped prompts and the harness, the frozen-fixture gate runs before the work is presented as done; automation prepares the verdict, the user approves it, and a failing exercise is fixed rather than committed over.

## Open questions

The design questions carried by the earlier draft are settled below and are not reopened.

Resolved during elaboration (locked, not reopened):

- **The field is mandatory for non-implemented specs.** The drafting agent computes and writes it as part of the spec, the same way it writes size. A non-implemented spec without the field means the agent failed its duty; the duty is a directive, never a mechanical gate, and implemented specs are outside the mandate.
- **The scale is a plain 1–10 integer scale plus criteria.** No grouped ranges and no intermediate qualifications; the endpoint anchors at 1 and 10 define its meaning and the model interpolates between them. The two consumer thresholds — interactive planning defaults to favouring 7 and above, unattended admission treats 10 as satisfying the no-user-decisions floor — are operational cut-offs outside the scale and explicitly overridable.
- **Score authority.** The spec agent assigns and updates the score as part of a spec write; the user may set or override any value at any time; there is no separate confirmation round — the spec write is the confirmation.
- **Migration is lazy.** Living planned specs and stubs gain the field when next written; implemented specs are not backfilled.
- **Implemented-spec retention.** An implemented spec keeps its last score, frozen; the field is not deleted at implementation.
- **The QA owns a bounded harness extension.** This spec's exercise runs on the Init age, drafts a stub, a lightly specified spec, and a fully specified spec, and checks their scores order as expected; the harness gains a bounded mechanism extension to carry more than one exercise owner and select ages. The Frozen-Fixture QA (CQ05) contract is otherwise untouched.
- **The harness mechanism extension stays inside this spec.** It is not carved out into a testing-category (`TI`) spec now: it remains a bounded change inside this spec and is flagged for the future testing roadmap. Frozen-Fixture QA (CQ05) §8's convention that new harness mechanism work lives in a testing-category spec is acknowledged as a coherence touchpoint, not a blocker, and no `TI` spec is created now.

All questions are resolved.

## Related specs

### Depends upon (if applicable)

None.

### Enables (if applicable)

- Non-interactive Sessions (NS01) — a dependent draft that already declares this spec as a dependency and already reads the maturity field in its elaboration axis; this spec supplies the field, while NS01 owns the session mechanics that consume it. Only the field itself is outstanding.

### Extends (if applicable)

- [SO01_spec_directory_organization](../spec_organization/SO01_spec_directory_organization.md) – same category; Spec Directory Organization (SO01) fixed where specs live, this spec adds the maturity field to the spec metadata convention.
- [SO02_spec_semantics_prompt_imposition](../spec_organization/SO02_spec_semantics_prompt_imposition.md) – Spec-Semantics Prompt Imposition (SO02) is locked and untouched; this spec adds the maturity field to the template SO02 fixed. It does not take up SO02's deferred richer-frontmatter work: what SO02 deferred was richer *estimate* fields, while maturity is a readiness datum distinct from effort. Richer effort estimates stay deferred, per the planning-document-layers theme.

### Supersedes (if applicable)

None.

### Superseded by (if applicable)

- [SO09_qa_scope_and_dead_reference_purge](./SO09_qa_scope_and_dead_reference_purge.md) — supersedes only this spec's non-occurrence wording, now retained as a feature boundary; the described system is unchanged.

### Constrains / constrained by (if applicable)

- Constrained by the [Spec Semantics](../../approaches/spec-semantics.md) theme — this is a functional spec: it states an observable surface and a real-complexity exercise, and its verdict is the user's judgement at that exercise. The field is a directive datum, never a gate.
- Constrained by [SO03_spec_readability_prompt_imposition](./SO03_spec_readability_prompt_imposition.md) — the prompt wording this spec imposes obeys the readability bar: plain words, behaviour in notional prose, concrete anchors confined to Technical details.
- Constrained by [CQ04_prompt_single_source_of_truth](../code_quality/CQ04_prompt_single_source_of_truth.md) — the hand-rolled prompt deltas migrate into the generator unchanged when that work lands.
- Constrained by [CQ05_frozen_fixture_qa](../code_quality/CQ05_frozen_fixture_qa.md) — it gates this spec's shipped-prompt changes and supplies the exercise ground. This spec owns its exercise content and a bounded mechanism extension, which stays inside this spec and is flagged for the future testing roadmap; CQ05 §8's testing-category expectation is a coherence touchpoint, not a blocker.
- [DC01_relation_graph](../document_coherence/DC01_relation_graph.md) — the field stays flat, greppable frontmatter; no materialized index or derived file.
- [DC04_staleness_detection](../document_coherence/DC04_staleness_detection.md) — maturity is currency metadata, not history, like the modification-date stamp; no sweeps and no changelog.
- Roadmap membership: none yet — un-roadmapped at creation, like SO01 and NS01. A roadmaps discovery moment may fire at this spec's wrap-up.

## Technical details

Anchors for the implementation planner:

- **Template and prompt surface.** The guidance vehicle is the shared `#### Spec semantics for managed specs` subsection, present identically in all three variant trees (`opencode_agentic/spec.md`, `opencode/spec.md`, `pi/prompts/spec.md`); the `opencode/` variant's distinctive objects are its embedded directive twins, kept in sync per the established convention. The frontmatter template gains `maturity` in the order `code`, `size`, `maturity`, `modified_date`, `approaches`. The subsection must carry a compact version of the scale — the criteria, the two endpoint anchors, and the plain 1–10 integer rule — because a managed project cannot read this meta-repo's spec; the shipped wording must be self-sufficient for scoring. Prompt-bloat guard: the criteria plus the two endpoint anchors, not the full essay.
- **Selection surface.** The candidate-listing and single-pick skills (`skills/next-specs-candidates/SKILL.md`, `skills/best-next-spec/SKILL.md`) gain reading and reporting of the field. The candidate table's current columns are `Spec code | Spec name | Dependencies | Rationale for next`; a `maturity` column is new, added beside them. The single-pick recommendation keeps its three terminal actions — plan this spec, elaborate the stub first, answer open questions before planning — and uses the score to choose among the non-planning terminals for below-threshold specs rather than dropping them. Dependency-readiness classification is unchanged and stays computed from the `### Depends upon` list; maturity is reported beside it, never merged into it. The skills remain a single copy in `skills/`, deployed to `.agents/skills` per the skills-location principle — no variant triplication.
- **Session consumption.** The non-interactive session workflow consumes the field through its elaboration-maturity axis, with the threshold carried in the approved mandate. That workflow lives in the two orchestrator-bearing variant prompts (`opencode_agentic/orchestrator.md`, `pi/prompts/orchestrator.md`) plus the `opencode/` embedded twins, per Non-interactive Sessions (NS01)'s own parity map. NS01 is a dependent draft that already names this spec in its `### Depends upon` and cites the `maturity` field in its elaboration axis, so only the field itself is outstanding; this spec's implementation supplies it without altering session mechanics.
- **No materialized index, no mechanical gate.** The field is flat, grep-queryable frontmatter (e.g. `grep -l '^maturity:' specs/`); no index file, no scheduler, no sweep, no blocking behaviour. The only mechanical checks are field shape and range in the harness; the judgement stays a judgement. The mandatory duty under Target state §1 is a directive on the drafting agent, never a precondition that blocks a write.
- **Roadmap guard.** Roadmaps link to the field by reading specs; they must not copy it into their tables or aggregate it into a planning number, per the planning-document-layers theme.
- **CQ04 migration.** Hand-roll the deltas across the variant trees now; the Prompt Single Source of Truth (CQ04) generator absorbs them unchanged when it lands — mechanism, not content.
- **CQ05 harness extension and gate.** `tests/test_cq05_frozen_fixture_qa.sh` must pass before the prompt and harness changes are presented as done. Per CQ05's division of labour this spec owns its exercise content, and per CQ05's age-coverage rule it states its coverage explicitly: the Init age only (the creation-time exercise). The harness today hardcodes a single exercise owner and the fixed `developed mature` age pair (`COVERED_AGES="developed mature"`, with exercise executables named `cq03_stub_<age>.sh` under `tests/fixtures/cq05/exercises/`); the bounded extension lets it carry this spec's exercise and select the age that exercise covers. This spec's exercise executable and golden output live under `tests/fixtures/cq05/exercises/` alongside the existing owner's. The CQ05 contract is otherwise untouched: self-containment, auto-run, auto-check, per-age report, and the no-blocking-gate rule all stand.
- **Coherence touchpoint — CQ05 §8.** CQ05 §8 expects new frozen-fixture harness mechanism work to live in a future testing-category (`TI`) spec, while this spec needs a bounded mechanism extension to run its own exercise. That extension stays inside this spec rather than being carved into a `TI` spec now, and is flagged for the future testing roadmap; CQ05 §8's testing-category convention is a coherence touchpoint, not a blocker. This spec does not create or claim the testing-infrastructure roadmap.
- **Dogfooding and migration.** This meta-repo dogfoods the system where applicable rather than standing as a managed project of its own system (cf. the [Spec Semantics](../../approaches/spec-semantics.md) scope note). Its non-implemented specs gain the field lazily on their next write; implemented specs are not backfilled. This spec itself carries the field at this elaboration write (see the frontmatter above), as the mandatory duty requires.
- **Known data anomaly.** Implemented spec `specs/code_quality/CQ01_deployment_script_robustness.md` carries `size: M` rather than the expected small/medium/big token. Any shape or range discipline this field introduces will meet that existing anomaly; it is noted here, not fixed by this spec.
- **Category convention.** New code `SO04` in `specs/spec_organization/`: the change is a spec-metadata convention, sitting beside the directory convention (SO01), the semantics imposition (SO02), and the readability imposition (SO03); a single frontmatter field does not warrant a new category. SO01's category table already carries the SO row and needs no edit.
- **Terminology collision.** "Maturity" already names fixture ages in Frozen-Fixture QA (CQ05) and Discovery Moments (DM01); the field's meaning is a spec's deliberation readiness, distinct from a project's age. Prompt wording should keep the two senses unambiguous where both appear.
