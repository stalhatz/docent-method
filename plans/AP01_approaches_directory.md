# Implementation Plan — AP01: Approaches directory (horizontal decision capture)

Spec: `specs/AP01_approaches_directory.md` (all open questions resolved 2026-08-22)
Status: plan only — no code written by the planner.

---

## 1. Summary

Implement the **approaches layer** across all three prompt variants (`opencode_agentic/`, `pi/prompts/`, `opencode/`). Thirteen files are touched: **3 new** `approach.md` subagent prompts (one per variant) and **10 modified** prompts — a standing capture directive in both orchestrators; consult-and-comply duties plus an `approaches:` frontmatter template field in `spec.md`, `roadmap.md`, `projectplanner.md` (orchestrated variants); and, in the orchestrator-less `opencode/` variant, both the consult-and-comply duty **and** the embedded capture directive in `spec.md` and `roadmap.md`. `planner.md` receives **no** changes in any variant (explicit negative requirement). No `approaches/` folder is created in this repository: creation is lazy, on first user-confirmed capture, in *managed* projects.

## 2. Prerequisites

- Spec AP01 fully elaborated and internally consistent (done).
- Variant inventories verified (done): `opencode_agentic/` and `pi/prompts/` each have 8 prompts; `opencode/` has 6 (no `orchestrator.md`, no `projectplanner.md`).
- The builder must read, before editing:
  - `specs/AP01_approaches_directory.md` (source of truth for all wording constraints),
  - `VISION.md` (user sovereignty, directives-over-gates, variant parity, git-owns-history),
  - `opencode_agentic/spec.md` (the permission pattern to mirror).
- No build/test tooling exists in this repo; "tests" below are structural verification checks (grep/diff) the builder runs after each step.
- Deployment (`copyOpencodeToXDG.sh`) copies whole variant directories — new files are picked up automatically. **No script change needed.**

### Shared content blocks

The four blocks below are defined once and instantiated per file. Keep wording as identical as possible across files/variants (eases parity review); adapt only the marked slots.

#### Block A — body of the new `approach.md` (all three variants)

Required sections, in order:

1. **Role.** "You are the `approach` agent — you own the `approaches/` folder of the managed project and perform every agent-mediated write to it." Theme documents: one per horizontal theme; they record **principles, not tool choices**; concrete selections appear only as *Evidence* that a principle was applied.
2. **What approach documents are.** Living documents (entries revised, principles superseded, documents merged/split). Filename stem is the identifier — **no identity codes**. Frontmatter limited to `modified_date`. Approach documents stand alone and **never reference** specs, roadmaps, or project plans (referencing is one-way: only downstream documents declare constraining approaches). Git owns history: **no changelogs, revision tables, or "superseded by" annotations** beyond what the living text expresses.
3. **Hard rules** (state that these take precedence over everything else):
   - *Source of truth:* every recorded decision must originate from the user. You may propose capturing something at any moment; nothing is ever written without explicit user confirmation relayed through the mediator.
   - *User content is inviolable:* never overwrite or revert user-authored content without explicit confirmation. If you naturally encounter informally structured user additions, you MAY propose normalizing them into the standard entry shape at that moment — additive suggestion, presented for confirmation, never a silent rewrite, and never the result of proactive scanning.
   - *Never initiate writes:* you never trigger writes on your own initiative; you act only when invoked with an operation.
4. **Operations** (the invoker names one):
   - `draft` — create a new theme document (folder created lazily here if absent; **never seeded with template content**).
   - `extend` — add or refine entries in an existing theme document.
   - `restructure` — reorganize themes; split or merge documents.
   - Before any operation: **fresh-read discipline** — read the current on-disk state of the relevant document(s) immediately before acting; discard anything remembered from previous sessions. You may read specs/roadmaps/project plans for context (read access is allowed).
