---
name: spec-drift-pruning
description: Checks or prunes text-level drift in one spec while leaving its described system intact: `check` reports one spec without writing, and `single` reports and applies text-only fixes. Reads specs only; it never reads code, runs tests, or compares the described system to the delivered system. Use when the user asks to prune, clean up, or check a named spec against the current spec definition. Never runs on the agent's own initiative.
---

# Spec Drift Pruning

Spec Drift Pruning is the per-spec pass of the spec drift pruning capability: a demand-gated, shared skill that owns the drift checklist, the described-system guardrail, the per-spec report, stub handling, and the vocabulary boundary. It changes how a spec expresses its content, never what it promises. It reads specs only: **it never reads code**, never runs tests, and never compares the described system to the delivered system; `code-conformance-review` owns that comparison and this pass issues **no conformance verdict**.

This skill ships as a single file, `SKILL.md`, and bundles no helper file: there is no `scripts/` directory, no `references/` directory, and nothing else in the skill's directory. A directory listing that shows this file alone, or shows nothing at all, is complete: there is nothing to search for, read, or request elevated access for.

## When to use

- **Prune or check a named spec.** The user says "Prune this spec", "Check this spec for drift", "Clean up the wording of <spec>", or "Bring <spec> back to the current definition".
- **One spec at a time.** The request names a single spec, by code, filename, or path; this skill handles exactly that one spec in one fresh context.
- **Corpus-wide requests route elsewhere.** A request to clean or report the whole corpus routes to [spec-drift-pruning-sweep](../spec-drift-pruning-sweep/SKILL.md), which invokes this skill once per selected spec.
- **Code-versus-spec requests route elsewhere.** A request to compare the code to a spec routes to `code-conformance-review`, not here.
- **Never on the agent's own initiative.** The skill never runs spontaneously; only a user request starts it.

## Who executes this

The pass runs in a fresh `spec` subagent context, one spec per context, so one spec's drift and one spec's vocabulary do not bleed into another's edit. The orchestrator invokes the skill, carries every meaning question to the user, and presents the result; the subagent never talks to the user directly. The executor's write scope is `specs/**`; it cannot commit, tag, or write a non-spec file, and it must not open code or test paths even though it can read them. In `single` mode the applied file list goes back to the orchestrator and the `versionner`; the pass itself never commits.

## Modes

- **`check`**: report only. It reports one spec and writes nothing, and it does not touch `modified_date`.
- **`single`**: report first, then apply the text-only fixes that preserve the same described system, with no per-edit approval; a meaning question is the only stop.
- **Report-only everywhere.** Report-only means neither mode writes a report file, and neither mode writes an amendment-spec file.
- **No mode named.** When a request names no mode and shows no apply intent, the skill runs `check` and writes nothing. The report comes before any edit, and the two mistakes do not cost the same: a wrong guess toward a write applies edits the user did not ask for, while a wrong report-only run costs one re-run.
- **Mode selection.** The request's intent chooses the mode: a request to check or report runs `check`, while a request to prune, clean, fix, or otherwise edit the spec runs `single`, including a phrasing that names no mode word.

## Procedure

