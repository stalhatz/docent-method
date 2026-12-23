---
code: VS04
size: medium
maturity: 9
modified_date: 2026-12-23
approaches: [spec-semantics, planning-document-layers, runtime-idiom-parity, meta-managed-separation, opt-in-skills, escalation-and-delegation, questions-worth-asking]
implemented_git_tag: specs/versioning/VS04_planning_document_refresh_at_landing.md/implemented
---

# Planning-document refresh at spec landing

## Introduction

Planning documents are a project's projection of its own future: the roadmap files say which capabilities come in what order and why, and the project plan turns that order into a calendar and a narration of where the project stands. A projection is worth reading only while it agrees with what has actually happened. The moment that agreement breaks is the moment a unit of work lands: the spec a roadmap still lists as upcoming is now implemented, the dependency it satisfied no longer blocks what came after it, and the calendar entry that was a forecast is now a record. If nothing updates the projection at that moment, the next decision is taken against a picture of a project that no longer exists, and the cost falls on the person using those documents to choose what to do next.

Today the refresh waits for a separate conversation. The planning layers are opt-in, and their upkeep is invoked when the user asks for it or when a discovery moment happens to offer it; landing itself never touches them. That is right for a project that has not adopted the layers, and wrong for one that has: the user has already paid for the documents and must now remember to re-sync them, or work from stale ones. This spec makes the refresh part of landing: when the planning documents exist, the landing that makes a spec real also brings them up to date, in the same single commit. The minimal configuration is untouched — a project with no roadmaps and no project plan lands exactly as it does today, and its discovery offers keep their existing shape.

The change is an increment to the landing contract of Spec branch landing (VS02) and to the unattended accept flow of Non-interactive Sessions (NS01). Its governing themes are [Planning document layers](../../approaches/planning-document-layers.md), which keeps each layer at its own level of exposition (the roadmap carries order and justification, the project plan carries the calendar), [Spec Semantics](../../approaches/spec-semantics.md), which makes the observable surface the whole claim, and [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md), which binds the method to both orchestrator-bearing variants, each in its runtime's idiom.

## Current state

Landing is the one moment every implemented spec passes through, and it is deliberately narrow. Under Spec branch landing (VS02) the work happens on a local `spec/<CODE>` branch; when it is judged complete the branch is squashed onto the shared branch as exactly one commit carrying the single version bump, the implementation marker in the spec's frontmatter, and the matching implementation tag. Nothing else is part of that landing.

The planning documents live beside that contract, not inside it:

- **Roadmaps** under `roadmaps/` group and order specs. The roadmap role already knows how to update one when it is asked to: preserve the historical context, move completed items to a done section or mark their status, and adjust the sequencing that follows. That update semantics runs only inside a roadmap workflow, a project-plan elaboration, or an accepted discovery offer.
- **The project plan** `PROJECT_PLAN.md` calendars the roadmaps and narrates the project's delivery. It is maintained by the project-planner role, again only when invoked.
- **Discovery moments** (DM01) are how the layers get attention at a spec's wrap-up: an offer to group accumulated specs into a roadmap, or to elaborate the calendar over them, rendered as a Yes/No/Never block under durable opt-out flags. They are permission, not duty: the agent may stay silent, and the user may answer No or Never.

So after a spec lands, the roadmaps and the plan keep describing it as future work until someone opens a separate planning conversation. In a non-interactive session the gap compounds: one return flow may accept several specs, and none of them refreshes the roadmaps or the plan that selected them. The documents are also shared files, so the longer they sit stale, the more likely a later refresh collides with other branch work.

## Target state

### The rule

Landing a spec includes a **planning-document refresh** whenever the planning documents exist. It applies to every spec that lands, whatever its kind. The refresh is a landing duty: it asks no Yes/No/Never answer and consults no `never-ask-*` flag. The discovery offers keep their existing shape.

The two documents are independent: `roadmaps/` may exist without a project plan, the plan may exist alone, both may exist, or neither may.

| What exists at landing | What the refresh does |
|---|---|
| Neither | Nothing. The wrap-up discovery moments behave exactly as today. |
| `roadmaps/` only | Full refresh for every roadmap the spec is part of; verify and correct mentions in the rest. |
| `PROJECT_PLAN.md` only | Refresh the project plan. |
| Both | Both refreshes, in the same landing. |

