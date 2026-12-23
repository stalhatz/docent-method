# VS04 — Implementation plan: planning-document refresh at spec landing

Branch: `spec/VS04` (cut from the shared branch at 4497f6b; the spec `specs/versioning/VS04_planning_document_refresh_at_landing.md` is committed there and the tree is clean). Governing spec read fresh; do not edit it and do not add `implemented_git_tag` to it now — the versionner does that on the squash commit at landing.

## 1. Summary

One landing beat carried across seven shipped surfaces in two runtime idioms, plus one new frozen-fixture exercise. The orchestrators (×2) gain the mandatory planning-document refresh inside step 15's landing sequence, ordered after the bump kind is determined and before the version file is authored and the squash forms, with branch-commit routing so the refresh rides the squash; the shared session skill carries the same refresh once in its accept verdict (and states discard leaves the documents untouched); the roadmap role (×2) gains a bounded landing-refresh mode with the three-tier membership rule (member = full, mentioned = verify-and-minimally-correct, unreferenced = no work) that preserves the roadmap's structure and adds no planning numbers; the project-planner role (×2) gains the matching bounded refresh to status-plus-sequencing depth. No new artifact, field, subagent, or gate. A fourteenth CQ05 owner exercise (`VS04`, Mature age only) is added under the harness's existing bounded-extension mechanism, with `t7` negative proofs for the seven mutations the spec names plus the golden tamper.

## 2. Prerequisites

1. `git status --short --branch` shows `## spec/VS04` and a clean tree. The spec file stays unmodified by the implementation.
2. There is no `AGENTS.md` in this repo. House conventions come from `CONTRIBUTING.md` (no hard line breaks in markdown; Conventional Commits), `TESTING.md`, `VOCABULARY.md`, and the plan shape of `plans/NS02_implementation.md` / `plans/SO08_implementation.md`.
3. Re-read every anchor immediately before editing; the spec's line numbers are orientation only. Current anchors verified: `opencode_v2/orchestrator.md` step 15 L94, version contract L229–241 (At landing L235, Exceptional L236); `pi/prompts/orchestrator.md` step 15 L55, version contract L149–161 (At landing L155, Exceptional L156); `skills/non-interactive-session/SKILL.md` accept L49, discard L51; `opencode_v2/roadmap.md` workflow step 6 L126–133, step 7 L134–136; `pi/prompts/roadmap.md` step 6 L91–97, step 7 L99–100; `opencode_v2/projectplanner.md` workflow L91–110; `pi/prompts/projectplanner.md` workflow L56–75.
4. Existing pins that must keep passing (the VS02 exercise asserts them): the step-15 line is byte-identical across the two orchestrators, the version-contract blocks are byte-identical across the two orchestrators, and the skill keeps `land the accepted work by squash`, the quoted `--no-ff`, `squash body naming the` + the `ns/…` branch phrase, `strip the branch-only session notes before the squash commit forms`, and a `versionner branch-commit mode` reference. The NS01 exercise also requires the literal `--no-ff` token in the skill. Every edit below preserves all of them.
5. The versionner prompts are **not** edited (see Step 5). Its branch-commit mode already implements the refresh commit, and it is not in the spec's parity map.
6. `roadmaps/` and `PROJECT_PLAN.md` both exist in this repo, so VS04's own landing performs the refresh check (Step 8). No roadmap references VS04 and the project plan does not carry it, so both are in the no-work tier.
7. The CQ05 gate is `bash tests/test_cq05_frozen_fixture_qa.sh`, run by the `tester` subagent, never by the orchestrator's shell. This plan names suites; it does not run them.

## 3. Requirement-to-action mapping (spec point by point)

