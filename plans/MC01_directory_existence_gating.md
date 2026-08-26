# Plan: MC01 — Directory existence as the adoption signal for optional layers

## 1. Summary

Implement `specs/MC01_directory_existence_gating.md`: make agent-initiated proposals of the optional layers (roadmaps, project plan, approaches) conditional on the layer's directory existing. Concretely: (a) replace the unconditional maturity check in the VISION workflow with a one-time, explicitly bounded discovery proposal for the project-plan layer; (b) gate the `roadmap`/`projectplanner` checks in Spec workflow step 14 and Roadmap workflow step 9 on `roadmaps/` existing (silent skip when absent, `spec` check stays unconditional); (c) gate the standing capture directive (both orchestrators + the two embedded copies in `opencode/`) on `approaches/` existing or the user asking to start capturing; (d) soften "Force" → "Invite" in both `projectplanner.md`; (e) make the categorization step conditional on `roadmaps/` in all 5 copies; (f) "should have and maintain" → "may maintain" in all 3 `roadmap.md`; (g) gate the planning-for-approaches clause in both `projectplanner.md`; (h) amend VISION.md principle 7 with a generic closing clause and fix the Future-directions line 51 reference to the renamed MC01 file.

**File manifest (9 files):** `opencode_agentic/orchestrator.md`, `pi/prompts/orchestrator.md`, `opencode_agentic/projectplanner.md`, `pi/prompts/projectplanner.md`, `opencode_agentic/roadmap.md`, `pi/prompts/roadmap.md`, `opencode/roadmap.md`, `opencode/spec.md`, `VISION.md`. Nothing else changes. `planner`, `builder`, `debugger`, `versionner`, `approach`, and the `opencode_agentic/spec.md` / `pi/prompts/spec.md` prompts are untouched (negative requirement).

## 2. Prerequisites

- **Spec status:** MC01 is **not** implemented (no `implemented_git_tag` in frontmatter; file is untracked in the working tree). Planning/implementation may proceed.
- **Working-tree state (verified):** the old stub `specs/MC01_minimal_configuration_conformance.md` is already deleted and the new `specs/MC01_directory_existence_gating.md` plus `specs/DM01_discovery_moments.md` are already present as untracked files. The rename described in the spec's "Supersedes" section is **already done** — do not re-do it. The implementation commit should include these untracked spec files (and the deletion) alongside the prompt changes, or at minimum must not revert them.
- **No test framework exists** in this repo. Following the AP01 plan's convention, "tests" are structural verification checks (grep/diff) the builder runs after each step.
- **AP01 is implemented** (commit 649deb2) and its capture directive is live in the current prompts — this plan gates it, it does not re-litigate its mechanics.

## 3. Implementation Steps

> Gate-phrasing rule applied throughout: gates are phrased as **directory existence** (`roadmaps/`, `approaches/`), never as "if the user has adopted…" or "if a project plan exists". Closed gates skip silently — no parenthetical hint, no mention of the skipped layer. No step converts "may propose when directly relevant" into a duty.

### Step 1 — VISION workflow step 3: one-time discovery proposal (2 files)

**Files:** `opencode_agentic/orchestrator.md` (lines 49–50), `pi/prompts/orchestrator.md` (lines 29–30).

**Current wording (identical in both):**
```
3. Check if objectives and ambitions are mature enough to be concretized into a project plan.
    - If that's the case call the `projectplanner` subagent to elaborate a project plan
```

**Target wording (proposed — the spec fixes semantics, not verbatim text):**
```
3. Once, right after the VISION document is created, propose the project-plan layer as a single, clearly-marked offer — present it saliently (e.g. a bolded line or blockquote) so it stands out from routine workflow text: a project plan is made of roadmaps, and the `projectplanner` subagent can elaborate it.
    - If the user declines, never raise it again unless a `roadmaps/` folder appears or the user initiates.
```

**Flags:**
- The spec gives no verbatim target for this item; the wording above is proposed to satisfy the spec's boundedness requirements: "once, right after VISION creation"; "if declined, never again unless `roadmaps/` appears or the user initiates"; no maturity-check frame (must not read as re-triggerable); project-plan-only (entails roadmaps), no mention of approaches. The salient-format clause was added on 2026-08-23 from a QA finding (the proposal must stand out from routine workflow text).
- This is the only discovery exception in MC01's scope (extended discovery is stubbed as DM01).

