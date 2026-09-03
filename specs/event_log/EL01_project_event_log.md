---
code: EL01
size: big
modified_date: 2026-08-31
---

# Project event log

## Introduction

VISION lists a tentative horizon: capture **what slips between documents and git** — rejected alternatives, signed-off deviations from approaches, incident/QA narratives, decision chronology. Everything a journal would hold today evaporates with the context window. EL01 is that horizon's first spec, built as **two objects with different lifetimes**: a short-lived **queue** facing coherence (change events record which edges/sections they touched; scans consume pending events; consumption *is* compaction), and a permanent **journal** whose bloat control is AP01's capture hard rule made structural — only user-confirmed, **non-derivable** items are ever written; anything re-derivable from git or current document state is by definition not an event. DC04's stamp is the queue's degenerate one-line form; this spec generalizes it. The stub is hosted by the [document coherence roadmap](../../roadmaps/document_coherence.md) but deliberately scoped beyond it, and deferred by design — the epic functions without it.

## Current state

Git and current document state are the project's only memory; everything a journal would hold evaporates with context windows. For coherence, DC04's commit-time edge match already produces candidate-check notes at the same chokepoint where `change` events would land.

## Target state (sketch)

- **Queue/journal duality** (roadmap-level constraint, binding): queue — coherence-facing, short-lived; change events record touched edges/sections, scans consume pending events and update stamps, consumed events become garbage. Journal — permanent memory, per-entry user-confirmed, non-derivable writes only.
- Kinds: `change` (queue), `decision`, `deviation`, `rejection`, `qa` (journal).
- Grep-ability: one entry per event, flat structured header (date / actor-doc / kind / refs), sharded by time (e.g. `events/2026-Q3.md`); must ship event-query command sheets per the tooling stance (we define the format, we ship the commands).
- Coherence payoff: replaces stamp-based staleness with incremental invalidation.
- Optional `events/` layer adopts MC01's pattern: directory existence as adoption signal, lazy materialization, purely-negative gate, never seeded.

## Open questions

1. **Folder / shard granularity** — `events/2026-Q3.md`? Monthly?
2. **Header grammar** — date / actor-doc / kind / refs — anything else?
3. **Change auto-write** — is a `change` event written automatically at the versionner chokepoint or agent-proposed post-change? Does DC04's chokepoint grow a queue-append duty in the same commit, or does EL01 own that wholesale?
4. **Journal confirmation UX** — per-entry vs batch-confirm (AP01's hard rule implies per-entry).
5. **Queue retention/GC** beyond consumption-is-compaction.
6. **Gating form** under MC01 — `events/` absent ⇒ fully silent?
7. **One spec or split** queue vs journal at elaboration (user decision 2026-08-31: one stub now, split if elaboration warrants).

## Related specs

Edges below are prose links; structured frontmatter edge fields arrive when DC01 lands.

### Depends upon (if applicable)
- [DC01_relation_graph](../document_coherence/DC01_relation_graph.md) — events reference edges.
- [DC04_staleness_detection](../document_coherence/DC04_staleness_detection.md) — the stamp is the degenerate queue this spec generalizes.

### Enables (if applicable)
- The full event-driven trigger model for the coherence roadmap (pending-event consumption replaces stamp-only triggers).

### Extends (if applicable)
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) — its capture hard rule becomes the journal's structural write discipline.
- [MC01_directory_existence_gating](../minimal_configuration/MC01_directory_existence_gating.md) — its gating pattern governs the optional `events/` layer.

### Supersedes (if applicable)
- [DC04](../document_coherence/DC04_staleness_detection.md)'s stamp-only trigger model, once EL01's queue lands (stamps remain as the fallback in unadopted projects).

## Technical details

None yet — stub.
