---
code: DC03
size: medium
maturity: 4
modified_date: 2026-09-16
approaches: [runtime-idiom-parity, skills-location]
---

# Coherence subagent

## Introduction

DC01 draws the map, DC02 writes the rulebook — DC03 asks: **who actually executes the checks, and where do they run?** Today the answer is bad on both counts: coherence duties, where they exist at all, are scattered as prose across the orchestrator/spec/roadmap/projectplanner prompts of each runtime variant, and every check spends the orchestrator's own context window — precisely the cost that makes a check skippable. DC03 proposes a dedicated `coherence` subagent: **read-only** (a detector, never a resolver — fixes route back through the owning agents), invoked by the orchestrator only after user-initiated document changes, scanning in a disposable context window and returning a compact verdict sheet. Two big savings in one move: **context isolation** (the orchestrator never pays for the corpus — the roadmap's single biggest token saving) and a **single home for the protocol** (one prompt file instead of duties replicated across four agents × two variants). Its method: the canonical grep commands, formalized as a `coherence-scan` skill.

## Current state

Coherence duties, where they exist at all, live scattered as prose across the orchestrator/spec/roadmap/projectplanner prompts in the two runtime variants (`opencode_agentic/`, `pi/prompts/`); every check pays in the orchestrator's own context window, which is precisely the cost that makes checks skippable.

## Target state (sketch)

- `coherence` subagent in both runtime variants; invoked ONLY by the orchestrator, only after user-initiated managed-document changes — never self-initiating (mirrors DM01's anti-solicitation bounds).
- Deny-all writes, report-only: detector never resolver — resolution routes through the owning agents.
- Verdict = edge list + stale/conflicting/dangling entries + recommended owner per finding, in AP01's conflict-output shape (provisions / proposed resolution / question to user).
- Method: a **`coherence-scan` skill carrying the canonical commands** — DC01's command-sheet recipes (forward-edge read, reverse-edge `grep -l`, stamp comparison) as agent-runnable verbatim lines (we define the format, we ship the commands). Placement obeys the [skills-location](../../approaches/skills-location.md) approach: `skills/` → `.agents/skills`, never runtime-private.
- Role precedent: `approach` owns writes to one document family; `coherence` owns reads across all families.
- Prompt capped to protocol + output shape (prompt-bloat risk guard).

## Open questions

1. **Verdict shape** — exact fields; per-finding owner recommendation.
2. **Skill packaging** — coherence-scan shipped with DC03 or fast-follow (placement obeys skills-location either way).
3. **Multi-turn relay** when the verdict needs user input (subagents can't talk to the user directly).
4. **Permissions** — read-only bash beyond deny-all (`git log`, `grep`, `find`)?
5. **Orchestrator wiring** — standing directive vs workflow step (AP01's non-procedural placement precedent vs DC04's chokepoint note).
6. **Rollout checklist** given CQ04 templates if landed first; size medium→big at elaboration.

## Related specs

Edges below are prose links; structured frontmatter edge fields arrive when DC01 lands.

### Depends upon (if applicable)
- [DC01_relation_graph](./DC01_relation_graph.md) — the graph is the scan substrate.
- [DC02_coherence_duties_and_bounding](./DC02_coherence_duties_and_bounding.md) — the protocol it enforces.
- [DC04_staleness_detection](./DC04_staleness_detection.md) — soft: feeds the verdict sheet's cheapest row.
- [CQ04_prompt_single_source_of_truth](../code_quality/CQ04_prompt_single_source_of_truth.md) — soft, advisory sequencing (not prerequisite): single-sourced prompts make DC03 author once instead of ×2.

### Enables (if applicable)
- [DC05_section_contracts](./DC05_section_contracts.md) — section-level comparison presupposes a working detector.

### Extends (if applicable)
- [AP01_approaches_directory](../approaches/AP01_approaches_directory.md) — mirrors its conflict-output shape and subagent role pattern (write-owning `approach` vs read-across `coherence`).

### Supersedes (if applicable)
None — supersedes the *duplication* of duties across prompts by consolidating, not by deleting.

## Technical details

None yet — stub. Rollout is two-variant (`opencode_agentic/`, `pi/prompts/`); the coordinator-less `opencode/` tree is retired by [CQ06_agentic_default_deployment](../code_quality/CQ06_agentic_default_deployment.md), so no embedded-directive twin is planned for it.