### Step 2 — Spec workflow step 14: dual gate on `roadmaps/` (2 files)

**Files:** `opencode_agentic/orchestrator.md` (lines 70–73), `pi/prompts/orchestrator.md` (lines 50–53).

**Current wording (identical in both):**
```
14. When the user tells you that QA is done :
    - Check with the `spec` subagent to add extra implementation (if it has any repercussions at the spec level) back to the spec
    - Check with the `roadmap` subagent to update relevant roadmaps
    - Check with the `projectplanner` subagent if any updates to the project plan are needed
```

**Target wording (nested form — change only the two sibling lines):**
```
14. When the user tells you that QA is done :
    - Check with the `spec` subagent to add extra implementation (if it has any repercussions at the spec level) back to the spec
    - If a `roadmaps/` folder exists:
        - Check with the `roadmap` subagent to update relevant roadmaps
        - Check with the `projectplanner` subagent if any updates to the project plan are needed
```

**Flags:**
- The `spec` update check stays **unconditional** (specs are part of the minimal configuration). Easy to over-gate — change only the two sibling lines.
- When the gate is closed, both checks are skipped silently: no `roadmap`/`projectplanner` invocation, no mention of roadmaps or the project plan. The conditional prefix is the gate itself, not a hint.
- Alternative accepted form (if the builder prefers flat bullets): put "If a `roadmaps/` folder exists, " at the start of each of the two sibling lines. The nested form is preferred because it expresses the single shared gate once.

### Step 3 — Roadmap workflow step 9: gate on `roadmaps/` (2 files)

**Files:** `opencode_agentic/orchestrator.md` (line 112), `pi/prompts/orchestrator.md` (line 92).

**Current wording (identical in both):**
```
9. When the user give you a thumbs up  check with the `projectplanner` subagent if any updates to the project plan are needed
```

**Target wording:**
```
9. When the user gives you a thumbs up, if a `roadmaps/` folder exists, check with the `projectplanner` subagent if any updates to the project plan are needed
```

**Flags:**
- The current line contains a typo ("give" → "gives") and a double space after "thumbs up". Since the line is rewritten anyway, fixing both is recommended; this is a judgment call the spec does not mandate.
- Same silent-skip rule as Step 2.

### Step 4 — Capture directive gate on `approaches/` (4 files)

**Files:** `opencode_agentic/orchestrator.md` (lines 120–124), `pi/prompts/orchestrator.md` (lines 109–113), `opencode/spec.md` (lines 87–96), `opencode/roadmap.md` (lines 72–81).

**Current wording — orchestrators (identical in both):**
```
## Capture horizontal decisions (approaches layer)

Whenever a horizontal, project-wide decision surfaces in conversation and the user
confirms it should be kept, invoke the `approach` subagent to record it in the
relevant theme document under `approaches/`.
```

**Target wording — orchestrators:**
```
## Capture horizontal decisions (approaches layer)

When `approaches/` exists or the user asks to start capturing, and a horizontal,
project-wide decision surfaces in conversation and the user confirms it should be
kept, invoke the `approach` subagent to record it in the relevant theme document
under `approaches/`.
```

**Current wording — `opencode/` embedded copies (identical in `opencode/spec.md` and `opencode/roadmap.md`):**
```
### Standing directive: capture horizontal decisions (approaches layer)

This directive applies continuously, in every context and at every stage of every
workflow. It is not a step of any workflow; do not wait for a workflow to reach it.

Whenever a horizontal, project-wide decision surfaces in conversation and the user
confirms it should be kept, direct the user to switch to the `approach` agent to
record it — e.g. *"Switch to the approach agent and ask it to extend `<theme>.md`
with this principle"* — handing over the confirmed decision content. You never
invoke the `approach` agent yourself; the user evokes it manually.
```