| Spec assertion | Concrete implementation action |
|---|---|
| **The rule** (L35): landing includes a planning-document refresh whenever the documents exist; every spec kind; asks no Yes/No/Never and consults no `never-ask-*` flag; discovery offers keep their shape | Orchestrator sub-bullet O1 (mandatory landing duty, no offer language, no flag token); exercise absence checks (no `never-ask` in any added block) + walk with all three flags present and unchanged |
| **Existence table** (L39–44): neither → nothing; roadmaps only → roadmap refresh; plan only → plan refresh; both → both | O1 opens with "When `roadmaps/` or `PROJECT_PLAN.md` exist"; the walk exercises all four cases (both, roadmaps-only, plan-only, neither) |
| **No reference, no work** (L46): a document that references the spec nowhere gets no work; the other is still refreshed | O1 "a roadmap that does not reference it gets no work"; R1 Not-referenced tier; P1 "every table and diagram that carries it"; walk: RM_C byte-identical, unreferenced `modified_date` unchanged, plan still refreshed when roadmaps do not mention the spec |
| **Roadmap refresh** (L66): status implemented with dated past-event record, leaves planned/next, next pointer advances, sequence adjusted for satisfied dependencies | R1 Member tier (all five facts); walk asserts each on a real roadmap |
| **Reference is structural; depth follows the kind** (L68–74): member full; mentioned verify-and-minimally-correct with no restructuring; not referenced no work; both → member governs | R1 three labelled tiers + "governed by the member refresh"; walk models each tier on a real roadmap |
| **Already-correct member is a no-op, not skipped** (L70) | R1 "verified against those facts and corrected if stale"; walk: RM_D verified, byte-identical, prints a verified line |
| **Structure preserved; no planning numbers** (L76) | R1 structure sentence + "adds no planning numbers"; exercise positive pins; `t7` N3 |
| **Project-plan refresh** (L78–80): implemented in tables/diagrams, bars/milestones done/reached, narration true, sequencing/decision points updated, keeps its exposition level, not re-planned | P1 (all clauses); walk asserts each; `t7` N4 |
| **Depth: status and sequencing, not a revision** (L82–95): in-scope list, out-of-scope list, contradiction escalation | R1 and P1 carry the bounds ("status and sequencing", "not re-discussed or re-scoped", "not re-planned", scenario/objective/figures stay); both carry the surface-the-conflict escalation |
| **Timing and commit routing** (L97–105): interactive beat after bump kind, before version file and squash; unattended accept before squash; exceptional direct commit rides; refresh edits are branch commits in branch-commit mode, no bump/freeze/tag | O1 ordering + branch-commit routing; O2 ordering in the version contract; O3 exceptional route; S1 accept beat; walk: refresh commit carries no bump/marker/tag and is inside the squash; `t7` N2 |
| **Freeze interaction** (L107–109): refresh precedes the freeze; records status without citing the landing commit hash; tag path deterministic may be named or just implemented+date | R1/P1 require only status + landing date (no hash); walk's refresh runs before the marker/tag exist; exercise asserts no hash is required |
| **Document metadata and consult-and-comply** (technical details): refreshed documents update their own `modified_date`; the owning roles' standing obligation applies; no new theme requirement | R1/P1 close with the `modified_date` update; the existing consult-and-comply sections are untouched (the obligation already covers any revision); no `approaches:` frontmatter change |
| **Parity and placement** (L111–113): both orchestrator-bearing variants in their idiom; shared skill one copy; opencode delegates to roadmap/projectplanner; pi uses its existing delegation model | Seven surfaces edited; blocks byte-identical across trees; `pi/prompts/orchestrator.md` "Working in pi" is left unchanged (it already says hand the persona over or do the small edit); exercise asserts single shared skill copy |
| **No new artifact or gate** (L115–117) | No new subagent, frontmatter field, document kind, or mechanical gate; only prompt text + exercise content. Surface-to-user on an incomplete refresh is in O1's escalation sentence |
| **Observable surface** (L121–129) — eight bullets | Covered by R1/P1/O1/S1 and the walk assertions (member, mention, unreferenced, plan, both/one/neither, accept/discard, no Yes/No/Never, escalation, two variants + one skill) |
| **Open questions resolved** (L137–145): three-tier coverage, timing, depth, scope incl. unattended, anchor, one-document case, freeze, commit routing, preferences | Each mapped above; the one-document case is the walk's independence group; preferences = no flag token in text + flags-present walk |
| **CQ05 gate** (L191): owner row, exercise, golden, vs02 idiom, `vs04-work/`, no literal `hooks`, required assertions, absence assertions, seven negative proofs | Section 5 of this plan, point for point |
| **Shipped-prompt wording positive and minimal** (L192) | Exact text in Section 4; exercise positive pins + forbidden-token absence per block; `t7` N7 |
| **CQ04 migration** (L193): hand-roll now, blocks cleanly delimited and identical across trees | Each added block is a self-contained section/bullet with a stable heading or lead phrase; byte-identity assertions across trees |
| **Approach non-trigger** (L194): Atomic State Changes not triggered | No approaches frontmatter change anywhere; in-repo edits only. The spec-level declaration stands; no prompt text added |
| **Roadmap relationship** (L195): un-roadmapped; RM02 nearest thematic home later | Nothing to implement; landing check records no roadmap reference. A roadmaps discovery moment may fire at wrap-up, separately |
| **Freeze and change discipline** (L196) | The implementation adds the marker only at landing; later described-system changes need an amendment spec |

## 4. Implementation steps

### Step 1 — Orchestrator step 15, both variants (byte-identical)

