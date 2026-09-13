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
   - For each candidate read its `maturity` score (1–10) beside dependency readiness and `size`; a non-implemented spec missing the field is a drafting failure, not silently tolerated.
   - The interactive default threshold favours **7 and above** as planning candidates; it is stated where the selection happens, is user-approvable and overridable, and shapes recommendations only — it never blocks or gates. Specs **below the threshold** are routed to a non-planning terminal (elaborate the stub first, or answer open questions before planning), never silently dropped.

3. **Pick the best one** by weighing, in order:
   1. **Readiness** — it can start now (hard constraint).
   2. **Roadmap/project priority** — does it serve the current focus of a roadmap or `PROJECT_PLAN.md`?
   3. **Unblocking value** — does it enable other specs?
   4. **Risk reduction** — does it remove a big unknown early?
   5. **Effort vs value** — smallest spec that delivers the most.
   6. **Maturity threshold** — the score routes a below-threshold candidate to elaborate the stub first or to answer open questions before planning instead of dropping it; a user override that plans a below-threshold spec is served.

4. **Justify the pick** in a short paragraph:
   - Why this spec now (dependencies, priority, unblocking, and the maturity reading beside dependency readiness, never merged into it).
   - Why not the runner-up.
   - What to do first: plan it (if full spec), elaborate it (if stub), or answer its open questions first; say how the maturity threshold routed the pick.

   Use the score to choose among the non-planning terminals for below-threshold specs — elaborate the stub first, or answer open questions before planning — rather than dropping them; the score never blocks, gates, or freezes anything.

5. **Output format**:

   > **Best next spec: `<code>` – `<name>`**
   > **Maturity:** `<score>/10` — (one-line rationale; how it routed the pick)
   > **Why:** (2–3 sentences)
   > **Runner-up:** `<code>` – `<name>` (why it lost)
   > **Next action:** e.g. "Call the planner to plan this spec", "Elaborate the stub first", "Answer open questions before planning".

If no spec is ready, output: **"Nothing is ready yet. Blockers: ... (list). Recommended first move: ..."**

## Maturity guard

Read the score as the spec's maturity judgement, not a project age. A score contradicted by visible evidence — for example a score of 10 beside a listed question requiring the user — surfaces the discrepancy to the user rather than being silently trusted or auto-corrected; nothing blocks and nothing recomputes mechanically.

## Spec-semantics guard

Respect the no-split rule: never recommend splitting a managed-spec to fit a size bucket (never split to fit) — minimization stops at notional conciseness and independent E2E-testable surface. Scope same-level comparisons to siblings in the same roadmap/category only — compare siblings in the same roadmap or category, never across categories or roadmaps. Treat the managed-spec's `size:` frontmatter as ground truth for effort (link, never duplicate it).
