---
code: CQ05
size: medium
modified_date: 2026-09-06
approaches: [meta-managed-separation]
implemented_git_tag: specs/code_quality/CQ05_frozen_fixture_qa.md/implemented
---

# Frozen fixture QA harness

## Introduction

Trustworthy quality judgement needs a repeatable exercise. When the thing being judged can only be exercised live — against mutable working state, with a person in the loop holding the context — every verdict is a one-off: it cannot be re-run, compared, or trusted twice. The way out is a frozen exercise ground: recreate a tiny synthetic stand-in at pinned past states, run a fixed exercise against each state, check fixed expectations automatically, and hand a human a verdict to approve. This spec defines that exercise ground for this repo's shipped prompts, skills, and scripts, so their quality claims rest on something re-runnable rather than on a single live run.

Per `approaches/meta-managed-separation.md`, the scope here is this repo QA-ing its shipped prompts against a synthetic stand-in; the single scope note is in Target state §1. Everywhere else, plain "toy repo / shipped prompts" wording applies.

## Current state

The repo has two testing precedents but no frozen exercise ground. The deployment script's integration suite builds small per-case sandboxes from the live tree — each case starts fresh, but nothing pins a past repo state and nothing replays the same exercise across states. The portable harness suite runs the persona-permission checks wherever the runtime is installed, but it exercises the live tree only. Interactive end-to-end QA stays a user-in-the-loop moment in the orchestrator workflow; the Spec-Semantics Prompt Imposition (SO02) open question on dogfood QA names the realism gap (a toy render plus a skill run proves too little) but proposes no fixture-repo mechanism. So today there is no way to say "recreate these past states and show the expectations still hold" — that sentence has no referent.

## Target state

The harness recreates isolated toy repos at pinned frozen toy states, auto-runs a fixed exercise against each state, auto-checks fixed expectations, and reports a verdict the user approves. Testing automation is in scope: auto-recreation, auto-run, and auto-check are the mechanism. Two things stay out: (a) mechanical blocking gates — no tool blocks writes or commits; (b) any change to interactive end-to-end QA itself — that workflow moment keeps its existing shape.

### 1. Scope and vocabulary

The fixture repo is the CLI to-do toy — a minimal synthetic managed-project stand-in continuing the TT01 task-tracker lineage: a deterministic dependency-free CLI to-do app (add/list/done, file-backed JSON) plus a few specs plus one roadmap, fully understandable by inspection — curated to exercise shipped prompts, skills, and scripts with predictable expected behaviour. It is explicitly NOT a copy of this (agents) repo: this repo is an atypical meta-harness, too complex to read choices and expected behaviour off directly, so the exercise ground is a toy simple enough to understand at a glance. "Frozen" means a pinned snapshot state of the toy fixture, not the frozen-document content cut of Coherence Duties and Bounding (DC02). The harness exercises shipped prompts, skills, and scripts against the toy repo, not against copies of this repo. No further meta-*/managed-* vocabulary is used.

### 2. Fixture self-containment contract

Each fixture is an isolated full copy of the toy carrying everything the exercise needs: the toy code plus toy specs/roadmap plus the pinned shipped prompts, skills, and scripts under test. The exercise inside a fixture never depends on the ambient environment around it: it runs identically regardless of where the developer's checkout sits, which runtime variant is under test, or what the surrounding shell exports. Environment influence is scrubbed out so no ambient directory or install-location value leaks into the run, and the same frozen toy state reproduces identically across all shipped prompt-variant trees (opencode_*/pi variants). Full copy of the toy is the default mechanism; a lighter mechanism is acceptable only if it is proven to satisfy this same isolation contract. The live tree of this repo never enters the fixture except as the pinned shipped prompts under test.

### 3. Frozen states

The harness recreates a small named set of pinned to-do states from the same CLI to-do lineage — three lifecycle pins, kept small on purpose:

- **Init** — empty/new project moment (bare to-do: empty list plus add, minimal CLI code, no specs, roadmaps, plans, or approaches yet); serves creation-time specs (exercises that start from nothing).
- **Developed** — mid-maturity elaboration moment (to-do with existing roadmaps plus specs/plans elaborated from them, e.g. due/tags/filter features); serves plan-elaboration specs (exercises that work up a project plan out of existing roadmaps).
- **Mature** — full-maturity moment (rich to-do: CLI code plus specs plus roadmaps plus plans plus approaches, e.g. a storage-format approach, plus full docs); serves spec-from-roadmap specs (exercises that create a spec from an existing roadmap in a rich project). Approaches appear only here: creation/plan moments don't need them; the spec-from-rich-project moment does.

