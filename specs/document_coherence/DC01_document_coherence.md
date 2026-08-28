---
code: DC01
size: small
modified_date: 2026-08-22
---

# Document coherence protocol

## Introduction

This stub operationalizes principle 3 of [VISION.md](../VISION.md) ("Documentation auto-updates"): apart from frozen/read-only documents (e.g. implemented specs), a change in one managed document should trigger a coherence check against the documents it relates to — vision ↔ roadmap ↔ spec ↔ project plan ↔ approach — resolving each tension by changing one side or the other, with the transitive property applying throughout. The spec must be **generic**: it covers all managed document kinds and their pairs, not just approaches. Origin: user pitch of 2026-08-22, recorded in VISION.md principle 3 and Future directions.

## Current state

AP01 implements drafting-time compliance for the approaches layer only (consult-and-comply). Post-change coherence propagation across all document pairs is currently unspecified.

## Target state

Directive-level coherence duties on agents after any managed document changes: conflicts surface to the user, either side may change, propagation applies transitively, and frozen documents are exempt. Explicitly no mechanical gates, sweeps, or tooling — directives only, consistent with VISION working rules.

## Open questions

1. **Renaming.** Is "document coherence protocol" too grandiose? What would a more modest name be?
2. **Scope of pairs.** Which document relations are first-class (spec↔roadmap, roadmap↔projectplan, spec↔approach, …) versus derived/transitive-only?
3. **Firing time.** Do coherence checks fire at write-time of the changed document only, or also lazily at read-time of related documents? (Must stay directive-level either way.)
4. **Bounding transitivity.** How is transitive propagation bounded so it does not create unbounded cascade obligations?
5. **Frozen documents.** Implemented specs are immutable truth-states — what does coherence mean when a living document conflicts with a frozen one?
6. **Parsimony.** How should the duties be phrased without duplicating AP01's consult-and-comply text (VISION principle 4)?

## Related specs

No roadmaps exist yet; no roadmap link can be recorded. No other specs besides AP01.

### Depends upon (if applicable)
None.

### Enables (if applicable)
None yet.

### Extends (if applicable)
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) – generalizes AP01's conflict-surfacing behaviour beyond the approaches layer to every document pair. Per VISION principle 4 (parsimony), this spec must NOT redescribe AP01's mechanisms; it references them.

### Supersedes (if applicable)
None.

## Technical details

None yet — stub.
