---
code: UC01
size: big
maturity: 7
modified_date: 2026-12-09
approaches: [document-intention, questions-worth-asking, runtime-idiom-parity, opt-in-skills, escalation-and-delegation]
implemented_git_tag: specs/UC01_research_at_idea_intake.md/implemented
---

# Research at idea intake

## Introduction

A person with a new idea usually meets a world that has already tried something like it. A competitor may have solved the problem, a library may already remove the need to build anything, or a measured constraint may already invalidate a hypothesis. Without a look outward at the moment the idea arrives, that knowledge is discovered later, after a document or an implementation has committed to a direction. The user pays for it in rework and in decisions made without facts they could have had.

Inside this development method, ideas enter through a vision document, a roadmap pitch, or a spec pitch. Today the intake check looks only inward: it asks whether the idea overlaps documents and git history already in the project. Nothing looks outward, and nothing durable holds what the outward look found. This spec adds that step: a `researcher` helper agent drafts findings about external prior art, and the user agrees to each finding before it lands in one of two project log files. The governing boundary between declarations of intention and records of reality is carried by [Document Intention](../approaches/document-intention.md); this spec links that principle and pins only the workflow, the files, and the agreement beat.

## Current state

When a user pitches a spec, the orchestrator sends the pitch to the `spec` subagent asking whether it has already been implemented or planned, or significantly overlaps existing specs (`opencode_agentic/orchestrator.md:97-103`; mirrored in `pi/prompts/orchestrator.md:58-64`). A roadmap pitch gets the same inward check (`opencode_agentic/orchestrator.md:124`). The subagent guidance at `opencode_agentic/spec.md:113-130` confines that check to planned and implemented specs and git history. A project's own history is therefore already in the agent's context; there is no separate research role, no external prior-art step, and no durable place for field facts.

There is no `logs/` folder and no researcher role in either variant. The role list in `VISION.md:38` is closed over its named roles, the pi permission table has no researcher entry, and neither deployment script installs a researcher prompt. Three optional layers have discovery moments and opt-out flags under [Discovery Moments](discovery_moments/DM01_discovery_moments.md); no fourth exists. The [Project Event Log](event_log/EL01_project_event_log.md) is a separate, deferred stub for user-confirmed, non-derivable project events, and this work does not touch it.

## Target state

Research is a step of the intake workflow wherever its trigger fires. It is not a fourth optional layer: there is no adoption offer, no durable opt-out flag, and no directory-presence gate for it. That does not make research a gate on the user's freedom — the user still decides everything, and a direct request for research is always served. It means that where the method's intake workflow is in play, the outward look belongs to that workflow rather than being an extra the user must remember to ask for.

The trigger set below is confirmed by the user:

| Idea entering the document chain | Research step |
|---|---|
| New spec pitch, including a mid-project feature absent from the project plan and every roadmap | Runs |
| Roadmap pitch | Runs |
| Vision change, including project birth | Runs |
| Bug with a known cause and a local fix | Does not run |
| Bug with an unknown cause, or one whose fix changes scope | Not yet ruled; outside this spec's scope until ruled |

The `researcher` is a helper agent invoked by the orchestrator. It drafts findings about external prior art: competing products, GitHub projects, articles, prior approaches, and possibly just a library dependency that removes the need to build. Findings include the case where existing solutions already cover the pitch — including a mere library dependency — reported plainly rather than manufactured into novelty. The project's own documents and history are naturally in its context and need no special handling. It returns a draft; it never writes a log file itself, never talks to the user directly, and never decides anything.

When the researcher finds no novelty, the orchestrator surfaces that finding to the user and opens the fail-fast discussion before the pitch proceeds into drafting: existing work already covers this, so spending time developing it may not be warranted. Drafting does not begin until the user answers. The agent raises the decision; the user makes it — a finding never binds an agent by itself, and the researcher does not veto the pitch. That finding is drafted and shown for agreement like any other entry, so the agreement beat governs its write.

Findings land in two incrementally filled files in a `logs/` folder:

| File | What it holds | Character |
|---|---|---|
| `logs/learnings.md` | Generic learnings about the field: computational constraints, user-demand constraints, things that change a hypothesis | Descriptive record of the world; newer information supersedes earlier entries |
| `logs/competition.md` | Competitors and prior solutions found outside the project | Descriptive record of the world; newer information supersedes earlier entries |

Each agreed entry states what was found, when, and from where. It is a record, not a decision, and it does not bind an agent by itself. The boundary and the crossing procedure are governed by [Document Intention](../approaches/document-intention.md): its two tests assign a sentence to an approach or a log, and a finding that suggests changing an approach does not change one on its own. The log keeps the finding and may add a one-way pointer to the approach theme; the approach never points back to the log.