Each member is identified by an exact pin and reproducible on demand. The three pins carry known behaviour deltas (one state passes an expectation another deliberately flips) so they are different enough to catch regressions in shipped behaviour yet small enough to hold in the head and cheap enough to re-run in full. The set is at least these three and stays small: a fourth pin is added only with justification (a consumer moment none of the three can serve), never by casual accretion. Age coverage is the owner's choice, stated explicitly: each spec covers only the toy age(s) matching its consumer moment — Init for creation (starts from nothing), Developed for plan-elaboration (works up a plan from existing roadmaps), Mature for spec-from-rich-project (creates a spec from a roadmap in a rich project). Covering one, two, or three ages is allowed; covering all three is never required. Each spec states explicitly in its own content which age(s) it covers (see §6). Who authors and curates the three instances and the re-pin versus retirement rules is open (see Open questions); the contract is only that every member is exactly pinned and re-creatable.

### 4. Auto-run and auto-check

For each covered frozen toy age, the harness builds a fresh copy, runs the fixed exercise, compares against the saved answers, and reports per-age pass/fail — all without human hands in the middle. In plain words, alongside the technical terms:

- **Creation (owner writes actions + expected answer).** The owning spec writes down a short list of toy actions plus the answer it expects back (its per-age checks plus saved answers). Example: add `buy-milk`, add `pay-rent --tag home`, then `list --tag home` should show only `pay-rent`. For behaviour with no screen output, the owner writes a one-line plain check instead — e.g. "a starting copy must reject `--tag`" (an expectation that the command fails rather than a screen text to compare).
- **Run (harness builds a fresh copy per covered age, runs, compares).** For each age the spec covers (§3), the harness builds a fresh copy of the toy at that pinned age, runs the listed actions inside that copy, and compares what happened against the saved answers.
- **Report (per-age pass/fail + mismatch + age).** The harness reports, for each covered age separately: pass or fail, what mismatched, and which age it mismatched on — so the approve-or-fix decision is informed.
- **On fail (agent fixes, does not commit).** A failing age means the agent fixes the shipped behaviour rather than committing over the failure. The human approve moment is preserved: automation prepares the verdict, never discharges it; forcing a commit over failure stays an explicit user override (see §5).

The exercise content itself — which actions and which expected answers — is not owned here (see §6); this spec owns only the mechanism that runs it and checks it. The technical contract behind these plain words (executable shape, exit codes, mismatch lines, golden outputs) lives in Technical details only.

### 5. Obligatory QA directives

Fixture QA is a MUST-run / MUST-fix stage of work touching shipped prompts, skills, or scripts, stated as directives over the existing workflow, never as mechanical gates:

- The agent runs the harness exercise before presenting work as done and fixes failures instead of committing over them.
- Nothing in the tooling blocks a write or a commit; the developer's sovereignty to force a commit over a failing exercise is preserved, but that path is an explicit override, never the normal flow.
- The human approve moment is preserved: automation prepares the verdict, never discharges it.

### 6. Division of labour: mechanism here, content in every spec

This spec is the anchor: it defines the harness mechanism and the contract every exercise honours (§§2–5, §7). The exercise content lives with each spec: every spec owns its testing content — its expected to-do behaviour expressed as actions plus expected answers (per-age checks plus saved answers, §4) against the frozen to-do lifecycle pin(s) matching its consumer moment — and exploits the harness to run it. Age coverage is the owner's choice, stated explicitly in the owning spec: Init for creation-time specs (exercises that start from nothing), Developed for plan-elaboration specs (exercises that work up a project plan out of existing roadmaps), Mature for spec-from-roadmap specs (exercises that create a spec from an existing roadmap in a rich project). A spec covers only the age(s) its behaviour consumes — one, two, or three ages allowed, all three never required — and states explicitly which age(s) it covers. The mapping examples (creation → Init, plan-elaboration → Developed, spec-from-rich-project → Mature) are guides to that choice, not fixed assignments. Concretely, the hardened extension behaviour of Extension Hardening (CQ03) is candidate content (its permission expectations expressed as to-do toy actions plus expected answers against its covered frozen to-do age(s)); the portable resolution contract of Test Harness Portability (CQ02) and the transactional deployment behaviour of Deployment Script Robustness (CQ01) are likewise content owners (their resolution / deployment expectations expressed as to-do toy actions plus expected answers against their covered age(s)), not mechanism duplicates. Future harness mechanism work belongs to new specs in the testing category (see §8); future exercise content belongs to the spec whose behaviour is exercised, expressed as to-do toy actions plus expected answers against the applicable pin(s).

