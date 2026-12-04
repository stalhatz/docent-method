---
code: SO07
size: medium
maturity: 10
modified_date: 2026-12-04
approaches: [spec-semantics, opt-in-skills, skills-location, questions-worth-asking]
implemented_git_tag: specs/spec_organization/SO07_spec_drift_pruning.md/implemented
---

# Spec drift pruning

## Introduction

Every project that runs on this system is steered by two teachers at once. One is the instruction the agent is given: the prompt that states what a spec is and how it should read. The other is the corpus the agent reads: the specs already on disk, which show that instruction applied. In practice the second teacher is often the stronger. An agent drafting a new spec copies the shape, the vocabulary, and the habits of the specs it has just read, and a corpus that has drifted teaches the drift more effectively than a prompt that forbids it. The result is quiet compounding: an old wording is imitated, the imitation becomes the next example, and the current rule loses ground without anyone deciding to abandon it.

This matters because the spec is the finest deliberate artifact in the method — the last place where what will be built is deliberately fixed before implementation (VISION principle 2). If the spec corpus stops demonstrating the current definition, the deliberation the method depends on erodes at its source. The people who pay are the user judging finished work against a spec, and the later developer or agent who reads the corpus as context and cannot tell which example still expresses the rule.

This spec adds the missing maintenance step: a demand-gated procedure that prunes text-level drift from a project's existing specs while leaving every spec's described system intact. It is not a new document kind, a new gate, or a new prompt. It is the procedure that makes the corpus keep teaching what the settled rules already say. The governing themes are [Spec Semantics](../../approaches/spec-semantics.md), which supplies the described-system/text line, and [Opt-In Skills](../../approaches/opt-in-skills.md), which places a demand-gated capability in a shared skill.

## Current state

The system has settled what a spec should be. The template fixes the section order and the meaning of each section. The readability bar requires plain expanded words, behavioural prose with concrete anchors confined to Technical details, and a demonstrable claim legible without chasing references. The maturity field records planning readiness for non-implemented specs and freezes at implementation. The freeze rule now sits on the described system, not the text: an implemented spec's scope, behaviour, constraints, and observable surface are frozen, while its wording, structure, terminology, citations, and presentation may be revised at any time. A described-system change needs an amendment spec; a defective, incomplete, or regressed implementation of an unchanged described system is a correction commit; and a false statement about what was implemented stays with a parenthetical correction. Those implementation-side routes belong to the code-conformance and versioning flow; this pass reads specs only and does not adjudicate them. The shipped spec-drafting guidance now states this rule, and the freeze spec's own text records it.

What has not changed is the corpus that guidance is read against. Many existing specs were written under earlier definitions, and they still carry the old shape and the old words. The drift is not random; it clusters into classes:

- **Structural.** A full spec may predate the observable-surface and QA pair; a stub may have grown full-spec sections; a heading may be missing or renamed; a supersession may be recorded in one of the two required places but not the other; a frontmatter key may sit outside the current order.
- **Readability.** Behavioural prose may lean on file paths, line ranges, symbol names, or compressed private terms; an Introduction may open on code rather than on the problem; a claim may need a second document to be understood.
- **Semantic (internal).** A spec's own sections may contradict each other; a status claim may be contradicted by another spec's frontmatter or by the roadmap; a maturity score may be missing on a planned spec or contradicted by a visible open question; a statement about what a rule permits may still use the retired freeze vocabulary.
- **Overlap and link.** A cross-reference may point at a moved or renamed spec; a Related-specs entry may sit under the wrong heading; two specs may repeat one passage instead of linking.
- **Terminology.** The corpus still uses the retired freeze vocabulary — content, immutable, cannot be altered — and retired runtime names, even where the rule they describe has moved on.

The freeze spec enumerated the implemented specs that carry the old wording and left them for this work; its enumeration is the starting evidence, not a complete census. The exact anchors live in that spec's own technical section, and they move as files are edited, so a pruning pass must re-read rather than trust a stored list.

The skill landscape does not cover this. The existing analysis skills select the next spec, compare roadmaps, review committed code against specs or for quality, list stubs, and normalize agreed names. None reads a spec's text and prunes it back toward the current definition. The closest neighbour, code conformance review, asks whether the code matches the spec; this asks whether the spec still demonstrates the current spec definition. The prune never reads code, runs tests, or checks whether the implementation matches; that comparison is code conformance review's job, and this skill stays on the text side of it. The vocabulary pass owns which name a recurring idea carries; this owns everything else about how the text presents the idea.

The prerequisite rule is now in force. What is missing is the procedure that applies it to the corpus — one spec at a time and across all specs — with a report-only mode for inspection and a hard stop whenever a proposed edit would change what a spec promises.

## Target state

### Two shared skills