In `opencode_v2/orchestrator.md` (current L94) and `pi/prompts/orchestrator.md` (current L55), replace the step-15 line and add one indented sub-bullet directly under it. The inserted text is identical in both trees; no pi-only parenthetical is added (the pi delegation idiom is already stated once in "Working in pi" and is not restated).

Old (both trees):

```
15. During the cycle, route iteration commits to the `Versionner` agent on the spec branch in branch-commit mode. When the work is judged complete, the closing beat is **landing the branch**: squash merge, the version bump you author, and the freeze/tag on the squash commit. This is a **non-optional closing beat** of the Spec workflow: never end an interactive cycle without it.
```

New (both trees):

```
15. During the cycle, route iteration commits to the `Versionner` agent on the spec branch in branch-commit mode. When the work is judged complete, the closing beat is **landing the branch**: the versioning role determines the bump kind, you refresh the planning documents, you author the version bump, and the squash merge forms with the freeze/tag on it. This is a **non-optional closing beat** of the Spec workflow: never end an interactive cycle without it.
    - **Planning-document refresh (mandatory landing duty).** When `roadmaps/` or `PROJECT_PLAN.md` exist, refresh them on the branch before the squash forms, after the bump kind is determined. Every roadmap the spec is part of is updated in full: implemented status with the landing date, out of the planned or next set, the next pointer advanced, the dependencies it satisfied resolved. A roadmap that only mentions it is verified and minimally corrected; a roadmap that does not reference it gets no work. The project plan is refreshed to status plus sequencing depth. Delegate the roadmap edits to the `roadmap` role and the plan edits to the `projectplanner` role, and route the edits to the `Versionner` agent as branch commits in branch-commit mode so the squash carries them. If the refresh cannot be completed or the landed spec contradicts a planning assumption, surface it with the options and take the user's decision.
```

Byte-stable, do not touch: the step-14 discovery-moment lines (current `opencode_v2/orchestrator.md` L92–93 and `pi/prompts/orchestrator.md` L53–54) and their flag semantics; the rest of step 15's sentence prefix ("During the cycle, route iteration commits… branch-commit mode."); `non-optional closing beat`.

### Step 2 — Orchestrator version contract, both variants

In `opencode_v2/orchestrator.md` L235 and `pi/prompts/orchestrator.md` L155 (At landing bullet), insert the refresh between the bump-kind determination and the version-file authoring. In L236 / L156 (Exceptional commits bullet), add the direct-commit route.

At landing, old → new (the rest of the bullet, including the component explanation, stays verbatim):

```
- **At landing**, take the role's highest-wins determination (any `feat` on the branch → minor, else patch) and **author the single version-file edit against the shared branch's current state** before the squash commit forms; stage it with the squash — you write it, the versionner never does.
```

```
- **At landing**, take the role's highest-wins determination (any `feat` on the branch → minor, else patch), refresh the planning documents (step 15's mandatory landing duty), and **author the single version-file edit against the shared branch's current state** before the squash commit forms; stage it with the squash — you write it, the versionner never does.
```

Exceptional commits, old → new:

```
- **Exceptional commits** landing directly on the shared branch keep the per-commit rule: take the artifact and component the role reports and **apply the bump before the commit lands**; the freeze applies normally if one completes a spec.
```

```
- **Exceptional commits** landing directly on the shared branch keep the per-commit rule: take the artifact and component the role reports and **apply the bump before the commit lands**; the freeze applies normally if one completes a spec, and the planning-document refresh rides that commit when the documents exist.
```

### Step 3 — Shared session skill, accept and discard beats

In `skills/non-interactive-session/SKILL.md`:

Accept (current L49), old prefix → new prefix (the remainder of the bullet, through `landed on the spot, one by one.`, stays verbatim; the quoted `--no-ff` re-scope, the `ns/…` body-naming, and the notes-strip clause are untouched):

```
- **accept** — the actor is the `Versionner`, never the parent: land the accepted work by squash like any other spec branch: commit the work with the normal implementation marker
```

```
- **accept** — the actor is the `Versionner`, never the parent: refresh the planning documents on the branch first (`roadmaps/` and `PROJECT_PLAN.md` when they exist, as the orchestrator's mandatory landing duty) and commit them in branch-commit mode; then land the accepted work by squash like any other spec branch: commit the work with the normal implementation marker
```

Discard (current L51), old → new:

```
- **discard** — remove the line of work (`git branch -D`), nothing merged.
```

```
- **discard** — remove the line of work (`git branch -D`), nothing merged; the planning documents stay untouched.
```

Do not touch §4's park mechanism, §5, the pinned conventions, the runtime-specific pieces, or the `branch list is the mandate` line (the single-copy check reads it).