### 7. Report

Every run ends in a verdict report to the developer and user: per-age pass/fail, what was exercised, and on failure what mismatched and which frozen to-do age it mismatched on, so the approve-or-fix decision is informed. The exact surface the report travels through is open (see Open questions).

### 8. Category and roadmap placement

This anchor stays where it is: code `CQ05` at its current path. It is a testing-infrastructure spec by subject and will be dual-listed against the testing-infrastructure roadmap once that roadmap exists. New harness mechanism specs go in the testing category with the `TI` prefix; that roadmap is planned, not yet created, and creating it is out of scope here. This spec is never split to fit a size bucket: it stays one anchor (mechanism plus contract) because the "what is this spec?" question — the repeatable exercise ground and its rules — is concisely answerable as one. Same-level comparisons apply softly to siblings in the same category only. The `size:` frontmatter above is the size ground truth; roadmaps link to it, never duplicate it.

## Observable surface

None observable in shipped runtime behaviour. No prompt, skill, or script changes what it emits; no workflow step changes shape. The observable change is developer-facing QA capability: a repeatable exercise can be invoked, re-run, and reported. That absence marks this as a testing spec, whose verdict is automatic pass/fail rather than user judgement of a surface.

## QA

The exercise proving this spec runs the harness mechanism end to end against real frozen to-do ages with real shipped content — void checks are insufficient. In plain words: take a real exercise drawn from an owning spec (for example, the permission expectations of Extension Hardening (CQ03) written as toy actions plus expected answers — add `buy-milk`, add `pay-rent --tag home`, `list --tag home` should show only `pay-rent`, plus a one-line check such as "a starting copy must reject `--tag`"), build a fresh copy of the toy at each covered age, run the actions inside each copy, compare against the saved answers, and show the per-age verdict report (pass/fail plus what mismatched plus which age). The run must cover the age(s) the owning spec claims (one, two, or three ages; all three never required for any single spec) and demonstrate the self-containment contract: the same to-do ages reproduce identically across prompt-variant trees with ambient environment influence scrubbed out, and a deliberately introduced wrong saved answer surfaces as a reported failure (naming the age and the mismatch) that the agent fixes rather than commits. QA artifacts produced here may be reused at workflow moments but are not automatic testing of shipped behaviour — they enable the approve-or-fix judgement. The user approves the verdict or explicitly forces over it.

## Open questions

1. **Curatorship of the three to-do instances.** Given the locked toy choice (CLI to-do app in the TT01 task-tracker lineage: add/list/done, file-backed JSON, deterministic, no deps), who authors and owns the Init / Developed / Mature instances of that to-do lineage, where the three pinned to-do instances live, and how they evolve: when a fourth pin is justified (a consumer moment none of the three can serve) versus when an existing pin is re-pinned to track evolved shipped behaviour versus when a stale pin is retired.
2. **Report channel.** Through which surface does the verdict report reach the developer and user (command output, file, prompt surface), and what is its minimal shape beyond per-age pass/fail plus mismatch plus age account?

Resolved during elaboration (locked, not reopened):

- **Testing automation in scope.** The harness auto-recreates, auto-runs, and auto-checks. Excluded is only mechanical blocking (no tool blocks writes; the user may force a commit as explicit override) and any change to interactive end-to-end QA itself (that workflow moment keeps its shape).
- **QA obligatory as directives.** Fixture QA is MUST-run / MUST-fix, phrased as directives over the workflow, never as gates.
- **Self-containment as reproducibility.** Isolation via pinned full copy of the toy (toy code plus toy specs/roadmap plus pinned shipped prompts under test), environment-scrubbed, identical across variant trees; full copy of the toy preferred, lighter mechanisms only if proven equivalent.
- **Division of labour.** Harness mechanism here; testing content owned by every spec as to-do toy expectations and run through the harness.
- **Category.** New mechanism specs go in the testing category with the `TI` prefix; this anchor stays `CQ05` at its current path and is dual-listed later. The testing-infrastructure roadmap is planned, not created here.
- **Expected-results format locked on option 1 (per-age checks plus saved answers).** Each spec owns its actions plus expected answers per covered age; the harness builds a fresh copy per covered age, runs, compares against golden stdout, and reports per-age pass/fail plus mismatch plus age. Technical contract: one executable per covered age, 0 on match / non-zero on mismatch, single `MISMATCH:` line, golden-stdout comparison. Plain-words workflow lives in Target §4 and QA; the contract lives in Technical details only.
- **Age coverage is owner's choice.** Each spec covers only the age(s) matching its consumer moment (Init = creation, Developed = plan-elaboration, Mature = spec-from-rich-project); one, two, or three ages allowed, all three never required; stated explicitly in §3 and §6 and in each owning spec.

