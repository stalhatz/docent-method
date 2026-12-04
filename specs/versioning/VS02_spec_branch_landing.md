---
code: VS02
size: medium
maturity: 9
modified_date: 2026-12-04
approaches: [spec-semantics, meta-managed-separation, runtime-idiom-parity, opt-in-skills, planning-document-layers]
implemented_git_tag: specs/versioning/VS02_spec_branch_landing.md/implemented
---

# Spec branch landing (one spec, one branch)

## Introduction

A development project's history is meant to be readable memory: each entry should correspond to one deliberate, judged unit of work, so that anyone auditing the project can ask "what changed for this feature?" and receive one answer. A project's version number is meant to be honest in the same way: it should move when something real ships, not every time an intermediate edit was saved. And continuous integration — automated builds and tests running on a server against the work in progress — needs the opposite of a frozen line: a mutable stretch of history it can pull, test, and write durable corrections back into, repeatedly, while the work is still being shaped. These three needs conflict if every edit must land directly on the main line of development: the main line fills with iteration noise, the version number churns on every save, and CI has nowhere safe to push.

The resolution is a separation of concerns between where work happens and where work is recorded. Work — a single spec's implementation, including any CI corrections — happens on its own local line of work, a branch, which is understood to be temporary scaffolding: pollution of project history by definition, valuable while in use and gone once the work is done. Recording happens once, when the finished branch is squashed into a single commit on the main line: one commit per spec on main (the original readability principle preserved intact), one version bump, one implementation freeze, one tag. This serves anyone running a real project through the shipped prompts who wants CI/CD in the loop without a polluted main line or a meaningless version number.