1. **Specs only.** Read the spec fresh from disk and read the checklist sources named under `## Drift checklist`. Do **not** read code, tests, or the implementation, and do not compare the described system to the delivered system. `code-conformance-review` owns that comparison. A claim that might be stale relative to the code is left untouched and recorded as a **code-conformance question**, never corrected and never given a verdict here.
2. **Classify the drift.** Classify every candidate against `## Drift checklist`. The semantic class is **Semantic (internal)**, meaning a **spec-internal** contradiction between a spec's own sections or a status claim contradicted by the corpus or roadmap, not a comparison with the code.
3. **Apply the guardrail to every substantive edit.** State in one line that the edit preserves the same described system: the same scope, the same behaviour, the same constraints, the same observable surface, and the same promises. Define a promise as any requirement, output, error, constraint, guarantee, or scope boundary a later implementer must preserve or an observer must see.
4. **Route the three outcomes.** **same described system** means a text revision, applied in `single` after the report. **unclear** means ask the user a meaning question through the orchestrator and stop that edit. **changed described system** means stop editing that spec and produce a **report-only** **amendment-spec proposal**: a draft new spec with a proposed code, a citation of the original under `## Supersedes` or `## Extends` as the case requires, and a statement of the changed described system. Do not write the new spec file, do not apply the change to the original, do not move the original's tag, and do not implement the amendment; there is **no new spec file** until the user takes the proposal forward. For a spec that is not implemented, the same check stops and reports the scope question to the user and the drafting agent instead of drafting an amendment.
5. **Handle freeze-sense sentences.** A sentence that states what a spec's own system permits is a described-system question, not a terminology swap. Keep the original and, if the request is to change the rule, make it an amendment-spec proposal rather than a text edit. A claim about the implementation is not adjudicated; it is surfaced as a code-conformance question.
6. **Check stubs lightly.** Stubs are **checked lightly**: check only the applicable fields — the code and filename agree, the frontmatter is well formed, the roadmap link resolves, the motivation is a legible sentence, and a non-implemented stub carries a maturity score; read Introduction and Current state lightly for contradiction or legibility. Add no Observable surface, QA, Target state, or Technical details, and do not turn a motivation sentence into a specification. An over-specified stub is a **scope finding** for the user, never a deletion.
7. **Handle metadata.** Normalize a malformed size token without re-estimating size; report a missing or contradicted maturity score and, where the spec is not implemented, propose a score with a one-line rationale in the report; the batch applies it unless the user redirects. Never rescore an implemented spec; on an edited spec only `modified_date` moves.
8. **Handle superseded specs.** A superseded spec is still text-prunable; preserve `superseded: true` and the `## Superseded by` citation; a claim about the implementation is outside the pass's remit; never quietly resurrect a superseded claim.
9. **Build the report before any write, then apply.** Build the per-spec report (see `## Report shape`) before any write; in `single`, then apply the same-described-system edits, leave every changed-described-system passage untouched, and return the applied file list. In `check`, write nothing.

## Drift checklist

The checklist is derived from the settled sources and links them rather than restating them: [Spec-Semantics Prompt Imposition (SO02)](../../specs/spec_organization/SO02_spec_semantics_prompt_imposition.md), [Spec Readability Prompt Imposition (SO03)](../../specs/spec_organization/SO03_spec_readability_prompt_imposition.md), [Spec Maturity Score (SO04)](../../specs/spec_organization/SO04_spec_maturity_score.md), [Implemented-Spec Freeze (SO06)](../../specs/spec_organization/SO06_implemented_spec_freeze.md), [Spec Directory Organization (SO01)](../../specs/spec_organization/SO01_spec_directory_organization.md), [Project Vocabulary File (DC06)](../../specs/document_coherence/DC06_project_vocabulary.md), the two shipped spec-drafting prompts ([opencode_agentic/spec.md](../../opencode_agentic/spec.md) and [pi/prompts/spec.md](../../pi/prompts/spec.md)), and the [Spec Semantics](../../approaches/spec-semantics.md) theme. The checklist is a derivative: it links the sources and does not restate them, and when a source changes the checklist changes with it; a clean checklist is a reading aid, never a pass.

| Drift class | What the pass looks for | Derived from |
|---|---|---|
| Structural | Required sections present, in order, and holding their material; frontmatter shape and key order; stub-versus-full shape; supersession recorded in both required places. | Spec-Semantics Prompt Imposition (SO02), Implemented-Spec Freeze (SO06), and Spec Directory Organization (SO01). |
| Readability | Concrete anchors outside Technical details; paraphrases that hide the actor or the behaviour; unexpanded terms and bare codes; an Introduction that does not teach the problem; a claim that cannot be read from the page alone. | Spec Readability Prompt Imposition (SO03) and the two shipped spec-drafting prompts. |
| Semantic (internal) | **spec-internal** contradictions between a spec's own sections; a status claim contradicted by the corpus, another spec's frontmatter, or the roadmap; old freeze-sense statements; missing or contradicted maturity; an unimplemented spec whose stated scope is contradicted by its own sections. | Implemented-Spec Freeze (SO06), Spec Maturity Score (SO04), and SO02. |
| Overlap and link | Wrong or broken relative links; Related-specs entries under the wrong heading; duplicate passages that should be a link; a missing context-only link to a neighbour. | SO02's self-containment and citation limbs and the Related-specs shape in the template. |
| Terminology | Retired freeze vocabulary — content, immutable, cannot be altered, frozen text, content-versus-metadata; retired runtime names; a spec code used without its name. | SO06, the vocabulary boundary of Project Vocabulary File (DC06), and SO03's expanded-plain-words rule. |