### Step 4a — Roadmap role, both variants

Insert the following section after workflow step 7 (opencode `opencode_v2/roadmap.md` after L136, before `## MermaidJS usage rules`; pi `pi/prompts/roadmap.md` after L100, before `## MermaidJS usage rules`). Identical text in both trees.

```
### Landing refresh (bounded)

When a spec lands, refresh every roadmap that references it, at the depth its reference deserves:

- **Member** — the spec has a tracked place in the ordering structure: a planned table row, a dependency or sequence node, an ordered scenario step, or a done-section entry. Update it in full as you already update roadmaps: its status becomes implemented with the landing date, it leaves the planned or next set, the next pointer advances, and the sequence after it is adjusted for the dependencies the completion satisfies. An entry that already reads implemented is verified against those facts and corrected if stale.
- **Mentioned** — prose that assigns no tracked place: another item's rationale, a relationship note, a passing mention. Verify the statement still holds after the landing and correct it minimally when it does not. Restructure nothing for a mention: no row, node, sequence step, or done-section entry is added, moved, or reordered.
- **Not referenced** — no work.

Keep the roadmap's own structure: a status column stays a status column, a done section receives the item, a dependency diagram marks the node done rather than deleting the record. A roadmap that is both a member and a mentioner is governed by the member refresh, which keeps its mentions true. The refresh adds no planning numbers. Keep to status and sequencing: the ambition, the selected scenario, and the set of specs are not re-discussed or re-scoped. When the landing contradicts a planning assumption, surface the conflict to the orchestrator with the options and a clear call to action. Update the roadmap's `modified_date`.
```

No new approach requirement: the existing consult-and-comply standing obligation already applies to any revision of a roadmap, so it is not restated. Frontmatter and permissions untouched.

### Step 4b — Project-planner role, both variants

Insert the following section after the workflow section (opencode `opencode_v2/projectplanner.md` after L110, before `### MermaidJS usage rules`; pi `pi/prompts/projectplanner.md` after L75, before `### MermaidJS usage rules`). Identical text in both trees.

```
### Landing refresh (bounded)

When a spec lands, refresh `PROJECT_PLAN.md` to status plus sequencing depth: the spec appears as implemented in every table and diagram that carries it, the calendar bars and milestones it completed are marked done or reached, the narration states what is now true, and the sequencing and decision points its landing resolved are updated. The plan keeps its own exposition level; it is not re-planned: the objective hierarchy, the selected scenario and its rationale, and the effort, duration, and risk figures stay as they are. When the landing contradicts a planning assumption, surface the conflict to the orchestrator with the options and a clear call to action. Update the plan's `modified_date`.
```

### Step 5 — Versionner role: no edit

`opencode_v2/versionner.md` and `pi/prompts/versionner.md` are not edited. The refresh edits are ordinary branch commits and branch-commit mode already governs them (no step-7 marker, no step-9 tag, no bump, conventional format). The versionner is not in the spec's parity map. The existing VS02 exercise pins the mode and must stay green.

### Step 6 — CQ05 exercise content

Create `tests/fixtures/cq05/exercises/vs04_planning_refresh_mature.sh` (executable) and `vs04_planning_refresh_mature.golden` per Section 5.

### Step 7 — Harness and `TESTING.md`

Edit `tests/test_cq05_frozen_fixture_qa.sh` and `TESTING.md` per Section 5.8.

### Step 8 — Landing (sequence note, not an implementation edit)

At squash landing: the versionner adds `implemented_git_tag: specs/versioning/VS04_planning_document_refresh_at_landing.md/implemented` to VS04's frontmatter and tags the squash commit (VS02/SO06). The planning-document refresh runs on the branch before the squash, after the bump kind is determined, and any edits it makes ride the squash. In this repo the check resolves to the no-work tier for both documents: no roadmap references VS04 and `PROJECT_PLAN.md` carries it nowhere, so both are verified and left unchanged (`modified_date` moves only on an actual edit). Do not add VS04 to a planning table to manufacture an edit: adding specs is outside the refresh's depth. A roadmaps discovery moment may still fire at the wrap-up, separately and under its own flag rules.

## 5. CQ05 assertion design (bounded extension)

### 5.1 Decision: a new owner row, following VS02

The spec requires the `VS04|mature|vs04_planning_refresh|…` owner row with its own exercise and golden. The exercise follows the `vs02_landing_mature.sh` idiom: `set -u`, `AGE="mature"`, `FIXTURE_ROOT` required, `VARIANT` default `pi` with an existence check only, `fail()` emitting a single `MISMATCH: mature <divergence>` line and exiting 1, fixed summary lines, exit 0. It reads every shipped tree regardless of `VARIANT`, so stdout is variant-independent. All scratch material lives under `$FIXTURE_ROOT/vs04-work/` (wiped each invocation); `$FIXTURE_ROOT/toy` is never mutated; pinned ages and existing goldens are never touched.

