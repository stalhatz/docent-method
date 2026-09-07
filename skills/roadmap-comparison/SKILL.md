---
name: roadmap-comparison
description: Compares the state of the project's roadmaps side by side and argues which one to pursue next. Use when deciding between epics or reviewing roadmap progress.
---

# Roadmap Comparison

Compare the current state of all roadmaps and recommend which one to pursue next, with a justification.

## When to use
- "Compare the roadmaps"
- "Which roadmap should we focus on next?"
- "Show me the state of our roadmaps"

## Who executes this
This skill is executed by the **roadmap agent** (the orchestrator delegates the request to it).

## Procedure

1. **Read the context**
   - `VISION.md` for long-term ambitions.
   - `PROJECT_PLAN.md` (if present) for the objective hierarchy and current focus.
   - Every file in `roadmaps/`.

2. **Extract per roadmap**:
   - **Ambition** — the long-term goal from its `## Long-term ambition`.
   - **Specs involved** — which specs it sequences (from the mermaid diagrams and prose).
   - **Progress** — how many of its specs are implemented vs planned vs stubs.
   - **Dependencies / blockers** — what the roadmap is waiting on.
   - **Selected scenario** — the chosen sequence and why.

3. **Build a comparison table**:

   | Roadmap | Ambition | Progress (impl / planned / stub) | Blockers | Momentum / value |

   - **Progress**: e.g. `2/5 done (1 stub)`.
   - **Blockers**: what must happen before it can move forward.
   - **Momentum / value**: how close it is to delivering its ambition and how much that ambition matters per `VISION.md` / `PROJECT_PLAN.md`.

4. **Recommend which roadmap to pursue next**. Weigh:
   - **Vision alignment** — how directly it serves the stated objectives.
   - **Progress / momentum** — an almost-complete roadmap usually beats a fresh one (finish what you started).
   - **Unblocking value** — does advancing it unlock other roadmaps or specs?
   - **Risk** — does it retire a big unknown (market, technical)?
   - **Effort to next milestone** — what's the cheapest next step with the most value.

5. **Output format**:

   - The comparison table.
   - **Recommendation:** "Pursue `<roadmap>` next because ..." (2–4 sentences: alignment, momentum, what it unblocks).
   - **Why not the others:** one line per non-chosen roadmap.
   - **First concrete move:** e.g. "Plan spec `<code>` of this roadmap", "Elaborate stub `<code>`", "Create stub specs to cover gap X".

Be ready to argue for deferring or dropping a roadmap entirely if it has weak vision alignment or is permanently blocked.

## Spec-semantics guard

Respect the no-split rule: never recommend splitting a managed-spec to fit a size bucket (never split to fit) — minimization stops at notional conciseness and independent E2E-testable surface. Scope same-level comparisons to siblings in the same roadmap/category only — compare siblings in the same roadmap or category, never across categories or roadmaps. Treat the managed-spec's `size:` frontmatter as ground truth for effort (link, never duplicate it).
