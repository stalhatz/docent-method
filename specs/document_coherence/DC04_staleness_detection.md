---
code: DC04
size: small
modified_date: 2026-09-04
---

# Staleness detection

## Introduction

DC02's rule says "check your neighbours after a change" — which begs the question: **how do you know a neighbour actually needs checking, without reading it?** DC04 answers with one trick: every document already carries a `modified_date` stamp, so staleness is a **one-line comparison, not a re-read** — if the related document's stamp is older than the change, a check is owed; if not, move on, zero tokens spent. The comparison plugs into two moments that run for free anyway: **at commit time** (the versionner already holds the list of files being committed; matching those paths against declared edges yields an advisory note — nothing is blocked) and **at read time** (an agent opening a document learns what it *owes*, not what it re-reads). The stamp is the only materialized datum the roadmap's tooling stance permits — per-document, so it can't drift — and the commit-time note is the degenerate one-line seed that EL01's queue later generalizes.

## Current state

`modified_date` frontmatter is an existing convention across specs, roadmaps and approach documents — carried, but compared by nobody. The versionner already lists staged paths (terminology guard: its step 4 "Detect commit coherence" is commit-message ↔ staged-files atomicity, unrelated to document coherence — this spec's addition must phrase distinctly).

## Target state (sketch)

- Stamps on all managed docs (convention formalized).
- Commit-time chokepoint: versionner matches staged document paths against DC01's declared edges → candidate-check note. Purely advisory — **nothing blocks a commit**.
- Lazy read-time duty: an agent encountering a doc learns what it owes, not what it re-reads.
- Ships (or, landing after DC01, references) the stamp-comparison recipe — exact commands for agents to run verbatim.
- Stamp-vs-changelog line: `modified_date` is currency metadata, not history (Git owns history).

## Open questions

1. **Which stamp wins when a doc changes without semantic change** (typo fixes vs relation-bearing edits — does `modified_date` lie?).
2. **Chokepoint output form** — note in the versionner's report or a separate orchestrator hand-off?
3. **Phrasing guard** — never readable as blocking the commit (advisory cap).
4. **Queue seed** — is the chokepoint note the degenerate `change` event that EL01's queue generalizes?

## Related specs

Edges below are prose links; structured frontmatter edge fields arrive when DC01 lands.

### Depends upon (if applicable)
- [DC01_relation_graph](./DC01_relation_graph.md) — edges to match staged paths against.

### Enables (if applicable)
- [DC03_coherence_subagent](./DC03_coherence_subagent.md) — the verdict sheet's staleness row.
- [EL01_project_event_log](../event_log/EL01_project_event_log.md) — its queue generalizes this spec's chokepoint note.

### Extends (if applicable)
None.

### Supersedes (if applicable)
None.

## Technical details

None yet — stub.
