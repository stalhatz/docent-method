---
code: AP01
size: big
modified_date: 2026-08-22
implemented_git_tag: specs/AP01_approaches_directory.md/implemented
---

# Approaches directory: horizontal decision capture

## Introduction

During development, many decisions are **horizontal**: they apply project-wide rather than to a single feature. How we test, how we handle errors, how we structure modules, when we prefer one class of solution over another — these decisions recur across many specs and roadmaps. Today they are either re-litigated in every new document, buried in conversation history, or applied inconsistently.

This spec introduces the **approaches layer**: theme documents living in an `approaches/` folder at the root of any project managed by the system. Its purpose is **not** to be a passive archive of past decisions. Approach documents form a horizontal guidance-and-constraint layer with three roles:

1. **Capture** — horizontal decisions are recorded as principles (with their rationale) when the user confirms them.
2. **Influence** — agents that create or edit specs, roadmaps, and project plans must consult the applicable approach documents and comply with the principles recorded there; conflicts surface to the user instead of being silently resolved.
3. **Traceability** — downstream documents declare the approach documents that constrain them via an `approaches:` frontmatter field, making the constraint visible and machine-findable.

Approach documents record **principles, not tool choices**, each entry carrying its rationale (objectives and hypotheses). Capture is strictly user-driven: nothing is ever written without explicit user confirmation. The capability is realised through (a) a standing capture directive in the orchestrator prompt (embedded in the `spec` and `roadmap` prompts in the variant lacking an orchestrator), (b) consult-and-comply directives in the `spec`, `roadmap`, and `projectplanner` prompts, (c) a new dedicated subagent named `approach` that owns the `approaches/` folder, and (d) an `approaches:` frontmatter field on specs and roadmaps.

This is the first spec in the repository; it bootstraps the `specs/` folder itself.

## Current state

The agentic system defines its agent prompts in three parallel variants:

| Variant | Orchestrator | Project planner | Spec agent | Roadmap agent | Other subagents |
|---|---|---|---|---|---|
| `opencode_agentic/` | yes (`orchestrator.md`) | yes (`projectplanner.md`) | yes (`spec.md`) | yes (`roadmap.md`) | builder, debugger, planner, versionner |
| `pi/prompts/` | yes (`orchestrator.md`) | yes (`projectplanner.md`) | yes (`spec.md`) | yes (`roadmap.md`) | same set |
| `opencode/` | **no orchestrator file** | **no `projectplanner.md`** (a `planner.md` exists) | yes (`spec.md`) | yes (`roadmap.md`) | builder, debugger, planner, versionner |

Relevant current properties:

- There is **no** `approaches/` folder convention anywhere in the system.
- Horizontal principles are not captured systematically; they surface only incidentally inside individual specs or roadmaps.
- There is no mechanism obliging `spec`, `roadmap`, or `projectplanner` agents to respect any cross-project decision record: every document starts from a blank slate, so contradictions between documents can arise unnoticed.
- Spec and roadmap documents currently have no frontmatter field linking them to any cross-project principle record.
- Users who do record such decisions today must do so offline, in personal notes or ad hoc files that the system neither knows about nor uses.
- The spec agent demonstrates the two patterns this spec reuses: (a) file-write permissions restricted by frontmatter (deny all, allow `specs/**`), and (b) orchestrator-mediated interactivity — the subagent produces questions/proposals which the orchestrator relays to the user.
- The `opencode/` variant lacks both an orchestrator and a project-planner prompt; its `spec.md` and `roadmap.md` exist like in the other variants.

## Target state

The target state is organised around four concerns: what approaches are; how they influence specs, roadmaps, and project plans; how they are referenced; and how they are created and updated throughout the project's life.

### What approaches are

#### Theme documents in approaches/

Every project managed by the system may have an `approaches/` folder at its root. It contains **theme documents**: one document per horizontal theme (e.g. testing, error handling). The folder is created lazily, on first confirmed capture, and is **never seeded with template content**: pre-seeded templates would embed non-user-authored material, violating the source-of-truth hard rule below.

