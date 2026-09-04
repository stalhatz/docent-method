---
code: DC05
size: medium
modified_date: 2026-09-04
---

# Section contracts

## Introduction

Map (DC01), rulebook (DC02), detector (DC03), stamps (DC04) — one expense remains: **what does a check actually *read*?** Today: whole files against whole files. But relations never really bind documents; they bind *sections* — a spec's `Target state` answers a roadmap's table row about that spec, not the roadmap entire. DC05 makes an edge name its endpoints, so a check reads two named paragraphs and escalates to full files only on suspicion. The rejected alternative is recorded on purpose: **claim-digests** (compare a summary first, full-read on mismatch) — a digest is a materialized derivative that goes stale exactly when its section changes, the recursion problem the stamp trick solves for whole documents but not for claims.

## Current state

Templates already give section headings near-stable shapes across the corpus, but nothing declares which pairs are contractual, and a coherence check (once DC03 exists) compares whole files by default.

## Target state (sketch)

- Section-anchor conventions on existing template shapes.
- A canonical binding table: which section pairs are contractual across document kinds (e.g. spec `Target state` ↔ roadmap planned-specs table row).
- Scan's comparison step reads the named section pair; full-file read is the escalation path only.
- Recorded rejected alternative: **claim-digests** (two-tier compare) — a digest is a materialized derivative that goes stale exactly when its section changes (recursion problem), contrary to the no-materialization stance; may resurface if section reads stay too expensive.

## Open questions

1. **Anchor convention** — heading names as stable keys given fixed templates, or explicit ids at all?
2. **Canonical binding table** — enumerate the contractual section pairs across doc kinds.
3. **Renamed/deleted contracted section mid-edit** — dangling-anchor check behaviour (rides on DC03).
4. **Graceful degradation** in projects adopting only some layers.

## Related specs

Edges below are prose links; structured frontmatter edge fields arrive when DC01 lands.

### Depends upon (if applicable)
- [DC01_relation_graph](./DC01_relation_graph.md) — edges are what gain section endpoints.
- [DC02_coherence_duties_and_bounding](./DC02_coherence_duties_and_bounding.md) — refines the comparison cost of a working protocol.
- [DC04_staleness_detection](./DC04_staleness_detection.md) — whole-doc stamps are the coarse pre-filter.
- [DC03_coherence_subagent](./DC03_coherence_subagent.md) — lands last by design: presupposes a working detector.

### Enables (if applicable)
None yet.

### Extends (if applicable)
None.

### Supersedes (if applicable)
None.

## Technical details

None yet — stub.
