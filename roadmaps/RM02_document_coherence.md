---
modified_date: 2026-09-16
approaches: [skills-location, planning-document-layers, runtime-idiom-parity]
---

# Roadmap: document coherence

**Origin:** supersedes the original DC01 stub ("Document coherence protocol", user pitch of 2026-08-22). The old stub file was deleted 2026-09-04 by user decision — git holds its record, no in-file lineage. Its directive core migrates to DC02; the graph, detection, bounding and event-log ambitions elaborate here.

## Long-term ambition

VISION principle 3 promises that "a change in one document should trigger a coherence check against the documents it relates to … resolving each tension by changing one side or the other." Today that promise is unfunded: after any managed-document change, an agent either re-reads wide swathes of `specs/`, `roadmaps/`, `approaches/` and `VISION.md` — burning thinking-cost and input tokens on every check — or skips the check and lets drift accumulate. The old DC01 stub named the duty but stayed silent on its *economics*; the economics are the product.

Coherence is a graph problem with four cost drivers, and this roadmap's goal is an economic protocol for each:

- **(A) Discovery** — knowing which documents are related without corpus-wide scans → a typed, greppable relation graph declared in frontmatter (DC01).
- **(B) Comparison** — knowing what to read in each related document without full-document re-reads → section contracts binding relations to sections, not whole files (DC05).
- **(C) Trigger** — knowing when a check is owed, without sweeps → a directive trigger model (DC02), one-line staleness stamps (DC04), and — deferred — consumption of change events from the project event queue (EL01).
- **(D) Propagation** — bounding the cascade → one-hop + user-gate bounding, directional cascade rules, frozen-document cuts (DC02).

The capstone is a **coherence subagent** (DC03): a read-only detector that runs each scan in a disposable context window and returns a compact verdict, so the orchestrator's context never pays for the corpus. Beyond coherence, the same event machinery seeds a **general project-memory utility** — the event log (EL01, stub hosted here, deliberately scoped beyond coherence) — capturing what slips between documents and git: rejected alternatives, signed-off deviations, incident/QA narratives, decision chronology.

Success looks like: a spec edit leads to a single grep over declared edges, a two-paragraph comparison, a one-line staleness verdict, and a conflict report the user dispatches in seconds — never a corpus re-read.

## Assumptions & constraints

- **Firmness cap — advisory automation (user-ratified 2026-09-04).** The machinery computes candidate lists and verdicts; every resolution remains an agent/user decision; the user can always wave a conflict through. **No blocking hooks, no hard workflow gates, no sweeps, no CI-style checks.** The gate is the user, not the machinery. This restates VISION principle 3 as amended 2026-09-04: "These checks are obligations on agents, never mechanical gates: advisory machinery (greppable conventions, stamps, read-only detectors) may make a check cheap, but never discharge it — resolution always belongs to the user." Consistent with the working rule *Directives over gates*.
- **Tooling stance.**
  (a) **Shipped code is a deliberate economy choice, not a prohibition.** Every artefact this repo ships into a managed project is surface it must own and maintain across languages (this repo alone carries bash + TypeScript + Python), so shipping is warranted only where the runtime and its plugins cannot serve — the bottom rung of VISION's *Capability sourcing* ladder (runtime provision → maintained plugin → shipped code). The earlier blanket "code shipped into managed projects: FORBIDDEN" predates that ladder and already overshot: DC03 ships a coherence-scan skill, and that skill is a legitimate bottom-rung provisioning, not an exception.
  (b) **Derive at query time; materialize only what regeneration cannot reach.** The mechanism is conventions shaped so grep answers the edge questions — flat greppable frontmatter relation lists, forward edges declared in-file, reverse lookup via `grep -l` returning filenames only. Standing rule: **"derive at query time, never materialize what you can regenerate"** — a materialized index is itself a coherence liability. The **only** materialized datum permitted is the per-document `modified_date` stamp, which turns staleness into a one-line comparison. Corollary: every spec that defines a document format MUST SHIP the exact query recipes (forward-edge read, reverse-edge `grep -l`, stamp comparison) for agents to run verbatim — we define the format, we owe the commands.
  (c) Repo-internal maintenance scripts are ordinary bottom-rung applications of the sourcing ladder (the CQ04 generation tool is the instance): optional dogfooding, never deployed to managed projects.