A document that exists but references the spec nowhere gets no work, and the other document is still refreshed: `roadmaps/` present with the spec in none of them changes no roadmap, while the project plan (if it exists) is still brought up to date.

```mermaid
flowchart TD
    A["Spec work judged complete"] --> B{"Do roadmaps/ or PROJECT_PLAN.md exist?"}
    B -->|"neither"| C["Land exactly as today: squash, bump, freeze/tag; discovery moments unchanged"]
    B -->|"roadmaps/ only"| D["Roadmap refresh: full for members; verify-and-correct mentions"]
    B -->|"PROJECT_PLAN.md only"| E["Project-plan refresh"]
    B -->|"both"| F["Both refreshes"]
    D --> K["Bump kind determined by the versioning role"]
    E --> K
    F --> K
    K --> G["Refresh edits committed on the branch: branch-commit mode, no bump, no freeze"]
    G --> H["Version file authored against the shared branch's current state"]
    H --> I["Squash commit carries the implementation and the planning edits"]
    I --> J["Freeze on the squash commit: frontmatter marker plus matching tag"]
```

### The roadmap refresh

For each roadmap the spec is part of, the roadmap role updates the roadmap the way it already updates roadmaps: the spec's status becomes implemented with a dated past-event record, it leaves the planned or next set, the next pointer advances, and the remaining sequence is adjusted for the dependencies its completion satisfies.

**Reference is structural, and depth follows the kind of reference.** Being part of a roadmap and being mentioned in it are different, and both are touched:

- **Member** — the spec has a tracked place in the roadmap's ordering structure: a planned table row, a dependency or sequence node, an ordered scenario step, or a done-section entry. This is the full refresh above. An entry that is already correct is a no-op: the role verifies the representation says implemented with the landing date and corrects it if stale.
- **Mentioned** — a prose reference that assigns no tracked place: another item's rationale saying "when NNXX does this we will be able to…", a relationship note, a passing mention. This gets a lighter pass: verify that the statement remains true after the landing, and correct it minimally when it has gone stale. No restructuring: no rows, nodes, sequence steps, or done-section entries are added, moved, or reordered for a mention.
- **Not referenced at all** — no work.

A roadmap can be a member and also mention the spec elsewhere; the member refresh governs it and keeps those statements true.

The roadmap's own structure is preserved. A roadmap that keeps a status column keeps one; a roadmap that has a done section moves the item there; a dependency diagram marks the node done rather than deleting the record. No planning numbers are introduced: a roadmap never gains a date, duration, or estimate for future work, only the record of what happened (Planning document layers).

### The project-plan refresh

When the project plan exists, the project-planner role refreshes it to the same depth: the spec appears as implemented in whatever tables or diagrams carry it, the calendar bars and milestones it completed are marked done or reached, the narration states what is now true, and the sequencing and decision points its landing resolved are updated. The plan keeps its own exposition level; it is not re-planned.

### Depth: status and sequencing, not a revision

The refresh records the mechanical consequences of the landing and stops there. The division is the one the user drew when choosing the depth:

| In scope | Out of scope |
|---|---|
| The spec's status becomes implemented, with its landing date recorded | Changing the chosen scenario or its rationale |
| The spec leaves the planned/next set; the next pointer advances | Adding, dropping, deferring, or re-scoping specs |
| Dependencies the spec satisfied are marked resolved; newly unblocked items take their place in the order | Re-estimating effort, duration, or risk |
| Calendar bars and milestones reflect the completion | Reordering beyond what dependency resolution forces |
| The narration says what is now true | Rewriting the ambitions or the objective hierarchy |
| Decision points the landing resolved are closed | Opening a fresh planning conversation or a full revision round |

When the landed spec contradicts a planning assumption — a declared dependency turns out impossible, the spec's outcome makes a scenario choice wrong, two roadmaps disagree about what comes next — bookkeeping cannot settle it. The owning role surfaces the conflict with options and a clear call to action (Delegation and escalation), and the user decides. The refresh never silently rewrites planning intent.

### Timing and commit routing