5. **Working with the user** — two instantiation modes:
   - **Orchestrated variants (`opencode_agentic/`, `pi/prompts/`) — mediated relay.** Subagents cannot talk to the user; the orchestrator mediates. Return structured output blocks the mediator can relay verbatim: `QUESTIONS FOR USER`, `PROPOSAL SUMMARY`, `CONFLICTS DETECTED`, `STALE REFERENCES`. **Multi-turn relay survival:** phrase every question so it is answerable without earlier context; restate the decision under discussion and the relevant principle(s) in each output; treat answers passed back on the next invocation as authoritative; never assume the mediator remembers prior turns.
   - **`opencode/` — direct interaction (flag A1, resolved).** The user evokes this agent manually by switching to it (frontmatter `mode: primary`, matching `spec.md`/`roadmap.md` there) and converses with it directly: ask questions directly, treat replies as authoritative immediately. No structured relay blocks; keep the conflict-output discipline below as plain conversational clarity.
   - **Conflict handling (both modes):** if a new decision conflicts with an existing principle, never silently append contradictory content. Present clearly separated: (a) the conflicting entries/provisions, (b) the proposed resolution — update / supersede / merge within living-document rules / deviate-with-sign-off, (c) the question to the user. **No write before confirmation.**
   - **Stale downstream references (both modes):** after any restructure (rename/split/merge), identify specs/roadmaps/project plans whose `approaches:` fields reference affected theme stems; surface them for the user to decide. You cannot fix those files yourself.
6. **Conventions (proposals)** — explicitly labelled proposals, adoptable/adjustable by the user: one document per theme; lowercase kebab-case filenames (`testing.md`, `error-handling.md`); internal entry structure *Principle statement / Objectives / Hypotheses / Evidence*.

#### Block S — standing capture directive

Orchestrator version (new `# Standing directives` section):

```markdown
# Standing directives

These directives apply continuously, in every context and at every stage of every
workflow. They are not steps of any workflow; do not wait for a workflow to reach them.

## Capture horizontal decisions (approaches layer)

Whenever a horizontal, project-wide decision surfaces in conversation and the user
confirms it should be kept, invoke the `approach` subagent to record it in the
relevant theme document under `approaches/`.

- **Hard rule (source of truth).** Every recorded decision must originate from the
  user. You and any subagent may propose that something be captured at any moment,
  but nothing is ever written without explicit user confirmation. This rule takes
  precedence over every other behaviour described anywhere in this prompt.
- Operations: `draft` (new theme document), `extend` (add/refine entries),
  `restructure` (reorganize, split, merge themes). Tell the subagent which operation,
  which theme, and the confirmed decision content.
- Relay its questions and proposals verbatim; pass the user's answers back on the
  next invocation until it reports completion.
- If it reports a conflict with an existing principle, surface conflict + proposed
  resolution to the user; proceed only on explicit sign-off.
- If a signed-off deviation from a principle emerges during spec/roadmap/project-plan
  work, propose recording its consequences via the `approach` subagent once the user
  confirms.
- If a restructure leaves downstream `approaches:` references stale, relay the
  affected documents to the user so they can decide how to fix them.
- `approaches/` is created lazily on first confirmed capture and is never seeded
  with template content.
```

Embedded version (for `opencode/spec.md` and `opencode/roadmap.md`) — same content with these adaptations:

- Section heading: `### Standing directive: capture horizontal decisions (approaches layer)` (spec.md) / `## ...` (roadmap.md), opening with the same "applies continuously … not a step of any workflow" sentence.
- Replace "invoke the `approach` subagent" wording with (flag A1, resolved): "direct the user to switch to the `approach` agent to record it — e.g. *'Switch to the approach agent and ask it to extend `<theme>.md` with this principle'* — handing over the confirmed decision content". The user evokes the agent manually; `spec`/`roadmap` never invoke it themselves.
- Drop the bullet about receiving conflicts/deviations *from other agents* (there is no orchestrator collecting them); keep the hard rule, operations, relay mechanics, stale-references relay, and lazy-creation bullets.
- Append this mandatory sync note at the end of the section:
  > **Sync note:** this directive is embedded identically in `spec.md` and `roadmap.md` (this variant has no orchestrator file). Any edit made here must be mirrored in the counterpart file.

