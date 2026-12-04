---
code: EL01
size: big
maturity: 9
modified_date: 2026-12-04
approaches: [spec-semantics]
---

# Project event log

## Introduction

A development project's real memory is not the chat that produced it. Version control records what changed; the documents record what is meant now. But a whole class of material falls between them: why an alternative was rejected, why an approach was deliberately deviated from, what an incident or a QA pass actually showed, in what order the consequential choices were made. None of that belongs in a commit message, and none of it survives in a document that states only current intent. When the context window closes, that material evaporates — and every later reader either re-derives the reasons or loses them.

[VISION.md](../../VISION.md) names this gap as a tentative horizon: a **project event log** for what slips between documents and git — rejected alternatives, signed-off deviations from approaches, incident/QA narratives, decision chronology — governed by the rule *events, not state*: the log must never become a changelog-in-disguise. This spec is that horizon's home, elaborated (user decision 2026-09-22, option A) as **journal-only**: the permanent, user-confirmed event journal. An earlier draft also carried a coherence-facing queue of auto-written change events consumed by scans; that queue is cut from this spec's scope entirely and parked as a coherence-internal someday-maybe inside Staleness detection (DC04). One spec remains — the split question is dissolved — and chokepoint auto-write ownership is out of scope entirely. The write path borrows its hard rule from Approaches Directory (AP01): nothing is ever written without explicit user confirmation, made structural here as a two-part gate (confirmed **and** non-derivable). The optional layer is gated by Discovery Moments (DM01)'s flag-and-moment governance. The stub is hosted by the [document coherence roadmap](../../roadmaps/RM02_document_coherence.md) but deliberately scoped beyond it, and deferred by design: the roadmap functions without it. The [Spec Semantics](../../approaches/spec-semantics.md) theme governs how this spec itself is shaped.

## Current state

Git and the current document state are the project's only durable memory. Git records what changed and documents record current intent, but the reasons, rejections, deviations, and narratives that accompanied the changes live nowhere at all: they evaporate with each context window. There is no events layer, no entry format for such records, and no write path — nothing in the system ever writes an event today, and no coherence machinery produces event-like notes either (Relation Graph (DC01) and Staleness detection (DC04) are unimplemented stubs; nothing exists at any commit chokepoint). A user who wants such a record keeps personal notes offline, which the system neither knows about nor can query.

## Target state

The target state is one optional, permanent, grep-able journal with a strict write gate, gated itself by flag-and-moment governance, and shipped with its query commands.

- **Journal, permanent.** An optional events layer holds the project's confirmed event journal. Entries are permanent: no garbage collection, ever. Bloat control is write discipline, not a retention policy — if the gate holds, the journal cannot bloat by construction.
- **Write discipline: user-confirmed AND non-derivable.** An entry is written only when both conditions hold. *User-confirmed*: the user has explicitly confirmed this exact entry — AP01's capture hard rule made structural. *Non-derivable*: anything re-derivable from git or from current document state is by definition not an event. Illustrative: a rejected alternative with its rationale counts; a signed-off deviation naming the approach it departs from counts; an incident or QA narrative counts; a decision with its chronology counts. By contrast "spec X was implemented at commit Y" does not count (git owns it), and "document Z now says W" does not count (current state owns it).
- **Entry format.** One entry per event. A flat structured header carries exactly four binding fields — the date, the document the event acts on (the actor-document), the kind, and the references — followed by a one-line summary as the entry body. No further fields, by parsimony. Four kinds only: decision, deviation, rejection, and QA narrative. The queue-era `change` kind is gone with the queue.
- **Quarterly time-shards.** Entries live in one file per calendar quarter; a quarter's file materializes lazily when its first entry is written. Shards keep every file small and make date-range queries a filename question first.
- **Per-entry confirmation UX.** Each proposed event is confirmed on its own. Batch-confirm does not exist anywhere: AP01's hard rule structurally forbids it, because each write is its own explicit user confirmation.
- **Optional-layer governance (extends Discovery Moments (DM01)).** The events layer follows DM01's flag-and-moment model: a new durable never-ask opt-out flag for the events kind plus one discovery moment in the spec-wrap-up family (step-14 style); folders are inert storage; adoption is user-initiated or offered only at the firing moment; materialization is lazy and never seeded; flags are pure permission, never a duty; and user initiation is always served regardless of flag or recency. **This extends DM01's currently closed set of three flags to a fourth** — flagged here for the user, to be surfaced at wrap-up.
- **Tooling stance: event-query command sheets.** We define the format, we ship the commands. The deliverable includes exact, verbatim-runnable query recipes for finding events by kind, by actor-document, by reference, and by date range across shards. No materialized index, ever — every query derives at read time over the shards.
- **No queue, no auto-write.** Nothing writes events automatically. There is no queue-append duty anywhere, no consumption model, and no chokepoint ownership: the versionner and the coherence machinery are untouched by this spec.