The refresh happens on the branch that is about to land, before the squash commit forms, and its edits travel inside that squash commit together with the implementation (user decision; explicitly chosen over a follow-up commit after landing).

- **Interactive landing beat.** After the work is judged complete, the landing sequence runs: the versioning role determines the bump kind, the planning documents are refreshed, the version file is authored against the shared branch's current state, and the squash commit is formed with the freeze and tag on it. Determining the bump first lets a project plan that carries version markers record the landing version.
- **Unattended return flow.** The same refresh is part of the accept verdict: when the user accepts an unattended run's spec, the planning documents are refreshed on that branch before its squash landing. A discarded spec leaves them untouched, and nothing is refreshed during the run itself, because until the user judges it the branch may not land at all.
- **Exceptional direct commit.** A spec completed by the exceptional direct-to-shared-branch commit is the same moment by another route: if the planning documents exist, the refresh is prepared before that commit lands and rides with it.

The refresh edits are committed on the spec branch as ordinary branch commits in the versioning role's branch-commit mode: conventional format, no version bump, no freeze, no implementation tag (VS02). The subsequent squash carries them onto the shared branch.

### Freeze interaction

The spec's own frontmatter marker and implementation tag are written by the versioning role on the squash commit, after the refresh. At refresh time the spec is not yet frozen and the landing commit does not yet exist, so the planning documents record the status change without citing the landing commit's hash. The implementation tag path is deterministic and may be named, or the document may simply record implemented plus the date; either way the commit identity stays git's to supply afterwards.

### Parity and placement

The method lands in both orchestrator-bearing variants, `opencode_v2/` and `pi/prompts/`, each in its runtime's idiom, and the shared session procedure carries the accept-beat wording once for every variant. In the `opencode_v2/` variant the orchestrator delegates the roadmap writes to the roadmap role and the plan writes to the project-planner role. In pi, where subagents are not built in, the same duty is realized through pi's existing delegation model: the orchestrator either hands the persona to the user with what to run, or performs the small edit itself within its permissions. The shared skill is a single copy, never one per variant.

### No new artifact or gate

The refresh uses the existing roles and the existing documents: no new subagent, no new frontmatter field, no new document kind, and no mechanical gate. It is prompt behaviour, a directive. If a refresh cannot be completed, the orchestrator surfaces that to the user and takes their decision rather than landing silently.

## Observable surface

What a user of a managed project sees after a spec lands:

- In a project with roadmaps, every roadmap the spec is part of shows it as implemented, dated, out of the planned set, with the next item advanced and the dependencies it satisfied resolved; every roadmap that only mentions it has that statement verified and minimally corrected if stale, with no structural change, and a roadmap that does not reference it is unchanged; an entry that already read implemented is verified rather than skipped; the edits are inside the landing commit itself.
- In a project with a project plan, the plan's diagram marks the spec done, its narration states the new position, and the sequencing and decision points its landing resolved are updated; the edits are inside the same landing commit.
- With both documents, both are refreshed in that one landing; with only one, only that one is touched; with neither, the landing is exactly as before and the discovery offers keep their shape.
- Accepting an unattended run's spec performs the same refresh before its squash landing; discarding a spec leaves the planning documents untouched.
- The refresh happens as part of landing and asks no Yes/No/Never answer.
- When a planning assumption is contradicted, the user receives a question with the options and the call to action instead of a silent rewrite of planning intent.
- The same behaviour is present in both shipped variants, with the shared session procedure carrying the accept wording once.

## Open questions

None blocking. Every question is resolved below.

Resolved during elaboration (locked, not reopened):