**Target wording — `opencode/` embedded copies (identical in both):**
```
### Standing directive: capture horizontal decisions (approaches layer)

This directive applies continuously, in every context and at every stage of every
workflow. It is not a step of any workflow; do not wait for a workflow to reach it.

When `approaches/` exists or the user asks to start capturing, and a horizontal,
project-wide decision surfaces in conversation and the user confirms it should be
kept, direct the user to switch to the `approach` agent to record it — e.g. *"Switch
to the approach agent and ask it to extend `<theme>.md` with this principle"* —
handing over the confirmed decision content. You never invoke the `approach` agent
yourself; the user evokes it manually.
```

**Flags:**
- The gate is phrased as a condition on the directive, inside the existing Standing directives section (non-procedural). Only the trigger sentence changes; the hard rule, operations list, and lazy-creation bullet stay verbatim.
- **Hard-rule tension (flag):** the directive's hard rule still says "You and any subagent may propose that something be captured at any moment". With the gate, "at any moment" is now bounded by the gate. The spec explicitly states the gate does not alter the hard rule ("It does not … (b) alter the hard rule that nothing is written without explicit user confirmation"), so **leave the hard rule verbatim** — the gate is the more specific rule and governs. Do not "fix" this tension by rewording the hard rule.
- The two `opencode/` copies must be updated **identically**; their sync notes ("Any edit made here must be mirrored in `spec.md`" / "…in `roadmap.md`") remain accurate and need no change.
- The gate phrase "when `approaches/` exists or the user asks to start capturing" must be **identical** to the Step 8 gate phrase (spec: "Phrase both gates identically so the planner does not introduce divergence").

### Step 5 — "Force" → "Invite" (2 files)

**Files:** `opencode_agentic/projectplanner.md` (line 84), `pi/prompts/projectplanner.md` (line 64).

**Current wording (identical in both):**
```
    - Force the user to define a hierarchy of short and mid term objectives if VISION.md does not do so
```

**Target wording:**
```
    - Invite the user to define a hierarchy of short and mid term objectives if VISION.md does not do so
```

**Flags:** Only the verb softens. The surrounding roadmap discussion, the proposed roadmaps, and the user's right to defer (the following bullet) are preserved verbatim — do not reword or drop neighbouring lines.

### Step 6 — Conditional categorization step (5 files)

**Files:** `opencode_agentic/roadmap.md` (line 81), `pi/prompts/roadmap.md` (line 61), `opencode/roadmap.md` (line 105), `opencode_agentic/projectplanner.md` (line 80), `pi/prompts/projectplanner.md` (line 60).

**Current wording (identical in all 5; note trailing space after the period):**
```
   - Categorize specs and propose roadmaps especially if there are many specs not belonging to any roadmap. 
```

**Target wording (verbatim from the spec):**
```
   - If `roadmaps/` exists, categorize specs and propose new roadmaps, especially if there are many specs not belonging to any roadmap.
```

**Flags:**
- The target adds the word "new" before "roadmaps" — this is the spec's verbatim target, keep it.
- When `roadmaps/` does not exist, the categorization/proposal is skipped silently. The surrounding landscape-scan lines stay unconditional: in `roadmap.md` the "Scan `specs/`." line; in `projectplanner.md` the "Read `VISION.md`" and "Scan `roadmaps/`." lines (scanning is not proposing).
- Normalize the trailing space on the rewritten line.

### Step 7 — "should have and maintain" → "may maintain" (3 files)

**Files:** `opencode_agentic/roadmap.md` (line 39), `pi/prompts/roadmap.md` (line 19), `opencode/roadmap.md` (line 39).

**Current wording (identical in all 3):**
```
You should have and maintain multiple roadmaps at the same time. Examples:
```

**Target wording:**
```
You may maintain multiple roadmaps at the same time. Examples:
```

### Step 8 — Planning-for-approaches gate (2 files)

**Files:** `opencode_agentic/projectplanner.md` (lines 67–72), `pi/prompts/projectplanner.md` (lines 47–52).

**Current wording (identical in both):**
```
#### Planning for approaches

You may also plan work that creates or updates approach documents: a project plan can
contain deliverables that are approach-document changes (potentially driven by a future
spec). Execution of such deliverables still routes through the orchestrator and the
`approach` subagent, with explicit user confirmation before anything is written.
```

**Target wording:**
```
#### Planning for approaches

When `approaches/` exists or the user asks to start capturing, you may also plan work
that creates or updates approach documents: a project plan can contain deliverables
that are approach-document changes (potentially driven by a future spec). Execution of
such deliverables still routes through the orchestrator and the `approach` subagent,
with explicit user confirmation before anything is written.
```