The capability is two shared skills, split by module boundary. `spec-drift-pruning` owns the per-spec pass: its `check` mode reports one spec without writing, and its `single` mode reports and applies the text-only fixes for one spec. `spec-drift-pruning-sweep` owns the corpus pass: its `check` mode reports the whole corpus without writing, and its `sweep` mode reports the corpus and then applies the batch of text-only fixes. The sweep is a thin caller: for each selected spec it invokes the single-spec pass, and it carries no separate pruning logic. The checklist, the guardrail, and the per-spec report shape live in `spec-drift-pruning`; the sweep owns the inventory, the corpus report, the batching, and the commit plan. This is the modular split the user chose: the single-spec pass is independently invocable, and the sweep can change its batching without touching the per-spec logic. There is no duplicated checklist: the sweep references the single-spec skill rather than copying it.

The report precedes the batch in both skills, so the safe default follows it: when a request names no mode and carries no apply verb, either skill runs its report-only mode and writes nothing. Explicit intent still selects its mode. In the single-spec skill an explicit "check" keeps the report-only mode, while "prune", "clean", or "fix" select the apply mode; in the sweep an explicit "sweep" selects the batch and "report" selects the report-only mode. Safety of the failure mode, not convenience, chooses the default: a wrong guess toward a write can edit many specs unattended, whereas a wrong report-only run costs one re-run.

Each of these two skills also states, in its own body, that it ships as a single file and bundles no helper file. The declaration uses harness-neutral wording: it names no runtime and assumes no particular skill envelope. Its purpose is that a reader neither hunts the skill's directory for bundled files nor attempts a privileged read to find them, because a loader that shows a sampled or empty file listing can read as "more files exist but were not shown". Only these two skills carry the declaration; the other ten shipped skills are unchanged.

### Who runs it

The orchestrator mediates every user interaction. The per-spec pass runs in a fresh `spec` subagent context, one spec per context, so one spec's drift and one spec's vocabulary do not bleed into another's edit. The single-spec skill can be invoked on its own; the sweep skill invokes it once per selected spec. The subagent returns its inventory row, its proposed edits or amendment proposal, and its equivalence notes to the orchestrator; the orchestrator presents the report and carries the result back. Subagents never talk to the user directly.

The skills are demand-gated: they start only when the user asks for them, never on the agent's own initiative. The fresh context is a context-hygiene choice, not a confirmation layer.

### Scope: text only

A prune changes how a spec expresses its content, never what it promises. It reads specs, not code: it never runs tests, never inspects the implementation, and never checks whether the code matches the spec; that comparison belongs to code conformance review. The following are in scope:

- **Structure.** Normalize a spec to the current template by moving, renaming, or reordering material that already exists — promoting an existing passage into the section it belongs under, restoring a missing heading when its content is present, removing a duplicated heading, correcting frontmatter key order and token forms.
- **Readability.** Rewrite behavioural prose into notional language, move concrete file paths, symbols, schemas, and line references into Technical details, expand shortened terms on first use, give the Introduction its pedagogical opening, and make the demonstrable claim readable from the page itself.
- **Terminology.** Replace retired freeze vocabulary with the current described-system vocabulary, retire stale runtime names, and cite every spec by name with its code on first use.
- **Citations and links.** Repair a wrong citation or a broken relative link, move a Related-specs entry under the correct heading, and correct a cross-reference to a renamed file.
- **Internal factual presentation.** Correct a presentation detail about the spec corpus or the spec's own structure — a wrong status claim, a mislabeled section, a broken link — where the correct fact is available from the corpus. Do not verify or correct a claim about the implementation; that is code conformance review's job.
- **Metadata presentation.** Normalize a malformed size token without re-estimating size; report a missing or contradicted maturity score and, where the spec is not implemented, propose a score with a one-line rationale in the report. The batch applies the proposed score unless the user redirects it, following Spec Maturity Score (SO04)'s no-separate-confirmation rule.

The following are out of scope and stop the pass for that spec:

- Inventing motivation, scope, requirements, observable surface, or QA that is not already present in the spec.
- Changing what the spec promises: adding, removing, or altering a requirement, output, error, constraint, guarantee, or scope boundary.
- Merging or splitting specs.
- Re-estimating size or rescoring an implemented spec's frozen maturity.
- Editing roadmaps, approaches, prompts, the vocabulary record, or any document other than a spec.
- Moving an implementation tag, writing the amendment-spec file or its implementation, performing a correction commit, or checking the implementation against the spec.
- Deleting content because a stub or a spec has grown beyond its intended depth; that is surfaced for the user, not pruned away.

A structural fix may promote or move existing material. It may not author a missing substantive section. A missing section whose content does not exist is a finding for the user or the drafting agent, not a prune.

### The drift checklist

