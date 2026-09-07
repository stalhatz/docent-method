---
name: next-specs-candidates
description: Lists the next potential specs to tackle as a table (spec code, spec name, dependencies, rationale). Use when deciding what to work on next, choosing the next spec, or reviewing the candidate backlog.
---

# Next Specs Candidates

Produce a table of the next potential specs to tackle, so the user can choose what to implement next.

## When to use
- "What specs should we tackle next?"
- "Show me the next candidates / the candidate backlog"
- "Which spec is ready to be planned?"

## Who executes this
This skill is executed by the **spec agent** (the orchestrator delegates the request to it).

## Procedure

1. **Read the landscape**
   - Scan the `specs/` folder.
   - For each spec read the frontmatter (`code`, `implemented_git_tag`, `superseded`) and the `## Related specs` section.
   - Scan `roadmaps/` and `PROJECT_PLAN.md` (if present) for stated priorities.

2. **Classify each spec**
   - Implemented (has `implemented_git_tag`) → not a candidate.
   - Superseded (`superseded: true`) → not a candidate.
   - Planned or stub → candidate.

3. **Determine readiness** for each candidate:
   - A spec is **ready** when all specs in its `### Depends upon` list are implemented.
   - A spec is **blocked** when at least one dependency is not yet implemented.
   - A **stub** is a candidate but must first be elaborated into a full spec.
   - Note the `size` (small/medium/big) from the frontmatter.

4. **Score the rationale** for each candidate. Consider:
   - **Readiness**: dependencies satisfied → can start now.
   - **Priority signals**: mentioned in a roadmap's current focus, in `PROJECT_PLAN.md`, or requested by the user.
   - **Unblocking value**: specs that unlock other candidates.
   - **Effort vs value**: size against the value it delivers.
   - **Open questions**: count of unresolved `## Open questions` (fewer = closer to planning).

5. **Build the table** with columns:

   | Spec code | Spec name | Dependencies | Rationale for next |
   |-----------|-----------|--------------|--------------------|

   - `Spec code` = the `code:` frontmatter value (e.g. `AU01`).
   - `Spec name` = the spec title.
   - `Dependencies` = comma-separated dependency spec codes, marking the ones not yet implemented (e.g. `PA01, PAY02*` where `*` = not implemented).
   - `Rationale for next` = one short sentence (e.g. *"All deps implemented; roadmap MVP focus; small."*).

6. Sort by recommended order: ready specs first (by unblocking value and roadmap priority), then blocked ones (by what they wait on), stubs last.

7. Present the table to the user. If nothing is ready, say so and state what must happen first (implement dependencies, elaborate stubs, answer open questions).

## Spec-semantics guard

Respect the no-split rule: never recommend splitting a managed-spec to fit a size bucket (never split to fit) — minimization stops at notional conciseness and independent E2E-testable surface. Scope same-level comparisons to siblings in the same roadmap/category only — compare siblings in the same roadmap or category, never across categories or roadmaps. Treat the managed-spec's `size:` frontmatter as ground truth for effort (link, never duplicate it).