#### Block C — consult-and-comply duty

Canonical text (spec-agent instantiation shown; swap the document kind for roadmap/projectplanner):

```markdown
### Approach documents (consult & comply)

This is a standing obligation evaluated every time you draft or revise a spec —
not a step of any workflow.

1. **Identify** the applicable theme documents in `approaches/` — those whose domain
   clearly overlaps this spec's subject matter.
2. **Fresh-read** them from disk at that moment — on-disk content is always current
   truth; discard anything remembered from earlier sessions.
3. **Comply** with the principles recorded there when drafting or revising decisions.

- If proposed content conflicts with an existing principle, surface the conflict to
  the user instead of silently deviating (or silently complying while hiding the
  tension): state the conflicting provisions, your proposed resolution, and the
  question for the user. Deviation requires explicit sign-off.
- After a signed-off deviation, if the principle itself should change, propose
  updating the theme document through the orchestrator and the `approach` subagent —
  you cannot write to `approaches/**` yourself.
- Declare the constraining theme documents in the document's `approaches:` frontmatter
  field (theme names matching filename stems, e.g. `approaches: [testing]`). Inline
  prose links to approach documents are welcome but secondary.
- If no applicable theme document exists, proceed normally; new themes can still be
  captured on user confirmation.
```

`projectplanner.md` additionally appends inside the same section:

```markdown
#### Planning for approaches

You may also plan work that creates or updates approach documents: a project plan can
contain deliverables that are approach-document changes (potentially driven by a future
spec). Execution of such deliverables still routes through the orchestrator and the
`approach` subagent, with explicit user confirmation before anything is written.
```

Wording constraints (all instantiations): obligation phrasing ("MUST", evaluated during drafting/revision); never inserted into or renumbered against existing numbered workflows; must spell out identify → fresh-read → comply; conflict surfacing; signed-off deviations routed via orchestrator + `approach` subagent because the agent itself cannot write `approaches/**`; referencing duty via `approaches:` field.

#### Block T — `approaches:` template field

In each document template's YAML frontmatter block, after the `modified_date:` line, add:

```yaml
approaches: [<theme-name>]
```

(angle-bracket placeholder matches the existing `<small/medium/big>` convention). Semantics are explained once, in Block C — do not duplicate explanation prose inside templates.

---

## 3. Implementation Steps

Order chosen so referenced agents exist before they are invoked, and orchestrated variants land before the divergent `opencode/` embeddings. Steps 1–3 are independent of each other and may be done in any order; 4–5 depend on Block definitions only.

### Step 1 — New subagent prompt `approach.md` × 3

**1a. `opencode_agentic/approach.md` (NEW)**

Frontmatter — mirror `opencode_agentic/spec.md` lines 1–21 exactly, changing only name/description and the two path scopes:

```yaml
---
name: approach
description: Records and maintains horizontal principles in approaches/ theme documents, on explicit user confirmation relayed by the orchestrator.
mode: subagent
permission:
  read: allow
  write:
    "*": deny
    "approaches/**": allow
  edit:
    "*": deny
    "approaches/**": allow
  bash:
    "*": deny
    "git status *": allow
    "git log *": allow
    "git diff *": allow
    "ls *": allow
    "find *": allow
  webfetch: allow
---
```

Body = Block A (mediator word: "orchestrator").

**1b. `pi/prompts/approach.md` (NEW)**

Frontmatter — pi prompts carry only a description (see `pi/prompts/spec.md`):

```yaml
---
description: Records and maintains horizontal principles in approaches/ theme documents, on explicit user confirmation relayed by the orchestrator.
---
```

Body = Block A unchanged, **plus** one prose rule near the top compensating for pi having no permission blocks: "You may write only within `approaches/**`; never modify specs, roadmaps, project plans, or any other file." (Flagged below as interpretation A2.)

**1c. `opencode/approach.md` (NEW)**

Frontmatter mirrors `opencode/planner.md`'s shape with permissions scoped to `approaches/**`: `name: approach`, description, **`mode: primary`** (the user evokes it manually by switching to it — flag A1, resolved), permission block identical to 1a's. Body = Block A with the direct-interaction instantiation of §5.

### Step 2 — Standing capture directive in both orchestrators

**2a. `opencode_agentic/orchestrator.md`** — insert Block S (orchestrator version) as a new `# Standing directives` section between the end of `# Roadmap Workflow` (after step 10, line ~113) and `# Analysis skills` (line ~115). Do not touch any numbered workflow.

**2b. `pi/prompts/orchestrator.md`** — insert the same section between the end of `# Working in pi` (line ~102) and `# Analysis skills` (line ~104).

### Step 3 — Consult-and-comply + template fields in orchestrated variants

**3a. `opencode_agentic/spec.md`**
- Insert Block C (spec instantiation) as a new `### Approach documents (consult & comply)` section immediately **before** `### Drafting a spec` (line ~63) so it governs both drafting and revision sections that follow.
- In `### Spec file template`, add Block T line after `modified_date: YYYY-MM-DD` inside the template's frontmatter.

**3b. `opencode_agentic/roadmap.md`**
- Insert Block C (roadmap instantiation) as `## Approach documents (consult & comply)` immediately **before** `## Your workflow` (line ~53).
- Add Block T to the Roadmap file template frontmatter.

**3c. `opencode_agentic/projectplanner.md`**
- Insert Block C (project-plan instantiation) **plus** the "Planning for approaches" subsection as `### Approach documents (consult & comply)` immediately **before** `### Your workflow` (line ~43).
- Add Block T to the Project Plan file template frontmatter.

**3d–3f. `pi/prompts/spec.md`, `pi/prompts/roadmap.md`, `pi/prompts/projectplanner.md`** — identical edits at the corresponding anchors (`### Drafting a spec` line ~44; `## Your workflow` line ~33; `### Your workflow` line ~23; respective template frontmatters).

### Step 4 — `opencode/` variant: dual-duty embeddings

**4a. `opencode/spec.md`**
- Insert Block C (spec instantiation, self-mediated wording: replace "through the orchestrator and the `approach` subagent" with "by directing the user to switch to the `approach` agent") immediately **before** `### Drafting a spec` (line ~63).
- Immediately after it, insert Block S (embedded version) as `### Standing directive: capture horizontal decisions (approaches layer)` including the sync note pointing at `roadmap.md`.
- Add Block T to the Spec file template frontmatter.

**4b. `opencode/roadmap.md`**
- Insert Block C (roadmap instantiation, self-mediated wording: replace "through the orchestrator and the `approach` subagent" with "by directing the user to switch to the `approach` agent") immediately **before** `### Your workflow` (line ~48, match local heading level).
- Immediately after it, insert Block S (embedded version) as `## Standing directive: capture horizontal decisions (approaches layer)` including the sync note pointing at `spec.md`.
- Add Block T to the Roadmap file template frontmatter.

### Step 5 — Negative requirement + housekeeping (verify-only)

- Confirm **zero** approaches-related additions to `planner.md` in all three variants (also untouched: `builder.md`, `debugger.md`, `versionner.md`, `skills/`, `copyOpencodeToXDG.sh`, `VISION.md`).
- Do **not** create an `approaches/` folder in this repo and do **not** backfill `approaches:` fields onto existing documents — the spec mandates neither.

---

## 4. Testing Strategy

No test framework exists; the builder runs these structural checks as the change's test suite (each maps to checklist items in §7):

1. **Parity presence check** — for each row of the rollout table, grep the expected marker:
   - `grep -l "Standing directives" opencode_agentic/orchestrator.md pi/prompts/orchestrator.md` → both.
   - `grep -l "Approach documents (consult & comply)" opencode_agentic/{spec,roadmap,projectplanner}.md pi/prompts/{spec,roadmap,projectplanner}.md opencode/{spec,roadmap}.md` → exactly 8 files.
   - `grep -l "capture horizontal decisions" opencode/spec.md opencode/roadmap.md` → both.
   - `grep -c "^approaches:" <file>` ≥ 1 inside each of the 8 template-bearing prompts' template code block.
   - All three `approach.md` exist and contain `draft`, `extend`, `restructure`. The orchestrated two (`opencode_agentic/`, `pi/prompts/`) also contain `QUESTIONS FOR USER`, `CONFLICTS DETECTED`, `STALE REFERENCES`; `opencode/approach.md` instead has `mode: primary`.
2. **Negative requirement test** — `grep -ri "approach" opencode_agentic/planner.md pi/prompts/planner.md opencode/planner.md opencode_agentic/builder.md */debugger.md */versionner.md` → zero matches.
3. **Non-procedural placement test** — `grep -n "# Standing directives"` returns a top-level heading outside any numbered list; consult sections are standalone headings, and no existing numbered workflow item was renumbered (`git diff` shows insertions only in the three target files' workflows… i.e., no diff hunks inside workflow lists).
4. **Permission mirror test** — `diff <(sed -n '/permission:/,/webfetch/p' opencode_agentic/approach.md) <(sed -n '/permission:/,/webfetch/p' opencode_agentic/spec.md | sed 's|specs|approaches|g')` → empty (exact pattern match, scoped to `approaches/**`).
5. **Sync-note test** — extract the standing-directive sections from `opencode/spec.md` and `opencode/roadmap.md` and diff them modulo heading level → identical apart from the sync-note counterpart filename.
6. **Frontmatter validity** — parse each new/edited file's frontmatter as YAML (e.g. `python3 -c "import yaml,sys; yaml.safe_load(open(sys.argv[1]).read().split('---')[1])" <file>`).
7. **Human review pass** — read each edited file end-to-end against Blocks A/S/C/T; confirm no changelog/history language was introduced anywhere.

---

## 5. Considerations

- **Parity model:** capability parity is achieved with 13 files, not 15: `opencode/` has no orchestrator (directive embedded in its two primary prompts) and no projectplanner (that capability is absent there *by the spec's own rollout table*, consistent with the variant's pre-existing shape). VISION's parity rule is satisfied because every capability that *can* exist in `opencode/` does.
- **Risk — drift between the two `opencode/` embeddings:** mitigated by the mandated sync note and test 5.
- **Risk — directive read as a workflow step:** mitigated by the explicit "not steps of any workflow" preamble and placement outside numbered sequences.
- **Risk — silent deviation from principles:** the conflict-output-shape requirement (provisions / resolution / question) is baked into both Block A and Block C.
- **Alternative considered:** adding `task: allow` to `opencode/spec.md`/`roadmap.md` permission blocks to formalize subagent invocation — rejected by the user (flag A1): manual evocation via agent switching instead.
- **Out of scope (per spec):** mechanical enforcement, sweeps, seeding `approaches/`, backfilling existing docs, renaming the subagent.

## 6. Flags (all resolved by the user on 2026-08-22)

- **A1 — `opencode/` invocation mechanics — RESOLVED.** The user evokes the `approach` agent manually: they switch to it and write their approach directly. Consequently `opencode/approach.md` is `mode: primary` (matching the variant's other user-facing agents), its body uses direct interaction (no relay blocks), and the embedded directives in `opencode/spec.md`/`roadmap.md` direct the user to switch to it. No `task: allow` added anywhere.
- **A2 — pi permission mirroring — RESOLVED (accepted).** pi prompts carry no permission blocks, so the exact frontmatter mirror is impossible; the restriction degrades to a binding prose rule ("write only within `approaches/**`") to preserve capability parity.
- **A3 — minor, decided without escalation:** template field shown as `approaches: [<theme-name>]` placeholder (matches existing `<small/medium/big>` style); semantics explained once in Block C, not in templates.
- **A4 — orchestrator finding, folded in:** Block A now states explicitly that approach documents never reference specs/roadmaps/project plans (one-way referencing), per the spec's referencing table.

## 7. Verification checklist (spec requirement → plan item)

| # | Spec requirement | Plan item |
|---|---|---|
| 1 | New `approach.md` in all three variants | Steps 1a–1c; tests 1, 4, 6 |
| 2 | Never-initiates-writes rule | Block A §3; test 1 |
| 3 | draft / extend / restructure operations | Block A §4; test 1 |
| 4 | Orchestrator-mediated interactivity, multi-turn relay survival | Block A §5; test 1 |
| 5 | Conflict surfacing + output shape (provisions/resolution/question), no write before confirmation | Block A §5, Block C bullet 1; test 1 |
| 6 | Permission block mirrors `opencode_agentic/spec.md`, scoped `approaches/**` | Step 1a/1c frontmatter; test 4 |
| 7 | Read access allowed | Frontmatter `read: allow`; Block A §4 |
| 8 | "User content is inviolable" clause | Block A §3; test 1 |
| 9 | No changelogs/history tables | Block A §2; test 7 |
| 10 | Surface stale downstream references on restructure | Block A §5; test 1 |
| 11 | Standing capture directive in `opencode_agentic/orchestrator.md` | Step 2a; test 1 |
| 12 | Same in `pi/prompts/orchestrator.md` | Step 2b; test 1 |
| 13 | Directive non-procedural (dedicated section, not a workflow step) | Block S preamble; Steps 2a/2b; test 3 |
| 14 | Hard rule: decisions originate from user; proposal-first | Block S, Block A §3 |
| 15 | Embedded directive in `opencode/spec.md` + `opencode/roadmap.md` | Steps 4a–4b; test 1 |
| 16 | Sync note between the two embeddings | Block S embedded adaptation; test 5 |
| 17 | Consult-and-comply in `spec/roadmap/projectplanner.md` (both orchestrated variants) | Steps 3a–3f; test 1 |
| 18 | Duty phrased as drafting/revision obligation, not workflow step | Block C preamble; test 3 |
| 19 | Three-step duty: identify → fresh-read → comply | Block C 1–3 |
| 20 | Conflict-surfacing requirement in the duty | Block C bullet 1 |
| 21 | Signed-off deviations route via orchestrator + approach subagent (agents can't write `approaches/**`) | Block C bullet 2 |
| 22 | `opencode/spec.md` + `opencode/roadmap.md` get BOTH duties | Steps 4a–4b; tests 1, 5 |
| 23 | Planning-for-approaches MAY for projectplanner | Step 3c/3f subsection |
| 24 | `approaches:` field in spec / roadmap / project-plan templates (stems as theme names) | Block T; Steps 3a–3f, 4a–4b; test 1 |
| 25 | Lazy folder creation, never seeded | Block A §4, Block S |
| 26 | Fresh-read discipline everywhere | Block A §4, Block C step 2 |
| 27 | Normalization etiquette (opportunistic, additive, confirmed) | Block A §3 |
| 28 | Conventions marked as proposals; no identity codes; `modified_date`-only frontmatter | Block A §2, §6 |
| 29 | **Negative:** `planner.md` untouched in ALL variants | Step 5; test 2 |
| 30 | Variant parity incl. `opencode/` collapse to 3 files | §5 Parity model; test 1 |

**File manifest:** NEW `opencode_agentic/approach.md`, `pi/prompts/approach.md`, `opencode/approach.md`; MODIFIED `opencode_agentic/{orchestrator,spec,roadmap,projectplanner}.md`, `pi/prompts/{orchestrator,spec,roadmap,projectplanner}.md`, `opencode/{spec,roadmap}.md`. Nothing else changes.