Approach documents receive **no identity codes** (unlike the specs' XXYY scheme): the filename stem **is** their identifier, and their frontmatter stays light — `modified_date` only.

#### Principles, not tools

Approach documents capture **principles**. For example, a testing theme records principles such as "fast deterministic feedback loops" and "test behaviour, not implementation". A concrete framework selection may appear only as evidence that a principle was applied — never as the core content of an entry. Each captured item carries its rationale: the objectives it serves and the hypotheses behind the decision.

#### Living documents

Approach documents are **living documents**, not append-only logs. Entries may be revised; principles may be replaced or superseded within the document; documents may be merged or split during restructuring. Revision history is git's job: documents must not embed their own changelog.

### How approaches influence specs, roadmaps, and project plans

This is the layer's primary purpose. Approach documents exist to **constrain and guide** the system's planning artifacts; without this role they would be decoration.

**Consult-and-comply duty.** When creating or editing a spec, a roadmap, or a project plan, the responsible agent (`spec` for specs, `roadmap` for roadmaps, `projectplanner` for project plans) MUST:

1. identify the applicable theme documents — those whose domain clearly overlaps the document's subject matter;
2. read them from disk at that moment — on-disk content is always current truth;
3. comply with the principles recorded there when drafting or revising decisions.

**Agent scope.** Exactly three agents carry the duty: `spec`, `roadmap`, and `projectplanner`. The `planner` agent (implementation-plan writer) is **deliberately excluded**: it neither reads nor updates approaches. Implementation planning translates already-approved specs into deliverables; re-consulting or re-litigating principles there would duplicate decisions already baked into the upstream artifacts.

**Conflict handling.** If content proposed for a spec, roadmap, or project plan conflicts with an existing principle, the agent must **surface the conflict to the user** rather than silently deviate (or silently comply while hiding the tension). Deviation from a principle requires **explicit user sign-off**. A signed-off deviation may reveal that the principle itself should change; in that case the agent proposes updating the approach document through Channel A, respecting the living-document rules above.

| Situation during spec/roadmap/project-plan work | Required behaviour |
|---|---|
| Content aligns with applicable principles | Proceed; declare the constraining approach docs (see referencing rules) |
| Content conflicts with an existing principle | Surface the conflict; wait for explicit sign-off before deviating |
| Deviation approved | Proceed; propose updating the approach document if the principle itself should change |
| No applicable theme document exists | Proceed normally; capture of new themes remains possible per Channel A |

**Planning for approaches.** The `projectplanner` additionally MAY plan work that creates or updates approach documents: a project plan can contain deliverables that are approach-document changes (potentially driven by a future spec). Execution of such deliverables still routes through the orchestrator and the `approach` subagent, with user confirmation per the hard rule.

**No mechanical enforcement.** There are no periodic sweeps, mechanical checks, or workflow steps anywhere in the system that enforce this layer. Everything is directive-based: instructions agents are required to follow, nothing that blocks writes.

### How approaches are referenced

Referencing is the *traceability* aspect of the layer, subordinate to influence: it makes visible in the downstream document which approach documents constrained it. Referencing between approach documents and specs/roadmaps is **one-way**:

| Document | SHOULD reference approach docs? | MAY be referenced FROM approach docs? |
|---|---|---|
| Spec | Yes, when there is clear domain overlap | Never |
| Roadmap | Yes, under the same condition | Never |
| Project plan | Yes, under the same condition | Never |
| Approach document | Never references specs, roadmaps, or project plans | — |

**Primary mechanism — the `approaches:` field.** Specs, roadmaps, and project plans gain an `approaches:` YAML frontmatter field listing the theme documents that constrain them, referenced by theme name matching the filename stem (e.g. `approaches: [testing]`). This structured field is the primary referencing mechanism; inline prose links to approach documents remain welcome but secondary.

Approach documents stand alone: their content reads as if it "could have fallen from the sky", independent of where the project currently stands.

### How approaches are created and updated throughout the project life

Two kinds of input reach the `approaches/` folder. They converge on the same conventions and the same conflict-handling behaviour.

#### Channel A — explicit, agent-mediated capture

Capture opportunities arise in many contexts: while elaborating a spec, when accepting a roadmap, at QA wrap-up, or when the user states a decision ad hoc in conversation. This is intentionally **not** a numbered step in any workflow. Instead, it is encoded as a **standing directive**:

> Whenever a horizontal, project-wise decision surfaces in conversation and the user confirms it should be kept, invoke the approach subagent to record it in the relevant theme document.

Because the trigger is conversational rather than sequential, the directive must be phrased so that it does not read as part of any workflow's ordered steps. In variants with an orchestrator it lives in `orchestrator.md`; in the `opencode/` variant, which has none, it lives embedded in `spec.md` and `roadmap.md`.

**Hard rule (source of truth).** Every recorded decision must **originate from the user**. Agents — orchestrator or subagents — MAY propose that something be captured, at any moment, but nothing is ever written without explicit user confirmation. This rule is absolute and takes precedence over any other behaviour described here.

##### The dedicated subagent

A new subagent named `approach` owns the `approaches/` folder and performs all agent-mediated writes. The name is pragmatic rather than perfect; renaming later is cheap — it touches the owning filename and its frontmatter, nothing else.

| Property | Requirement |
|---|---|
| Initiative | NEVER triggers writes on its own; always invoked by the orchestrator |
| Operations | `draft` (create a new theme document), `extend` (add or refine entries in an existing one), `restructure` (reorganize themes, split or merge documents) |
| Interactivity | May conduct an interactive session with the user, mediated by the orchestrator: the subagent returns questions/proposals that the orchestrator relays, exactly like the spec agent's pattern |
| Conflict handling | If a new decision conflicts with an existing principle in a theme document, it must surface the conflict and propose updating the living document — never silently append contradictory content |
| Permissions | Write/edit restricted to `approaches/**`: deny-all default with a single allow exception, mirroring how the spec agent is restricted to `specs/**` in its frontmatter |
| Read access | Read allowed (it must be able to inspect specs/roadmaps for context when drafting, and its own folder when extending/restructuring) |

The subagent exists in all three prompt variants (see rollout below). Signed-off deviations discovered during spec/roadmap/project-plan work also reach the folder through this subagent: the `spec`/`roadmap`/`projectplanner` agents cannot write to `approaches/**` themselves, so they propose the update and the orchestrator invokes the subagent upon confirmation.

#### Channel B — input without agent mediation

The user may edit approach documents directly on disk, without any agent involvement. This channel is **not a special mechanism**: it is the explicit acknowledgement of how input reaches the agents, and it generalises into a flat principle covering every document kind the system manages —

> **On-disk state is current truth, for all document kinds alike.** If a spec changes on disk, that file is now the spec; the same holds for roadmaps and approach documents.

Consequences:

- **Uniform fresh-read discipline.** All agents read whichever documents they need from disk at the moment of use; contents remembered from previous sessions are discarded. No component may assume approaches content (or any other document) is unchanged since it last looked.
- **No sweeps.** Nothing periodically scans for changes, and no workflow step verifies currency. When an agent naturally encounters informally structured offline additions, it MAY propose normalizing them into the standard entry shape at that moment; normalization is subject to the same hard rule: proposal first, write only after confirmation.
- **No overwrites.** Agents must never overwrite or revert user-authored content without explicit confirmation.
- Git owns history uniformly; no changelogs expected inside any of these documents.

#### Convergence

Both channels produce and modify the same kind of document under the same suggested conventions, route conflicts through the same surfacing behaviour, and treat git as the sole history mechanism.

### Rollout scope

The capability touches several prompt files in all three variants:

| Variant | `orchestrator.md` — standing capture directive | `spec.md` — consult-and-comply | `roadmap.md` — consult-and-comply | `projectplanner.md` — consult-and-comply | New subagent file |
|---|---|---|---|---|---|
| `opencode_agentic/` | yes | yes | yes | yes | new `approach.md` |
| `pi/prompts/` | yes | yes | yes | yes | new `approach.md` |
| `opencode/` | no orchestrator file — directive embedded in `spec.md` and `roadmap.md` instead | yes — plus the embedded capture directive | yes — plus the embedded capture directive | n/a — file does not exist | new `approach.md` |

Two placement models follow. In variants **with** an orchestrator, the standing capture directive lives in `orchestrator.md` only; `spec.md` and `roadmap.md` there carry solely the consult-and-comply duty. In the `opencode/` variant, `spec.md` and `roadmap.md` carry **both** the consult-and-comply duty **and** the embedded standing capture directive.

### Suggested document conventions (proposals)

The following are **proposals**, listed as such; they may be adopted as-is, adjusted, or promoted to binding conventions:

- One document per theme; lowercase kebab-case filenames (e.g. `testing.md`, `error-handling.md`).
- A simple internal structure per entry: Principle statement / Objectives / Hypotheses / Evidence (the concrete selection that evidences the principle).

Decided beyond the proposals: approach documents carry no identity codes (the filename stem is their identifier) and their frontmatter is limited to `modified_date`.

## Open questions

None — all open questions were resolved by the user on 2026-08-22. The resolutions are folded into the target state above.

## Related specs

No other specs exist yet — this is the first spec in the repository, and it bootstraps the `specs/` folder. The subsections below are therefore all empty.

### Depends upon (if applicable)
None.

### Enables (if applicable)
None yet. Future specs whose domains acquire theme documents may reference them per the referencing rules above. Planning work that creates or updates approach documents (planning-for-approaches) may become its own future spec.

### Extends (if applicable)
None.

### Supersedes (if applicable)
None.

## Technical details

Gotchas and considerations for the implementation planner:

- **Permission mirroring.** The subagent's frontmatter permission block must follow the exact pattern of `opencode_agentic/spec.md`: `read: allow`, write and edit with `"*": deny` plus an `"approaches/**": allow` exception, and bash locked down similarly (read-only git inspection commands at most).
- **Interactivity relay.** Subagents cannot talk to the user directly. Any question the approach subagent needs answered (e.g. during conflict resolution) must be returned to the orchestrator as structured output and relayed verbatim, then the user's answer passed back on the next invocation. Design the subagent prompt so multi-turn sessions survive this relay.
- **Consult-and-comply placement.** In `spec.md`, `roadmap.md`, and `projectplanner.md`, the duty must be phrased as an obligation evaluated during drafting and revision — not inserted as a numbered workflow step, mirroring how the capture directive avoids procedural placement. The prompts must spell out the three-step duty (identify → fresh-read → comply), the conflict-surfacing requirement, and the rule that signed-off deviations route any resulting approach-document update through the orchestrator and the approach subagent (none of the three agents can write `approaches/**` themselves). In the `opencode/` variant, `spec.md` and `roadmap.md` additionally carry the embedded capture directive.
- **Planner exclusion is a negative requirement.** `planner.md` must receive NO approaches-related additions in any variant — no reading duty, no mention. Easy to miss precisely because it requires doing nothing.
- **Fresh reads across sessions.** On-disk state is current truth for all document kinds. All agents touching approaches content must assume nothing about its contents between sessions: edits may have happened outside any agent's knowledge. Reading from disk immediately before use is mandatory; cached or remembered contents must be discarded. This applies to the consult-and-comply step as much as to the subagent's extend/restructure operations.
- **Normalization etiquette.** Proposals to restructure user-authored informal content must arise opportunistically (when an agent naturally encounters such content), never from proactive scanning; they must be additive suggestions presented for confirmation, never silent rewrites. The subagent prompt should include an explicit "user content is inviolable" clause alongside the hard rule.
- **Standing-directive placement.** Where an orchestrator exists, the capture directive goes into a dedicated non-procedural section (e.g. "standing directives"), never into numbered workflow sequences. In `opencode/`, the embedded copies inside `spec.md` and `roadmap.md` need the same non-procedural phrasing, plus a note that the two embeddings must stay in sync when edited.
- **`approaches:` field mechanics.** Theme names in the field match filename stems exactly. The `spec` agent's own file template gains an optional `approaches:` field; the `roadmap` and `projectplanner` templates likewise. When the subagent restructures themes (renames, splits, merges), downstream `approaches:` entries in specs/roadmaps can go stale; the subagent cannot fix those files itself, so it must surface affected documents to the orchestrator for the user to decide.
- **Conflict output shape.** When a conflict with an existing principle is detected — whether by the subagent during capture or by `spec`/`roadmap`/`projectplanner` agents during drafting — the response must clearly separate: the conflicting entries/provisions, the proposed resolution (update/supersede/merge/deviate-with-sign-off), and the question to the user. No diff-like write may occur before confirmation.
- **Variant parity checklist.** Changes land in three directories and, where the file is present, five file kinds per variant: `orchestrator.md`, `spec.md`, `roadmap.md`, `projectplanner.md`, and the new `approach.md`. In `opencode/` the checklist collapses to `spec.md`, `roadmap.md`, and `approach.md`. A rollout that touches only `opencode_agentic/` — or only the orchestrator files — is incomplete.
- **Naming collision.** The filename `approach.md` does not collide with any existing prompt file in any variant (verified against current inventories).
- **History discipline.** Because git owns history, neither the subagent nor the documents should maintain changelogs, revision tables, or "superseded by" annotations beyond what the living text itself expresses.

Illustrative structure of an approach document (proposal, for orientation only):

```markdown
---
modified_date: 2026-08-22
---

# Testing

## Fast deterministic feedback loops

Objectives:
- Keep iteration time low enough that tests run on every change.

Hypotheses:
- Slow or flaky suites discourage running tests, degrading overall quality.

Evidence:
- Test framework chosen for its sub-second startup and hermetic defaults.
```