- **Variant parity.** New capability in every variant, each in its runtime's native idiom — parity measured at the method level over the two orchestrator-bearing variants, per the amended VISION rule and [runtime-idiom-parity](../approaches/runtime-idiom-parity.md); DC03 costs a new prompt ×2 + orchestrator wiring ×2; CQ04, if landed first, largely absorbs this tax. A cost, never an exemption.
- **Parsimony vs. AP01.** AP01's consult-and-comply, conflict-surfacing and capture hard rule are *referenced*, never redescribed (VISION principle 4). DC generalizes them from the approaches layer to all managed document kinds.
- **Use what you need (principle 7) + DM01 governance.** Coherence machinery is naturally inert without adopted layers; invocation follows user-initiated document changes, so it is not an agent-initiated proposal. Any future optional layer (an `events/` folder) adopts DM01's pattern: flag-and-moment permission (flags are pure permission, never a directory gate), lazy materialization, never seeded.
- **Queue/journal duality (roadmap-level constraint for EL01).** Two objects with different lifetimes: the **queue** is coherence-facing, short-lived, consumption *is* compaction (change events record touched edges/sections; scans consume pending events and update stamps; consumed events become garbage; the `modified_date` stamp is its degenerate one-line form). The **journal** is permanent memory; bloat control is write discipline inherited from AP01's hard rule: only user-confirmed, **non-derivable** items are ever written — anything re-derivable from git or current document state is by definition not an event. Operationalizes VISION's "events, not state / no changelog-in-disguise". Detailed format is spec-level.
- **Frozen documents: content vs metadata (user decision 2026-09-04).** The frozen-cut protects an implemented spec's CONTENT (no retrofitting, no re-implementation); frontmatter/indexing metadata on implemented docs may be updated (e.g. DC01's migration adding edge fields) without any exception ceremony.
- **Solo maintainer; no CI; git is the sole history mechanism** (no changelog — one Origin line). No hard deadline; planning is observability, never commitment (VISION principle 6).
- **Terminology.** Versionner step 4 "Detect commit coherence" (commit-message ↔ staged-files atomicity) is unrelated to document coherence; DC04's addition must phrase distinctly.
- **Approaches.** [skills-location](../approaches/skills-location.md) constrains DC03: the coherence-scan skill lives in `skills/`, deploys to the cross-harness `.agents/skills` location, never runtime-private. [runtime-idiom-parity](../approaches/runtime-idiom-parity.md) governs the variant-parity constraint above and DC03's rollout: method-level parity over the two orchestrator-bearing variants, each in its native idiom, with shipped code as the sourcing ladder's bottom rung. [atomic-state-changes](../approaches/atomic-state-changes.md) governs state-mutating operations outside the working tree — this roadmap deploys none, so it is not declared. [planning-document-layers](../approaches/planning-document-layers.md) governs this roadmap's own form: no planning numbers; the sequencing below is calendarized in the project plan, not here.

## The four cost drivers, mapped

| Driver | Problem | Answer | Spec |
|---|---|---|---|
| (A) Discovery | Which docs relate? Corpus-wide scans | Typed edge frontmatter, grep-queryable; forward declared, reverse by `grep -l` | DC01 |
| (B) Comparison | What to read in each related doc? Full re-reads | Relations bind sections, not documents; check reads two paragraphs, not two files | DC05 |
| (C) Trigger | When is a check owed? Sweeps | Write-time duty + lazy read-time duty (DC02); one-line stamp comparison + commit-time edge match (DC04); pending-event consumption (EL01, deferred) | DC02/DC04/EL01 |
| (D) Propagation | How far does the cascade go? Unbounded re-checks | One-hop + user-gate; up→down propagates as edits, down→up only as surfaced questions; frozen docs cut propagation (content only; metadata exempt) | DC02 |

## Planned specs

The five specs below were created as stubs (category `DC` = document coherence) alongside this roadmap; the event-log stub (category `EL`) is hosted here but scoped beyond coherence. DC01's code slot carries a *new* scope by the user's decision of 2026-09-04 (old stub deleted outright; git holds its history; its directive core migrates to DC02).