The skill reads the corpus against a checklist derived from the settled sources: Spec-Semantics Prompt Imposition (SO02) for the template and taxonomy, Spec Readability Prompt Imposition (SO03) for the readability bar, Spec Maturity Score (SO04) for the maturity field, Implemented-Spec Freeze (SO06) for the described-system/text rule, the two shipped spec-drafting prompts for the current prompt-side wording, and the [Spec Semantics](../../approaches/spec-semantics.md) theme for the stated rationale. The checklist is a derivative: it links the sources and does not restate them. When a source changes, the checklist changes with it. A clean checklist is a reading aid, never a pass.

| Drift class | What the pass looks for | Derived from |
|---|---|---|
| Structural | Required sections present, in order, and holding their material; frontmatter shape and key order; stub-versus-full shape; supersession recorded in both required places. | The spec template and taxonomy of Spec-Semantics Prompt Imposition (SO02); the freeze route of Implemented-Spec Freeze (SO06); Spec Directory Organization (SO01) for code, filename, and category sync. |
| Readability | Concrete anchors outside Technical details; paraphrases that hide the actor or the behaviour; unexpanded terms and bare codes; an Introduction that does not teach the problem; a claim that cannot be read from the page alone. | Spec Readability Prompt Imposition (SO03); the pedagogical-Introduction and notional-prose rules it carries forward. |
| Semantic (internal) | A spec's own sections contradict each other; a status claim contradicted by the corpus; old freeze-sense statements; missing or contradicted maturity; an unimplemented spec whose stated scope is contradicted by its own sections. | Implemented-Spec Freeze (SO06); Spec Maturity Score (SO04); SO02 for the observable-surface/QA verdict split. |
| Overlap and link | Wrong or broken relative links; Related-specs entries under the wrong heading; duplicate passages that should be a link; a missing context-only link to a neighbour. | SO02's self-containment and citation limbs; the Related-specs shape in the template. |
| Terminology | Retired freeze vocabulary — content, immutable, cannot be altered, frozen text, content-versus-metadata; retired runtime names; a spec code used without its name. | SO06; the vocabulary boundary of Project Vocabulary File (DC06); SO03's expanded-plain-words rule. |

A freeze-sense sentence that states what a spec's own system permits is a described-system question, not a terminology swap: the pass keeps the original and, if the request is to change the rule, proposes an amendment rather than editing. The pass does not decide whether a claim about the implementation is true; a statement that might be stale relative to the code is left untouched and surfaced as a code-conformance question, not corrected here.

### The guardrail: before/after described-system equivalence

Every proposed edit carries an equivalence check. The pass states, in one line per substantive edit, what changed in the text and why the described system did not change: the same scope, the same behaviour, the same constraints, the same observable surface, and the same promises. A promise is any requirement, output, error, constraint, guarantee, or scope boundary the spec asks a later implementer to preserve or an observer to see.

The check has three outcomes:

- **Same described system.** The edit is a text revision. It may be applied after approval; it changes no promise.
- **Unclear.** The pass asks the user a meaning question through the orchestrator — for example, whether a sentence is a promise or an aside. This is a question about meaning and scope, which the user owns; it is not a question about how the skill is built.
- **Changed described system.** The pass stops editing that spec and reports an **amendment-spec proposal** in the conversation: a draft new spec with a proposed code, a citation of the original under Supersedes or Extends as the case requires, and a statement of the changed described system. It does not write the new spec file, does not apply the change to the original, does not move the original's tag, and does not implement the amendment; the file is created only when the user takes the proposal forward. For a spec that is not implemented, the same check applies, but the route is to stop and report the scope question to the user and the drafting agent rather than to draft an amendment.

A correction commit is outside the skill. The pass does not inspect the implementation, so it cannot detect a defect, an incomplete implementation, or a regression; if another review reports one, the correction route belongs to the implementation and versioning flow, which moves the tag. The pruning pass never moves a tag.

A superseded spec is still text-prunable, but its `superseded: true` marker and its `## Superseded by` citation are preserved. A claim about the implementation in a superseded spec is outside the pass's remit; the pass never quietly resurrects a superseded claim.

### Report, then batch

The sweep is a batch process, not a per-spec approval queue. It has two phases. The **report** first inventories the corpus: spec code and name, size and maturity, the drift classes found, a severity, the proposed route, the planned commit batches, and every amendment-spec proposal. The report is the user's observability and consent moment; it is presented before any edit. The **batch** then applies the text-only fixes across the selected scope, committing in batches, without asking the user to approve each spec or each edit. The user can interrupt the run; no per-edit question is asked. If the user wants to inspect before the batch, they invoke the report-only mode (`check`), which writes nothing.

