---
name: spec-drift-pruning-sweep
description: Sweeps a project's spec corpus for text-level drift: `check` inventories the whole corpus and reports without writing, and `sweep` reports the corpus and then batch-applies text-only fixes in category commit batches by invoking `spec-drift-pruning` once per spec. Reads specs only; it never reads code, runs tests, or compares the described system to the delivered system. Use when the user asks for a corpus-wide spec cleanup or a corpus drift report. Never runs on the agent's own initiative.
---

# Spec Drift Pruning Sweep

Spec Drift Pruning Sweep is the corpus pass of the spec drift pruning capability: a thin caller over [spec-drift-pruning](../spec-drift-pruning/SKILL.md) that owns the inventory, the corpus report, the batching, and the commit plan. The checklist, the guardrail, and the per-spec report shape stay in that skill; the sweep carries no separate pruning logic and does not restate the checklist. It reads specs only: **it never reads code**, never runs tests, and never compares the described system to the delivered system; `code-conformance-review` owns that comparison and the sweep issues **no conformance verdict**.

This skill ships as a single file, `SKILL.md`, and bundles no helper file: there is no `scripts/` directory, no `references/` directory, and nothing else in the skill's directory. A directory listing that shows this file alone, or shows nothing at all, is complete: there is nothing to search for, read, or request elevated access for.

## When to use

- **Sweep or report the corpus.** The user says "Sweep the specs", "Report drift across all specs", "Clean up the spec corpus", or "Check the whole spec corpus".
- **Narrowed scope.** A scope argument narrows the run, in words such as "only SO specs", "only `specs/code_quality/`", or "exclude implemented specs".
- **Single-spec requests route elsewhere.** A single-spec request routes to `spec-drift-pruning`, not here.
- **Code-versus-spec requests route elsewhere.** A request to compare the code to the specs routes to `code-conformance-review`, not here.
- **Never on the agent's own initiative.** The skill never runs spontaneously; only a user request starts it.

## Who executes this

The orchestrator runs the sweep. For each selected spec it invokes `spec-drift-pruning` in a fresh `spec` subagent context, one spec per context; the orchestrator aggregates the per-spec reports into the corpus report, carries meaning questions, and presents the result. The `versionner` makes the commits. Subagents never talk to the user and never read code.

## Modes

- **`check`**: inventory and corpus report only; it writes nothing.
- **`sweep`**: corpus report first, then batch-apply text-only fixes.
- **Report-only everywhere.** Report-only means no report file and no amendment-spec file.
- **No mode named.** When a request names no mode and shows no apply intent, the skill runs `check` and writes nothing. The report comes before the batch, and the two mistakes do not cost the same: a wrong guess toward a write can edit many specs unattended, while a wrong report-only run costs one re-run.
- **Mode selection.** The request's intent chooses the mode: a request to report runs `check`, while a request to sweep, clean, or otherwise edit the corpus runs `sweep`, including a phrasing that names no mode word.

## Procedure

1. **Inventory.** Enumerate the spec corpus under `specs/**/*.md`; capture the spec code and name (or "no code" as a finding), path, `size`, `maturity`, `implemented_git_tag` presence, `superseded` presence, and the immediate category directory. The default scope is all specs in the project; a scope argument narrows it. Re-read the files; do not trust a stored list or line numbers. Do not read code or tests.
2. **Per-spec analysis.** Invoke `spec-drift-pruning` in `check` mode once per selected spec in a fresh context; collect its drift classes, severity, route, proposed edits, equivalence notes, amendment proposals, code-conformance questions, findings, and vocabulary candidates. Do not classify drift here and do not copy the checklist.
3. **Corpus report, before any edit.** Build the report in the pinned shape (see `## Corpus report shape`): spec code and name, size and maturity, drift classes, severity, route, planned commit batches, every amendment-spec proposal, and every code-conformance question. State explicitly that no file has been edited, staged, or committed yet, and that no code was read.
4. **Present the report.** The report is the user's observability and consent moment. Present it through the orchestrator and then continue; do not ask "shall I proceed?" — the user's request to run the sweep is the mandate, and the report is the opportunity to stop, redirect, or narrow the scope. The user can interrupt at any point; if the user wants inspection only, stop (that is `check`).
5. **Batch apply.** Group the selected specs by immediate category directory; cap each batch at 8 specs and split a larger category further. For each batch, invoke `spec-drift-pruning` in `single` mode once per spec in a fresh context; the single-spec pass applies the same-described-system edits and returns the applied file list. Ask **no per-spec or per-edit solicitation**. A meaning question stops that edit and is reported; a changed described system stops that spec and becomes a **report-only** amendment-spec proposal with the original untouched and **no new spec file** written. A possible stale claim about the implementation is reported as a **code-conformance question**, never corrected. Collect the batch's file list and drift classes.
6. **Commits.** Hand each batch's file list and drift classes to the orchestrator and the `versionner`; the versionner makes one commit per category directory by default, split by the 8-spec cap. The sweep never commits directly and never runs `git tag`. Run the batch on a branch or a scratch copy, never on `main`; where a project does not branch for this work, the batch edits the working tree under the batch. An implemented spec's text edit keeps its implementation tag and frozen maturity; only `modified_date` moves.
7. **Final report.** State the batches committed, the edits applied, the findings left for the user, every amendment-spec proposal, every code-conformance question, every vocabulary candidate, and anything the user interrupted or redirected.