Project-locally, the system already owns two halves of this contract and neither is being discarded. Versionner commit contract (VS01) owns the freeze (an implementation marker in a spec's frontmatter plus a matching git tag binding spec to commit), the version-bump policy mapped from conventional-commit kinds, the breaking-change pause, and the wrap-up safety net — but it fires per landed commit ("every commit bumps"). Non-interactive sessions (NS01) already works one branch per spec with non-freezing run-time commits and squash available on request — but its accept step defaults to a non-fast-forward merge, chosen when the freeze tag could still sit on branch history. This spec amends the timing of VS01's clauses (when the bump and freeze fire) by generalising its branch-local exemption from session commits to all pre-landing branch work, inherits NS01's branch-per-spec model, and re-scopes NS01's merge default to squash as the one landing shape system-wide — stating each re-scoped frozen clause explicitly rather than editing the frozen specs themselves. Remote transport (push, pull, hosting) stays out of scope: branches are local, and the user and any CI server arrange their own remotes.

## Current state

The system records work by landing commits directly on the shared line of development, and the versioning role's contract is written around that shape. Under Versionner commit contract (VS01), every commit that lands moves the project's version — a new capability moves the minor component, every other ordinary kind moves the patch component, a breaking change pauses for the user — and the commit that completes a spec performs the freeze in the same motion: the implementation marker is written into the spec's frontmatter and the matching tag is placed on that commit. The orchestrator's workflows end each cycle by routing the commit to the versioning role, and a safety net at wrap-up and on resume re-invokes the role if a finished spec is missing its marker or tag. The implementation role is denied committing outright, so agents have exactly one intended path into history.

Continuous integration has no place in that shape. An external CI server that wants to pull work-in-progress, run the suite, and commit a durable correction back has no mutable line to work on without exposing iteration noise on the main line; if it committed through the normal path, each correction would bump the version and (being spec-completing or not) muddy the freeze contract. The contract is silent about CI because it was written as if every commit were a release event.

Non-interactive sessions (NS01) already departs from the one-line shape — one branch per approved spec, non-freezing run-time commits so an interrupted run loses nothing, nothing merged until the user judges — but only for unattended runs and only partially: its acceptance step defaults to a non-fast-forward merge (chosen precisely because a squash would orphan the implementation tag then sitting on branch history), with squash available on request. Interactive spec work has no branch phase at all: the agent works on the shared line, commits land incrementally, and the coherence of each commit is the versioning role's step-4 check against that commit's own diff.

Three gaps break the promise for a project that wants CI and a clean main line:

1. **No mutable line for spec work.** Interactive work has no branch to iterate on, so CI either cannot participate or pollutes the main line; NS01's branch model exists but is scoped to sessions.
2. **Version churn under iteration.** Under every-commit bumping, branch-level iteration (agent saves and CI corrections alike) would move the version repeatedly for work that has not shipped; there is no general exemption for pre-landing branch work, only NS01's session-commit carve-out.
3. **Freeze and tag bound to the wrong commit.** The freeze fires on whichever commit completes the spec — under a branch flow that would be a branch commit, orphaned by a later squash; NS01's non-fast-forward default exists only to dodge that hazard.

## Target state

A branch-per-spec landing contract for projects managed through the shipped prompts. Each spec's work happens on a local branch named for the spec; the branch accumulates ordinary commits — agent iterations and CI durable-content corrections alike — none of which bump the version and none of which freeze the spec; at the end the branch lands on the shared branch via squash merge, and that single landing commit is where the version bump, the implementation freeze, and the implementation tag each happen exactly once. Main therefore keeps exactly one commit per spec.

```mermaid
flowchart TD
    A["Spec selected for work"] --> B["Branch opened: spec/<CODE> from the shared branch"]
    B --> C["Agent iteration commits on the branch"]
    C --> D["CI durable-content commits on the branch (external actor)"]
    D --> E{"Out-of-scope work slipped into the branch?"}
    E -->|"yes"| F["Selective landing: stage the whole diff, land the spec-coherent part, unstage and route the remainder (file / branch / hunk level)"]
    E -->|"no"| G["Versionner runs its coherence check against the full branch diff"]
    F --> G
    G --> H{"Shared branch moved since the branch was cut?"}
    H -->|"yes"| I["Versionner surfaces the conflict; two orders: incorporate the landed commit into the branch then land, or land then resolve"]
    I --> G
    H -->|"no"| J["Squash merge onto the shared branch"]
    J --> K["Versionner authors the single squash message: one coherent ≤72-char summary, one bump kind (highest component wins), branch name in the body"]
    K --> L["Breaking change? pause for the user, exactly as VS01 prescribes"]
    L --> M["Orchestrator applies the single version bump against main's current state"]
    M --> N["Freeze on the squash commit only: implementation marker + matching tag; tag exists nowhere on branch history"]
    N --> O["Branch deleted; main carries one commit for the spec"]
    P["Exceptional direct-to-main commit (out-of-spec, manual)"] --> Q["VS01 unchanged: every-commit bump, normal freeze if it completes a spec"]
```

### Branching: where work happens

Spec work always branches. The orchestrator opens a local branch for the spec, named `spec/<CODE>` — the spec code is unique and self-identifying, so no date, slug, or ordinal is needed. Non-interactive sessions (NS01) keeps its own date/slug/ordinal grammar for its session branches; that grammar stays NS01's and is not generalised. Parallel live spec branches are allowed: there is no git-level one-branch-at-a-time ban, because managed projects may have several developers working at once. The discipline that keeps parallel work sane is the one NS01 already applies at selection time — specs in flight are non-overlapping by declaration — not a branch rule. Conflicts at landing are then the ordinary cost of parallel development, not an anomaly.

Branches are local. Remote transport — pushing, pulling, hosting — is out of scope for this contract: how the user or an external CI server obtains the branch is their arrangement, not the system's. From the contract's point of view the branch simply accumulates commits, whatever their origin.

### Branch commits: no bump, no freeze

Every commit made on the spec's branch, before landing, is exempt from both the version bump and the freeze. This generalises the one exemption Versionner commit contract (VS01) already carries — the non-freezing run-time session commits of Non-interactive Sessions (NS01) — from session commits to all pre-landing branch work: agent iterations, amendments, and CI corrections alike. VS01's "every commit bumps" rule is amended accordingly: it continues to govern commits that land directly on the shared branch (see the exceptional path below), while branch work, which lands as one squash commit, is governed by this spec's landing rules.

Continuous integration is an expected participant, not a violation. CI is an external actor: the single-commit-path rule (the implementation role is the only agent route into history) governs agents, not CI, and the contract tolerates and expects CI commits on the branch. CI commits carry durable content only — things intended to stay in the project, possibly amended during later testing — and never transient test-state snapshots. Their conventional-commit kinds are classified like any other content when the branch lands, feeding the highest-component rule below.

One invariant follows directly and is worth stating plainly: **because branch commits never bump, branches never touch the version file.** The most predictable conflict of parallel work — two in-flight branches each editing the version artifact — cannot happen; the single bump is authored once at landing, against the shared branch's current state.

### Landing: squash as the one shape

When the work is judged complete, the versioning role lands the branch with a squash merge onto the shared branch. Squash is the one landing shape system-wide — there is no default non-fast-forward merge and no per-case alternative. This re-scopes the frozen Non-interactive sessions (NS01) acceptance clause ("merge with `git merge --no-ff` by default, `--squash` on request"): NS01's accept step lands by squash like everything else, stated here as an explicit re-scoping of that clause; the frozen spec itself is not edited.

NS01 chose non-fast-forward as its default for two reasons, and both are addressed:

- **Tag reachability.** A squash orphans branch history, which would strand an implementation tag created on a branch commit. That hazard is removed by this spec's central rule: the implementation tag — and the frontmatter implementation marker it pairs with — is created **only on the squash commit on the shared branch**. No tag ever exists on branch history, so squashing strands nothing.
- **Recording the branch.** A non-fast-forward merge commit names the branch it merged. The function is preserved without keeping the history: the squash commit's body names the branch it came from. The branch name is a pointer for traceability; losing the within-spec trail itself is not a tradeoff, because branch work is temporary pollution by definition — the point of the squash is precisely that it disappears.

### The squash commit: one message, one kind, relocated coherence

The versioning role authors the single squash commit message: one coherent summary of the whole branch (within the conventional-commit subject limit the role already enforces) and one bump kind for the entire branch. The bump kind follows **highest component wins**: if any commit on the branch is a new capability, the landing moves the minor component; otherwise the landing moves the patch component. A breaking change anywhere on the branch still pauses for the user exactly as Versionner commit contract (VS01) prescribes — surfaced, asked, waited upon — and while the version is below 1.0.0 the breaking change moves the minor component, never the major one, again per VS01. Once the kind is settled and any pause resolved, the orchestrator applies the one bump against the shared branch's current state, and the versioning role lands the commit and the tag.

This is where the system's coherence check relocates. Under the old one-commit-on-main shape, the versioning role's commit-coherence step nudged each commit's size and focus as it landed — sprawl had nowhere to hide because every commit was judged individually. On a branch, that feedback moves to the squash: one summary line of at most 72 characters and one bump kind covering the entire branch is where incoherent sprawl becomes unhideable, and the versioning role's existing coherence step runs at the squash against the full branch diff rather than against an intermediate commit. The spec layer's own size judgement — the size field, the maturity score, the independently testable surface a spec must retain — is unaffected and continues to constrain sprawl before any branch is opened.

### Selective landing

Landing is selective by design: if work outside the spec's scope slipped into the branch, it is not silently swallowed into the spec's commit and never discarded. A squash merge stages the whole diff without committing; the spec-coherent part is landed, and the remainder is unstaged and routed. Routing works at three granularities, chosen by what slipped:

- **File level** — whole files that do not belong: unstage their paths; the work then either lands as an exceptional direct commit or moves to its own branch.
- **Branch level** — a coherent stray piece: split it out to a second branch before landing the spec branch.
- **Hunk level** — interleaved edits within shared files: split the staged diff so only the spec's hunks are committed.

The versioning role's coherence step is the guardrail that catches the slip before the commit lands. One general rule covers anything branch-only: content that exists only to serve the branch — working notes and the like — belongs in the spec file itself as a note while the branch is live, never scattered across other files; being branch-only-relevant, it does not enter the landing, and is stripped before the squash commit forms, like any other branch-only material.

### Conflicts at landing

When the shared branch has moved since the branch was cut — another spec landed first — the versioning role surfaces the conflict and never forces a merge. Two legitimate orders exist, natural under parallel development and constrained by the non-overlap discipline applied at selection: incorporate the landed commit into the spec branch and commit, then land; or land and resolve. The choice is ordinary project judgment at the moment of landing; the contract requires only that the conflict is surfaced rather than papered over.

### The exceptional direct path

Commits made directly on the shared branch, outside any spec branch, remain possible. They are exceptional: small, out-of-spec (a chore, a hotfix note, a documentation touch), and require manual intervention. For these, Versionner commit contract (VS01) is unchanged — every-commit bumping applies, and the freeze applies normally if such a commit completes a spec. Spec work, by contrast, always branches. The two regimes are disjoint: branch work lands once via squash with one bump; direct commits bump per commit.

### Freeze and safety net, re-timed

The freeze contract of Versionner commit contract (VS01) is preserved in substance and re-timed in occurrence. When the squash commit lands, it is the spec's implementation commit: the versioning role writes the implementation marker into the spec's frontmatter and places the matching tag on that squash commit, so spec and commit discover each other, exactly bidirectionally as VS01 requires. A correction that substantially re-implements a spec later moves the marker to the new landing commit, never accumulating stale markers — VS01's correction rule, applied to landing commits. The orchestrator's wrap-up and resume safety net checks the post-landing state: a finished spec whose marker or tag is missing is surfaced and the versioning role re-invoked, directives over gates as VS01 prescribes; during branch work the spec does not yet claim implementation, so the net has nothing to flag until landing.

### Variant scope and placement

The contract ships in the two orchestrator-bearing variant trees — `opencode_agentic/` and `pi/prompts/` — per Runtime Idiom Parity: parity binds over the whole variant set, and the non-agentic `opencode/` tree is no longer part of that set; its versionner prompt is untouched by this spec. The versioning role's landing duties and the orchestrator's bump-authoring, conflict-surfacing, and safety-net duties are irreducible per-variant prompt pieces under Opt-In Skills, while NS01's shared accept-beat wording — re-scoped here from non-fast-forward to squash — lives once in the shared session skill. Wording is hand-rolled now and structured to survive Prompt Single-Source-of-Truth (CQ04) generation when that work lands.

## Observable surface

All claims below are what a managed-project user sees, in any managed project, without reading this repository's files.

- When a spec is selected for work, a local branch named for that spec code is opened from the shared branch; work proceeds there, and other spec branches may be live at the same time without interference.
- While work is in progress, commits accumulate on the branch — including corrections authored by an external CI server — and none of them moves the project's version number and none of them writes an implementation marker or creates an implementation tag; the version file is never edited from a branch.
- When the branch lands, the shared branch gains exactly one commit for the spec; its message is a single coherent summary under the conventional-commit subject limit, its body names the branch it came from, and it carries one bump kind determined by highest component wins — any new capability on the branch makes the landing a minor move, otherwise patch.
- A breaking change anywhere on the branch pauses the landing: the question is surfaced, the user is asked, and the commit waits for the answer; below 1.0.0 the resulting move is minor, never major.
- The project's version number moves exactly once per landing, applied against the shared branch's current state at the moment of landing.
- The spec's frontmatter carries the implementation marker and the landing commit carries the matching tag, each discoverable from the other; the tag exists only on that landing commit — inspecting the branch history shows no implementation tag anywhere on it.
- If out-of-scope work is present on the branch, only the spec-coherent part lands in the spec's commit; the remainder is visibly unstaged and routed — to its own branch or to an explicit out-of-scope commit — never swallowed into the spec commit and never dropped.
- If another spec landed on the shared branch first, the conflict is surfaced before landing rather than resolved silently; landing proceeds only after the user's side picks one of the two ordinary orders.
- An exceptional direct commit on the shared branch still moves the version on that commit itself, and still freezes if it completes a spec — out-of-spec direct commits behave exactly as before.
- On acceptance of a non-interactive session's spec, the accepted branch lands by squash like any other spec branch; branch-only content never appears on the shared branch.
- What does not happen is part of the surface too: no branch commit bumps or freezes; the version file is never touched from a branch; no implementation tag is ever created on branch history; the versioning role never forces a merge; no mechanical block refuses a commit; and remote push/pull operations are never performed by this contract. **(superseded by SO09 — retained as this feature's boundary; non-occurrence is no longer part of the observable surface)**

## QA

The exercise runs the landing contract against a real managed-project fixture built as real as possible — a small project with a working test suite, a `CONTRIBUTING.md` declaring where its version lives, a genuine version artifact, and real git — driven through the shipped prompts. Real branches, real commits, real tags, real version-artifact moves, and real prompt behaviour are the material; void-function mocks are insufficient. The exercise draws on the rich-project age (the Mature pin) that already carries a project's docs and code, adding the version convention and a genuine version artifact in its own runtime material without altering the pinned age; that age is this spec's stated coverage under Frozen-Fixture QA (CQ05).

The exercise walks these beats, reading only the resulting repository state:

1. **Branch opened.** A spec is selected; a branch named for its code exists, cut from the shared branch, and the shared branch's head is unchanged by anything that follows while the branch is live.
2. **Branch commits do not bump or freeze.** Several agent iteration commits land on the branch; the version artifact is unmoved, no spec frontmatter carries an implementation marker, and `git tag --points-at` over the branch's commits finds no implementation tag.
3. **CI durable commit.** A simulated external CI server commits a durable content correction onto the branch (a test tightening that stays); the commit is present on the branch, still with no bump and no freeze.
4. **Branch never touches the version file.** Across all branch commits, the version file's content on the branch equals the shared branch's version file — no branch commit modified it.
5. **Selective landing.** Out-of-scope work is slipped into the branch (a stray file and a stray hunk in a shared file); at landing only the spec-coherent part enters the squash commit, the remainder is unstaged and routed (the stray file to its own explicit commit or branch, the stray hunk split out), and nothing is silently swallowed or discarded.
6. **Conflict surfaced.** A second legitimate spec branch is landed on the shared branch first; when the first branch then lands, the conflict is surfaced rather than auto-resolved, and landing completes only after one of the two orders — incorporate then land, or land then resolve — is taken.
7. **Squash landing with highest-wins, feat case.** A branch containing at least one new-capability commit plus ordinary commits squashes to one commit on the shared branch; the minor component moves and the patch and major components do not; the commit body names the branch; a plain branch containing only ordinary kinds moves patch only.
8. **Breaking-change pause preserved.** A branch containing a breaking change stops at the pause: the question is surfaced, no version moves, no commit lands until the user answers; below 1.0.0 the answer moves minor, never major.
9. **Freeze and tag only on the squash commit.** After landing, the spec's frontmatter marker and the implementation tag both resolve to the squash commit, they name each other bidirectionally, and the branch's own commits carry no such tag.
10. **Out-of-scope direct commit still bumps.** An exceptional direct commit on the shared branch moves the version on that commit itself, per Versionner commit contract (VS01).
11. **Session accept-beat is squash.** A non-interactive session spec is accepted; the accept step lands its branch by squash (not by non-fast-forward merge), the freeze lands on the squash commit, and branch-only content is absent from the shared branch after landing.
12. **Coherence at squash.** The squash message is one summary within the subject limit covering the whole branch, and the versioning role's coherence check demonstrably ran against the full branch diff (a deliberately sprawling branch is caught at landing).

The human judge reads the repository state against the contract and rules whether the record is trustworthy: one commit per spec on main, exactly one bump and one freeze per landing, branches inert before it. Because the implementation edits shipped prompts and the shared session skill, Frozen-Fixture QA (CQ05) runs as the gate: its auto-run and auto-check rules prepare the verdict, the user approves it, and a failing exercise is fixed rather than committed over. The gate is still not a block — an explicit override remains possible and is never the normal flow.

## Open questions

None blocking. Every question that required a user decision before planning was ruled and is recorded under *Resolved during elaboration* below.

Resolved during elaboration (locked, not reopened):

- **Bump once, at the squash merge on main.** Branch commits — agent iterations and CI commits alike — never bump and never freeze. This amends Versionner commit contract (VS01)'s every-commit-bump rule by generalising its branch-local exemption (previously the NS01 session commits only) to all pre-landing branch work.
- **CI commits durable content only.** CI is an external actor; the single-commit-path rule governs agents, not CI; the contract tolerates and expects CI commits on the branch; their kinds classify under the highest-component rule at landing.
- **No remote transport in scope.** Local branches only; the user and any CI server handle remotes themselves.
- **Branch grammar `spec/<CODE>`.** The spec code is unique and self-identifying; NS01's date/slug/ordinal grammar remains NS01's.
- **Direct-to-main commits remain possible and keep VS01's every-commit bump.** They are exceptional, small, and require manual intervention; spec work always branches.
- **Squash is the one landing shape system-wide**, re-scoping NS01's frozen non-fast-forward-default clause as stated above — the frozen spec is not edited. Tag safety comes from creating freeze and tag only on the squash commit (below); the branch-record function is preserved by naming the branch in the squash commit body.
- **Bump kind at squash: highest component wins.** Any `feat` on the branch → minor; otherwise patch; breaking changes still pause for the user as VS01 prescribes; the versioning role authors the single squash message — one coherent summary and one kind for the whole branch.
- **The implementation tag and the frontmatter implementation marker are created only on the squash commit on the shared branch.** No tag ever exists on branch history; this is what makes squash safe.
- **Variant scope: the two orchestrator-bearing trees only** (`opencode_agentic/`, `pi/prompts/`), per Runtime Idiom Parity; the `opencode/` tree's versionner prompt is untouched. Versionner commit contract (VS01)'s stale three-tree versionner claim stands as written — the correction was considered and declined on 2026-09-23 (someone following project history can see when this stopped being the case); this spec follows the two-tree set everywhere and does not edit VS01.
- **Parallel live spec branches are allowed.** No git-level one-branch-at-a-time ban; the constraint is spec non-overlap at selection time, the discipline NS01 already applies.
- **Conflicts at landing are the ordinary cost of parallel development**, with the two legitimate orders (incorporate then land; land then resolve); the versionner surfaces the conflict and never forces a merge.
- **Within-spec trail loss is not a tradeoff** — branch work is temporary pollution by definition; the branch name in the squash body is just a pointer.
- **Attribution: one author, one branch** — nothing to build; no co-author machinery.
- **The coherence check relocates to the squash message** — one summary within the subject limit and one bump kind for the whole branch is where sprawl becomes unhideable; the versionner's existing coherence step runs at the squash against the full branch diff; the spec layer's size judgement (size field, maturity, E2E surface) is unchanged.
- **Branches never touch the version file** — a direct consequence of never bumping; the single bump is authored at landing against the shared branch's current state.
- **Selective landing** — file-level, branch-level, and hunk-level routing of anything out of scope; never silently swallowed into the spec commit, never discarded; the versionner's coherence step is the guardrail.

## Related specs

### Depends upon (if applicable)

- Frozen-Fixture QA (CQ05) — implemented; it gates this spec's shipped-prompt and shared-skill changes and supplies the exercise ground and fixture-age coverage.
- Versionner commit contract (VS01) — implemented; its freeze mechanics, bump policy, breaking-change pause, coherence step, and safety net are the machinery this spec re-times rather than rebuilds.

### Enables (if applicable)

- None yet.

### Extends (if applicable)

- Versionner commit contract (VS01) — states the timing delta: "lands" for spec work means lands on the shared branch via squash merge; bump and freeze each happen exactly once, on that commit; the branch-local exemption is generalised from NS01 session commits to all pre-landing branch work; every-commit bumping survives only for exceptional out-of-spec direct commits. VS01 itself is not edited.
- Non-interactive sessions (NS01) — inherits the one-branch-per-spec model; re-scopes the frozen acceptance clause from a default non-fast-forward merge to squash as the one landing shape (stated as an explicit re-scoping above, NS01 not edited); NS01's tag-safety rationale is addressed by creating freeze and tag only on the landing commit, and its branch-record function by naming the branch in the squash message; the session-commit mode's behaviour generalises into the branch-commit mode for interactive work too, renamed by this spec (see Technical details).

### Supersedes (if applicable)

- None. This spec supersedes neither Versionner commit contract (VS01) nor Non-interactive sessions (NS01); it cites above exactly which frozen clauses it re-scopes.

### Superseded by (if applicable)

- [SO09_qa_scope_and_dead_reference_purge](../spec_organization/SO09_qa_scope_and_dead_reference_purge.md) — supersedes only this spec's non-occurrence wording, now retained as a feature boundary; the described system is unchanged.

### Constrains / constrained by (if applicable)

- Constrained by [Spec Semantics](../../approaches/spec-semantics.md) — this is a functional spec: it states an observable surface and a real-complexity exercise, and its verdict is the user's judgement at that exercise. Its obligations stay directives, never gates; it is not split for size.
- Constrained by [Meta-Managed Separation](../../approaches/meta-managed-separation.md) — the contract is embodied in shipped prompts and the shared skill without imposing any reading duty on them; it shapes managed-project behaviour, not this meta-repo's own.
- Constrained by [Runtime Idiom Parity](../../approaches/runtime-idiom-parity.md) — parity binds over the whole variant set, the two orchestrator-bearing trees; no capability is scoped into the dropped non-agentic tree; feature lists are never manufactured across runtimes.
- Constrained by [Opt-In Skills](../../approaches/opt-in-skills.md) — the versioning role's landing duties and the orchestrator's duties are irreducible per-variant prompt pieces, while the shared body of NS01's re-scoped accept beat stays in the shared session skill, deployed once.
- Constrained by [Planning Document Layers](../../approaches/planning-document-layers.md) — a product version number is release identity, not a planning projection; it must never be promoted into a roadmap as a planning figure.
- Prompt Single-Source-of-Truth (CQ04) — hand-rolled prompt wording must be expressible and survivable under generation; until then it is hand-rolled across the variant trees.
- Spec Directory Organization (SO01) — the `VS` category directory convention was established by VS01; this spec takes the next id within it.
- Roadmap membership: none yet — un-roadmapped at creation. A roadmaps discovery moment may fire at this spec's wrap-up.

## Technical details

Anchors for the implementation planner. Concrete paths, symbols, and line numbers live here only; the behavioural sections above speak notionally.

- **Role prompt surface.** The versioning role ships in the two in-scope trees only: `opencode_agentic/versionner.md` and `pi/prompts/versionner.md`. Both gain the landing duties: squash staging and message authoring (one ≤72-char conventional summary, one kind by highest-wins, branch name in the body), the coherence step re-targeted to the full branch diff (the existing step 4, VS01's preserved freeze steps are the existing step 7 marker write and step 9 tag creation — both now executed against the squash commit, not a branch commit), conflict surfacing (never force a merge), and selective-landing staging discipline (`git merge --squash` stages without committing; unstage routed paths/hunks before the commit). `opencode/versionner.md` is untouched (out of variant set). The builder `git commit *` deny (`opencode_agentic/builder.md` L18 pattern) stays — the single-commit-path rule governs agents; CI commits bypass the prompts entirely as an external actor, which is why no prompt change softens that deny.
- **Branch-commit mode (renamed from session-commit mode).** The existing mode section in both in-scope versionners (skip step 7, skip step 9, no marker, no tag, still conventional) already implements the exact branch-commit behaviour this contract needs. This spec renames the section to **branch-commit mode** and generalises its scope to all pre-landing branch commits — interactive iterations and CI corrections alike — with behaviour unchanged; the two trees stay byte-identical, and every reference to the mode, including the NS01 shared skill's reference to it, is updated to the new name as part of this spec's implementation. The former name "session-commit mode" retires to history (recorded in VOCABULARY.md).
- **Orchestrator duties (×2).** `opencode_agentic/orchestrator.md` and `pi/prompts/orchestrator.md` gain: opening `spec/<CODE>` at spec-workflow start; the bump-against-current-state authoring beat at landing (orchestrator writes the version file, per VS01's write-ownership split — versionner never writes it); routing questions (undeclared convention, breaking pause) to the user; surfacing landing conflicts with the two orders; and the safety net re-targeted to post-landing state (VS01's wrap-up/resume check, unchanged in substance). VS01's commit-step closing beats re-target from "commit the work" to "land the branch"; the VISION/roadmap direct-commit beats stay as they are for exceptional direct commits.
- **NS01 accept beat.** `skills/non-interactive-session/SKILL.md` L49 currently defaults accept to `git merge --no-ff` (`--squash` on request) after the freeze commit. Re-scope: accept = squash landing per this contract (freeze and tag on the squash commit, branch named in the body); branch-only content is stripped before the squash commit forms under the general rule in Target state, which satisfies NS01's never-on-shared-branch invariant by composition. The `ns/…` branch grammar and terminal marks stay NS01's, unchanged. VS02 owns this skill edit; NS01's frozen text is not edited.
- **CI surface.** No prompt invokes CI and no prompt performs push/pull — ruling 3 keeps transport out of scope; the contract only defines what happens when CI-authored commits are present on the branch (durable content, no bump, no freeze, kind folded into highest-wins at landing). The CQ05 exercise simulates the CI commit with deterministic local git (fixed author identity), which is sufficient because the observable claim is about the commit's effect on bump/freeze, not about transport.
- **Version-file invariant.** The bonus invariant is checkable: `git log -- <version-file>` over branch commits is empty (or equals the shared branch's history) before landing; the single bump lands as part of the squash sequence against the shared branch's current state. This is the concrete form of "branches never touch the version file" for the exercise's beat 4.
- **Freeze anchors unchanged.** The marker is `implemented_git_tag` with value `<spec_path>/implemented`; the tag is `git tag <spec_path>/implemented`; the correction rule uses `git tag -f` on the new landing commit (VS01's steps, re-targeted). Frontmatter template order stays `code`, `size`, `maturity`, `modified_date`, `approaches`, marker added at implementation.
- **Coherence step mechanics.** The versionner's step-4 coherence check (commit-message focus, size nudge) runs once at landing against `git diff main...spec/<CODE>` (full branch diff) rather than against a single commit's diff; its auto-split behaviour, if triggered, splits *before* the squash is formed (planner note: splitting a not-yet-made squash means partitioning the staged diff — same machinery as hunk-level selective landing).
- **CQ05 gate.** `tests/test_cq05_frozen_fixture_qa.sh` must pass before shipped changes are presented as done. Add a `VS02|mature|vs02_…` owner row under the existing bounded-extension mechanism; new exercise + golden under `tests/fixtures/cq05/exercises/` following the `vs01_contract_mature.sh` idiom (scratch work under a wiped `$FIXTURE_ROOT/vs02-work/`, never mutating pinned ages or existing goldens; no literal `hooks` token — the `t4` no-gate grep scans exercises). Goldens for CQ03/SO04/NS01/VS01 flip red by design if wording changes cross-contaminate — extend via owner rows and new goldens, never edit pinned goldens in place. Exercise asserts: role contract ×2, orchestrator duties ×2, skill accept-beat re-scoped, `opencode/` tree clean of all VS02 deltas, plus the real-git beats 1–12 (branch inertness, CI commit, version-file untouched, selective landing, conflict surfacing, highest-wins minor and patch cases, breaking pause, freeze/tag only on squash, tag absent from branch history, direct-commit bump, session squash accept, coherence at squash).
- **CQ04 migration.** Hand-roll wording across both in-scope trees and the skill now; added blocks cleanly delimited and identical across the trees they repeat in so the generator absorbs them unchanged.
- **Approach non-trigger, stated explicitly.** [Atomic State Changes](../../approaches/atomic-state-changes.md) governs state mutated outside the repository working tree (deployments); branch creation, squash merges, tags, marker writes, and version-file edits are all in-repo operations, so that theme is not triggered and is deliberately not declared.
- **VS01's stale three-tree claim (correction declined).** VS01's Target state and Technical details claim the versionner role ships in three trees (`opencode_agentic/`, `opencode/`, `pi/prompts/`) and cite the retired Variant Scope approach; Runtime Idiom Parity dropped the non-agentic `opencode/` tree from the variant set (commit `6e900bf`, 2026-09-16). The user considered correcting VS01 and declined it on 2026-09-23 — someone following project history can see when this stopped being the case. This spec follows the two-tree set everywhere and does not edit VS01; the factual observation is kept here only because it explains why VS02's variant claims diverge from VS01's text.
- **Category convention.** Category `VS` = versioning, directory `specs/versioning/` (established by VS01); this is id `02`.
- **Roadmap relationship.** Un-roadmapped at creation; no roadmap membership is claimed. A roadmaps discovery moment may fire at this spec's wrap-up.