```mermaid
flowchart TD
    P["Candidate event noticed in conversation"] --> C["Per-entry user confirmation"]
    C -->|"not confirmed"| X["Nothing written"]
    C -->|"confirmed"| D{"Non-derivable?<br/>not in git, not in current docs"}
    D -->|"derivable"| X
    D -->|"non-derivable"| W["One entry appended to the<br/>current quarterly shard"]
```

## Observable surface

What the user sees, in a managed project that adopts the layer:

- At a spec wrap-up (or on the user's own initiation), one salient Yes/No/Never offer for the events layer may appear, in plain words with the decision bolded; silence otherwise. Answering Never writes the durable opt-out and no offer ever returns — yet a direct user request is still served. Answering Yes (or initiating directly) materializes the events folder lazily, created empty and never seeded with template content.
- When the user confirms an event, exactly one entry appears in the current quarter's shard: a four-field header line (date, actor-document, kind, references) plus a one-line summary. Nothing appears without that confirmation, and no batch-confirm is ever offered — two proposed events take two confirmations.
- A derivable candidate never becomes an entry, even when proposed: "spec X was implemented at commit Y" is refused as not-an-event because git already holds it; likewise anything restating current document state.
- The shipped command sheets, run verbatim, return the right entries: filtering by kind, by actor-document, by reference, and by date range across shards each answer correctly against the entries actually written.
- The absences are part of the surface: no queue, no `change` entries, no auto-written events at any commit or coherence chokepoint, no index or manifest file anywhere, no garbage collection, and no prompt step that conditions anything on the events folder being on disk. **(superseded by SO09 — retained as this feature's boundary; non-occurrence is no longer part of the observable surface)**

## QA

The exercise enabling good user judgement runs on a real managed-project fixture built as real as possible: a small project with real specs, at least one approach theme on disk, genuine git history, and a live conversation in which decisions actually get made. Real files, real commits, and the shipped prompt behaviour are the material; void-function mocks are insufficient.

The exercise walks these beats:

1. **Adoption.** At a spec wrap-up the events discovery moment fires (or the user initiates directly) and a Yes/No/Never block appears once under the layered voice. Yes → the events folder materializes empty, never seeded. Never → the durable flag is written and no offer returns; a direct user request after Never is still served.
2. **Confirmed non-derivable writes.** The user confirms three separate events — a rejection (alternative A versus B, with its rationale), a signed-off deviation (naming the approach theme it departs from), and a QA narrative from a real failing-then-passing run. Each takes its own confirmation; no batch is offered. Each lands as one entry with the four-field header and one-line summary in the current quarter's shard.
3. **Write-discipline refusals.** Two candidates fail the gate: one is merely proposed and never confirmed → nothing is written; one is confirmed but derivable ("spec X was implemented at commit Y", already in git) → still no entry, because the gate is *and*, not *or*. A derivable entry appearing anywhere is a defect the judge looks for.
4. **Command sheets.** The exercise runs the shipped recipes verbatim: by kind returns exactly the rejection and QA entries and nothing else; by actor-document returns only entries whose actor-document matches; by reference returns only entries referencing the named spec or approach theme; by date range spanning two quarters (the fixture carries confirmed entries in two shards) returns exactly the cross-shard subset with no leakage. The judge reads the outputs against the entries actually written.
5. **Absences.** Repository inspection confirms: no queue, no change-kind entries, no auto-written events anywhere, no index or manifest files, no garbage collection, and no prompt condition on the events folder's presence.

The human judge rules on the whole surface — entries correct, discipline enforced on both gate halves, queries exact, gating and confirmation respected. Because the implementation touches shipped prompts (the new flag, the discovery moment, and the write-discipline/confirmation directives), Frozen-Fixture QA (CQ05) gates those changes: automation prepares the verdict, the user approves it, and a failing exercise is fixed rather than committed over.

## Open questions

None — resolved at elaboration (2026-09-22).

## Related specs

Edges below are prose links; structured frontmatter edge fields arrive when Relation Graph (DC01) lands.

### Depends upon (if applicable)
None. The journal can be specified, built, and used without waiting on any unimplemented spec: entries reference documents by prose path or code today, and nothing here participates in the relation graph.

### Enables (if applicable)
None. The queue-era enables-edge (pending-event consumption replacing stamp-based triggers) left with the cut queue; coherence's someday-maybe — whether the chokepoint note could grow into pending-event consumption — lives inside DC04 as a coherence-internal note, not as an edge from this spec.

### Extends (if applicable)
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) — Approaches Directory (AP01): its capture hard rule (nothing written without explicit user confirmation) becomes this journal's structural write discipline, joined by the non-derivable filter.
- [DM01_discovery_moments](../discovery_moments/DM01_discovery_moments.md) — Discovery Moments (DM01): its flag-and-moment governance gates the optional events layer — one new durable never-ask flag plus one discovery moment, folders inert, lazy materialization, never seeded, flags pure permission — extending DM01's currently closed set of three flags to a fourth (surfaced to the user).

### Supersedes (if applicable)
None. Staleness detection (DC04)'s stamps remain the staleness mechanism; this spec supersedes nothing.

### Superseded by (if applicable)

- [SO09_qa_scope_and_dead_reference_purge](../spec_organization/SO09_qa_scope_and_dead_reference_purge.md) — supersedes only this spec's non-occurrence wording, now retained as a feature boundary; the described system is unchanged.

### Constrains / constrained by (if applicable)
- [NS01_non_interactive_sessions](../non_interactive_sessions/NS01_non_interactive_sessions.md) — Non-interactive Sessions (NS01): its session notes are run state, not event-log shards — session-scoped, machine-maintained, deletable at accept — while an entry here is user-confirmed and non-derivable. The journal's QA kind may consume judgment narratives only on the user's confirmation; NS01 already carries its side of this relation.
- [VS01_versionner_commit_contract](../versioning/VS01_versionner_commit_contract.md) — Versionner commit contract (VS01) is implemented and frozen. Its forward-reference to an EL01 queue-append coexisting at the commit chokepoint is **historically moot** once the queue was cut (user decision 2026-09-22): no queue-append exists to coexist with. VS01 stays untouched per the frozen-document rule; this note records the mootness for future readers.
- Constrained by the [Spec Semantics](../../approaches/spec-semantics.md) theme (declared in frontmatter) — functional spec: observable surface plus a real-complexity exercise, judged by the user; no size-based split (the one-spec decision dissolves the split question).

## Technical details

Anchors for the implementation planner. Concrete paths, symbols, and schema live here; the behavioural sections above speak notionally.

- **Storage layout.** Optional layer root `events/`; quarterly shards named `events/YYYY-Qn.md` (binding example: `events/2026-Q3.md`, RM02's example), one file per calendar quarter, created lazily when a quarter's first entry is written. The folder and files are never seeded with template content.
- **Entry grammar.** One entry per event: a flat structured header line carrying exactly four binding fields — `date` (ISO calendar date), `actor-doc` (path or code of the document the event acts on), `kind` (one of `decision`, `deviation`, `rejection`, `qa` — the queue-era `change` kind does not exist), `refs` (comma-separated prose references: spec codes, file paths, approach theme names) — followed by one line of summary body. No further fields (parsimony, decided 2026-09-22). Exact delimiter and bracket syntax is the planner's pin; the hard constraint is grep-ability: every field must be matchable by a literal-token grep, since the command sheets depend on it.
- **Write-discipline gate.** Gate = user-confirmed AND non-derivable. Derivable means re-derivable from `git log`/`git show` or from current document state — such an item is by definition not an event, even if the user confirms it (the gate is *and*, not *or*). Counts: rejected alternative with rationale; signed-off deviation naming the approach theme; incident/QA narrative; decision-chronology entry. Does not count: implementation records (git owns them), restatements of current document content, roadmap past-date records already on disk, and NS01 session notes (run state, deleted at accept).
- **Confirmation UX.** Per-entry only; no batch-confirm path exists in any prompt wording. The proposal/confirmation relay follows the established orchestrator-mediated pattern (subagent returns the proposed entry, orchestrator relays, user confirms, then the write happens).
- **Flag and moment (the DM01 extension).** New durable token `never-ask-events`, stored with exactly DM01's Never mechanics (append lazily to `AGENTS.local.md` at the managed-project root on first Never; `.gitignore` gains the file on first Never-creation; the one-line `AGENTS.md` link if that file is present). One discovery moment in the spec-wrap-up step-14 family, rendered as DM01's Yes/No/Never block under Layered voice, with DM01's recency and first-vs-next rules unchanged. **Extends DM01's closed set of three flags (`never-ask-roadmaps`, `never-ask-approaches`, `never-ask-project-plan`) to four** — DM01 itself is implemented and stays frozen; the fourth flag and its moment ship as EL01's surface, exactly the way Non-interactive Sessions (NS01) added run-mode suppression without editing DM01. This extension is decided in this spec but flagged for the orchestrator to surface to the user at wrap-up. Folders stay inert: no prompt step conditions anything on `events/` presence; materialization is lazy and never seeded; the flag is pure permission, never a duty; user initiation is always served.
- **Command-sheet deliverable.** Event-query command sheets: exact grep recipes agents run verbatim — (i) by kind, (ii) by actor-doc, (iii) by ref, (iv) by date range across shards (shard-filename selection plus in-file date match). Representative shapes, to be pinned with the entry grammar: `grep -n` on a kind token over `events/*.md`; `grep -l` on an actor-doc token for filenames-only reverse lookup; a ref-token grep; a two-shard glob plus date filter for ranges. No materialized index, ever (derive at query time — the same hard constraint DC01 states for edges). The vehicle (a section of this spec's shipped documentation, a standalone shipped file, or a skill) is the planner's call; if it ships as a skill, the Opt-In Skills and Skills Location themes govern placement.
- **Prompt surface.** The discovery-moment offer wording, the write-discipline/confirmation directives, and the never-flag mechanics land in the orchestrator prompts of the variants that carry DM01's moments (per DM01's moment-to-prompt mapping, including the `opencode/` embedded-twin subsection where applicable). Frozen-Fixture QA (CQ05) gates the shipped-prompt changes; Prompt Single Source of Truth (CQ04) absorbs the hand-rolled deltas unchanged when it lands.
- **No coherence integration, by decision.** No queue, no `change` kind, no chokepoint append duty, no stamp interplay: DC04's stamps remain the staleness mechanism, and DC04's parked someday-maybe (pending-event consumption) must not be re-coupled to this spec when either is planned. VS01's chokepoint duties are untouched.
- **Refs are prose, not edges.** References are prose paths, spec codes, and theme names usable today; events do not join Relation Graph (DC01)'s typed-edge graph, and this spec carries no dependency on DC01 landing. Related-spec prose links become structured frontmatter edge fields when DC01 lands, per the standing stub convention.
- **Category and roadmap.** Category `EL` = event log, directory `specs/event_log/`, per Spec Directory Organization (SO01)'s table. Hosted by RM02 (document coherence) but deliberately scoped beyond it and deferred by design — the roadmap functions without this spec.
