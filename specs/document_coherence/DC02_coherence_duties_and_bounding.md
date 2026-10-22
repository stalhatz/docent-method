---
code: DC02
size: medium
modified_date: 2026-10-22
---

# Coherence duties and bounding

## Introduction

DC01 draws the map; DC03 builds the executor; **DC02 is the rulebook** of the [document coherence roadmap](../../roadmaps/RM02_document_coherence.md) — it says what an agent must actually *do* when a managed document changes. Three questions:

- **When is a check owed?** Right after changing a document (check its declared neighbours), and lazily when opening a related document and noticing a tension — never as a background sweep.
- **What happens on conflict?** Surface it to the user; either side may change, or the user waves it through; nothing is silently fixed.
- **How far do the ripples go?** One hop to neighbours, then only if the user says so. Edits flow downhill as proposals, uphill only as questions. A frozen (implemented) document's *described system* is never changed to satisfy a living one; the text may be revised while it still describes the same system, and its metadata is exempt from that cut.

This is the elaborated target state of the original DC01 stub (deleted 2026-09-04; git holds its record) — its directive core migrates here, its open questions fold in as decisions. The roadmap's only purely behavioural spec: no format, no code, no agent file — just the law that DC01's graph runs on and DC03's detector applies.

## Current state

VISION principle 3 (as amended 2026-09-04) states the duty; AP01 implements a drafting-time version of it for the approaches layer only (consult-and-comply). Post-change coherence propagation across the other document pairs is unspecified — agents either re-read broadly or drift.

## Target state (sketch)

- Conflict-surface-not-silence, either-side resolution — per VISION principle 3 and by reference to AP01's mechanisms, never restating them (VISION principle 4).
- **Trigger model:** fires at write-time of the changed document and lazily at read-time of related documents; never sweeps.
- **Directional cascade:** up→down propagates as proposed edits; down→up only as surfaced questions.
- **Frozen-document cut:** an implemented document's described system is never changed to satisfy a living doc; the text may be revised at any time while it still describes the same system; conflicts with frozen docs resolve by changing the living side or recording the tension; frontmatter/indexing **metadata is exempt** from the cut (described-system/text rule: metadata on implemented docs is freely updatable, no exception ceremony).
- **Bounding:** one hop + user gate — transitivity is never discharged automatically.
- Advisory cap throughout: duties are obligations on agents, never mechanical gates (amended principle 3; *Directives over gates*).

## Open questions

1. **Interim home for the duties** before DC03 exists: orchestrator standing directive + template notes?
2. **One-hop measured on a typed edge** — does `extends` count in both directions?
3. **Interaction with AP01's signed-off-deviation path** — does coherence ever *trigger* a deviation proposal, and who routes it?

Resolved during elaboration (locked, not reopened):

- **Frozen-side-is-factually-wrong (2026-10-22).** A false statement about what was implemented, with no amendment spec or superseding spec correcting it, is kept for the record with a parenthetical correction beside it naming the actual behaviour; other factual errors — a wrong citation, a broken link, an outdated cross-reference, a presentation detail — are corrected directly. An implementation that is defective, incomplete, or has regressed under an unchanged described system takes a correction commit, which moves the implementation tag to the correcting commit.

## Related specs

Edges below are prose links; structured frontmatter edge fields arrive when DC01 lands.

### Depends upon (if applicable)
- [DC01_relation_graph](./DC01_relation_graph.md) — duties need declared edges to fire on.

### Enables (if applicable)
- [DC03_coherence_subagent](./DC03_coherence_subagent.md) — the detector is the protocol's execution home.

### Extends (if applicable)
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) — generalizes AP01's consult-and-comply and conflict-surfacing duties from the approaches layer to all managed document kinds.

### Supersedes (if applicable)
- The original DC01 stub "Document coherence protocol" (2026-08-22, deleted 2026-09-04) — this spec is its elaborated target state.

## Technical details

None yet — stub.