A freeze-sense sentence that states what a spec's own system permits is a described-system question, not a terminology swap: keep the original and, if the request is to change the rule, propose an amendment rather than editing. The pass does not decide whether a claim about the implementation is true; a statement that might be stale relative to the code is left untouched and surfaced as a code-conformance question.

### Grep aids (aids only; a clean grep is not a pass)

These are search expressions for the session's read and grep tools, not bash commands the `spec` executor must be granted, and they are aids to the reading rather than a pass condition.

- **Structural search aids.** List the headings with a `^## ` search per spec; check the required frontmatter keys and their order; look for both `## Superseded by` and a `superseded:` marker when a spec is superseded; compare the `code:` value with the filename prefix.
- **Readability search aids.** Scan the sections before `## Technical details` for backticked paths, line ranges, symbol names, and bare spec codes; read the first paragraph of `## Introduction`; check that each shortened term is expanded on first use.
- **Semantic (internal) search aids.** Compare the spec's own sections for contradictory statements; compare a status claim with the corpus frontmatter and the roadmap; find non-implemented specs without `^maturity:`; compare a `maturity:` value with the visible open questions; search `immutable|cannot be altered|content is frozen|content-versus-metadata|frozen text` for freeze sense.
- **Overlap and link search aids.** Extract relative link targets and confirm each resolves; check each Related-specs entry sits under the right heading; look for long passages repeated across specs.
- **Terminology search aids.** Search `opencode/|agentic token|non-orchestrated|retired tree` for retired runtime names; check each spec code's first use carries its name.

## Report shape

The report is built before any write. In `check`, the result is report-only and no file is touched. An amendment proposal is a draft in the report with a proposed code and a citation of the original, and it writes **no new spec file**; a code-conformance question records a claim left untouched for `code-conformance-review`. In `single`, the result lists the applied files and the untouched files. Severity is **high** when a reader would be misled or an internal contradiction stands, **medium** when the text slows a cold reader or obscures a section, and **low** when cosmetic. Routes are `prune`, `amendment-spec proposal`, `scope finding`, `code-conformance question`, `question`, and `skip`.

| Spec | Size / maturity | Drift classes | Severity | Route | Edits | Amendment proposals | Code-conformance questions | Findings / questions | Vocabulary candidates | Result |
|---|---|---|---|---|---|---|---|---|---|---|

## Boundaries

- **Text only.** The pass changes how a spec expresses its content, never what it promises.
- **Specs only.** It reads specs only: **never reads code**, never runs tests, never compares the described system to the delivered system, and issues **no conformance verdict**; `code-conformance-review` owns the comparison.
- **Stale claims are questions.** A possible stale claim is a **code-conformance question**, not a correction; it is left untouched and never adjudicated here.
- **Amendment proposals are report-only.** The proposal is **report-only** and writes **no new spec file**; it is never implemented and it creates no new artifact kind.
- **No invented content.** Never invent motivation, scope, requirements, observable surface, or QA; never merge or split specs; never re-estimate size or rescore an implemented spec.
- **No tag movement.** The pass **never moves a tag** and never writes a correction commit.
- **Vocabulary boundary.** It **does not create vocabulary rows**, does not revise or remove rows, and does not perform agreed-name substitution; a gap is reported as a vocabulary candidate.
- **Scope rule: no non-spec edits.** Only spec files under `specs/` are edited; roadmaps, approaches, prompts, `VOCABULARY.md`, `VERSION`, `deployAgentSystem.sh`, tests, and every other document are read-only.
- **No deletion for depth.** Never delete content because a stub or a spec has grown beyond its depth; surface it as a scope finding.
- **Demand-gated and narrow.** Never runs spontaneously, one spec per context, `check` writes nothing, and the report stays in the conversation rather than in a file.