**Flags:** The gate phrase is identical to Step 4's ("when `approaches/` exists or the user asks to start capturing"), preserving AP01's lazy materialization of `approaches/`. Only the first sentence gains the leading gate; the rest of the clause is preserved.

### Step 9 — VISION.md amendment (1 file)

**File:** `VISION.md`.

**9a. Principle 7 (line 32) — generic closing clause.**

Current wording:
```
7. **Use what you need.** No document is imposed. The minimum workflow is: (a) have a vision document, (b) use specs to describe what you are about to implement. Everything else — roadmaps, project plans, approaches — is a good-to-have. Agents may propose such documents when directly relevant, but must never push toward them: no constant solicitation, no nudging the user into structure they didn't ask for (e.g. a structured approach to risks within a roadmap or project plan may sound like a good idea, yet forcing it through repeated solicitation violates this principle).
```

Target wording (append the generic closing clause after the parenthetical):
```
7. **Use what you need.** No document is imposed. The minimum workflow is: (a) have a vision document, (b) use specs to describe what you are about to implement. Everything else — roadmaps, project plans, approaches — is a good-to-have. Agents may propose such documents when directly relevant, but must never push toward them: no constant solicitation, no nudging the user into structure they didn't ask for (e.g. a structured approach to risks within a roadmap or project plan may sound like a good idea, yet forcing it through repeated solicitation violates this principle), but must respect user preference to only use part of the documentation machinery.
```

**9b. Future directions line 51 — fix the renamed-file reference.**

Current wording:
```
- Elaborate `specs/MC01_minimal_configuration_conformance.md` (stub) — making project-planner engagement conditional on user adoption (principle 7 conformance).
```

Target wording (recommended — point to the renamed file, drop "(stub)"):
```
- Elaborate `specs/MC01_directory_existence_gating.md` — making project-planner engagement conditional on user adoption (principle 7 conformance).
```

**Flags:**
- The clause must be **generic** — no directories, folders, or mechanisms mentioned in VISION.md (the directory-existence gating lives in the agent prompts, not the constitution).
- Exact placement of the clause (appended after the parenthetical vs. as a separate closing sentence) is a judgment call; the spec fixes only the clause text and the generic constraint. The appended form above matches the task's clause wording ("but must respect…").
- For 9b the spec allows either pointing to the renamed file **or** dropping the line. The update form is recommended because the repo's convention retains implemented specs in Future directions (AP01's line is still present); dropping is also acceptable. Handle 9a and 9b in the same commit.

## 4. Testing Strategy

No test framework exists; the builder runs these structural checks as the change's test suite (modelled on the AP01 plan's convention).

1. **Parity presence check** — each target phrase appears exactly once in each expected file:
   - `grep -c "Once, right after the VISION document is created" opencode_agentic/orchestrator.md pi/prompts/orchestrator.md` → `1` each.
   - `grep -c "If a \`roadmaps/\` folder exists" opencode_agentic/orchestrator.md pi/prompts/orchestrator.md` → `2` each (step 14 gate + step 9 gate).
   - `grep -c "When \`approaches/\` exists or the user asks to start capturing" opencode_agentic/orchestrator.md pi/prompts/orchestrator.md opencode/spec.md opencode/roadmap.md opencode_agentic/projectplanner.md pi/prompts/projectplanner.md` → `1` each (capture-directive gate ×4 + planning-for-approaches gate ×2).
   - `grep -c "Invite the user to define a hierarchy" opencode_agentic/projectplanner.md pi/prompts/projectplanner.md` → `1` each.
   - `grep -c "If \`roadmaps/\` exists, categorize specs and propose new roadmaps" opencode_agentic/roadmap.md pi/prompts/roadmap.md opencode/roadmap.md opencode_agentic/projectplanner.md pi/prompts/projectplanner.md` → `1` each (5 copies).
   - `grep -c "You may maintain multiple roadmaps" opencode_agentic/roadmap.md pi/prompts/roadmap.md opencode/roadmap.md` → `1` each.
   - `grep -c "must respect user preference to only use part of the documentation machinery" VISION.md` → `1`.
   - `grep -c "MC01_minimal_configuration_conformance" VISION.md` → `0`.