The write discipline is an agreement beat scoped to research-log entries. The researcher drafts the entry, the orchestrator shows the draft to the user, and the orchestrator asks *"do you agree?"* before the entry lands. Agreement writes one entry; disagreement leaves no file change. This is a confirmed scoped exception to [Questions Worth Asking](../approaches/questions-worth-asking.md), whose principle that a finding is not a decision stays intact and whose file is not edited by this spec. No other document write acquires a confirmation gate here.

```mermaid
flowchart TD
    I["New idea at intake"] --> T{"Trigger fires?"}
    T -->|"no"| P["Proceed with the existing workflow"]
    T -->|"yes"| R["researcher drafts findings"]
    R --> D["Orchestrator shows draft<br/>and asks 'do you agree?'"]
    D -->|"no"| P
    D -->|"yes"| L["Append entry to logs/learnings.md<br/>or logs/competition.md"]
    L --> N{"Existing solutions already cover the pitch?"}
    N -->|"yes"| F["Orchestrator states this plainly and asks<br/>whether to proceed; user decides"]
    F -->|"continue"| C
    F -->|"stop"| S["Pitch stops before drafting"]
    N -->|"no"| C
    C{"Finding suggests an approach change?"}
    C -->|"no"| P
    C -->|"yes"| X["Surface conflict with provisions and a<br/>proposed resolution; user decides; route<br/>to approach or spec subagent"]
    X --> P
```

When a finding does suggest an approach change, the orchestrator surfaces the conflicting provision, a proposed resolution — update, supersede, merge, or deviate-with-sign-off — and the question to the user. Only the user decides. On confirmation the `approach` subagent performs the theme change; a feature-scoped consequence routes to the `spec` subagent. The finding stays in its log entry with its provenance and any one-way pointer. A research finding alone never edits `approaches/**`, a spec, or a roadmap.

The project event log remains separate and deferred. It shares the descriptive log character and declares the project's own history; these two files declare the world. This spec neither extends nor modifies [Project Event Log](event_log/EL01_project_event_log.md), and it writes no event entries.

Variant stance: this cycle delivers the capability in `opencode_agentic/`, where the researcher can fetch external material. The pi tree is deferred entirely — no researcher prompt, no permission row, and no intake wiring — and its lack of web-fetch capability (`roadmaps/RM03_runtime_harnesses.md:61`) is recorded as a **declared gap**, not manufactured into parity. A user on pi is not given a degraded substitute presented as the capability. The user's ruling is to proceed without blocking on pi.

This is one functional spec. Its demonstrable claim is that findings exist because research ran and was agreed; it is not split merely to fit a size bucket.

## Observable surface

On a new spec pitch, a roadmap pitch, or a vision change, the user sees a researcher's draft of external findings before the pitch proceeds into document drafting.

On a pitch where existing solutions already cover the idea, the user sees that stated plainly and is asked whether to proceed; drafting does not start before that answer. The finding is still drafted and shown for agreement before any log entry lands. This is a discussion the orchestrator opens, not a veto by the agent.

Each draft is shown to the user with the question *"do you agree?"*. An entry appears in `logs/learnings.md` or `logs/competition.md` only after agreement, and a declined draft produces no file change.

An agreed entry states what was found, when, and from where, so a later reader can judge it and supersede it with newer information.

A finding that points at an approach change is surfaced as a conflict carrying the competing provision, a proposed resolution, and a question. The user's answer decides whether the approach changes; the finding remains in the log with a one-way pointer to the theme when relevant.

A user who asks for research directly is served without any adoption offer or preference flag.

Where external retrieval is unavailable, the user is told plainly that the run's findings are limited to material available locally rather than receiving a silent substitute.

## Open questions

1. **Unknown-cause bugs and scope-changing fixes.** The confirmed trigger excludes only the bug with a known cause and a local fix. Whether a bug of unknown cause, or a fix that changes scope, calls research is not ruled; it stays outside this spec's surface until the user rules.
2. **Vocabulary capture.** The role name `researcher` and the two log names need rows in [VOCABULARY.md](../VOCABULARY.md); rows accrue only through user-confirmed capture. The row wording is to be put to the user.
3. **Entry provenance.** "From where" is required as a field; the exact entry delimiter is left to the implementation planner.

## Related specs

### Depends upon (if applicable)

None. The role and log convention can be specified and built without waiting on an unimplemented spec.

### Enables (if applicable)

None yet. Findings may later feed an approach change or a spec amendment, but no downstream work is blocked on this spec.

### Extends (if applicable)

