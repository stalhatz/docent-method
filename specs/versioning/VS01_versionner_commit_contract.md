---
code: VS01
size: medium
maturity: 9
modified_date: 2026-12-04
approaches: [spec-semantics, meta-managed-separation, runtime-idiom-parity, opt-in-skills, planning-document-layers]
implemented_git_tag: specs/versioning/VS01_versionner_commit_contract.md/implemented
---

# Versionner commit contract

## Introduction

A development project's memory is not the chat that produced it; it is version control plus the documents that state intent. The promise of this system is *traceability* — a line that runs vision to roadmaps to specs to plans to code — and *continuity* — decisions that survive context windows because they live in versioned documents. That promise holds only if the moment work is recorded actually happens and records the whole truth: that a spec declared finished is provably the one that was built, and that a project which carries a version number carries an honest one.

Who this serves is anyone running a real project through the shipped prompts — the managed-project user, not the maintainer of this repository. What is at stake is the trustworthiness of the record. A spec's "implemented" claim is a frozen truth state; if the freeze can silently not happen, the document layer lies. A release that ships without its version moving, or with a version that ignores whether the change was a fix or a breaking change, makes the number meaningless to every downstream consumer. Today the recording step is a privilege of a single dedicated role, described in its instructions but guaranteed by nothing and silent about version numbers — and instructions that only sometimes run are indistinguishable, from the user's side, from instructions that do not exist. The role already performs the freeze by hand; what it does not yet have is a stated contract, a version policy, or any guarantee the step is reached. This spec fixes the contract the recording step must satisfy, leaving the [Spec Semantics](../../approaches/spec-semantics.md) and [Meta-Managed Separation](../../approaches/meta-managed-separation.md) themes intact: obligations stay directives, and a shipped prompt embodying a rule never gains a duty to read the rule's home.

## Current state

The system separates roles: a dedicated versioning role owns commits, and the implementation role is deliberately barred from committing, so there is exactly one intended path by which work enters history. The orchestrator's workflows end each interactive cycle — spec completion, roadmap acceptance — by asking that versioning role to commit, and the versioning role's instructions already describe adding an implementation marker to a completed spec's metadata and creating a matching tag.

Three gaps break the promise:

1. **The freeze is unguaranteed.** The marker-and-tag behaviour exists only as advice inside one shipped prompt. Nothing in any spec states what the contract is, nothing verifies it held, and no detection exists. A spec can therefore sit with an implementation marker but no tag, a tag but no marker, or the marker added to the wrong commit.
2. **Version numbers are ignored entirely.** The versioning role enforces a commit-message convention but says nothing about the project's version. A project that carries a version artifact receives no bump, or an arbitrary one, and the relationship between the kind of change and the size of the bump is undefined.
3. **The path itself can be skipped.** Because the only commit path is an orchestrator instruction, an agent that finishes work and simply fails to route the commit leaves the work unrecorded.

A concern that is deliberately *not* this spec's: the state written inside a spec's own metadata. The versioning role introduces no new spec metadata of its own — it adds only the implementation marker the existing freeze already prescribes — and this spec does not attempt to police all possible metadata duplication across the system. Whatever freshness a spec's metadata needs belongs to the spec-agent surface, not to the versioning role, and this spec assigns the versioning role no metadata-maintenance duty of any kind.

## Target state

A generic **commit contract** for projects managed through the shipped prompts. It is generic because a managed project may be written in any language with any layout: the contract names roles, obligations, and observable outcomes, and it must not assume this repository's files.