The user's request to run the sweep is the mandate; the report is the opportunity to stop or redirect it. This follows the freeze rule's treatment of a text revision as an ordinary document write, not a separately confirmed decision, and Questions Worth Asking: the system does not ask the user to approve its own implementation details, and a text-only prune is not a decision about what the project builds. A change that would alter a described system is never applied: it stops at an amendment-spec proposal, which the report lists, and no new spec file is written until the user takes it forward. The user's value still wins on every meaning question; the batch does not manufacture scope decisions.

Commits are batched for readable history: one commit per category directory by default, split further by a stated spec-count cap when a category is large, and every batch's file list and drift classes are stated in the report. The host project's discipline applies: this meta-repo runs the batch on a branch or a scratch copy, never directly on `main`; a managed project may edit its working tree under the batch. The versioning role makes the commits; the prune never commits directly. A batch that edits an implemented spec's text keeps its implementation tag and frozen maturity; only `modified_date` moves. The single-spec skill, invoked alone, follows the same shape at one spec's scale: report, then apply its text-only fixes; `check` reports only.

The sweep's default scope is all specs in the project; a scope argument may narrow it. Severity is a judgement stated in the report: high means a reader would be misled or an internal contradiction stands; medium means the text slows a cold reader or obscures a section; low means cosmetic.

### Stubs

A stub is a planned spec with a title, a one-sentence motivation, and a link to the roadmap that demands it. It is not held to the full-spec structure. The pass checks only the fields and sections that apply to a stub: the code and filename agree, the frontmatter is well formed, the roadmap link resolves, the motivation is a legible sentence, and a non-implemented stub carries a maturity score. It also reads the Introduction and Current state lightly for contradiction or legibility, but it adds no content. It does not add Observable surface, QA, Target state, or Technical details to a stub, and it does not turn a sentence of motivation into a specification.

If a stub has grown full-spec sections or has become so detailed that its scope is no longer a stub's, the pass surfaces that as a scope finding for the user; it does not delete the content. Over-specifying a stub is a drafting decision, not a text prune.

### Implemented specs

Implemented specs are in scope for text pruning. Under the freeze rule, a text revision may change wording, structure, terminology, citations, and presentation while the described system stays the same; the implementation tag stays on its implementing commit, the maturity score stays frozen, the code stays as identity, and the modification date updates because the file was touched.

The pass does not verify the implementation. It does not read code or tests, and it does not decide whether a statement about what was implemented is true. A claim that might be stale relative to the code is left untouched and surfaced as a code-conformance question; code conformance review or the correction/parenthetical route owns it. The pass never handles that route itself.

A proposed change that would alter the described system is an amendment-spec proposal, never a prune. The pass stops, reports the proposal in the report, and leaves the original untouched until the user decides.

### The vocabulary boundary

The pruning skill does not replace the vocabulary normalization skill. It may correct freeze-sense terminology and retired runtime names as text, under the guardrail. It does not add, revise, or remove rows in the project vocabulary record; it does not perform corpus-wide agreed-name substitution; and it does not decide which name a recurring idea should carry. Those remain the vocabulary pass's subject, and its record remains the authority.

If a text fix depends on which name is canonical, the pass uses the vocabulary record where one exists; if no record covers the idea, it uses plain words and reports the gap to the orchestrator as a vocabulary candidate. It never creates the row itself. If a proposed rename would also sharpen or change a definition, that is a vocabulary decision, not a text prune.

### What does not change

The skills are the procedure. They add no new document kind, no automatic gate, no new harness, and no new prompt line. They live as shared skills and deploy through the existing skills path; they are not forked per runtime. No orchestrator, spec, roadmap, approach, or prompt is edited by this spec. `check` mode produces its report in the conversation, not as a file. An amendment proposal is a draft in the report; when the user takes it forward, it becomes an ordinary spec file, not a new artifact kind. The frozen-fixture harness stays green but gains no new exercise from this spec.

```mermaid
flowchart TD
    U["User asks for a prune"] --> M{"Which skill"}
    M -->|"spec-drift-pruning"| R1["Per-spec report"]
    M -->|"spec-drift-pruning-sweep"| R2["Corpus report: inventory, batch plan, amendment proposals"]
    R1 --> E{"Does the described system stay the same?"}
    R2 --> B["Batch: apply text-only fixes in commit batches"]
    B --> E
    E -->|"Yes"| D["Apply edit; commit batch"]
    E -->|"Unclear"| Q["Stop that edit; report a meaning question"]
    E -->|"No"| A["Stop; report an amendment-spec proposal"]
    Q --> D
    D --> N{"More specs?"}
    A --> N
    N -->|"Yes"| B
    N -->|"No"| O["Report results"]
```

## Observable surface