## Related specs
### Depends upon (if applicable)
- [CQ02_test_harness_portability](../code_quality/CQ02_test_harness_portability.md) – the portable resolution contract this harness builds on and must not break; its expectations are also candidate exercise content.
- [CQ01_deployment_script_robustness](../code_quality/CQ01_deployment_script_robustness.md) – the per-case sandbox pattern is the closest precedent; its transactional deployment behaviour is candidate exercise content.

### Enables (if applicable)
- Future testing-category (`TI`) harness mechanism specs: this anchor defines the mechanism and contract they extend with new capabilities.

### Extends (if applicable)
- [CQ03_extension_hardening](../code_quality/CQ03_extension_hardening.md) – hardened extension behaviour is the first candidate exercise content replayed through this harness.

### Supersedes (if applicable)
None.

### Touchpoints / constraints
- [SO02_spec_semantics_prompt_imposition](../spec_organization/SO02_spec_semantics_prompt_imposition.md) (dogfood QA open question; notional-targeting limbs) – this harness answers the QA-realism gap without touching the builder or the interactive end-to-end moment: the builder stays Red-Green-Refactor unit/integration only, the user-in-the-loop moment keeps its shape, and no auto-built end-to-end suite is smuggled in.
- [DC03_coherence_subagent](../document_coherence/DC03_coherence_subagent.md) – no overlap: the Coherence Subagent (DC03) is a read-only detector over documents, this harness recreates fixtures and checks expectations; they share only the advisory instinct (automation prepares, human disposes).
- [DC02_coherence_duties_and_bounding](../document_coherence/DC02_coherence_duties_and_bounding.md) – terminology only: "frozen" here means toy fixture snapshot state, not the frozen-document content cut.

## Technical details

- **Precedent mechanisms (notional anchors above, concrete here).** The per-case sandbox precedent is the `make_fixture()` helper in the deployment-script integration suite, which copies script plus source trees per case under a temp `HOME`. The portable harness precedent is the `piPkgDir` ordered resolution chain (explicit override first, then package-path lookup, then global-root lookup) with per-step validation and a single guiding stderr error path. Neither mechanism is reused directly; they bound what the planner may assume already exists.
- **Self-containment mechanics for the planner.** The fixture copy must include the CLI to-do code (add/list/done, file-backed JSON, deterministic, no deps) plus to-do specs/roadmap plus the shipped trees for all prompt variants (opencode_*/pi) pinned at the frozen to-do state. The in-fixture run must scrub environment influence: no read of ambient install-location overrides or working-directory values from outside the fixture, and no dependence on the invoking checkout's path. Verification is greppable and behavioural: the same frozen to-do pin recreated twice (including across variant trees under test) yields identical exercise outcomes; injecting an ambient-only value changes nothing.
- **Full-copy default.** The planner starts from plain recursive copy of the pinned to-do toy. A worktree, tarball, or other lighter mechanism may replace it only with a demonstrated equivalence argument: same pinned to-do inputs, same scrubbed environment, identical outcomes across variant trees.
- **No mechanical gates.** The implementation adds no pre-write hook, no commit blocker, and no CI gate. Obligatory force comes from workflow directives (the agent's MUST-run / MUST-fix duty plus the user approve moment), not from tooling that refuses writes. The force-commit override path must keep working.
- **Untouched shapes.** The orchestrator's user-run interactive end-to-end moment and the builder's Red-Green-Refactor unit/integration shape are inputs, not targets: the harness must not reshape, replace, or auto-build either. Exercise content that lives in `## QA` sections of owning specs stays QA-enabling (real data enabling judgement), never automatic testing of shipped behaviour.
- **Test plan.** Recreate the covered lifecycle pin(s) (Init / Developed / Mature — as many as the owning spec covers, one to three, never required all three) and show identical outcomes across variant trees with a scrubbed environment; introduce one wrong saved answer and show a per-age failure report naming the to-do age and the mismatch, followed by fix-not-commit behaviour; show the force-commit override still functions as an explicit path; show the interactive end-to-end workflow moment and builder shape unchanged.
- **Technical contract for per-age checks plus saved answers (locked option 1).** Each owning spec ships one executable check per covered age. Each executable exits 0 on match and non-zero on mismatch; on mismatch it emits a single `MISMATCH:` line naming the age and the divergence, and the harness compares captured stdout against the saved golden stdout for that age. Plain-words descriptions (§4, QA) are the readable face; this contract is the enforceable ground truth for the planner.