2. **Negative requirement test** — old wording fully removed from the prompt directories (scope greps to the prompt dirs; the spec file itself legitimately quotes the old phrases):
   - `grep -rn "Check if objectives and ambitions are mature" opencode_agentic pi/prompts` → `0`.
   - `grep -rn "Force the user to define" opencode_agentic pi/prompts` → `0`.
   - `grep -rn "Categorize specs and propose roadmaps especially" opencode_agentic pi/prompts opencode` → `0`.
   - `grep -rn "should have and maintain" opencode_agentic pi/prompts opencode` → `0`.
   - `grep -rn "Whenever a horizontal, project-wide decision surfaces" opencode_agentic pi/prompts opencode` → `0` (all four directive instances now carry the gate).

3. **File-manifest / untouched-prompts test** — `git diff --name-only` (against the pre-change state) lists exactly the 9 files: the 8 prompts + `VISION.md`. `planner.md`, `builder.md`, `debugger.md`, `versionner.md`, `approach.md`, and `opencode_agentic/spec.md` / `pi/prompts/spec.md` must show **no** diff. `plans/AP01_approaches_directory.md` must also be untouched (it is a historical plan, not a prompt).

4. **Step-14 dual-gating test** — the `spec` check remains unconditional and outside the gate:
   - `grep -c "Check with the \`spec\` subagent" opencode_agentic/orchestrator.md pi/prompts/orchestrator.md` → `1` each, and a manual diff review confirms it is not nested under the `roadmaps/` conditional.

5. **`opencode/` embedding sync test** — extract the standing-directive sections from `opencode/spec.md` and `opencode/roadmap.md` and diff them modulo heading level (`###` vs `##`) → identical apart from the sync-note counterpart filename.

6. **Silent-skip / no-strengthening review** — manual diff review confirms: (a) no parenthetical hints like "(if roadmaps exist)" were added to gated steps; (b) no gated step gained a "must"/"should" duty — the gate only subtracts; (c) the roadmap workflow's stub-spec nudging (step 7) and AP01's consult-and-comply mechanics are untouched.

## 5. Considerations

- **Ambiguity — item 1 target wording.** The spec fixes semantics but not verbatim text for the VISION step 3 rewrite. The proposed wording in Step 1 satisfies every boundedness requirement; if the user prefers different phrasing, only the two orchestrator lines change.
- **Ambiguity — item 9a clause placement.** The spec fixes the clause text ("but must respect user preference to only use part of the documentation machinery") and the generic constraint, but not its exact position. The appended-after-parenthetical form is proposed; a standalone closing sentence is an acceptable alternative.
- **Ambiguity — item 9b.** Spec allows "point to the renamed file or be dropped". Update form recommended (matches repo convention of retaining implemented specs in Future directions); dropping is acceptable.
- **Judgment call — roadmap step 9 typo.** "give" → "gives" and the double space are fixed as part of the rewrite; the spec does not mandate it but the line is being rewritten anyway.
- **Hard-rule tension (item 4).** The capture directive's hard rule ("may propose that something be captured at any moment") now sits under the gate. Per the spec, leave the hard rule verbatim — the gate is the operative, more specific rule. Do not reword it.
- **Risk — over-gating step 14.** The `spec` check must stay unconditional; the spec flags this as the easy mistake. Test 4 guards it.
- **Risk — divergence between the two `opencode/` embeddings.** Mitigated by the sync notes and test 5.
- **Risk — drift between the capture-directive gate and the planning-for-approaches gate.** Both must use the identical phrase "when `approaches/` exists or the user asks to start capturing"; test 1 checks all six instances.
- **Working-tree note.** The spec rename (old MC01 stub deleted, new MC01 + DM01 stub untracked) is already staged in the working tree. The implementation commit should include these files and the deletion, or at minimum not revert them.
- **Out of scope (do not touch):** `planner`, `builder`, `debugger`, `versionner`, `approach` prompts; `opencode_agentic/spec.md`, `pi/prompts/spec.md`; `plans/AP01_approaches_directory.md`; the roadmap workflow's stub-spec nudging; AP01's consult-and-comply mechanics; DM01 (stub, depends on this spec).