Its obligations split by how far they reach across the prompt variants. The versioning role's own contract — the freeze it already performs, plus the reading of the version convention and the determination of the bump — applies to every variant tree that carries the versioning role (`opencode_agentic/`, `opencode/`, `pi/prompts/`). The duty to author the file edits that apply the contract — the managed project's version file and its `CONTRIBUTING.md` — belongs to the orchestrator, as do the guarantee that the commit step is taken and the safety net below; those apply only to the variants that carry an orchestrator (`opencode_agentic/`, `pi/prompts/`). The orchestrator-less `opencode/` tree has no workflow to host them, and its absence there is scoped out under [Variant Scope](../../approaches/variant-scope.md), not a parity gap. The versioning role never gains write access to the version file: it reads, determines, commits, and tags, and it keeps its existing freeze edit of a spec's frontmatter, untouched.

The contract has three parts: the freeze it must preserve, the version bump it must add, and the guarantee that the commit step is actually reached.

```mermaid
flowchart TD
    A["Work completes on a spec"] --> B{"Orchestrator routes the commit to the versionner"}
    B --> C["Versionner freeze: implementation marker + matching tag (existing duty, preserved)"]
    B --> D["Versionner reads the managed project's CONTRIBUTING.md for the version convention"]
    D -->|"convention declared"| E{"Versionner classifies the commit kind"}
    D -->|"not declared"| Q["Orchestrator asks the user; orchestrator writes the answer into CONTRIBUTING.md"]
    Q --> E
    E -->|"new capability (feat)"| F["Orchestrator applies a minor bump; versionner commits and tags"]
    E -->|"any other ordinary kind"| G["Orchestrator applies a patch bump; versionner commits and tags"]
    E -->|"breaking change"| H["Versionner returns the question; orchestrator asks the user; the commit waits"]
    H -->|"version below 1.0.0"| I["Orchestrator applies a minor bump; versionner commits and tags"]
    H -->|"version 1.0.0 or above"| J["Orchestrator applies the user's answer; versionner commits and tags"]
    E -. "NS01 non-freezing run-time session commit" .-> L["Exempt: no bump, no freeze"]
    A -. "orchestrator safety net at wrap-up and on resume" .-> R["Finished spec missing its marker or tag: surfaced; versionner re-invoked"]
```

### 1. The freeze contract (existing behaviour, preserved)

When a commit completes a spec, that commit is the spec's implementation. The versioning role **already performs this freeze**: it adds the spec's implementation marker to the spec's frontmatter and places the matching marker on the commit, so the spec and the commit that realised it are discovered from each other. This is not new work; the new write ownership changes nothing here, and the role keeps this edit exactly as it is. What the contract adds around the freeze is the guarantee and detection below that it actually happened. A correction commit that substantially re-implements a spec moves the marker to the new commit rather than leaving it on the superseded one. A commit explicitly made outside the freeze — a run-time commit during an unattended run — freezes nothing and adds no marker, exactly as the existing non-freezing mode already prescribes.

The contract is bidirectional and locally checkable without reading spec prose: a spec that claims implementation names the commit, and that commit carries the spec's marker.

### 2. The version-bump contract

When a commit lands, the project's version number moves by a policy mapped from the commit's own conventional-commit kind. The versioning role does not guess where the version lives: the canonical version-file location and convention are declared in the managed project's `CONTRIBUTING.md`, which the role reads. If `CONTRIBUTING.md` does not declare it, the role does not guess — it returns a question, the orchestrator puts it to the user, and the orchestrator writes the user's answer into `CONTRIBUTING.md` so future commits find it.

The versioning role does not edit the version artifact itself. Once the role determines the bump, the orchestrator authors the edit to the version file, and the versioning role then lands the commit and tag. One writer of the version artifact is preserved, and the role's commit-and-tag remit is undisturbed.

**Every commit bumps.** The policy maps each commit's own kind to the component that moves:

| Commit kind | Version component moved |
|---|---|
| New capability (a `feat` commit) | minor |
| Any other ordinary kind (defect repair, documentation, tests, refactor, chore, performance) | patch |
| Breaking change | never automatic — see below |