## Commit batching

Commits are batched for readable history: the default is one commit per category directory, split further by a stated spec-count cap of 8 when a category is large, and the split is stated in the report. Each batch's file list and drift classes are stated in the report, and the `versionner` authors the commit message while this skill never commits directly. The batch runs on a branch or a scratch copy, never directly on `main`; a project that does not branch may edit its working tree under the batch. A batch that edits an implemented spec's text keeps its implementation tag and frozen maturity, and only `modified_date` moves. A spec directly under `specs/` is its own batch; a flat spec is a normal batch, not a structural finding.

## Corpus report shape

The corpus report is the consent and observability moment and precedes every edit; it is not a file, and no code was read to build it. It carries the per-spec inventory and the batch plan in two tables:

| Spec code / name | Size | Maturity | Drift classes | Severity | Route | Planned batch |
|---|---|---|---|---|---|---|

| Batch | Category directory | Specs | File list | Drift classes | Within cap |
|---|---|---|---|---|---|

Below the tables it lists every amendment-spec proposal (proposed code under the amendment-code convention when it amends exactly one spec, citation of the original, changed described system; report-only, no new spec file) and every code-conformance question (claims left untouched for `code-conformance-review`). Routes are `prune`, `amendment-spec proposal`, `scope finding`, `code-conformance question`, `question`, and `skip`.

## Boundaries

- **Thin caller.** The checklist, the guardrail, and the per-spec report shape stay in `spec-drift-pruning`; this skill carries no separate pruning logic and does not restate the checklist.
- **Report precedes the batch.** The corpus report comes before any edit, and **no per-spec or per-edit solicitation** is made; the user can interrupt.
- **`check` writes nothing.** The report-only mode touches no file, and report-only also means no report file and no amendment-spec file.
- **Specs only.** It reads specs only: **never reads code**, never runs tests, never compares the described system to the delivered system, and issues **no conformance verdict**; `code-conformance-review` owns the comparison.
- **Stale claims are questions.** A possible stale claim is a **code-conformance question**, not a correction; it is left untouched and never adjudicated here.
- **Amendment proposals are report-only.** The amendment is **report-only** and writes **no new spec file**; it is never implemented.
- **The versionner commits.** The `versionner` commits and this skill never commits directly; it **never moves a tag** and never runs `git tag`.
- **Vocabulary boundary.** It **does not create vocabulary rows**, does not perform agreed-name substitution, and reports a gap as a vocabulary candidate.
- **Scope rule: no non-spec edits.** Only spec files under `specs/` are edited; roadmaps, approaches, prompts, `VOCABULARY.md`, the project's version file and deployment script, tests, and every other document are read-only.
- **No invented content or restructuring.** No merge or split, no size re-estimation, no rescore of an implemented spec, no invented motivation, scope, observable surface, and no content deletion because a stub or spec has grown beyond its depth.
- **No new artifact and no spontaneity.** No report file, index, or changelog is created; the skill never runs on the agent's own initiative.