### 5.2 New files

- `tests/fixtures/cq05/exercises/vs04_planning_refresh_mature.sh`
- `tests/fixtures/cq05/exercises/vs04_planning_refresh_mature.golden` (generated from the final green run; never hand-edited, never regenerated to paper over a mismatch)

### 5.3 Owner row and age coverage

Append to `OWNER_REGISTRY`:

```
VS04|mature|vs04_planning_refresh|VS04 planning-document refresh at landing: refresh duty x2 orchestrators + shared skill accept beat, ordered bump kind -> refresh -> version bump -> squash; three-tier roadmap pass (member full, mention verify-and-correct, unreferenced no work) and bounded plan refresh; wording positive/minimal with design-time disambiguations absent; real-git walk of member/mention/already-correct/unreferenced refreshes, independent documents, branch-commit routing inside the squash; discovery lines and flag semantics byte-stable
```

Mature age only: the landing moment, the same consumer moment VS01/VS02 claim. No new pin; `recreate()` already ships the two variant trees and `skills/`.

### 5.3b Surface paths and block extraction

```
OR_AG="$SHIPPED/opencode_v2/orchestrator.md"    OR_PI="$SHIPPED/pi/prompts/orchestrator.md"
RM_AG="$SHIPPED/opencode_v2/roadmap.md"         RM_PI="$SHIPPED/pi/prompts/roadmap.md"
PP_AG="$SHIPPED/opencode_v2/projectplanner.md"  PP_PI="$SHIPPED/pi/prompts/projectplanner.md"
SK="$SHIPPED/skills/non-interactive-session/SKILL.md"
SC_AG="$SHIPPED/opencode_v2/sessionchild.md"    SC_PI="$SHIPPED/pi/prompts/sessionchild.md"
```

Helpers: `step15_line` = `sed -n '/^15\. During the cycle/p'`; `refresh_bullet` = `grep -F 'Planning-document refresh (mandatory landing duty)'`; role block = `awk '/^### Landing refresh \(bounded\)$/{f=1; print; next} f && /^#{1,3} /{exit} f'`; accept line = `grep -F '^- \*\*accept\*\*'`; discard line = `grep -F '^- \*\*discard\*\*'`.

### 5.4 Static assertions (shipped text)