- A user invokes `spec-drift-pruning-sweep` and receives a corpus report before any edit: spec code and name, size and maturity, the drift classes found, a severity, the proposed route, the planned commit batches, and every amendment-spec proposal. The report is the observability and consent moment.
- The batch then applies the text-only fixes across the scope and commits in batches; no per-spec or per-edit approval is asked. The user can interrupt the run.
- `spec-drift-pruning` invoked alone reports one spec and applies its text-only fixes; its `check` mode reports only. `spec-drift-pruning-sweep`'s `check` mode reports the whole corpus without writing.
- A user invokes either skill without naming a mode and without an apply verb, and receives the report — one spec for the per-spec skill, the whole corpus for the sweep — with no file written and no modification date moved.
- Reading either skill's body, a user finds a plain statement that the skill is a single file with no bundled helper files, so a partial or sampled file listing is not a reason to search the directory or to seek a privileged read.
- A real text-only fix is visible as a before-and-after inside one spec: a retired freeze-wording sentence becomes the current wording, a concrete anchor moves from behavioural prose into Technical details, or a section that already had its content under another heading is restored to its proper place. The spec's promises read the same before and after.
- A proposed change that would add, remove, or alter a promise does not appear as an edit. It appears as an amendment-spec proposal in the report with a proposed code and a citation of the original; the original is untouched, no new spec file is written, and the user decides whether to take the amendment forward.
- An implemented spec that carries a claim about what was implemented is left untouched; the report surfaces it as a code-conformance question, not as a prune. An implemented spec that only needed wording, structure, terminology, or link repair is rewritten; its implementation tag and frozen maturity do not move, and its modification date updates.
- A stub is checked lightly: its code, filename, frontmatter, roadmap link, motivation sentence, and maturity are inspected, and no full-spec sections are invented for it.
- What does not happen is part of the surface too: no unreported sweep (the report precedes the batch), no per-edit solicitation, no invented scope or QA, no spec merge or split, no rescoring of an implemented spec, no code reading, no conformance verdict, no tag movement, no vocabulary-row creation, and no prompt or roadmap edit. **(superseded by SO09 — retained as this feature's boundary; non-occurrence is no longer part of the observable surface)**

## QA

The exercise runs on real material, not invented examples. It has seven beats: a corpus report, a batch apply, a spec-internal contradiction, an amendment proposal, a stub check, a toy-fixture run, and a cold read, plus the shipped-skill gate. The batch beats confirm that the report precedes the edits and that no per-spec solicitation occurs.

1. **Corpus report.** Work in a scratch copy of this repository's specs. Run the sweep's `check` mode over the corpus and read the report. Confirm that it surfaces the drift classes — retired freeze vocabulary, internal contradictions, concrete anchors in behavioural sections, and missing or incomplete sections — and that the severity, proposed route, planned commit batches, and amendment proposals are listed and defensible. The report is expected to find more than the enumerated list; the enumerated list is evidence, not a ceiling. Then repeat the invocation with no mode named and no apply verb — the sweep with no scope argument, and the per-spec skill on one spec — and confirm each falls back to the report: the drift is reported, nothing is written, no report file appears, and no spec's modification date moves.
2. **Batch apply.** Choose a real spec carrying a retired freeze-wording sentence, a concrete anchor outside Technical details, or a section whose content exists under a nonstandard heading. Run the single-spec skill or the sweep and apply a text-only fix: rewrite the freeze-wording sentence to the current described-system vocabulary, move the anchor into Technical details, or promote the existing content into its proper section. Confirm the report preceded the edit, the change is committed in the stated category batch, no per-spec approval was requested, and the one-line equivalence note holds: no scope, behaviour, constraint, observable surface, or promise changed. Confirm the implementation tag and maturity of an implemented target did not move, and its modification date updated.
3. **A spec-internal contradiction.** Take a spec whose own sections or status claim contradict the corpus — for example, a spec that calls itself a stub while carrying full sections, or a status claim contradicted by another spec's frontmatter — and fix it textually. Confirm the fix uses corpus evidence, not code; the described system is unchanged; the tag, if implemented, does not move; and any question that would require the implementation is surfaced as a code-conformance question rather than resolved.
4. **An amendment proposal.** Take a desired change that would alter a spec's described system — merging two specs that were split by size, or adding a new requirement — and run the pass. Confirm it stops editing, reports an amendment-spec proposal with a proposed code and a citation of the original, leaves the original untouched, writes no new spec file, and does not implement the amendment. Confirm no text-only edit could produce the same outcome without changing a promise.
5. **A stub check.** Run the pass on a stub. Confirm it checks only the applicable fields and sections, proposes no full-spec content, and does not over-specify the stub. Confirm that an over-specified stub is surfaced as a scope finding rather than pruned by deletion.
6. **Toy-fixture run.** In a scratch copy of the shipped toy fixture, run the pass over its small spec set. Confirm the inventory and a text-only fix work on a corpus small enough to read whole, without the skill needing this repository's history or private vocabulary. The toy fixture is the portability check; the real corpus is the realism check.
7. **Cold read.** A reader with no project knowledge reads a pruned spec and a copy of its unpruned original, and states after one reading what each spec promises. The two statements must be the same; the pruned text should be easier to read. A reader who finds a changed promise, a missing section, or a newly invented claim is a failed exercise.
8. **Shipped-skill gate.** Because two skills are shipped, run the frozen-fixture harness and keep it green. No new exercise is required by this spec; if the implementation adds one, it follows the harness's existing owner mechanism and bounded-extension rules.

The human judge reads the before-and-after specs, the corpus report, and the amendment proposal, and rules whether the pass stayed inside the text level: the report preceded the batch, no per-spec solicitation occurred, every applied edit is a text revision, every described-system change is a proposal, and no code-level claim is adjudicated. QA artifacts may be reused at gates but are not automatic testing.

## Resolved decisions

- **Two skills.** `spec-drift-pruning` owns the per-spec pass and `spec-drift-pruning-sweep` owns the corpus report and batch; the sweep calls the single-spec skill and carries no separate pruning logic. The modularity win is real, and the cross-skill call is the only cost; the checklist is not duplicated.
- **Report, then batch.** The sweep reports the corpus state first, then applies the batch of text-only fixes without per-spec or per-edit solicitation. Commits are batched by category (with a stated cap); the user can interrupt; a substance change stops at an amendment proposal. `check` remains report-only.
- **Stub depth.** The pass checks code/filename, frontmatter, roadmap link, motivation, and maturity, and reads Introduction/Current state lightly for contradiction or legibility; it adds no full-spec content.
- **In-place or branch.** The host project's discipline applies: this meta-repo runs on a branch or scratch copy, never directly on `main`; a managed project may edit its working tree under the batch; the versionner commits.
- **Vocabulary boundary.** Agreed-name substitution belongs to `project-vocabulary`; a rename that sharpens or changes a definition is a vocabulary decision and is reported, never applied as a text prune; the pruning skills never create rows.
- **Stand-alone.** The spec stands alone, like SO01–SO06; a roadmap may adopt it later.
- **No code-level checking.** The pass reads specs only. It never reads code, runs tests, or compares the described system to the delivered system; code conformance review owns that comparison. A claim that might be stale relative to the code is surfaced as a code-conformance question, never corrected by this pass.
- **Report-only amendment proposal.** A described-system change is reported as a draft proposal in the report; the pass writes no new spec file. The user creates the ordinary spec file only when taking the proposal forward.
- **Report-only default mode.** Invoked with no mode named and no apply verb, both skills run the report-only mode: they report and write nothing. Explicit intent keeps its existing mapping — "check" stays report-only, "prune", "clean", or "fix" select the single-spec apply mode, "sweep" selects the corpus batch, and "report" selects the corpus report. The report precedes the batch in both skills, and the asymmetric cost decides it: a wrong guess toward a write can edit many specs unattended, whereas a wrong report-only run costs one re-run. Safety of the failure mode, not convenience, chooses the default.
- **Folded into this spec rather than an amendment spec.** The default mode and the single-file declaration are described-system changes to an implemented spec. They are folded into this spec in place because the implementing commit `3a871f4` is not yet pushed — `main` is five commits ahead of the remote — so no reader has seen the published record; this amendment must be read as part of this spec's described system. The ruling does not license later folds: once this spec is pushed, any further described-system change takes the normal amendment-spec route under Implemented-Spec Freeze (SO06).

## Open questions

None remain open.

## Related specs

### Depends upon (if applicable)

- [SO06_implemented_spec_freeze](./SO06_implemented_spec_freeze.md) — Implemented-Spec Freeze (SO06) supplies the described-system/text line and the amendment-spec route. The correction-commit and parenthetical-correction routes are implementation-side; this pass does not perform them. Without the described-system line the pass could not tell a text prune from a described-system change. It is implemented, so the dependency is satisfied; SO06 also names this spec as the future pruning work.

### Enables (if applicable)

- Future corpus-wide coherence work that needs a clean spec corpus to read. No spec is currently blocked on this one.

### Extends (if applicable)

- None. This spec does not add a new spec-content rule; it adds the procedure that applies the settled rules. It sits beside, rather than extending, Spec-Semantics Prompt Imposition (SO02), Spec Readability Prompt Imposition (SO03), Spec Maturity Score (SO04), and Implemented-Spec Freeze (SO06).

### Supersedes (if applicable)

- None.

### Superseded by (if applicable)

- [SO09_qa_scope_and_dead_reference_purge](./SO09_qa_scope_and_dead_reference_purge.md) — supersedes only this spec's non-occurrence wording, now retained as a feature boundary; the described system is unchanged.

### Touchpoints / constraints

- [SO02_spec_semantics_prompt_imposition](./SO02_spec_semantics_prompt_imposition.md) — Spec-Semantics Prompt Imposition (SO02) owns the template and the three-way taxonomy the structural and semantic checks read. Its text is implemented and its described system stays frozen; this spec may propose text revisions to it under SO06, never a new requirement.
- [SO03_spec_readability_prompt_imposition](./SO03_spec_readability_prompt_imposition.md) — Spec Readability Prompt Imposition (SO03) owns the readability bar. Its note calling another implemented spec "immutable" is one of the text-only fixes this skill is meant to make.
- [SO04_spec_maturity_score](./SO04_spec_maturity_score.md) — Spec Maturity Score (SO04) owns the maturity field and its implementation freeze. The pass may report or propose a score for a non-implemented spec; it never changes an implemented score and never recomputes one silently.
- [DC06_project_vocabulary](../document_coherence/DC06_project_vocabulary.md) — Project Vocabulary File (DC06) owns agreed names and the vocabulary record. This spec owns text-level terminology outside that record; the boundary is stated in Target state. DC06's old exception is a worked case where a freeze-sense change touches a described system, so the pass proposes an amendment rather than editing.
- [CQ05_frozen_fixture_qa](../code_quality/CQ05_frozen_fixture_qa.md) — Frozen-Fixture QA (CQ05) gates shipped skills. The harness must stay green; this spec adds no exercise and no harness mechanism.
- [CQ04_prompt_single_source_of_truth](../code_quality/CQ04_prompt_single_source_of_truth.md) — Prompt Single Source of Truth (CQ04) is mechanism, not content. This spec changes no prompt, so it imposes no preservation duty on CQ04's generator.
- [SO01_spec_directory_organization](./SO01_spec_directory_organization.md) — Spec Directory Organization (SO01) fixes the code, filename, and category conventions the structural check reads. `SO07` is the next free id in the spec-organization category.
- [Skill Location](../../approaches/skills-location.md) and [Opt-In Skills](../../approaches/opt-in-skills.md) — the two skills are shared copies under the system's skills tree, deployed once to the cross-harness location, never forked per runtime. They are demand-gated, so they belong in skills rather than in an orchestrator prompt.
- [Questions Worth Asking](../../approaches/questions-worth-asking.md) — the pass asks the user about meaning and scope, not about how the skill is built. The user's value wins on every disputed judgement.
- [Spec Semantics](../../approaches/spec-semantics.md) — supplies the described-system/text line, the no-split rule, and the directive-over-gate stance the guardrail follows.

## Technical details

- **Skill paths and deployment.** The skills are `skills/spec-drift-pruning/SKILL.md` (the per-spec pass) and `skills/spec-drift-pruning-sweep/SKILL.md` (the corpus report and batch). The single-spec directory exists and is empty at the time of drafting; the implementation creates both files. `deployAgentSystem.sh` already copies `./skills` to `.agents/skills` for both the user and project targets, so no deployment-script change is needed. Both are shared copies; `opencode_agentic/` and `pi/` read them through the shared location, and no per-variant fork is created. The single-spec frontmatter carries `name: spec-drift-pruning`; the sweep frontmatter carries `name: spec-drift-pruning-sweep`; each description states its modes and the text-only boundary. The sweep skill references the single-spec skill by name and does not duplicate the checklist.
- **Modes and executor.** The single-spec skill has `check` (report one spec) and `single` (report and apply one spec). The sweep skill has `check` (report the corpus) and `sweep` (report and batch-apply the corpus). A request need not name a mode: when it names no mode and carries no apply verb, both default to `check` and write nothing; an explicit "check" stays `check`, the single-spec skill's "prune"/"clean"/"fix" still select `single`, and the sweep's "report" selects `check` while "sweep" selects `sweep`. Both run the per-spec pass in a fresh `spec` subagent context; the sweep invokes the single-spec skill once per selected spec. The orchestrator is the only role that talks to the user. The sweep is a thin caller over the single-spec pass; the checklist, the guardrail, and the per-spec report shape live in the single-spec skill. The orchestrator's existing skill-delegation surface is enough; no orchestrator prompt line is added by this spec.
- **Single-file skills.** `skills/spec-drift-pruning/` and `skills/spec-drift-pruning-sweep/` each contain exactly one file, `SKILL.md`; neither ships a `scripts/` directory, a `references/` directory, or any other bundled file. Each skill's body states this in harness-neutral wording — it names no runtime and assumes no particular skill envelope — so a reader who sees a sampled or empty file listing does not hunt the directory or attempt a privileged read. Only these two skills carry the declaration; the other ten shipped skills are unchanged.
- **Checklist markers and greps.** These are aids to the reading, not a pass condition; a clean grep is explicitly insufficient. The planner can use:
  - Structural: list headings with `grep -n '^## '` per spec; check the required frontmatter keys and their order; check for both `## Superseded by` and a `superseded:` marker when a spec is superseded; check `code:` against the filename prefix.
  - Readability: scan the sections before `## Technical details` for backticked paths, line ranges, symbol names, and bare spec codes; read the first paragraph of `## Introduction`; check that each shortened term is expanded on first use.
  - Semantic (internal): compare each spec's own sections for contradictory statements; compare a status claim with the corpus frontmatter and roadmap; find non-implemented specs without `^maturity:`; compare a `maturity:` value with the visible open questions; `grep -nE 'immutable|cannot be altered|content is frozen|content-versus-metadata|frozen text'` for freeze-sense vocabulary.
  - Overlap and link: extract relative link targets and confirm each resolves; check each Related-specs entry sits under the right heading; look for long passages repeated across specs.
  - Terminology: `grep -nE 'opencode/|agentic token|non-orchestrated|retired tree'` for retired runtime names; check each spec code's first use carries its name.
  The exact grep expressions are the planner's to finalize; the classes and the source links are the contract.
- **Corpus anchors.** The starting enumeration is SO06's subsection "Left for the future pruning skill (SO07), not corrected here". It names the implemented specs that carry old **wording or structure** — retired freeze vocabulary, retired runtime names, missing sections, and stale cross-references — including Spec-Semantics Prompt Imposition (SO02), Spec Readability Prompt Imposition (SO03), Spec Maturity Score (SO04), Project Vocabulary File (DC06), Agentic-by-Default Deployment (CQ06), Spec Branch Landing (VS02), Versionner Commit Contract (VS01), Non-Interactive Sessions (NS01), and The Pi Variant Stops Naming Private Quality Machinery (AG04). A count or behaviour that is stale relative to the implementation is a code-conformance finding, not a pruning anchor; read it as context only. Project Event Log (EL01) is a live spec with a historical note and no implementation tag. Line numbers drift as files change: re-read the files at implementation and treat SO06's list as a starting inventory, not a stored truth.
- **Prompt surface.** No prompt edits. The files named here are for orientation only: `opencode_agentic/spec.md`, `pi/prompts/spec.md`, and the orchestrators are not touched. The skills are discoverable through their own descriptions; if a prompt line naming them is wanted later, that is a separate change, not part of this spec.
- **Parity.** The shared skills are the parity mechanism. There is no per-variant copy, no per-variant branch, and no prompt-side duplication. The two surviving variants read `.agents/skills` natively, per Skill Location. The retired third tree is not reintroduced.
- **QA commands.** Run `bash tests/test_cq05_frozen_fixture_qa.sh` because a skill is shipped; it must stay green. Run the deployment suite `bash tests/test_deployAgentSystem.sh` if the skill is added to the copied tree and the deployment shape is in doubt; it asserts the shared skills location and should not need a change. The corpus exercise is the real-complexity QA; the harness is the shipped-surface gate. No new exercise owner is required by this spec. If one is added, it follows the existing owner registry and bounded-extension mechanism in the harness, and its golden output is generated from the real shipped text, never hand-written.
- **Overlap with neighbour skills.** `code-conformance-review` reviews committed code against its specs; the prune never reads code, so the two do not overlap. The prune's only subject is spec text. `project-vocabulary` normalizes agreed names and owns the vocabulary record; this skill corrects freeze-sense terminology as text and defers all agreed-name decisions to that record. `code-quality-review`, `code-style-review`, and `code-security-review` inspect code, not spec prose. `next-specs-candidates`, `best-next-spec`, `stub-specs-table`, and `roadmap-comparison` read the corpus for selection and comparison, not for text pruning. No merge with any of them is implied.
- **No new artifact.** `check` mode's report stays in the conversation. A text prune edits existing specs. An amendment proposal is a draft in the report with a proposed code and a citation; it becomes a normal spec file only when the user takes it forward. No report file, index, changelog, or new frontmatter field is introduced.
- **Category and roadmap.** New code `SO07` at `specs/spec_organization/SO07_spec_drift_pruning.md`. SO06 is landed, Separation of Concerns Prompt Imposition (SO05) exists only on its branch, no SO05 or SO07 file exists on `main`, and no SO07 code appears in git history, so `SO07` is the next free id. The spec stands alone (resolved); a roadmap may adopt it later.
- **Relationship to SO06's forward reference.** SO06 records that SO07 is the future pruning spec and that it was to be stubbed after SO06. This file is the full draft; the relationship between that forward reference and this draft is left for the user and the planner. The maturity score is 10: the two-skill split, the report-then-batch process, stub depth, in-place versus branch, the vocabulary boundary, and roadmap membership are settled.