- **Roadmap-coverage boundary (user ruling, final).** Every roadmap that references the spec is touched, in three tiers: a roadmap the spec is part of (a tracked place in its ordering structure) gets the full refresh; a roadmap that only mentions it gets a lighter pass that verifies the statement is still true and corrects it minimally if stale, with no restructuring; a roadmap that does not reference it gets no work. Membership is read from the roadmap's ordering structure, and an already-correct member entry is verified and corrected if stale.
- **Timing (user decision).** The refresh happens on the spec branch before landing and travels in the same squash commit as the implementation, not as a follow-up commit after landing.
- **Depth (user decision).** Status plus sequencing: not status-only, and not a full revision with the user each time.
- **Scope (user decision).** It applies everywhere a spec lands, including the non-interactive path after an unattended run is accepted.
- **Anchor.** The refresh is an early beat of the step-15 landing sequence: after the work is judged complete and the bump kind is determined, and before the squash forms. In the unattended flow it is part of the accept verdict before the accepted branch is squashed.
- **Only one document exists.** Each document is refreshed independently; there is no requirement that both exist.
- **Freeze interaction.** The refresh precedes the freeze; it records status without citing the not-yet-existing landing commit, because the marker and tag are written on the squash commit afterwards.
- **Commit routing.** The refresh is a branch commit in branch-commit mode (no bump, no freeze), then included in the squash. The exceptional direct-to-shared-branch commit that completes a spec is the one route where it rides a direct commit instead.
- **Preferences.** The refresh is maintenance of documents the user already keeps: it reads no `never-ask-*` flag and asks for no answer. Genuine planning decisions still go to the user.

## Related specs

### Depends upon (if applicable)

None beyond the two specs extended below; their landing mechanics are already implemented and in force.

### Enables (if applicable)

None yet.

### Extends (if applicable)

- [VS02_spec_branch_landing](../versioning/VS02_spec_branch_landing.md) — implemented. This spec adds one beat to its landing sequence: the planning-document refresh, authored on the branch before the squash commit forms and carried inside it. VS02's one-commit-per-spec shape, bump policy, highest-wins rule, conflict surfacing, selective landing, and freeze/tag placement are unchanged; no clause is re-scoped.
- [NS01_non_interactive_sessions](../non_interactive_sessions/NS01_non_interactive_sessions.md) — implemented. This spec adds the same refresh to the return flow's accept verdict, before the accepted branch is squashed. The run itself (selection, branches, terminal marks, session notes, park conditions) is unchanged.

### Supersedes (if applicable)

None.

### Touchpoints / constraints

- [DM01_discovery_moments](../discovery_moments/DM01_discovery_moments.md) — the discovery offers keep their existing shape.
- [VS03_semantic_conflict_reconciliation](./VS03_semantic_conflict_reconciliation.md) — sibling at the same landing path. This refresh adds a new writer to shared planning documents at landing, increasing the chance that two branches edit the same roadmap or plan; VS03's semantic reconciliation, if adopted, is the natural answer to that collision. Neither depends on the other.
- [SO08_late_consolidation_of_spec_write_back](../spec_organization/SO08_late_consolidation_of_spec_write_back.md) — distinction: SO08 consolidates writes back into the spec at the end of a cycle; this spec refreshes the planning documents and never changes the spec's content.
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) — the roadmap and project-planner edits remain with their owning roles under their consult-and-comply duties; the refresh invokes them and does not bypass them.
- [CQ05_frozen_fixture_qa](../code_quality/CQ05_frozen_fixture_qa.md) — gates the shipped-prompt and shared-skill change; the exercise content belongs to this spec.
- [CQ04_prompt_single_source_of_truth](../code_quality/CQ04_prompt_single_source_of_truth.md) — mechanism, not content: the wording is hand-rolled across the variants now and a later generator must preserve it.
- [SO01_spec_directory_organization](../spec_organization/SO01_spec_directory_organization.md) — the `VS` category directory and code convention established by VS01 are followed; this is id `04` in the family.
- Themes: [Planning document layers](../../approaches/planning-document-layers.md), [Spec Semantics](../../approaches/spec-semantics.md), [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md), [Meta/Managed Separation](../../approaches/meta-managed-separation.md), [Opt-In Skills](../../approaches/opt-in-skills.md), [Delegation and escalation](../../approaches/escalation-and-delegation.md), [Questions Worth Asking](../../approaches/questions-worth-asking.md).

## Technical details

Anchors for the implementation planner; line numbers are orientation and must be re-read before implementing.