For each orchestrator (×2):
1. The refresh sub-bullet is present exactly once (`refresh_bullet` count 1) and carries the positive duty tokens: `mandatory landing duty`, `refresh them on the branch before the squash forms`, `after the bump kind is determined`, `Every roadmap the spec is part of is updated in full`, `implemented status with the landing date`, `the next pointer advanced`, `the dependencies it satisfied resolved`, `only mentions it is verified and minimally corrected`, `does not reference it gets no work`, `status plus sequencing depth`, `branch commits in branch-commit mode so the squash carries them`, `surface it with the options`.
2. Ordering inside the step-15 line: `bump kind` before `refresh the planning documents` before `squash merge forms`.
3. Version contract: the At-landing bullet carries `refresh the planning documents (step 15` and that phrase precedes `author the single version-file edit`; the Exceptional bullet carries `planning-document refresh rides that commit`.
4. Discovery byte-stability: the two `Discovery moment:` lines equal a pinned here-doc captured verbatim at implementation time (never retyped), equal across the two trees, and the `## Discovery initiative` and `## Discovery offer shape` sections are byte-identical across the two trees and still carry `never-ask-roadmaps`, `never-ask-approaches`, `never-ask-project-plan`.
5. Step-15 line and version-contract block are byte-identical across the two orchestrators (the VS02 pins' own contract).

Shared skill:
6. The accept line carries `refresh the planning documents on the branch first`, `orchestrator's mandatory landing duty`, `branch-commit mode`, and the refresh precedes `land the accepted work by squash`.
7. The refresh phrase occurs exactly once in the skill; the discard line carries `the planning documents stay untouched`.
8. VS02/NS01 pins intact: `land the accepted work by squash`, the quoted `--no-ff` token, `squash body naming the` + the `ns/…` branch phrase, `strip the branch-only session notes before the squash commit forms`, `versionner branch-commit mode`, `branch list is the mandate`, `NS-TERMINAL`, `NS-STATUS`.

Roadmap role (×2):
9. The block carries `Landing refresh (bounded)`, `Member`, `Mentioned`, `Not referenced`, `tracked place in the ordering structure`, `its status becomes implemented with the landing date`, `it leaves the planned or next set`, `the next pointer advances`, `dependencies the completion satisfies`, `already reads implemented is verified against those facts`, `correct it minimally when it does not`, `Restructure nothing for a mention: no row, node, sequence step, or done-section entry is added, moved, or reordered`, `a status column stays a status column`, `adds no planning numbers`, `status and sequencing`, `not re-discussed or re-scoped`, `surface the conflict`, `modified_date`.
10. The blocks are byte-identical across the two roadmap trees.

Project-planner role (×2):
11. The block carries `Landing refresh (bounded)`, `status plus sequencing depth`, `implemented in every table and diagram that carries it`, `calendar bars and milestones`, `done or reached`, `narration states what is now true`, `sequencing and decision points`, `not re-planned`, `objective hierarchy, the selected scenario and its rationale`, `surface the conflict`, `modified_date`.
12. The blocks are byte-identical across the two project-planner trees.

Children (×2):
13. Neither `sessionchild` prompt carries the refresh duty (the parent refreshes at accept).

Positive/minimal wording (every added block: O1, the two version-contract fragments, the accept and discard lines, R1, P1):
14. The block contains none of the forbidden tokens: `directory`, `folder`, `historical`, `future`, `suppress`, `never-ask`, `Yes/No/Never`, `discovery`, `offer` (case-insensitive). This is the absence of the four design-time disambiguations (directory-gating contrast, future-facing versus historical, offer suppression, "not a discovery offer"), scoped to the added text only.

### 5.5 Real-git walk under `$FIXTURE_ROOT/vs04-work/`

Fixed git identities and dates (`GIT_CONFIG_NOSYSTEM=1`, `GIT_CONFIG_GLOBAL=/dev/null`, landing date 2026-09-23). A seeded managed project carries a spec, `VERSION`, `CONTRIBUTING.md`, `AGENTS.local.md` with all three `never-ask-*` flags, four roadmaps, and a project plan. The exercise models the refresh deterministically (its own narrow model, not a reimplementation of the roles) and asserts the outcomes:

1. **Member roadmap** (`RM_A.md`: planned row, mermaid node, next pointer, "BB01 depends on AA01", status column, a second prose line mentioning AA01, `modified_date: 2026-09-01`): after the refresh the row reads implemented with the landing date, AA01 has left the planned set, `Next:` names BB01, the dependency is marked resolved, the mention line is kept true, and `modified_date` is the landing date.
2. **Mention-only roadmap** (`RM_B.md`: a standalone stale sentence plus a rationale mentioning AA01 inside DD01's row, no tracked place for AA01): every stale statement is minimally corrected; diff shows only those sentences changed; row count, mermaid node count, done-section entry count, heading set unchanged, and no AA01 row is created.
3. **Already-correct member** (`RM_D.md`: implemented row with the landing date, advanced next pointer, resolved dependency): the refresh verifies and changes nothing (byte-identical, `modified_date` included) and the run logs a `verified` line rather than skipping it.
4. **Unreferenced roadmap** (`RM_C.md`): byte-identical, `modified_date` unchanged, no log line.
5. **Project plan**: the AA01 gantt bar moves from `active` to `done`, its milestone from planned to reached, the narration states the landing, the sequencing line is updated, the resolved decision point is closed; the scenario heading and rationale are byte-identical (not re-planned).
6. **Independence**: separate projects with roadmaps only (plan untouched, no plan created), plan only (roadmaps untouched), and neither (no file created or changed).
7. **Flags**: the refresh runs while `AGENTS.local.md` carries all three `never-ask-*` flags and the file is unchanged afterwards.
8. **Branch-commit routing**: on `spec/AA01`, the refresh edits are committed in branch-commit mode (conventional message, stated in the body). Assert: `VERSION` unmoved, no `implemented_git_tag` in any spec, no implementation tag pointing at the branch commit, `main` unmoved. Then the modelled squash: marker + one minor bump (the branch carries a `feat`) + tag on the squash. Assert: the squash commit's `--name-only` includes `roadmaps/RM_A.md` and `PROJECT_PLAN.md` (the refresh edits are inside the landing commit), `main` gained exactly one commit, the version moved exactly once, and the branch refresh commit carries no marker/tag/bump.

### 5.6 Deterministic summary lines (golden)

```
VS04 planning-document refresh at landing Mature-age exercise
orchestrators: refresh duty x2, ordered bump kind -> refresh -> version bump -> squash; discovery lines byte-stable
version-contract: refresh before the version-file authoring; exceptional direct commit carries it
skill-accept: refresh before the squash in the single shared skill; discard leaves planning untouched; --no-ff quote and ns/ markers intact
roadmap-role: bounded refresh x2 (member full, mention verify-and-correct, unreferenced no work, no restructuring, no planning numbers); blocks byte-identical
projectplanner-role: bounded refresh x2 (diagram status, milestones, narration, sequencing/decision points, no re-planning); blocks byte-identical
wording: positive rules present; design-time disambiguations absent from every added block
member: implemented + dated, out of the planned set, next pointer advanced, satisfied dependency resolved, modified_date current
member-already-correct: verified with no edit (not skipped)
mention: stale statement minimally corrected; rows, nodes, steps, done entries unchanged
unreferenced: no work; modified_date unchanged
project-plan: bar done, milestone reached, narration current, sequencing and decision point updated; scenario untouched
independence: roadmaps only -> plan untouched; plan only -> roadmaps untouched; neither -> no work
flags: refresh runs with never-ask flags present and writes none
branch-commit: refresh edits ride the squash; no bump, no marker, no tag on the branch commit
```

No timestamps, paths, or hashes. `grep -c '^MISMATCH:'` on any red run is exactly 1.

### 5.7 Negative proofs (`t7`)

Each mutates a shipped file in its own throwaway fixture, requires VS04 red with exactly one `MISMATCH: mature` line, restores the shipped tree, and requires green again. The real repository is never mutated.

1. Remove the duty from one variant: delete the refresh sub-bullet in `pi/prompts/orchestrator.md`.
2. Move the refresh to a follow-up commit after landing: reorder the step-15 line in `opencode_v2/orchestrator.md` so `refresh the planning documents` follows `squash merge forms`.
3. Add a future date or estimate to a roadmap: replace `The refresh adds no planning numbers.` with a permission to add a date or estimate in `opencode_v2/roadmap.md`.
4. Change a scenario or drop a spec: replace the `not re-discussed or re-scoped` sentence with a permission to re-scope the scenario and drop specs in `opencode_v2/roadmap.md`.
5. Leave a stale mention uncorrected: drop `and correct it minimally when it does not` from `opencode_v2/roadmap.md`.
6. Restructure a mention-only roadmap: replace the `Restructure nothing for a mention:` sentence with a permission to add a row or sequence step in `pi/prompts/roadmap.md`.
7. Reintroduce a design-time disambiguation: append ` This is not a discovery offer and asks no Yes/No/Never answer.` to the refresh sub-bullet in `opencode_v2/orchestrator.md`.
8. Tamper `vs04_planning_refresh_mature.golden` → red via the golden-stdout comparison.

### 5.8 Harness edits (`tests/test_cq05_frozen_fixture_qa.sh`) and `TESTING.md`

- Decision log (top comment): add a `VS04 bounded extension (plan Step 7)` entry after the AG14 entry: fourteenth owner row, Mature only, what it asserts, no new age, runtime material under `vs04-work/`, CQ05 contract and shape budgets unchanged, no TI spec created. Do not use the literal `hooks` anywhere (the `t4` audit greps the harness and the exercises for it).
- `OWNER_REGISTRY`: append the row from §5.3.
- `t1` (`test_recreate_twice`): add `"VS04 mature"` to the owners array. The loop then covers recreate-twice byte-identity, identical outcomes across recreates, and cross-variant identity.
- `t2` (`test_ambient_noop`): add a VS04/mature block after the AG14 block (clean-env run matches golden; injected `PI_PKG_DIR`/`CQ05_LOADER_DIR`/`PERSONA`/`XDG_CONFIG_HOME`/`FOO` change nothing). Add the new temp dirs to the final cleanup lists.
- `t6` (`test_lifecycle_delta`): extend the registry-ages assertion with `test "$(owner_field VS04 2)" == "mature"` and its description; add a VS04/mature end-to-end green block after AG14.
- `t7` (`test_separation`): add VS04's `.sh`/`.golden` to the per-age executable+golden assertion; add `vs04_indep` to the independent-mismatch block (and extend that record's description); add the VS04 golden-tamper check; add the eight negative proofs from §5.7 with a `so08_negative`-style helper (`recreate`, back up `shipped/`, mutate, run, require `rc != 0` + `MISMATCH: mature` prefix + one `MISMATCH:` line, restore, require `rc == 0`).
- `TESTING.md`: "Thirteen owners in fourteen owner-age cases (…)" → "Fourteen owners in fifteen owner-age cases (…, VS04)".

## 6. Testing strategy

### (a) Unit / integration — mocks acceptable

1. Scope: `git status --short` shows exactly the seven prompt/skill files, the two new exercise files, the harness, and `TESTING.md`; the spec file is unmodified.
2. `bash -n tests/test_cq05_frozen_fixture_qa.sh` and `bash -n tests/fixtures/cq05/exercises/vs04_planning_refresh_mature.sh` parse.
3. `bash tests/test_cq05_frozen_fixture_qa.sh` is green with the VS04 row; every pre-existing owner stays green (no existing golden weakened, flipped, or deleted).
4. `bash tests/test_cq05_frozen_fixture_qa.sh --selfcheck` is green, including the new `t1`/`t2`/`t6`/`t7` blocks and the eight negative proofs.
5. `bash tests/test_deployAgentSystem.sh` stays green (no deployment change planned).
6. Byte-stability spot checks outside the exercise: step-14 discovery lines unchanged (`git diff` shows no hunk on them); the two versionner prompts untouched; the two sessionchild prompts untouched; the version-contract blocks still byte-identical across trees; the added blocks byte-identical across trees.
7. No forbidden token in the added blocks, and no literal `hooks` in the harness or in `tests/fixtures/cq05/exercises/`.

### (b) QA-enabling — real-data exercise, explicitly not automatic testing

- On a real managed project that keeps `roadmaps/` and `PROJECT_PLAN.md`, land a spec and read the result: every member roadmap shows it implemented and dated with the next pointer advanced and satisfied dependencies resolved, a mention-only roadmap has its prose corrected without structural change, an unreferenced roadmap is untouched, and the plan's diagram, milestones, narration, and sequencing reflect the landing — all inside the landing commit. Repeat with only one document, then neither. Accept an unattended run's spec: the same refresh happens on the branch before the squash; discard a spec: the documents are untouched. Read the added wording in both variants and judge it positive and minimal. This is real-data judgement, not automatic testing; the CQ05 harness prepares the verdict, the user approves it.

## 7. Planner pins (explicit decisions for review)

- P1 — The step-15 line and version-contract insertions stay byte-identical across the two orchestrators; no pi-only parenthetical (the "Working in pi" section already translates any "call the X subagent" instruction).
- P2 — The refresh sub-bullet sits under step 15 as an indented bullet, not as a new numbered step; step 14 is untouched.
- P3 — The roadmap and project-planner refresh blocks are identical across their two trees and are placed as `### Landing refresh (bounded)` sections inside the workflow area.
- P4 — The versionner prompts are not edited (branch-commit mode already covers the refresh commit; not in the parity map).
- P5 — Exercise anchors: owner `VS04`, prefix `vs04_planning_refresh`, age `mature`, scratch `$FIXTURE_ROOT/vs04-work/`.
- P6 — The golden is §5.6's fifteen lines in that order.
- P7 — The negative-proof mutation set is §5.7's eight cases.
- P8 — `TESTING.md` count update is part of the change (documentation truthfulness), flagged because it is beyond the seven behaviour surfaces.
- P9 — The design-time disambiguation absence check is scoped to the added blocks, with the token list in §5.4 item 14.

## 8. Considerations

- **Sequence.** Steps 1–4 (the seven surfaces) must all be in place before the exercise is finalised: the exercise asserts presence and byte-identity across all of them, so a partial rollout fails parity by construction. Build the exercise after the prompt text, generate the golden from the final green run, then wire the harness. Run the gate last.
- **Byte-stable neighbours.** The risky edits are the step-15 line (pinned equal across trees by VS02, and its prefix by other exercises) and the version-contract block (pinned equal by VS02). Touch only the stated sentences and keep the trees identical; the full harness run catches cross-contamination.
- **Pi idiom.** Keeping the beat text identical while pi's existing delegation model interprets "call the X role" is the parity-correct choice; inventing a pi-only wording would create a variant difference the spec forbids.
- **The exercise must not become a second implementation.** Its walk is a narrow deterministic model of the outcomes (rows, pointers, a sentence, a gantt tag, a milestone) and its static group carries the prompt rules; the role logic is never reimplemented wholesale.
- **Golden discipline.** A mismatch is fixed in the shipped text or the exercise, never by regenerating the golden to match a wrong output.
- **No-reference is a real outcome.** At this repo's own landing both documents are in the no-work tier; inventing an edit (or adding VS04 to a planning table) would exceed the refresh's depth. The separate roadmaps discovery moment may still fire.
- **`t4` constraint.** No literal `hooks` token in the new exercise or in the harness's new comment; this is a trap that fails an unrelated audit.
- **One document only.** Each role refreshes only its own document; the orchestrator selects what exists. The walk covers all four existence combinations.
- **Already-correct is verified, not skipped.** The spec makes the no-op an explicit outcome with a verification; the walk logs it, so a later implementation that silently skips cannot pass.
