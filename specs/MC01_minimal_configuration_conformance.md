---
code: MC01
size: small
modified_date: 2026-08-22
---

# Minimal-configuration conformance of agent prompts

## Introduction

VISION.md principle 7 ("Use what you need") makes vision + specs the minimum workflow; roadmaps, project plans, and approaches are opt-in. Agents may propose such documents when directly relevant but must never push. The orchestrator prompts currently violate this by unconditionally routing through `projectplanner` checks that presuppose a project plan exists — users running the minimal workflow get solicited for planning artifacts they never adopted.

## Current state

Three instances verified in `opencode_agentic/orchestrator.md`, present likewise in `pi/prompts/orchestrator.md`:

1. **VISION workflow step 3** — "Check if objectives and ambitions are mature enough to be concretized into a project plan." / "If that's the case call the `projectplanner` subagent to elaborate a project plan"
2. **Spec workflow step 14** — "Check with the `projectplanner` subagent if any updates to the project plan are needed"
3. **Roadmap workflow step 9** — "check with the `projectplanner` subagent if any updates to the project plan are needed"

Variant asymmetry: the `opencode/` variant has no orchestrator file, so it is unaffected by these specific instances; the corrections concern only the two orchestrator-bearing variants.

## Target state

`projectplanner` engagement becomes conditional on the user having adopted a project plan; agents serve the minimal workflow unless the user opts in. Phrased as directive-level corrections, consistent with VISION working rules.

**Out of scope:** the roadmap workflow nudging toward stub specs is fine — specs and stub specs are part of the minimal configuration per the user's ruling of 2026-08-22. Recorded so elaboration does not over-correct.

## Open questions

1. **Full audit.** Are there other principle-7 violations across all agent prompts in all three variants beyond the three instances (e.g. pushes toward roadmaps/approaches rather than plans)? An audit pass is needed during elaboration.
2. **Adoption signal.** How is "user has adopted a project plan" represented — presence of a plan document on disk, or an explicit user statement?
3. **Rollout coordination.** Should these corrections land together with AP01's implementation (same files) or as a separate change?
4. **AP01 conditionality.** Does conditionality also apply to the approaches directives once AP01 lands (its lazy-creation rule seems consistent already — confirm)?
5. **Naming.** Is "minimal-configuration conformance" the right frame, or too abstract?

## Related specs

No roadmaps exist yet; no roadmap link can be recorded. Origin: user pitch of 2026-08-22 following VISION principle 7 ratification.

### Depends upon (if applicable)
None decided — whether this lands together with or after AP01 is open question 3.

### Enables (if applicable)
None yet.

### Extends (if applicable)
None.

### Supersedes (if applicable)
None.

Light cross-reference for rollout coordination only: [AP01_approaches_directory](AP01_approaches_directory.md) touches the same prompt files (`orchestrator.md` among them); per VISION principle 4, nothing from AP01 is redescribed here.

## Technical details

None yet — stub.