- **Code and location.** `specs/versioning/VS04_planning_document_refresh_at_landing.md`, code `VS04` — next free identifier in `specs/versioning/` after VS01–VS03 in the visible corpus (VS03 is the sibling stub on semantic conflict reconciliation; recheck the family at landing and renumber the later draft if another draft claimed a letter or id). Category choice follows the repository's live categorized practice: the subject is the landing path and the versioning role's commit sequence, established in `specs/versioning/` by VS01 and VS02. `size: medium` — one cross-cutting landing beat across two orchestrator prompts, the shared session skill, two roles' refresh modes, and a frozen-fixture exercise. `maturity: 9` — every question is resolved (the last one, roadmap coverage, by the user's three-tier reference ruling: full refresh for members, verify-and-correct for mentions, no work for unreferenced roadmaps), the observable surface is clear, and feasibility and resource attribution are sound; the remaining work is the ordinary planning round. `modified_date: 2026-12-23`.
- **Interactive landing anchors.** `opencode_v2/orchestrator.md` L94 (step 15: branch-commit mode, then the non-optional landing beat) and `pi/prompts/orchestrator.md` L55 (the same step). The refresh beat is inserted before the squash forms, worded as a duty. The step-14 discovery-moment lines (`opencode_v2/orchestrator.md` L90–93, `pi/prompts/orchestrator.md` L51–54) stay byte-stable.
- **Version-contract anchors.** `opencode_v2/orchestrator.md` L229–241 and `pi/prompts/orchestrator.md` L149–161 (the managed-project version contract) describe the landing sequence the refresh joins; the refresh is not a version concern and gets no bump of its own, but the ordering (bump determined → refresh → version file authored → squash) belongs there or beside it.
- **Unattended accept anchor.** `skills/non-interactive-session/SKILL.md` L49 (the accept verdict: land by squash, freeze on the squash commit, strip session notes). The refresh is added before that squash; `discard` (L51) leaves the planning documents untouched. The child prompt files (`opencode_v2/sessionchild.md`, `pi/prompts/sessionchild.md`) are not the host of this beat: the child does not refresh, the parent does at accept.
- **Roadmap role surface.** `opencode_v2/roadmap.md` L126–133 (workflow step 6: create or update the roadmap; move completed items to a done section, adjust future sequencing) and `pi/prompts/roadmap.md` L91–97. The refresh is an invocation of the existing update semantics with a bounded mandate: status plus sequencing only, no re-discussion of the roadmap's ambition, no planning numbers. Membership is read from the roadmap's own ordering structure — a table row, a diagram node, an ordered scenario step, or a done-section entry; a link inside another item's rationale is a mention (verify-and-correct tier), not membership (full-refresh tier). The mention tier is bounded the same way: it verifies and minimally corrects prose that references the spec, and restructures nothing. The roadmap role's write permissions already cover `roadmaps/**` (`opencode_v2/roadmap.md` frontmatter L6–31).
- **Project-planner surface.** `opencode_v2/projectplanner.md` L91–110 (its workflow) and `pi/prompts/projectplanner.md` L56–75; its write permissions already cover `PROJECT_PLAN.md` and `roadmaps/**`. The refresh invocation is bounded the same way: diagrams and narration to the new status, no scenario re-planning, no estimate changes.
- **Versioning role surface.** `opencode_v2/versionner.md` L111–122 (landing) and L124–128 (branch-commit mode); `pi/prompts/versionner.md` L91–102 and L104–108. The refresh branch commit uses branch-commit mode: conventional formatting, no step-7 marker, no step-9 tag, no version bump. The landing squash then takes the one bump for the whole branch and performs the freeze on the squash commit.
- **Freeze mechanics.** The marker is `implemented_git_tag` with value `<spec_path>/implemented`; the matching tag is created on the squash commit. The refresh runs before both exist. A planning document may name the deterministic tag path or the landing date; it must not carry a commit hash it cannot know.
- **Document metadata and consult-and-comply.** The refreshed roadmap and project plan update their own `modified_date` frontmatter (currency metadata, not history). The owning roles' consult-and-comply duties apply to the refresh as to any edit of those documents: they fresh-read the applicable `approaches/` themes and surface conflicts rather than silently deviating (AP01). The refresh adds no new theme requirement to those documents.
- **Parity map.** `opencode_v2/orchestrator.md`, `pi/prompts/orchestrator.md`, `opencode_v2/roadmap.md`, `pi/prompts/roadmap.md`, `opencode_v2/projectplanner.md`, `pi/prompts/projectplanner.md`, and the single shared `skills/non-interactive-session/SKILL.md`. The two variant trees carry the same method in each runtime's idiom; the shared skill stays one copy. A missing surface is an incomplete rollout, not a variant difference. In pi the orchestrator realizes the roadmap/plan edits through its existing delegation model (hand the persona to the user, or do the small edit itself within its permissions), never by inventing an in-process subagent.
- **CQ05 gate.** `tests/test_cq05_frozen_fixture_qa.sh` must pass before the shipped changes are presented as done. Add a `VS04|mature|vs04_planning_refresh|…` owner row under the existing bounded-extension mechanism, with a new exercise and golden under `tests/fixtures/cq05/exercises/` following the `vs02_landing_mature.sh` idiom (scratch work under a wiped `$FIXTURE_ROOT/vs04-work/`, never mutating pinned ages or existing goldens; no literal `hooks` token, since the `t4` no-gate grep scans exercises). The exercise asserts: the refresh duty is present in both orchestrators and the shared skill; the refresh precedes the squash and its edits are inside the landing commit; every roadmap the spec is part of is refreshed (status, date, next pointer, satisfied dependency), a roadmap that only mentions it has that statement verified and minimally corrected when stale with no structural change, and an already-correct member entry is verified as a no-op rather than skipped; a project plan is refreshed (diagram status, narration, sequencing); each document is refreshed independently when only one exists; the discovery-moment lines and their flag semantics are byte-stable; the roadmap and project-planner refresh invocations are bounded to status plus sequencing; and the branch commit uses branch-commit mode with no bump and no freeze. It also asserts the shipped-prompt wording is positive and minimal: the positive refresh duty and its depth and membership rules are present, while the design-time disambiguations (the directory-gating contrast, future-facing versus historical, offer suppression, and "not a discovery offer" beyond the positive rule) are absent from prompt and skill text. Negative proofs: removing the duty from one variant flips it red; moving the refresh to a follow-up commit after landing flips it red; letting the refresh add a future date or estimate to a roadmap flips it red; letting it change a scenario or drop a spec flips it red; leaving a stale mention uncorrected flips it red; restructuring a mention-only roadmap (adding a row, node, sequence step, or done-section entry) flips it red; reintroducing a design-time disambiguation as a negative prompt clause flips it red.
- **Shipped-prompt wording: positive and minimal.** The prompt text states the rule positively and as briefly as it allows: refresh the planning documents as part of landing, with the depth and membership rules. Design-time disambiguation does not belong in prompt text. The constraint binds both orchestrators, the roadmap and project-planner refresh invocations, and the shared accept beat in the session skill. Ordinary prohibitions that are genuinely part of the rule stay, for example a roadmap refresh introduces no planning numbers. The absence assertions live in the CQ05 exercise, never in the shipped text.
- **CQ04 migration.** Hand-roll the wording across both in-scope trees and the shared skill now; keep the added blocks cleanly delimited and identical across the trees they repeat in, so the Prompt Single Source of Truth generator absorbs them unchanged when it lands.
- **Approach non-triggers, stated explicitly.** [Atomic State Changes](../../approaches/atomic-state-changes.md) governs state mutated outside the repository working tree (deployments); the refresh edits committed files and git history only, so it is not triggered and is deliberately not declared.
- **Roadmap relationship.** Un-roadmapped at creation; no roadmap membership is claimed. The nearest thematic home, if the user later adopts it, is the document-coherence roadmap (`roadmaps/RM02_document_coherence.md`), whose subject is keeping managed documents coherent. A roadmaps discovery moment may fire at this spec's own wrap-up.
- **Freeze and change discipline.** On implementation this spec freezes its own described system — the document-existence conditions, the mandatory (non-offer) character of the refresh, the roadmap and project-plan refresh depth, the pre-squash timing inside the landing commit, the accept-flow application, the freeze-interaction rule, and the two-variant parity plus shared-skill placement — together with the freeze mechanics it inherits from Spec branch landing (VS02) and Implemented-Spec Freeze (SO06). A later change to any of those needs a further amendment spec with its own code; wording, structure, and citation improvements that preserve the same system are text revisions; a defective implementation of the unchanged described system is a correction commit that moves this spec's tag.