| Code | Spec | Driver | Scope (one line) | Status |
|---|---|---|---|---|
| [DC01](../specs/document_coherence/DC01_relation_graph.md) | Relation graph | A | Typed edge frontmatter (depends/enables/extends/relates); forward declaration + grep reverse; no materialized indexes; ships query recipes | stub |
| [DC02](../specs/document_coherence/DC02_coherence_duties_and_bounding.md) | Coherence duties & bounding | C, D | The directive protocol: trigger model, frozen-doc cuts (content vs metadata), directional cascade, one-hop + user-gate bounding | stub |
| [DC03](../specs/document_coherence/DC03_coherence_subagent.md) | Coherence subagent | A–D | Read-only detector subagent, orchestrator-invoked post-change; verdict/conflict-report output; coherence-scan skill carrying canonical commands; two-variant rollout | stub |
| [DC04](../specs/document_coherence/DC04_staleness_detection.md) | Staleness detection | C | `modified_date` stamps, commit-time edge match at the versionner chokepoint, lazy read-time checks | stub |
| [DC05](../specs/document_coherence/DC05_section_contracts.md) | Section contracts | B | Relations bind sections not whole documents ("spec Target state ↔ roadmap table row") | stub |
| [EL01](../specs/event_log/EL01_project_event_log.md) | Project event log | C (+memory) | General project-memory utility; queue/journal duality per constraints above | stub, deferred |

## Dependency flow

```mermaid
flowchart LR
    DC01["DC01 Relation graph"] --> DC02["DC02 Duties & bounding"]
    DC01 --> DC04["DC04 Staleness stamps"]
    DC02 --> DC03["DC03 Coherence subagent"]
    DC04 --> DC03
    DC03 --> DC05["DC05 Section contracts"]
    CQ04["CQ04 Prompt single-source (RM01, external)"] -.mitigates cross-variant rollout tax.-> DC03
    EL01["EL01 Event log (stub, deferred)"] -.replaces stamp-only trigger.-> DC04
```

DC01 is foundational — every driver needs edges before anything can traverse them. DC02 defines the protocol the detector enforces; DC03 is its execution home. DC04 needs only DC01. DC05 refines the comparison cost of a protocol that already works — last by design.

## Selected scenario — graph, protocol, then machinery

| Scenario | Sequence | Benefits | Costs / risks |
|---|---|---|---|
| **A. Graph, protocol, then machinery** (selected) | DC01 → DC02 → DC04 → DC03 (after CQ04) → DC05; EL01 stays stub | Economic core lands first as cheap conventions; subagent lands on single-sourced prompts; each step independently useful | Full payoff arrives only late in the sequence; DC01/DC02/DC04 prompt/template edits pre-CQ04 pay the cross-variant rollout tax |
| B. Minimum viable coherence | DC01 → DC02 (→ DC04) only | Cheapest; duties + edges already kill most corpus re-reads | Detector burns orchestrator context (no isolation); staleness manual; no section bounding |
| C. Detection-first | DC03 first, corpus-wide grep fallback | Subagent sooner | Pre-graph scans are exactly the cost the roadmap exists to remove; verdicts lack a protocol; rejected |

**Rationale for A:** the graph is the predicate of all four drivers; the protocol is what the detector is *for*. DC04 rides after DC02 because it is small, rides on existing stamps, and gives DC03's verdict sheet its cheapest row. DC03 is gated on CQ04's verify stage — heaviest prompt-surface item, cheaper to author once prompts are single-sourced. DC05 last: section contracts presuppose a working detector. Scenario B is the named off-ramp if available time/energy runs out mid-roadmap — conventions are durable and the protocol readable as prose.

This roadmap's sequencing is calendarized — best-effort projections, observability only (VISION principle 6) — in [PROJECT_PLAN.md](../PROJECT_PLAN.md), per the [planning-document-layers](../approaches/planning-document-layers.md) principle: a roadmap carries no planning numbers. EL01 stays out of the sequence: a stub parked here until its own elaboration is pitched.

## Spec-by-spec assessment