A **breaking change is never applied automatically**. The role returns to the orchestrator with the question, the orchestrator asks the user, and the commit waits for the user's answer before proceeding; the orchestrator then applies the resulting decision to the version file before the commit proceeds. While the project's version is below 1.0.0, a breaking change moves the **minor** component — the Semantic Versioning convention for pre-1.0 releases — and never the major one. At 1.0.0 and above, the user's answer decides the bump.

**One explicit exemption.** The non-freezing run-time session commits of Non-interactive Sessions (NS01) are exempt from the bump: they are branch-local run state recorded during an unattended run, not a release, so they neither move the version nor freeze a spec. This exemption is flagged deliberately so the user can overturn it; if overturned, every-commit bumping would apply to those commits too. The exemption does not touch the acceptance-time freeze NS01 owns at the close of a session.

The role reports which version artifact it read and which component is to move, so the user can correct a wrong reading rather than discover it later. A project that carries no version at all, as declared in its `CONTRIBUTING.md`, is unaffected: the absence of a version is a legitimate project shape, not a gap to backfill.

### 3. The guarantee that the commit step is taken

The decision to call the versioning role lives in the orchestrator's prompt and workflow: the orchestrator's workflows end each interactive cycle by telling the role to commit. Keeping that step from being skipped is **prompt behaviour — directives over gates** — not a mechanical block: a writer is never stopped, and no commit is refused. Two coordinated means make the step hard to skip without pretending to enforce it:

- **Orchestrator hardening** — the commit step becomes a non-optional closing beat of every workflow that ends in work, reinforced as a standing directive, so it is reached by construction rather than by remembering a numbered line.
- **An orchestrator-side safety net** — at its spec wrap-up (the moment it invokes the versioning role) and whenever it resumes work after a gap, the orchestrator checks that a finished spec carries its implementation marker and its matching tag; if either is missing it re-invokes the versioning role rather than proceeding. The check is a standing directive, never a mechanical gate: it blocks nothing and refuses no commit.

Both means live in the orchestrator, so both are scoped to the orchestrator-bearing variants under [Variant Scope](../../approaches/variant-scope.md). No general-purpose fallback commit route is offered. The separation-of-roles working rule keeps the freeze logic with its single owner, and the runtimes that have no subagents by design cannot host such a route; a second route would duplicate the freeze outside that owner. This is stated so a planner does not reintroduce it.

## Observable surface

All claims below are what a managed-project user sees, in any managed project, without reading this repository's files.

