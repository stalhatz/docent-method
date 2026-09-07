---
name: best-next-spec
description: Recommends the single best next spec to tackle, with justification. Use when you need a decisive pick for what to work on next.
---

# Best Next Spec

Recommend exactly one spec as the best next thing to tackle, with a clear justification.

## When to use
- "What is the best next spec to tackle?"
- "What should we work on now?"
- "Which spec should I plan next?"

## Who executes this
This skill is executed by the **spec agent** (the orchestrator delegates the request to it).

## Procedure

1. Run the analysis from the `next-specs-candidates` skill (read `specs/`, `roadmaps/`, `PROJECT_PLAN.md`; classify; compute readiness and rationale).

2. **Shortlist** the candidates:
   - Ready candidates (all dependencies implemented, not superseded, not already implemented).
   - Exclude stubs unless no full spec is ready (if only stubs are available, say the best move is to elaborate a specific stub).

3. **Pick the best one** by weighing, in order:
   1. **Readiness** — it can start now (hard constraint).
   2. **Roadmap/project priority** — does it serve the current focus of a roadmap or `PROJECT_PLAN.md`?
   3. **Unblocking value** — does it enable other specs?
   4. **Risk reduction** — does it remove a big unknown early?
   5. **Effort vs value** — smallest spec that delivers the most.

4. **Justify the pick** in a short paragraph:
   - Why this spec now (dependencies, priority, unblocking).
   - Why not the runner-up.
   - What to do first: plan it (if full spec), elaborate it (if stub), or answer its open questions first.

5. **Output format**:

   > **Best next spec: `<code>` – `<name>`**
   > **Why:** (2–3 sentences)
   > **Runner-up:** `<code>` – `<name>` (why it lost)
   > **Next action:** e.g. "Call the planner to plan this spec", "Elaborate the stub first", "Answer open questions before planning".

If no spec is ready, output: **"Nothing is ready yet. Blockers: ... (list). Recommended first move: ..."**

## Spec-semantics guard

Respect the no-split rule: never recommend splitting a managed-spec to fit a size bucket (never split to fit) — minimization stops at notional conciseness and independent E2E-testable surface. Scope same-level comparisons to siblings in the same roadmap/category only — compare siblings in the same roadmap or category, never across categories or roadmaps. Treat the managed-spec's `size:` frontmatter as ground truth for effort (link, never duplicate it).