### DC01 — Relation graph — driver A
- **Value:** foundational. Converts discovery from O(corpus) to one grep.
- **Design nucleus:** typed edges (`depends_on`, `enables`, `extends`, `relates`, `supersedes`) as flat frontmatter lists alongside `code`/`modified_date`/`approaches:`; forward edges declared in-file at write-time; reverse discovery via `grep -l` returning filenames only; hard constraint: frontmatter stays grep-queryable — no materialized index files, ever. The spec must ship the canonical query recipes (forward-edge read, reverse-edge grep, stamp comparison) as a command-sheet deliverable — we define the format, we ship the commands.
- **Approaches carve-out (user decision 2026-09-04):** approach documents stay non-declaring. Rationale is ECONOMY only: downstream docs already declare via `approaches:` and reverse lookup is one grep, so upstream declaration would be a redundant, drift-prone duplicate. (AP01's "could have fallen from the sky" rule protects approach-doc CONTENT and says nothing about metadata; it is not invoked here.)
- **Migration:** existing living docs get edge frontmatter; implemented docs' METADATA is in scope too (content-vs-metadata rule — no exception ceremony).
- **Risk:** low; edge neglect mitigated by DC02 write-time duty + DC03 dangling-edge detection.
- **Rollout surface:** convention + template changes in spec/roadmap/projectplanner prompts (cross-variant rollout tax).
- **Dependencies:** none. **Blocks:** DC02–DC05, EL01.

### DC02 — Coherence duties & bounding — drivers C, D
- **Value:** the protocol proper — elaborated target state of the superseded DC01 stub, its open questions folded in as decisions.
- **Design nucleus:** conflict-surface-not-silence and either-side resolution per VISION principle 3 (no restatement of AP01 mechanisms); trigger fires at write-time of the changed doc AND lazily at read-time of related docs; never sweeps; **directional cascade** — up→down propagates as proposed edits, down→up only as surfaced questions; **frozen documents cut propagation** — content never rewritten to satisfy a living doc; conflicts with frozen docs resolved by changing the living side or recording the tension; metadata/indexing exempt from the cut (content-vs-metadata rule); one-hop + user-gate bounding.
- **Risk:** medium — subtlest spec in the roadmap. Over-tight duties re-import re-read cost; under-tight permit drift. Worst failure mode is a noisy suggestion the user ignores, not a blocked workflow (advisory cap).
- **Rollout surface:** prose duties in prompts (the duplication DC03's single home removes).
- **Dependencies:** DC01.

### DC03 — Coherence subagent — execution home
- **Value:** (i) context isolation is the biggest token saving — scan burns in a disposable window, compact verdict back; (ii) single home for the protocol — one `coherence.md` instead of duties replicated across spec/roadmap/projectplanner/orchestrator ×2 variants. Role precedent: `approach` owns writes to one family; `coherence` owns reads across all families — deny-all writes, report-only, detector never resolver (resolution routes through owning agents).
- **Design nucleus:** invoked by orchestrator after managed-document changes (never self-initiating — mirrors MC01/DM01 anti-solicitation bounds); verdict = edge list + stale/conflicting/dangling entries + recommended owner per finding, in AP01's conflict-output form (provisions / proposed resolution / question to user); method = the canonical grep commands, formalized as a `coherence-scan` skill carrying DC01's command-sheet recipes for agents to run verbatim (skills-location: `skills/` → `.agents/skills`).
- **Cost:** new prompt ×2 + orchestrator wiring ×2 — cross-variant rollout tax, cheapest after CQ04. Medium-high prompt-bloat risk; spec must cap the prompt to protocol + output shape.
- **Dependencies:** DC01 + DC02; benefits from DC04's verdict row; sequenced after CQ04.

### DC04 — Staleness detection — driver C
- **Value:** turns "is this related doc older than the doc it relates to?" into a one-line `modified_date` comparison — the only materialized datum the tooling stance permits.
- **Design nucleus:** stamps on all managed docs (existing convention); commit-time chokepoint — versionner already holds the staged-path list; matching changed document paths against declared edges costs ~nothing and yields a candidate-check note; lazy read-time checks — an agent encountering a doc learns what it owes, not what it re-reads. Advisory: nothing blocks a commit.
- **Risk:** low. Stamp-vs-changelog line: `modified_date` is currency metadata, not history.
- **Rollout surface:** one versionner step + template conventions (cross-variant tax on versionner.md).
- **Dependencies:** DC01. **Feeds:** DC03's verdict sheet, EL01's queue design.

### DC05 — Section contracts — driver B
- **Value:** last big token win — a check reads two paragraphs, not two files. Relations bind sections: "spec `Target state` ↔ roadmap table row"; the edge names its endpoints.
- **Design nucleus:** section-anchor conventions on existing template shapes; scan's comparison step reads the named pair of sections, escalates to full files only on suspicion.
- **Rejected/deferred alternative:** claim-digests (two-tier compare) — a digest is a materialized derivative that goes stale exactly when its section changes (recursion problem); the stamp trick solves this for whole documents but not claims. May resurface if section reads stay too expensive.
- **Risk:** medium — over-specifying anchors invites silent breakage on renames; mitigated by DC03 dangling checks; DC05 lands last on a working detector.
- **Dependencies:** DC01–DC04.

### EL01 — Project event log (stub, deferred; hosted here, scoped beyond coherence)
- **Value:** VISION horizon given a home: general project-memory utility for what slips between documents and git (rejected alternatives, signed-off deviations, incident/QA narratives, decision chronology). For coherence: replaces stamp-based staleness with incremental invalidation (queue).
- **Design nucleus (roadmap-level, binding):** queue/journal duality per constraints above. Kinds: `change` (queue), `decision`, `deviation`, `rejection`, `qa` (journal). Grep-ability: one entry per event, flat structured header (date / actor-doc / kind / refs), sharded by time (e.g. `events/2026-Q3.md`).
- **Why a stub, why here:** elaboration needs a real capture pain to bite on; the roadmap functions without it.
- **Dependencies:** DC01 (events reference edges); DC04 (stamp is the degenerate queue EL01 generalizes).

## Relationship to existing specs and roadmaps

- **[AP01](../specs/approaches/AP01_approaches_directory.md) (implemented, tagged)** — generalization anchor; inherited: no-mechanical-enforcement clause, Channel-B on-disk-is-truth/no-sweeps/fresh-reads, conflict-output shape, capture hard rule, `approaches:` as greppable-edge precedent. Carve-out: approach docs stay non-declaring — ECONOMY rationale only (grep reverse lookup + downstream declarations suffice; upstream declaration would be a redundant, drift-prone duplicate). AP01 stays unedited: content frozen; metadata migration is future DC01 work.
- **[DM01](../specs/discovery_moments/DM01_discovery_moments.md) (implemented, tagged; supersedes [MC01](../specs/minimal_configuration/MC01_directory_existence_gating.md))** — governance precedent for any future `events/` layer (flag-and-moment permission, lazy materialization, pure permission never a duty, user-initiated bootstrap). DC03 invocation rides user-initiated changes — not a proposal — but must never mutate into solicitation. No overlap otherwise; coherence checks fire after user-initiated changes, not agent proposals — shared bounding instinct only. DM01 remains un-roadmapped.
- **[SO01](../specs/spec_organization/SO01_spec_directory_organization.md) (stub)** — layout convention obeyed (`specs/document_coherence/`, `specs/event_log/`). SO01's category table gains `| EL | event log | specs/event_log/ |` when EL01 is created.
- **[code_quality roadmap](RM01_code_quality.md) / CQ04** — conceptual neighbours, not overlap. CQ04 absorbs DC03's cross-variant rollout tax (sequencing); DC04 extends the versionner (terminology guard vs its "commit coherence" step); CQ04's repo-internal tooling (a bottom-rung application of the sourcing ladder) is the precedent for DC's dogfooding allowance.
- **PROJECT_PLAN.md** — RM02 candidate ("document coherence & discovery", pending D2) partially resolved: the coherence strand roadmaps here; the discovery strand (DM01) does not. Projectplanner pass after acceptance.
- **VISION.md** — principle 3 (as amended 2026-09-04) is the charter; Directives over gates, Git owns history (one Origin line, no changelog), Agentic by default, Capability sourcing (shipped code is the ladder's bottom rung, so DC03's scan skill is a legitimate provisioning rather than an exception), principle 6 (projections = observability). Event-log horizon enters as EL01.
- **Git history** — no prior coherence machinery; old DC01 stub (commit f0fa837) deleted outright per user decision; git holds its record.

## Defer/drop candid assessment

- **Deferrable without harming ambition:** DC05, EL01 (already deferred by design; the stamp is its stand-in).
- **Not deferrable:** DC01, DC02. DC03 is the large item whose value is context isolation; if available time/energy runs out, Scenario B's stop-point after DC02(+DC04) is a legitimate coherent end state — DC03/DC05 rescheduled, not redesigned.
- **Dropped:** none. **Rejected:** claim-digests (see DC05); blocking enforcement rungs.