None. [Approaches Directory](approaches/AP01_approaches_directory.md) is implemented and frozen; this spec uses its conflict-output shape and its `approach` subagent without changing either. [Discovery Moments](discovery_moments/DM01_discovery_moments.md) is implemented and frozen; this spec adds no fourth flag and no fifth moment.

### Supersedes (if applicable)

None.

### Constrains / constrained by (if applicable)

- [Document Intention](../approaches/document-intention.md) — governing horizontal theme: approaches declare development intention, logs declare realities, and a finding never binds an agent by itself. Referenced, not duplicated.
- [Questions Worth Asking](../approaches/questions-worth-asking.md) — its record-versus-decision distinction holds; the agreement beat is a scoped exception whose file is untouched.
- [Runtime Idiom Parity](../approaches/runtime-idiom-parity.md) — governs the declared-gap stance for pi and the ban on manufacturing a runtime feature.
- [Opt-In Skills](../approaches/opt-in-skills.md) — research fires at a natural moment on the agent's initiative, so its shared body belongs in prompts, not in a demand-gated skill.
- [Delegation and escalation](../approaches/escalation-and-delegation.md) — governs the context and means given to the researcher and the shape of its handoff to the orchestrator.
- [Project Event Log](event_log/EL01_project_event_log.md) — separate and deferred; same log character, different domain. Not extended or modified.
- [Roadmap: runtime harnesses](../roadmaps/RM03_runtime_harnesses.md) — source of the recorded pi web-access gap; no roadmap membership for this spec.
- [Spec Directory Organization](spec_organization/SO01_spec_directory_organization.md) — supplies the `UC` prefix while the vision is unsettled.

## Technical details

- **Code and location.** Code `UC01`, filename `UC01_research_at_idea_intake.md`, flat in `specs/`; no category directory and no registry file while `VISION.md` remains a preliminary draft. No roadmap membership; like Discovery Moments, this capability ships through the workflow rather than needing a roadmap.
- **Log storage.** `logs/` at the managed-project root, with `logs/learnings.md` and `logs/competition.md` created lazily on the first agreed entry and never seeded with template content. One entry per agreed finding; the entry carries the finding, when it was found, and its source. Exact delimiter and field spelling are the implementation planner's pin; the hard constraint is readability and grep-ability by date and source. No changelog inside a log — git owns document history, and a finding's "when" is provenance, not a revision record.
- **Role surface.** New `researcher` helper prompt in `opencode_agentic/researcher.md`, with least-privilege permissions: read, glob, grep, and external fetch; **no write or edit grant at all** — the orchestrator performs the agreed append; no commit path. The prompt frontmatter grants the fetch tools. The pi tree is deferred this cycle: no `pi/prompts/researcher.md` and no `PERSONAS` row in `pi/extensions/persona-permissions.ts`.
- **Orchestrator wiring.** `opencode_agentic/orchestrator.md` gains the research step at intake — the new-spec workflow, the roadmap workflow, and the vision-change moment — and the agreement relay, phrased as a directive consistent with the existing workflow. The trigger table is stated explicitly. The existing inward overlap check stays intact; this step is additional to it. The `pi/prompts/orchestrator.md` tree is untouched this cycle.
- **Agreement relay.** The researcher returns a structured draft through the orchestrator; the orchestrator relays the draft and the question *"do you agree?"* under [Layered voice](communication/CM01_layered_orchestrator_voice.md), passes the answer back on the next invocation, and the write happens only after agreement. The scoped exception to Questions Worth Asking applies to this entry write alone; that theme's file is untouched.
- **Deployment and governance surfaces.** `deployAgentSystem.sh` gains the new prompt file in its default install map; the pi install map is untouched this cycle, and the transitory V2 track copies the V1 role set as a seed and is not a parity obligation. `VISION.md`'s separation-of-roles role list gains `researcher`; the list is closed today, so adding a role is a described-system change owned by this spec, not an incidental prompt edit. `VOCABULARY.md` gains `researcher`, `learnings log`, and `competition log` rows only through the orchestrator's user-confirmed capture path. [Prompt Single Source of Truth](code_quality/CQ04_prompt_single_source_of_truth.md) absorbs these hand-rolled prompt deltas unchanged when it lands.
- **Quality surface.** Shipped-prompt changes are subject to this project's existing test and quality-assurance gates before being presented as done; the mechanism is not restated here.
- **Hands-off to the governing theme.** The two tests for sentence kind, the finding-to-approach crossing procedure, the one-way pointer rule, and the completed-versus-non-completed vertical split all live in [Document Intention](../approaches/document-intention.md). This spec never restates them as its own principles.