- When a spec's work is completed and its commit lands, the spec's metadata carries the implementation marker and the commit carries the matching marker, each discoverable from the other; a later correction commit moves the marker rather than accumulating stale ones. This is the existing freeze, preserved rather than changed.
- When a commit lands, the project's version number moves by the commit's own kind: a new capability moves the minor component; every other ordinary kind — a defect repair, documentation, tests, a refactor, a chore, performance work — moves the patch component. Every commit bumps. The orchestrator authors the version-file edit and the role states which version artifact it read and which component is bumped.
- A breaking change never moves the version automatically: the role surfaces the question, the orchestrator asks the user, the commit waits for the user's answer before proceeding, and the orchestrator applies the resulting decision. While the version is below 1.0.0 the breaking change moves the minor component, never the major one; at 1.0.0 and above the user's answer decides.
- The canonical version location and convention come from the managed project's `CONTRIBUTING.md`; when they are not declared there, the user is asked rather than guessed at, and the orchestrator writes the answer into `CONTRIBUTING.md` so a later commit finds it.
- The non-freezing run-time session commits of Non-interactive Sessions (NS01) do not move the version: they are branch-local run state, and they are exempt from the bump as well as from the freeze.
- A project that carries no version at all is left alone.
- A spec that claims implementation without its marker or tag, or work reported as done with no commit behind it, is surfaced as a discrepancy instead of passing silently: the orchestrator checks at its wrap-up and on resume and re-invokes the versioning role when the marker or tag is missing.
- What does not happen is part of the surface too: no mechanical block refuses a commit; the versioning role never edits the version file; the freeze is never performed twice by two different routes; a run-time commit in an unattended run still freezes nothing; and no general-purpose fallback route carries the freeze. **(superseded by SO09 — retained as this feature's boundary; non-occurrence is no longer part of the observable surface)**

## QA

The exercise runs the contract against a real managed-project fixture built as real as possible — a small project with a working test suite, a `CONTRIBUTING.md` declaring where its version lives, and a genuine version artifact — driven through the shipped prompts. Real repositories, real commits, real tags, and real prompt behaviour are the material; void-function mocks are insufficient. The exercise draws on the rich-project age (the Mature pin) that already carries a project's docs and code, adding the version convention and a genuine version artifact in its own runtime material without altering the pinned age; that age is this spec's stated coverage under Frozen-Fixture QA (CQ05).

The exercise walks these beats, reading only the resulting repository state:

1. **Freeze preserved.** A spec is implemented through the shipped workflow and its commit lands; the spec metadata and the commit tag name each other.
2. **Correction moves the marker.** A follow-up correction commit re-implements the spec substantially; the marker moves to the new commit, and no stale marker remains on the old one.
3. **New capability moves the minor component.** A new-capability commit lands; the minor component moves and the others do not, and the role reports the artifact it read and the component it determined.
4. **Ordinary kinds move the patch component.** A defect-repair commit and a documentation or test commit each land; the patch component moves each time and the minor and major do not.
5. **Breaking change pauses and asks.** A breaking change is staged; the role does not move the version, it surfaces the question, the orchestrator asks the user, and the commit waits for the answer before the orchestrator applies it and the commit proceeds.
6. **Pre-1.0 breaking change moves the minor component.** In a fixture whose version is below 1.0.0, a breaking change moves the minor component and never the major one.
7. **Undeclared version convention.** A fixture whose `CONTRIBUTING.md` does not declare the version location: the role asks rather than guessing, the user answers, and the orchestrator writes the answer into `CONTRIBUTING.md` so a later commit finds it.
8. **Missed marker surfaced by the safety net.** A spec is placed in a state that claims implementation while no marker or tag exists; at its wrap-up and again on resume the orchestrator surfaces the discrepancy and re-invokes the versioning role rather than proceeding silently.
9. **Non-freezing session commit is exempt.** A run-time commit made in the non-freezing unattended mode lands without moving the version and without adding a marker to any spec.

The human judge reads the repository state against the contract and rules whether the record is trustworthy. Because the implementation edits shipped prompts, Frozen-Fixture QA (CQ05) runs as the gate: its auto-run and auto-check rules prepare the verdict, the user approves it, and a failing exercise is fixed rather than committed over. The gate is still not a block — an explicit override remains possible and is never the normal flow.

## Open questions

None blocking. Every question that required a user decision before planning is resolved and recorded under *Resolved during elaboration* below.

One decision is **flagged for the user's attention but is not a blocking question**: the Non-interactive Sessions (NS01) bump exemption in §2. It is a default the user may overturn at any time, and planning can proceed either way; overturning it would make every-commit bumping apply to branch-local run-state commits too.

Resolved during elaboration (locked, not reopened):

- **The freeze is existing behaviour to preserve.** The implementation marker plus matching tag already live in the versioning role's instructions; this spec adds only the guarantee and detection that they happened, never a redesign of the freeze. The freeze edit stays with the role.
- **Write ownership.** The orchestrator writes the managed project's version file and its `CONTRIBUTING.md`; the versioning role never gains write access to the version file. Division of labour: the orchestrator edits files; the versioning role commits and tags, and keeps its existing freeze edit of a spec's frontmatter. When the version convention is missing, the orchestrator asks the user and writes the answer into `CONTRIBUTING.md`. When a breaking change is detected, the orchestrator asks the user and then applies the version decision to the version file before the commit proceeds.
- **Version location is declared, not guessed.** The canonical version-file location and convention come from the managed project's `CONTRIBUTING.md`; when undeclared, the orchestrator asks and writes the answer back into `CONTRIBUTING.md`.
- **Bump scope and policy.** Every commit bumps: a new capability moves the minor component; every other ordinary kind moves the patch component; a breaking change is never applied automatically and is decided by the user; below 1.0.0 a breaking change moves the minor component, never the major one. The NS01 non-freezing run-time session commits are exempt and flagged for overturn.
- **Safety net.** The "a spec claims implementation but has no marker or tag" check is an orchestrator-side directive, non-blocking: the orchestrator verifies at its spec wrap-up (when it invokes the versioning role) and when resuming work after a gap, and re-invokes the versioning role if the marker or tag is missing. Prompt behaviour, directives over gates; no mechanical gate.
- **No new metadata.** The versioning role introduces no new spec metadata of its own beyond the existing implementation marker, and this spec does not attempt to police all possible metadata duplication across the system. Any concern about metadata staying fresh inside a spec belongs to the spec-agent surface.
- **No fallback commit route.** The general-purpose fallback route is rejected; the guarantee is orchestrator hardening plus the orchestrator-side safety net, and it is prompt behaviour, directives over gates.
- **Variant scope.** The role's own contract — the freeze, the version-convention reading, and the bump determination — ships in every tree that carries the role; the orchestration-driven file-editing duty, the guarantee, and the safety net ship only in the orchestrator-bearing trees, and the orchestrator-less tree's absence is scoped out under [Variant Scope](../../approaches/variant-scope.md).

## Related specs

### Depends upon (if applicable)

None. The contract can be written and implemented without waiting on any spec.

### Enables (if applicable)

- Frozen-Fixture QA (CQ05) is the gate this spec's shipped-prompt changes pass through; the relationship is a gate dependency, not a capability this spec unlocks.

### Extends (if applicable)

- Non-interactive Sessions (NS01) — Non-interactive Sessions owns the non-freezing run-time commit mode and its acceptance-time freeze; this spec states the freeze contract the acceptance step depends on and exempts that mode's run-time commits from the bump. It does not re-litigate session mechanics.

### Supersedes (if applicable)

None. No existing spec owns the versioning commit contract.

### Superseded by (if applicable)

- [SO09_qa_scope_and_dead_reference_purge](../spec_organization/SO09_qa_scope_and_dead_reference_purge.md) — supersedes only this spec's non-occurrence wording, now retained as a feature boundary; the described system is unchanged.

### Constrains / constrained by (if applicable)

- Constrained by [Spec Semantics](../../approaches/spec-semantics.md) — this is a functional spec: it states an observable surface and a real-complexity exercise, and its verdict is the user's judgement at that exercise. Its obligations stay directives, never gates.
- Constrained by [Meta-Managed Separation](../../approaches/meta-managed-separation.md) — the contract is embodied in shipped prompts without imposing any reading duty on them, and it shapes managed-project behaviour, not this meta-repo's own.
- Constrained by [Variant Scope](../../approaches/variant-scope.md) — the role's own contract follows the role wherever it ships; the orchestrator-driven file-editing duty, guarantee, and safety net are scoped to the orchestrator-bearing variants, and the orchestrator-less tree's absence is not a parity gap.
- Constrained by [Opt-In Skills](../../approaches/opt-in-skills.md) — the versioning role is one of the irreducible per-variant pieces that stays in prompts rather than moving to a skill, so this spec's rules land in the role prompts, not in a skill.
- Spec maturity score (SO04) — SO04 owns the maturity field and its frozen-at-implementation retention. Any metadata-staleness concern inside a spec's text belongs to the spec-agent surface, not to the versioning role; this spec assigns the versioner no metadata-maintenance duty and does not reopen SO04's design.
- Staleness detection (DC04) — Staleness detection adds an advisory note at the same commit chokepoint; this spec and DC04 both use the chokepoint rather than owning each other's output.
- Project event log (EL01) — Project event log proposes a queue-append at the same chokepoint; if it lands, its entries and this spec's commit duties coexist at that point.
- Prompt single-source-of-truth (CQ04) — Prompt single-source-of-truth will generate the role prompts from one source, so this spec's wording must be expressible and survivable under generation. Until then the wording is hand-rolled across the variant trees.
- [SO01_spec_directory_organization](../spec_organization/SO01_spec_directory_organization.md) — this spec introduces the new `VS` category directory following SO01's convention.
- Roadmap membership: none yet — un-roadmapped at creation.

## Technical details

Anchors for the implementation planner. Concrete paths, symbols, and line numbers live here only; the behavioural sections above speak notionally.

- **Role prompt surface.** The versioning role prompt exists as `opencode_agentic/versionner.md`, `opencode/versionner.md`, and `pi/prompts/versionner.md`. All three carry the same numbered commit workflow. The existing freeze is the "Verify frontmatter" step (`opencode_agentic/versionner.md` L83, `opencode/versionner.md` L83, `pi/prompts/versionner.md` L70) and the "Create implementation tag" step (`opencode_agentic/versionner.md` L87–89, `opencode/versionner.md` L87–89, `pi/prompts/versionner.md` L74–76). This spec preserves those steps unchanged and adds the version-bump section wherever the role ships. The non-freezing run-time mode is the "Session-commit mode" section (`opencode_agentic/versionner.md` L104–106; `pi/prompts/versionner.md` L91–93), absent from `opencode/versionner.md` because that tree hosts no sessions; those session commits are exempt from the bump (see §2).
- **Write ownership (resolved).** File authorship is split: the orchestrator writes the managed project's version file and its `CONTRIBUTING.md`; the versioning role never gains write access to the version file. The role keeps its existing freeze edit of a spec's frontmatter (`implemented_git_tag`) and its commit-and-tag remit; this spec does not redesign that edit and does not widen the role's permission block. In the orchestrator-less `opencode/` tree there is no orchestrator to author the version-file or `CONTRIBUTING.md` edit; the role still ships its version-convention reading and bump determination, while the file-editing half is orchestration-driven and its absence there is scoped out under [Variant Scope](../../approaches/variant-scope.md). The planner must not widen the versioning role's permissions to write the version file.
- **Orchestrator invocation surface.** The commit step lives at the end of the orchestrator workflows: the first commit (`opencode_agentic/orchestrator.md` L51, whose pre-existing `verionner` typo this hardening corrects), spec-workflow step 15 (`opencode_agentic/orchestrator.md` L76), and roadmap-workflow step 10 (`opencode_agentic/orchestrator.md` L115); mirrored in `pi/prompts/orchestrator.md` (L30, L55, L94). No test, gate, or fallback enforces it. The `opencode/` tree has no orchestrator, so the guarantee and safety net under §3 have no host there — their absence is scoped out under [Variant Scope](../../approaches/variant-scope.md), not a partial rollout. The hardening adds these closing beats as non-optional and as a standing directive; the orchestrator-side safety net is the standing wrap-up-and-resume check defined in §3.
- **Single commit path.** The implementation role is denied `git commit *` in `opencode_agentic/builder.md` L18 and `opencode/builder.md` L18, confirming the versioning role is the only intended commit route. No fallback route is to be added (see §3).
- **Version convention surface.** The canonical version-file location and convention are declared in the managed project's `CONTRIBUTING.md`. The role reads `CONTRIBUTING.md`, determines the bump, and reports what it read; the orchestrator applies the bump to the declared artifact. When `CONTRIBUTING.md` is absent or silent, the role asks via the orchestrator and the orchestrator writes the answer back into `CONTRIBUTING.md`. The role must not guess the version location from language and layout conventions (a Node manifest, a Python project manifest, a Rust package manifest, or a plain version file are all plausible but none is assumed). This repository is not the target and is not special-cased. It now carries a repo-local `VERSION` file and a `CONTRIBUTING.md` declaring it — a separate dogfooding move committed on its own, not this spec's output — so under the contract its own orchestration would find the convention declared rather than ask; whether that dogfooding choice stays here remains a separate consideration, not a target-state claim.
- **Two-beat invocation (determine, then land).** The bump contract runs as two beats, not one suspended call: the role reads the convention, determines and reports the component, and returns control to its caller; the caller authors the version-file edit; the role is then re-invoked to land the commit and the tag. The commit waits for the user's answer when the convention is undeclared or the change is breaking. The caller that authors the edit is the orchestrator in the orchestrator-bearing trees, and the user in the orchestrator-less `opencode/` tree — that tree gains no orchestrated file-editing duty, staying scoped out under [Variant Scope](../../approaches/variant-scope.md). A planner should not model the role as holding an invocation open while the caller edits, and the orchestrator must route the second beat explicitly.
- **Freeze marker anchors.** The implementation marker is `implemented_git_tag` in a spec's frontmatter, added at implementation, and the matching tag is `git tag <spec_path>/implemented`. The maturity field and its frozen-retention rule are defined by Spec maturity score (SO04) and echoed in the shared template subsection (`opencode_agentic/spec.md` around L179–183). The template fixes the frontmatter order `code`, `size`, `maturity`, `modified_date`, `approaches`, with `implemented_git_tag` added at implementation. The role adds `implemented_git_tag` as part of the existing freeze and introduces no other spec metadata of its own; this spec does not attempt to police all possible metadata duplication, and `maturity` and the rest are the spec agent's surface.
- **Approach non-triggers, stated explicitly.** The [Atomic State Changes](../../approaches/atomic-state-changes.md) theme governs state mutated outside the repository working tree (deployments); the commit, tag, marker, and version-file edits of this contract are in-repo git and file operations, so that theme is not triggered and is deliberately not declared. The [Planning Document Layers](../../approaches/planning-document-layers.md) theme bans planning projections from roadmaps; a product version number is release identity, not a planning projection, so the theme is not in tension with this spec — it is declared because this spec was drafted under it and because a version number must never be promoted into a roadmap as a planning figure.
- **CQ04 migration.** Hand-roll the prompt wording across the variant trees now; the Prompt Single Source of Truth (CQ04) generator, when it lands, absorbs it unchanged — mechanism, not content.
- **CQ05 gate.** `tests/test_cq05_frozen_fixture_qa.sh` must pass before the shipped-prompt changes are presented as done. Per Frozen-Fixture QA (CQ05), this spec owns its exercise content and states its age coverage: the Mature age (the rich-project moment that already carries docs and code) as the stated coverage, with the `CONTRIBUTING.md` version convention, a genuine version artifact, a working test suite, and real git built at runtime under the exercise's own `vs01-work/` scratch seeded from that age's toy, so the pinned age stays unmutated — the same bounded-extension pattern NS01 established — plus the spec-with-implementation-claim case that supplies the detection beat. The harness registry currently carries owners CQ03 (`developed mature`), SO04 (`init`), and NS01 (`mature`); a VS01 owner row is added under the same mechanism, asserting the role's contract in all three variant trees and the orchestrator-driven file-editing, guarantee, and safety net only in the two orchestrator-bearing trees, with the `opencode/` tree asserted clean of the guarantee. Automation prepares the verdict; the user approves it.
- **Category convention.** New category `VS` = versioning, directory `specs/versioning/`, first id `01`. The Spec Directory Organization (SO01) category table gains a row when SO01 is next touched; this spec does not edit it.
- **Roadmap relationship.** Un-roadmapped at creation; no roadmap membership is claimed. A roadmaps discovery moment may fire at this spec's wrap-up.
